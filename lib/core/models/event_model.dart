import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/firestore_helpers.dart';

/// Événement historique affiché dans la timeline (issu de la collection
/// Firestore `detections` produite par la peluche).
class EventModel {
  const EventModel({
    required this.id,
    required this.type,
    required this.title,
    required this.details,
    required this.time,
    this.day = 'Today',
    this.createdAt,
    this.rawType,
  });

  final String id;
  /// Catégorie UI : `alert` (rouge), `warning` (orange), `calm` (vert), `snapshot`.
  final String type;
  final String title;
  final String details;
  final String time;
  final String day;
  final DateTime? createdAt;
  /// Valeur brute du champ embarqué (`CALM`, `MILD`, `HIGH`, `CRY_MILD`, ...).
  final String? rawType;

  String get emoji {
    switch (type) {
      case 'alert': return '🚨';
      case 'warning': return '😢';
      case 'calm': return '🟢';
      case 'snapshot': return '📸';
      default: return '😢';
    }
  }

  Color get color {
    switch (type) {
      case 'alert': return AppColors.destructive;
      case 'warning': return AppColors.chartOrange;
      case 'calm': return AppColors.success;
      case 'snapshot': return AppColors.primary;
      default: return AppColors.chartOrange;
    }
  }

  String get displayTitle => title;

  /// Construit un événement à partir d'un document `detections`.
  /// Renvoie `null` quand le document est trop pauvre pour la timeline
  /// (par ex. document minimaliste avec seulement `detection: NO_CRY`).
  static EventModel? fromDetection(String id, Map<String, dynamic> data) {
    final rawType = FirestoreParse.toStr(data['type']);
    final rawDetection = FirestoreParse.toStr(data['detection']);
    final source = rawType ?? rawDetection;
    if (source == null) return null;

    final upper = source.toUpperCase();
    final duration = FirestoreParse.toInt(data['duree_cry_sec']) ?? 0;
    final temp = FirestoreParse.toDouble(data['temperature']);
    final hum = FirestoreParse.toDouble(data['humidite']);

    String type;
    String title;
    String details;
    if (upper.contains('HIGH')) {
      type = 'alert';
      title = 'High crying detected';
      details = duration > 0
          ? 'Duration: ${duration}s'
          : 'Multiple cry episodes';
    } else if (upper.contains('MILD') || upper == 'CRY') {
      type = 'warning';
      title = 'Crying detected';
      details = duration > 0 ? 'Duration: ${duration}s' : 'Short cry episode';
    } else if (upper == 'PERIODIC') {
      type = 'calm';
      title = 'Periodic check';
      if (temp != null && hum != null) {
        details = '${temp.toStringAsFixed(1)}°C · ${hum.toStringAsFixed(0)}%';
      } else {
        details = 'Routine sensor reading';
      }
    } else {
      // CALM, NO_CRY, NO_CRY_CALM, NO_CRY_MILD, NO_CRY_HIGH
      type = 'calm';
      title = 'Calm period';
      if (temp != null && hum != null) {
        details = '${temp.toStringAsFixed(1)}°C · ${hum.toStringAsFixed(0)}%';
      } else {
        details = 'No crying detected';
      }
    }

    // Indique le mode HIGH déjà calmé pour différencier visuellement.
    if (upper == 'NO_CRY_HIGH') {
      title = 'Cry session ended';
      details = duration > 0 ? 'Duration: ${duration}s' : details;
    }

    final dt = FirestoreParse.toDateTime(data['timestamp']);
    return EventModel(
      id: id,
      type: type,
      title: title,
      details: details,
      time: formatShortTime(data['timestamp']),
      day: formatRelativeDay(data['timestamp']),
      createdAt: dt,
      rawType: source,
    );
  }
}
