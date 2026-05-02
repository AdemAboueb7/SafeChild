/// Helpers communs pour absorber les variantes de schéma Firestore
/// produites par la partie embarquée SafeChild.
///
/// Le firmware ESP32 publie aujourd'hui des documents avec des formats
/// hétérogènes (timestamp en string `"2026-04-28 11:24:37"` ou en int
/// d'uptime, types `CALM`/`MILD`/`CRY_MILD`/etc.). Ces utilitaires
/// centralisent le parsing pour que le reste de l'app travaille avec
/// des valeurs normalisées.
library;

class FirestoreParse {
  /// Lit un nombre depuis un document Firestore quelle que soit sa
  /// représentation (int, double, string, null).
  static double? toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static int? toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String? toStr(dynamic value) {
    if (value == null) return null;
    final s = value.toString().trim();
    return s.isEmpty ? null : s;
  }

  /// Tente de convertir un timestamp Firestore embarqué en `DateTime`.
  ///
  /// Formats supportés :
  /// - chaîne `"2026-04-28 11:24:37"` (fuseau Tunisie UTC+2 selon le rapport)
  /// - chaîne ISO `"2026-04-28T11:24:37"`
  /// - int en millisecondes Unix (>= 10^12)
  /// - int en secondes Unix (>= 10^9)
  /// - sinon `null` (uptime ESP32 par exemple)
  static DateTime? toDateTime(dynamic value) {
    if (value == null) return null;
    if (value is String) {
      final iso = value.contains('T') ? value : value.replaceFirst(' ', 'T');
      final parsed = DateTime.tryParse(iso);
      if (parsed != null) return parsed;
      return null;
    }
    if (value is num) {
      final v = value.toInt();
      if (v >= 1000000000000) {
        return DateTime.fromMillisecondsSinceEpoch(v);
      }
      if (v >= 1000000000) {
        return DateTime.fromMillisecondsSinceEpoch(v * 1000);
      }
      return null;
    }
    return null;
  }

  /// Retourne une clé numérique de tri "récence" quelle que soit la forme
  /// du timestamp (DateTime absolu, epoch, compteur uptime).
  ///
  /// - Si `timestamp` est un DateTime absolu, on retourne ms epoch.
  /// - Si c'est un entier uptime/compteur, on retourne l'entier.
  /// - Si absent/non exploitable, on retourne `null`.
  static int? toRecencyKey(dynamic value) {
    final dt = toDateTime(value);
    if (dt != null) {
      return dt.millisecondsSinceEpoch;
    }
    return toInt(value);
  }

  /// Compare deux documents Firestore par leur champ `timestamp`,
  /// du plus récent au plus ancien. Les documents non datables
  /// passent en fin de liste.
  static int compareByTimestampDesc(
    Map<String, dynamic> a,
    Map<String, dynamic> b,
  ) {
    final da = toDateTime(a['timestamp']);
    final db = toDateTime(b['timestamp']);
    if (da == null && db == null) return 0;
    if (da == null) return 1;
    if (db == null) return -1;
    return db.compareTo(da);
  }

  /// Compare deux documents par récence avec fallback sur compteur uptime.
  /// Permet de garder l'UI réactive même si le firmware envoie des timestamps
  /// non absolus (ex: secondes depuis démarrage).
  static int compareByRecencyDesc(
    Map<String, dynamic> a,
    Map<String, dynamic> b,
  ) {
    final ka = toRecencyKey(a['timestamp']);
    final kb = toRecencyKey(b['timestamp']);
    if (ka == null && kb == null) return 0;
    if (ka == null) return 1;
    if (kb == null) return -1;
    return kb.compareTo(ka);
  }
}

/// Niveau global de l'état bébé déduit du champ `type` de `detections`.
enum CryStatus { calm, mild, high }

extension CryStatusX on CryStatus {
  String get id => switch (this) {
        CryStatus.calm => 'calm',
        CryStatus.mild => 'mild',
        CryStatus.high => 'high',
      };

  bool get isAlert => this == CryStatus.high;
}

/// Normalise les valeurs `type` rencontrées dans `detections` vers un
/// statut cohérent pour l'UI.
CryStatus parseCryStatus(dynamic raw) {
  final s = (FirestoreParse.toStr(raw) ?? '').toUpperCase();
  if (s.contains('HIGH')) return CryStatus.high;
  if (s.contains('MILD')) return CryStatus.mild;
  if (s == 'CRY') return CryStatus.mild;
  return CryStatus.calm;
}

