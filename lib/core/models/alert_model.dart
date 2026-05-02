import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/firestore_helpers.dart';

/// Alerte affichée dans l'écran Notifications.
///
/// Les documents Firestore `alerts` produits par l'embarqué utilisent
/// le champ `alert` (`ALERT_CRY_MILD`, `ALERT_TEMP_CHAUD`, etc.) plus
/// les valeurs capteurs au moment du déclenchement.
class AlertModel {
  const AlertModel({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    this.type = 'crying',
    this.unread = false,
    this.createdAt,
    this.aiConfidence,
    this.plushReaction,
    this.hasSnapshot = false,
    this.code,
  });

  final String id;
  final String title;
  final String description;
  final String time;
  /// Catégorie UI : `crying`, `danger`, `connection`, `system`.
  final String type;
  final bool unread;
  final DateTime? createdAt;
  final int? aiConfidence;
  final String? plushReaction;
  final bool hasSnapshot;
  /// Code embarqué brut (`ALERT_CRY_MILD`, `ALERT_GAZ`, ...) si disponible.
  final String? code;

  String get normalizedType => type;

  Color get stripColor {
    if (!unread) return AppColors.mutedForeground.withValues(alpha: 0.5);
    switch (normalizedType) {
      case 'danger':
        return AppColors.destructive;
      case 'crying':
        return AppColors.chartOrange;
      case 'connection':
      case 'system':
        return AppColors.primary;
      default:
        return AppColors.chartOrange;
    }
  }

  String get emoji {
    switch (normalizedType) {
      case 'danger':
        return '🚨';
      case 'crying':
        return '😢';
      case 'connection':
        return '📡';
      case 'system':
        return 'ℹ️';
      default:
        return '😢';
    }
  }

  IconData get icon {
    switch (normalizedType) {
      case 'danger':
        return Icons.error_outline;
      case 'connection':
        return Icons.wifi_off_rounded;
      case 'system':
        return Icons.info_outline_rounded;
      default:
        return Icons.volume_up_rounded;
    }
  }

  /// Construit un `AlertModel` à partir d'un document `alerts` Firestore.
  /// Retourne `null` quand le document est purement un marqueur de lecture
  /// (par exemple `{ "read": true }` sans contenu d'alerte).
  static AlertModel? fromFirestore(String id, Map<String, dynamic> data) {
    final code = FirestoreParse.toStr(data['alert']);
    if (code == null) return null;

    final category = parseAlertCategory(code);
    final title = alertTitleFromCode(code);
    final description = alertDescriptionFromCode(code, data);
    final dt = FirestoreParse.toDateTime(data['timestamp']);
    final timeLabel = formatShortTime(data['timestamp']);
    final dayLabel = formatRelativeDay(data['timestamp']);
    final displayTime = dt == null ? 'Earlier' : '$dayLabel · $timeLabel';

    return AlertModel(
      id: id,
      title: title,
      description: description,
      time: displayTime,
      type: category.id,
      unread: data['read'] != true,
      createdAt: dt,
      code: code,
      // Pour la validation mobile, on autorise le CTA snapshot sur les alertes
      // cry/danger même si le backend n'envoie pas explicitement hasSnapshot.
      hasSnapshot: category == AlertCategory.crying || category == AlertCategory.danger,
    );
  }
}
