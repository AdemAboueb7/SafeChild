import '../utils/firestore_helpers.dart';

/// Snapshot temps réel du bébé tel qu'affiché dans le dashboard parent.
///
/// Il est dérivé de la dernière détection enrichie publiée par la carte
/// embarquée dans la collection `detections` (voir
/// [docs/ARCHITECTURE_SAFECHILD.md](../../../docs/ARCHITECTURE_SAFECHILD.md)
/// et le rapport scénarios).
class DashboardState {
  const DashboardState({
    this.status = CryStatus.calm,
    this.temperature = 22,
    this.humidity = 55,
    this.pressure,
    this.gas = 0,
    this.lightLabel = 'CLAIR',
    this.lightValue,
    this.comfort = 'IDEAL',
    this.cryCount = 0,
    this.cryDurationSeconds = 0,
    this.crySessions = 0,
    this.lastEventAt,
    this.babyName = '',
    this.rawType,
  });

  final CryStatus status;
  final int temperature;
  final int humidity;
  final double? pressure;
  final int gas;
  final String lightLabel;
  final int? lightValue;
  final String comfort;
  final int cryCount;
  final int cryDurationSeconds;
  final int crySessions;
  final DateTime? lastEventAt;
  final String babyName;
  /// Valeur brute du champ `type` Firestore, utile pour le debug.
  final String? rawType;

  bool get isAlert => status == CryStatus.high;

  /// Niveau sonore approximatif déduit de l'état détecté
  /// (l'embarqué actuel n'expose pas de niveau dB direct).
  int get soundLevel {
    switch (status) {
      case CryStatus.calm:
        return 30;
      case CryStatus.mild:
        return 65;
      case CryStatus.high:
        return 90;
    }
  }

  String get airQuality {
    if (gas <= 0) return 'Unknown';
    if (gas < 600) return 'Good';
    if (gas < 1200) return 'Fair';
    return 'Poor';
  }

  /// Construit l'état dashboard à partir d'un document `detections`
  /// enrichi (avec `type` et capteurs). Les documents minimalistes
  /// (`detection: CRY|NO_CRY`) ne doivent pas être passés ici.
  factory DashboardState.fromDetection(Map<String, dynamic> data) {
    final temp = FirestoreParse.toDouble(data['temperature']);
    final hum = FirestoreParse.toDouble(data['humidite']);
    final pressure = FirestoreParse.toDouble(data['pression']);
    final gas = FirestoreParse.toInt(data['gaz']) ?? 0;
    final ldr = FirestoreParse.toInt(data['ldr_valeur']);
    return DashboardState(
      status: parseCryStatus(data['type'] ?? data['detection']),
      temperature: temp?.round() ?? 22,
      humidity: hum?.round() ?? 55,
      pressure: pressure,
      gas: gas,
      lightLabel: FirestoreParse.toStr(data['lumiere']) ?? 'CLAIR',
      lightValue: ldr,
      comfort: FirestoreParse.toStr(data['confort_bebe']) ?? 'IDEAL',
      cryCount: FirestoreParse.toInt(data['cry_count']) ?? 0,
      cryDurationSeconds: FirestoreParse.toInt(data['duree_cry_sec']) ?? 0,
      crySessions: FirestoreParse.toInt(data['nb_cry_session']) ?? 0,
      lastEventAt: FirestoreParse.toDateTime(data['timestamp']),
      rawType: FirestoreParse.toStr(data['type']),
    );
  }

  DashboardState copyWith({String? babyName}) {
    return DashboardState(
      status: status,
      temperature: temperature,
      humidity: humidity,
      pressure: pressure,
      gas: gas,
      lightLabel: lightLabel,
      lightValue: lightValue,
      comfort: comfort,
      cryCount: cryCount,
      cryDurationSeconds: cryDurationSeconds,
      crySessions: crySessions,
      lastEventAt: lastEventAt,
      babyName: babyName ?? this.babyName,
      rawType: rawType,
    );
  }
}