/// Familles de l'écran d'alertes (pills `Crying`, `Danger`, `System`).
enum AlertCategory { crying, danger, system, connection }

extension AlertCategoryX on AlertCategory {
  String get id => switch (this) {
        AlertCategory.crying => 'crying',
        AlertCategory.danger => 'danger',
        AlertCategory.system => 'system',
        AlertCategory.connection => 'connection',
      };
}

/// Mapping des codes embarqués `ALERT_*` vers les catégories UI.
AlertCategory parseAlertCategory(String code) {
  final c = code.toUpperCase();
  if (c == 'ALERT_CRY_HIGH' ||
      c == 'ALERT_GAZ' ||
      c == 'ALERT_TEMP_FROID' ||
      c == 'ALERT_TEMP_CHAUD') {
    return AlertCategory.danger;
  }
  if (c == 'ALERT_CRY_MILD') return AlertCategory.crying;
  if (c == 'ALERT_HUM_SEC' || c == 'ALERT_HUM_HUMIDE') {
    return AlertCategory.system;
  }
  return AlertCategory.system;
}

/// Titre humain pour un code d'alerte embarqué.
String alertTitleFromCode(String code) {
  switch (code.toUpperCase()) {
    case 'ALERT_CRY_HIGH':
      return 'Prolonged crying detected';
    case 'ALERT_CRY_MILD':
      return 'Crying detected';
    case 'ALERT_GAZ':
      return 'Gas detected in the room';
    case 'ALERT_TEMP_FROID':
      return 'Room is too cold';
    case 'ALERT_TEMP_CHAUD':
      return 'Room is too warm';
    case 'ALERT_HUM_SEC':
      return 'Air is too dry';
    case 'ALERT_HUM_HUMIDE':
      return 'Air is too humid';
    default:
      return code;
  }
}

/// Description humaine d'une alerte, basée sur les données environnementales.
String alertDescriptionFromCode(String code, Map<String, dynamic> data) {
  final temp = FirestoreParse.toDouble(data['temperature']);
  final hum = FirestoreParse.toDouble(data['humidite']);
  final gas = FirestoreParse.toInt(data['gaz']);
  switch (code.toUpperCase()) {
    case 'ALERT_CRY_HIGH':
      return 'Multiple cry episodes detected. Check on your baby.';
    case 'ALERT_CRY_MILD':
      return 'A short crying episode was detected.';
    case 'ALERT_GAZ':
      return gas != null
          ? 'Gas sensor reading is high (MQ2: $gas).'
          : 'Gas sensor reading is high.';
    case 'ALERT_TEMP_FROID':
      return temp != null
          ? 'Room temperature dropped to ${temp.toStringAsFixed(1)}°C.'
          : 'Room temperature is below the safe range.';
    case 'ALERT_TEMP_CHAUD':
      return temp != null
          ? 'Room temperature reached ${temp.toStringAsFixed(1)}°C.'
          : 'Room temperature is above the safe range.';
    case 'ALERT_HUM_SEC':
      return hum != null
          ? 'Humidity dropped to ${hum.toStringAsFixed(0)}%.'
          : 'Air is drier than recommended.';
    case 'ALERT_HUM_HUMIDE':
      return hum != null
          ? 'Humidity reached ${hum.toStringAsFixed(0)}%.'
          : 'Air is more humid than recommended.';
    default:
      return 'Sensor reading outside safe range.';
  }
}

/// Format court "HH:mm" pour les listes d'événements ; renvoie "—" si
/// le timestamp ne peut pas être interprété.
String formatShortTime(dynamic raw) {
  final dt = FirestoreParse.toDateTime(raw);
  if (dt == null) return '—';
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

/// Format jour relatif ("Today", "Yesterday", "DD/MM").
String formatRelativeDay(dynamic raw) {
  final dt = FirestoreParse.toDateTime(raw);
  if (dt == null) return 'Earlier';
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final eventDay = DateTime(dt.year, dt.month, dt.day);
  final diffDays = today.difference(eventDay).inDays;
  if (diffDays == 0) return 'Today';
  if (diffDays == 1) return 'Yesterday';
  return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';
}
