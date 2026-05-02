import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/services/app_language_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/services/firebase_service.dart';
import '../../core/widgets/tab_bar.dart';
import '../../l10n/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.currentPath,
    required this.onTabTap,
    required this.onPairing,
    required this.onSignOut,
  });

  final String currentPath;
  final void Function(String path) onTabTap;
  final VoidCallback onPairing;
  final VoidCallback onSignOut;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  static bool _bool(Map<String, dynamic> m, String key, bool fallback) =>
      m[key] as bool? ?? fallback;

  static int _int(Map<String, dynamic> m, String key, int fallback) {
    final v = m[key];
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is double) return v.round();
    return fallback;
  }

  static String _str(Map<String, dynamic> m, String key, String fallback) =>
      m[key] as String? ?? fallback;

  void _update(String key, dynamic value) {
    final failedMsg = AppLocalizations.of(context).commonSaveFailed;
    FirebaseService.instance
        .updateSettings({key: value})
        .catchError((Object _, StackTrace _) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failedMsg)),
        );
      }
    });
  }

  late AnimationController _avatarScaleController;
  final ScrollController _scrollController = ScrollController();

  Map<String, dynamic> _settings = {};
  Map<String, dynamic> _profile = {};
  StreamSubscription<Map<String, dynamic>>? _settingsSub;
  StreamSubscription<Map<String, dynamic>>? _profileSub;

  @override
  void initState() {
    super.initState();
    _avatarScaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
    _settingsSub = FirebaseService.instance.settingsStream().listen((data) {
      if (mounted) setState(() => _settings = data);
    });
    _profileSub = FirebaseService.instance.userProfileStream().listen((data) {
      if (mounted) setState(() => _profile = data);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  @override
  void dispose() {
    _settingsSub?.cancel();
    _profileSub?.cancel();
    _scrollController.dispose();
    _avatarScaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = _settings;
    final lullabyOnCrying = _bool(s, 'lullabyOnCrying', true);
    final vibrationOnCrying = _bool(s, 'vibrationOnCrying', true);
    final ledBreathing = _bool(s, 'ledBreathing', true);
    final crySensitivity = _int(s, 'crySensitivity', 1);
    final alertAfterMinutes = _int(s, 'alertAfterCryingMinutes', 2);
    final pushNotifications = _bool(s, 'pushNotifications', true);
    final soundAlerts = _bool(s, 'soundAlerts', true);
    final vibrationAlerts = _bool(s, 'vibrationAlerts', false);

    final profile = _profile;
    final fullName = _str(profile, 'fullName', l10n.commonFallbackParent);
    final babyName = _str(profile, 'babyName', '');
    final email = FirebaseService.instance.currentUser?.email ??
        _str(profile, 'email', '');
    final allowedWifi = _str(profile, 'allowedWifiSsid', '');
    final displayWifi = allowedWifi.isEmpty ? 'Wi-Fi' : allowedWifi;

    return Scaffold(
              backgroundColor: AppColors.bg,
              body: SafeArea(
                child: Column(
                  children: [
                    _buildHeader(context),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        padding: EdgeInsets.fromLTRB(
                          AppTokens.screenPaddingHorizontal,
                          0,
                          AppTokens.screenPaddingHorizontal,
                          100,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildProfileCard(
                              context,
                              fullName: fullName,
                              email: email,
                              babyName: babyName,
                            ),
                            const SizedBox(height: 28),
                            _sectionLabel(l10n.settingsSectionPlushReactions),
                            const SizedBox(height: 8),
                            _groupCard(
                              context,
                              rows: [
                                _switchRow(
                                  context,
                                  icon: Icons.music_note_rounded,
                                  iconColor: AppColors.secondary,
                                  label: l10n.settingsLullabyOnCrying,
                                  value: lullabyOnCrying,
                                  onChanged: () =>
                                      _update('lullabyOnCrying', !lullabyOnCrying),
                                ),
                                _divider(),
                                _switchRow(
                                  context,
                                  icon: Icons.vibration_rounded,
                                  iconColor: AppColors.blue,
                                  label: l10n.settingsVibrationOnCrying,
                                  value: vibrationOnCrying,
                                  onChanged: () => _update(
                                      'vibrationOnCrying', !vibrationOnCrying),
                                ),
                                _divider(),
                                _switchRow(
                                  context,
                                  icon: Icons.light_mode_rounded,
                                  iconColor: AppColors.chartOrange,
                                  label: l10n.settingsLedBreathing,
                                  value: ledBreathing,
                                  onChanged: () =>
                                      _update('ledBreathing', !ledBreathing),
                                ),
                                _divider(),
                                _chevronRow(
                                  context,
                                  icon: Icons.music_note_rounded,
                                  iconColor: AppColors.chartPurple,
                                  label: l10n.settingsChooseLullaby,
                                  onTap: () => _showComingSoon(
                                    l10n.settingsLullabySoon,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _sectionLabel(l10n.settingsSectionAlertThresholds),
                            const SizedBox(height: 8),
                            _groupCard(
                              context,
                              rows: [
                                _sliderRow(
                                  context,
                                  icon: Icons.hearing_rounded,
                                  iconColor: AppColors.blue,
                                  label: l10n.settingsCrySensitivity,
                                  valueIndex: crySensitivity,
                                  labels: [
                                    l10n.settingsSensitivityLow,
                                    l10n.settingsSensitivityMedium,
                                    l10n.settingsSensitivityHigh,
                                  ],
                                  onChanged: (i) => _update('crySensitivity', i),
                                ),
                                _divider(),
                                _stepperRow(
                                  context,
                                  icon: Icons.timer_outlined,
                                  iconColor: AppColors.chartOrange,
                                  label: l10n.settingsAlertAfter,
                                  value: alertAfterMinutes,
                                  options: const [1, 2, 3],
                                  onChanged: (v) =>
                                      _update('alertAfterCryingMinutes', v),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _sectionLabel(l10n.settingsSectionNotifications),
                            const SizedBox(height: 8),
                            _groupCard(
                              context,
                              rows: [
                                _switchRow(
                                  context,
                                  icon: Icons.notifications_rounded,
                                  iconColor: AppColors.blue,
                                  label: l10n.settingsPushNotifications,
                                  value: pushNotifications,
                                  onChanged: () => _update(
                                      'pushNotifications', !pushNotifications),
                                ),
                                _divider(),
                                _switchRow(
                                  context,
                                  icon: Icons.volume_up_rounded,
                                  iconColor: AppColors.primary,
                                  label: l10n.settingsSoundAlerts,
                                  value: soundAlerts,
                                  onChanged: () =>
                                      _update('soundAlerts', !soundAlerts),
                                ),
                                _divider(),
                                _switchRow(
                                  context,
                                  icon: Icons.vibration_rounded,
                                  iconColor: AppColors.mutedForeground,
                                  label: l10n.settingsVibrationAlerts,
                                  value: vibrationAlerts,
                                  onChanged: () => _update(
                                      'vibrationAlerts', !vibrationAlerts),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _sectionLabel(l10n.settingsSectionParentRoutine),
                            const SizedBox(height: 8),
                            _groupCard(
                              context,
                              rows: [
                                _chevronRow(
                                  context,
                                  icon: Icons.nights_stay_rounded,
                                  iconColor: AppColors.chartPurple,
                                  label: l10n.settingsActivateNightMode,
                                  onTap: () => _applyRoutinePreset(
                                    title: l10n.settingsNightModeApplied,
                                    updates: {
                                      'lullabyOnCrying': true,
                                      'vibrationOnCrying': false,
                                      'pushNotifications': true,
                                      'soundAlerts': false,
                                      'vibrationAlerts': true,
                                    },
                                  ),
                                ),
                                _divider(),
                                _chevronRow(
                                  context,
                                  icon: Icons.wb_sunny_rounded,
                                  iconColor: AppColors.chartOrange,
                                  label: l10n.settingsActivateDayMode,
                                  onTap: () => _applyRoutinePreset(
                                    title: l10n.settingsDayModeApplied,
                                    updates: {
                                      'lullabyOnCrying': true,
                                      'vibrationOnCrying': true,
                                      'pushNotifications': true,
                                      'soundAlerts': true,
                                      'vibrationAlerts': false,
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _sectionLabel(l10n.settingsLanguage.toUpperCase()),
                            const SizedBox(height: 8),
                            _groupCard(
                              context,
                              rows: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.settingsLanguageHint,
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: AppColors.mutedForeground,
                                            ),
                                      ),
                                      const SizedBox(height: 10),
                                      SegmentedButton<String>(
                                        segments: [
                                          ButtonSegment(
                                            value: 'fr',
                                            label: Text(l10n.langFr),
                                          ),
                                          ButtonSegment(
                                            value: 'en',
                                            label: Text(l10n.langEn),
                                          ),
                                          ButtonSegment(
                                            value: 'ar',
                                            label: Text(l10n.langAr),
                                          ),
                                        ],
                                        selected: {Localizations.localeOf(context).languageCode},
                                        onSelectionChanged: (value) {
                                          final code = value.first;
                                          AppLanguageService.instance.setLocale(code);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _sectionLabel(l10n.settingsSectionDevice),
                            const SizedBox(height: 8),
                            _groupCard(
                              context,
                              rows: [
                                _chipRow(
                                  context,
                                  icon: Icons.power_rounded,
                                  iconColor: const Color(0xFF22C55E),
                                  label: l10n.settingsPlushConnection,
                                  chipLabel: l10n.settingsConnected,
                                  chipColor: const Color(0xFF22C55E),
                                  onTap: () => _showComingSoon(
                                    l10n.settingsDiagSoon,
                                  ),
                                ),
                                _divider(),
                                _chevronRow(
                                  context,
                                  icon: Icons.wifi_rounded,
                                  iconColor: AppColors.blue,
                                  label: l10n.settingsWifiNetwork,
                                  trailing: displayWifi,
                                  onTap: () => _showChangeWifiDialog(context,
                                      currentSsid: allowedWifi),
                                ),
                                _divider(),
                                _valueRow(
                                  context,
                                  icon: Icons.memory_rounded,
                                  iconColor: AppColors.mutedForeground,
                                  label: l10n.settingsFirmwareVersion,
                                  value: 'v1.2.4',
                                ),
                                _divider(),
                                _textButtonRow(
                                  context,
                                  icon: Icons.bluetooth_rounded,
                                  iconColor: AppColors.blue,
                                  label: l10n.settingsBleRePair,
                                  onTap: widget.onPairing,
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _sectionLabel(l10n.settingsSectionAccount),
                            const SizedBox(height: 8),
                            _groupCard(
                              context,
                              rows: [
                                _chevronRow(
                                  context,
                                  icon: Icons.lock_rounded,
                                  iconColor: AppColors.blue,
                                  label: l10n.settingsChangePassword,
                                  onTap: () => _showChangePasswordDialog(context),
                                ),
                                _divider(),
                                _chevronRow(
                                  context,
                                  icon: Icons.privacy_tip_outlined,
                                  iconColor: AppColors.mutedForeground,
                                  label: l10n.settingsPrivacyData,
                                  onTap: _showPrivacyInfo,
                                ),
                                _divider(),
                                _logOutRow(context),
                              ],
                            ),
                            const SizedBox(height: 32),
                            _buildAppVersion(context),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    StreamBuilder<int>(
                      stream: FirebaseService.instance.unreadAlertsCountStream(),
                      builder: (context, badgeSnap) => AppTabBar(
                        currentPath: widget.currentPath,
                        onTap: widget.onTabTap,
                        alertBadgeCount: badgeSnap.data ?? 0,
                      ),
                    ),
                  ],
                ),
              ),
            );
  }

  Widget _buildHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppTokens.screenPaddingHorizontal,
        20,
        AppTokens.screenPaddingHorizontal,
        16,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(l10n.settingsTitle, style: AppTokens.titleStyle),
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context, {
    required String fullName,
    required String email,
    required String babyName,
  }) {
    final l10n = AppLocalizations.of(context);
    final displayName = fullName.isEmpty ? l10n.commonFallbackParent : fullName;
    final initials = displayName.isNotEmpty
        ? displayName.trim().substring(0, 1).toUpperCase()
        : '?';

    // Start at 0.95 so the card is visible from first frame; animate to 1.0.
    return ScaleTransition(
      scale: Tween<double>(begin: 0.95, end: 1.0).animate(
        CurvedAnimation(
          parent: _avatarScaleController,
          curve: Curves.easeOutBack,
        ),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppTokens.mainCardRadius),
        boxShadow: AppTokens.cardShadow,
      ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.blue, Color(0xFF6366F1)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.blue.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials,
                    style: GoogleFonts.nunito(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.mutedForeground,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (babyName.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          l10n.settingsWatching(babyName),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.mutedForeground,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _showEditProfileDialog(context,
                    fullName: fullName, babyName: babyName),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.blue,
                  side: const BorderSide(color: AppColors.blue),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(l10n.settingsEditProfile),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final formKey = GlobalKey<FormState>();
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    bool obscureCurrent = true;
    bool obscureNew = true;
    bool obscureConfirm = true;
    bool loading = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: !loading,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            Future<void> handleSave() async {
              if (loading) return;
              if (!formKey.currentState!.validate()) return;
              setState(() => loading = true);
              final current = currentController.text.trim();
              final next = newController.text.trim();
              try {
                await FirebaseService.instance.changePassword(
                  currentPassword: current,
                  newPassword: next,
                );
                if (!ctx.mounted || !mounted) return;
                Navigator.of(ctx).pop();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.settingsPasswordUpdated),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                });
              } on FirebaseAuthException catch (e) {
                if (!mounted) return;
                String msg = l10n.settingsPasswordChangeFailed;
                if (e.code == 'wrong-password') {
                  msg = l10n.settingsCurrentPasswordIncorrect;
                } else if (e.code == 'weak-password') {
                  msg = l10n.errorPasswordTooShort;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(msg),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                setState(() => loading = false);
              } catch (_) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.settingsGenericErrorRetry),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                setState(() => loading = false);
              }
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Text(l10n.settingsChangePassword),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: currentController,
                      obscureText: obscureCurrent,
                      decoration: InputDecoration(
                        labelText: l10n.settingsCurrentPassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureCurrent
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() => obscureCurrent = !obscureCurrent);
                          },
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return l10n.settingsEnterCurrentPassword;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: newController,
                      obscureText: obscureNew,
                      decoration: InputDecoration(
                        labelText: l10n.settingsNewPassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureNew
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() => obscureNew = !obscureNew);
                          },
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return l10n.settingsEnterNewPassword;
                        }
                        if (v.length < 8) {
                          return l10n.errorPasswordTooShort;
                        }
                        if (v == currentController.text) {
                          return l10n.settingsPasswordDifferentRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: confirmController,
                      obscureText: obscureConfirm,
                      decoration: InputDecoration(
                        labelText: l10n.settingsConfirmNewPassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscureConfirm
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() => obscureConfirm = !obscureConfirm);
                          },
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return l10n.settingsRepeatNewPassword;
                        }
                        if (v != newController.text) {
                          return l10n.settingsPasswordsMismatch;
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: loading ? null : () => Navigator.of(ctx).pop(),
                  child: Text(l10n.commonCancel),
                ),
                FilledButton(
                  onPressed: loading ? null : handleSave,
                  child: loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.commonSave),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showComingSoon(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showPrivacyInfo() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsPrivacyTitle),
        content: Text(l10n.settingsPrivacyBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonClose),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(text, style: AppTokens.sectionLabelStyle);
  }

  Widget _groupCard(BuildContext context, {required List<Widget> rows}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppTokens.miniCardRadius),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Column(children: rows),
    );
  }

  Widget _rowInk(
    BuildContext context, {
    required Widget child,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.miniCardRadius),
        highlightColor: AppColors.blueLight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: child,
        ),
      ),
    );
  }

  Widget _iconBox(IconData icon, Color iconColor) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 18, color: iconColor),
    );
  }

  Widget _divider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16 + 36 + 12,
      endIndent: 16,
      color: AppColors.border,
    );
  }

  Widget _switchRow(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required bool value,
    required VoidCallback onChanged,
  }) {
    return _rowInk(context, onTap: onChanged, child: Row(
      children: [
        _iconBox(icon, iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.foreground,
                ),
          ),
        ),
        _AnimatedSwitch(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.blue,
        ),
      ],
    ));
  }

  Widget _chevronRow(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    String? trailing,
    required VoidCallback onTap,
  }) {
    return _rowInk(context, onTap: onTap, child: Row(
      children: [
        _iconBox(icon, iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.foreground,
                ),
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedForeground,
                ),
            overflow: TextOverflow.ellipsis,
          ),
        if (trailing != null) const SizedBox(width: 8),
        Icon(
          Icons.chevron_right_rounded,
          color: AppColors.mutedForeground,
          size: 22,
        ),
      ],
    ));
  }

  Widget _chipRow(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required String chipLabel,
    required Color chipColor,
    required VoidCallback onTap,
  }) {
    return _rowInk(context, onTap: onTap, child: Row(
      children: [
        _iconBox(icon, iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.foreground,
                ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: chipColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            chipLabel,
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: chipColor,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Icon(
          Icons.chevron_right_rounded,
          color: AppColors.mutedForeground,
          size: 22,
        ),
      ],
    ));
  }

  Widget _valueRow(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          _iconBox(icon, iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.foreground,
                  ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedForeground,
                ),
          ),
        ],
      ),
    );
  }

  Widget _textButtonRow(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return _rowInk(context, onTap: onTap, child: Row(
      children: [
        _iconBox(icon, iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.blue,
                ),
          ),
        ),
      ],
    ));
  }

  Widget _logOutRow(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _rowInk(
      context,
      onTap: () => _confirmLogOut(context),
      child: Row(
        children: [
          _iconBox(Icons.logout_rounded, AppColors.dangerRed),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.settingsLogout,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.dangerRed,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sliderRow(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required int valueIndex,
    required List<String> labels,
    required ValueChanged<int> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBox(icon, iconColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.foreground,
                      ),
                ),
              ),
              Text(
                labels[valueIndex.clamp(0, labels.length - 1)],
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.blue,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.blue,
              inactiveTrackColor: AppColors.muted,
              thumbColor: AppColors.blue,
            ),
            child: Slider(
              value: valueIndex.toDouble().clamp(0.0, (labels.length - 1).toDouble()),
              min: 0,
              max: (labels.length - 1).toDouble(),
              divisions: labels.length - 1,
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepperRow(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required int value,
    required List<int> options,
    required ValueChanged<int> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          _iconBox(icon, iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.foreground,
                  ),
            ),
          ),
          ...options.map((min) {
            final selected = value == min;
            return Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Material(
                color: selected
                    ? AppColors.blue
                    : AppColors.muted.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: () => onChanged(min),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Text(
                      AppLocalizations.of(context).settingsMinutesShort(min),
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : AppColors.mutedForeground,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAppVersion(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Text(
        l10n.settingsAppVersion,
        style: AppTokens.metaStyle,
      ),
    );
  }

  Future<void> _applyRoutinePreset({
    required String title,
    required Map<String, dynamic> updates,
  }) async {
    final l10n = AppLocalizations.of(context);
    try {
      await FirebaseService.instance.updateSettings(updates);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(title)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.commonSaveFailed)),
      );
    }
  }

  Future<void> _confirmLogOut(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsLogoutConfirmTitle),
        content: Text(l10n.settingsLogoutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.dangerRed),
            child: Text(l10n.settingsLogout),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      await FirebaseService.instance.signOut();
      if (!mounted) return;
      widget.onSignOut();
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.settingsLogoutFailed)),
      );
    }
  }

  Future<void> _showEditProfileDialog(
    BuildContext context, {
    required String fullName,
    required String babyName,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final nameController = TextEditingController(text: fullName);
    final babyController = TextEditingController(text: babyName);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsEditProfileTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: l10n.settingsFullName,
                  border: const OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: babyController,
                decoration: InputDecoration(
                  labelText: l10n.settingsChildName,
                  border: const OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final baby = babyController.text.trim();
              try {
                await FirebaseService.instance.updateUserProfile(
                  fullName: name.isEmpty ? null : name,
                  babyName: baby.isEmpty ? null : baby,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!context.mounted) return;
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.settingsProfileUpdated)),
                  );
                });
              } catch (e) {
                if (context.mounted) {
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.settingsProfileUpdateFailed)),
                  );
                }
              }
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    nameController.dispose();
    babyController.dispose();
  }

  Future<void> _showChangeWifiDialog(BuildContext context,
      {required String currentSsid}) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final controller = TextEditingController(text: currentSsid);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsWifiTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.settingsWifiOnlyBody),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: l10n.settingsWifiSsidLabel,
                border: const OutlineInputBorder(),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              final ssid = controller.text.trim();
              if (ssid.isEmpty) return;
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              // Run save after dialog is closed to avoid _dependents.isEmpty (stream rebuild during pop).
              WidgetsBinding.instance.addPostFrameCallback((_) async {
                try {
                  await FirebaseService.instance.setAllowedWifi(ssid);
                  if (!context.mounted) return;
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(l10n.settingsWifiSaved(ssid)),
                    ),
                  );
                } catch (e) {
                  if (context.mounted) {
                    messenger.showSnackBar(
                      SnackBar(content: Text(l10n.settingsWifiSaveFailed)),
                    );
                  }
                }
              });
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    controller.dispose();
  }
}

class _AnimatedSwitch extends StatelessWidget {
  const _AnimatedSwitch({
    required this.value,
    required this.onChanged,
    required this.activeColor,
  });

  final bool value;
  final VoidCallback onChanged;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: (_) => onChanged(),
      activeThumbColor: activeColor,
      activeTrackColor: activeColor.withValues(alpha: 0.5),
    );
  }
}
