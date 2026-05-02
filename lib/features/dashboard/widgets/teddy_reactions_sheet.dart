import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

/// Storage values stay in English so they match what the firmware writes
/// to Firestore. Only the visible labels are localized.
enum _Lullaby { twinkle, brahms, hushLittle, rockABye }

enum _Vibration { off, gentle, strong }

enum _Led { off, auto, always }

extension on _Lullaby {
  String get storageValue {
    switch (this) {
      case _Lullaby.twinkle:
        return 'Twinkle Twinkle';
      case _Lullaby.brahms:
        return 'Brahms Lullaby';
      case _Lullaby.hushLittle:
        return 'Hush Little Baby';
      case _Lullaby.rockABye:
        return 'Rock-a-bye Baby';
    }
  }

  String label(AppLocalizations l10n) {
    switch (this) {
      case _Lullaby.twinkle:
        return l10n.lullabyTwinkle;
      case _Lullaby.brahms:
        return l10n.lullabyBrahms;
      case _Lullaby.hushLittle:
        return l10n.lullabyHushLittle;
      case _Lullaby.rockABye:
        return l10n.lullabyRockABye;
    }
  }
}

_Lullaby _lullabyFromStorage(String? value) {
  for (final v in _Lullaby.values) {
    if (v.storageValue == value) return v;
  }
  return _Lullaby.twinkle;
}

extension on _Vibration {
  String get storageValue => name; // off | gentle | strong

  String label(AppLocalizations l10n) {
    switch (this) {
      case _Vibration.off:
        return l10n.commonOff;
      case _Vibration.gentle:
        return l10n.teddyVibrationGentle;
      case _Vibration.strong:
        return l10n.teddyVibrationStrong;
    }
  }
}

_Vibration _vibrationFromStorage(String? value) {
  for (final v in _Vibration.values) {
    if (v.name == value) return v;
  }
  return _Vibration.gentle;
}

extension on _Led {
  String get storageValue => name; // off | auto | always

  String label(AppLocalizations l10n) {
    switch (this) {
      case _Led.off:
        return l10n.commonOff;
      case _Led.auto:
        return l10n.teddyLedAuto;
      case _Led.always:
        return l10n.teddyLedAlways;
    }
  }
}

_Led _ledFromStorage(String? value) {
  for (final v in _Led.values) {
    if (v.name == value) return v;
  }
  return _Led.auto;
}

/// Modal content for "Teddy Reactions": Lullaby, Vibration mode, Light (LED).
/// Shown from the home page when the user taps the Teddy Reactions button.
class TeddyReactionsSheet extends StatefulWidget {
  const TeddyReactionsSheet({super.key, FirebaseService? service})
      : _service = service;

  final FirebaseService? _service;

  @override
  State<TeddyReactionsSheet> createState() => _TeddyReactionsSheetState();
}

class _TeddyReactionsSheetState extends State<TeddyReactionsSheet> {
  Map<String, dynamic> _settings = {};
  StreamSubscription<Map<String, dynamic>>? _sub;

  FirebaseService get _service => widget._service ?? FirebaseService.instance;

  @override
  void initState() {
    super.initState();
    _sub = _service.settingsStream().listen((data) {
      if (mounted) setState(() => _settings = data);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _update(String key, dynamic value) {
    final messenger = ScaffoldMessenger.of(context);
    final failedMsg = AppLocalizations.of(context).commonSaveFailed;
    _service.updateSettings({key: value}).catchError((Object _, StackTrace _) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(failedMsg)));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lullaby = _lullabyFromStorage(_settings['lullaby'] as String?);
    final vibration = _vibrationFromStorage(_settings['vibration'] as String?);
    final ledMode = _ledFromStorage(_settings['ledMode'] as String?);

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: MediaQuery.of(context).padding.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.muted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.teddyReactionsTitle,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
            ),
            const SizedBox(height: 24),
            _SectionHeader(
              icon: Icons.music_note_rounded,
              color: AppColors.secondary,
              label: l10n.teddyLullabyLabel,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<_Lullaby>(
              initialValue: lullaby,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.inputBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.muted),
                ),
              ),
              items: _Lullaby.values
                  .map((v) => DropdownMenuItem(
                        value: v,
                        child: Text(v.label(l10n)),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) _update('lullaby', v.storageValue);
              },
            ),
            const SizedBox(height: 24),
            _SectionHeader(
              icon: Icons.vibration_rounded,
              color: AppColors.primary,
              label: l10n.teddyVibrationLabel,
            ),
            const SizedBox(height: 12),
            _SegmentedRow<_Vibration>(
              values: _Vibration.values,
              selected: vibration,
              activeColor: AppColors.primary,
              labelOf: (v) => v.label(l10n),
              onTap: (v) => _update('vibration', v.storageValue),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(Icons.lightbulb_outline_rounded,
                    color: AppColors.chartOrange, size: 22),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.teddyLedLabel,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.teddyLedSubtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.mutedForeground,
                          ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SegmentedRow<_Led>(
              values: _Led.values,
              selected: ledMode,
              activeColor: AppColors.chartOrange,
              labelOf: (v) => v.label(l10n),
              onTap: (v) => _update('ledMode', v.storageValue),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 10),
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class _SegmentedRow<T> extends StatelessWidget {
  const _SegmentedRow({
    required this.values,
    required this.selected,
    required this.activeColor,
    required this.labelOf,
    required this.onTap,
  });

  final List<T> values;
  final T selected;
  final Color activeColor;
  final String Function(T value) labelOf;
  final ValueChanged<T> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: values.map((v) {
        final isSelected = v == selected;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Material(
              color: isSelected
                  ? activeColor
                  : AppColors.muted.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => onTap(v),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    labelOf(v),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? Colors.white
                          : AppColors.mutedForeground,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
