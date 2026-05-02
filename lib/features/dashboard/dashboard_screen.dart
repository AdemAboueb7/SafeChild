import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/models/dashboard_state.dart';
import '../../core/services/firebase_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/tab_bar.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/alert_modal.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.alertState = false,
    required this.currentPath,
    required this.onCamera,
    required this.onTabTap,
    FirebaseService? service,
  }) : _service = service;

  final bool alertState;
  final String currentPath;
  final VoidCallback onCamera;
  final void Function(String path) onTabTap;
  final FirebaseService? _service;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Timer? _refreshTimer;
  DateTime _lastUpdate = DateTime.now();
  bool _isRefreshing = false;

  FirebaseService get _firebase => widget._service ?? FirebaseService.instance;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) {
        setState(() {
          _lastUpdate = DateTime.now();
          _isRefreshing = true;
        });
        Future.delayed(const Duration(milliseconds: 800), () {
          if (!mounted) return;
          setState(() => _isRefreshing = false);
        });
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    setState(() {
      _lastUpdate = DateTime.now();
      _isRefreshing = true;
    });
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _isRefreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<DashboardState>(
      key: ValueKey<int>(_lastUpdate.millisecondsSinceEpoch),
      stream: _firebase.dashboardStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(l10n.dashboardSyncing),
                ],
              ),
            ),
          );
        }
        final state = snapshot.data ?? const DashboardState();
        final showAlert = widget.alertState || state.isAlert;
        return _DashboardContent(
          state: state,
          alertState: showAlert,
          currentPath: widget.currentPath,
          onCamera: widget.onCamera,
          onTabTap: widget.onTabTap,
          service: _firebase,
          lastUpdate: _lastUpdate,
          isRefreshing: _isRefreshing,
          onRefresh: _onRefresh,
        );
      },
    );
  }
}

class _DashboardContent extends StatefulWidget {
  const _DashboardContent({
    required this.state,
    required this.alertState,
    required this.currentPath,
    required this.onCamera,
    required this.onTabTap,
    required this.service,
    required this.lastUpdate,
    required this.isRefreshing,
    required this.onRefresh,
  });

  final DashboardState state;
  final bool alertState;
  final String currentPath;
  final VoidCallback onCamera;
  final void Function(String path) onTabTap;
  final FirebaseService service;
  final DateTime lastUpdate;
  final bool isRefreshing;
  final Future<void> Function() onRefresh;

  @override
  State<_DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<_DashboardContent>
    with TickerProviderStateMixin {
  bool _showAlertModal = false;
  DateTime _now = DateTime.now();
  Timer? _clockTimer;
  late AnimationController _pulseController;
  late AnimationController _waveformController;
  late AnimationController _entranceController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _showAlertModal = widget.alertState;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _waveformController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _pulseController.dispose();
    _waveformController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  Widget _slideUp(Widget child, double start, double end) {
    return AnimatedBuilder(
      animation: _entranceController,
      builder: (context, _) {
        final t = ((_entranceController.value - start) / (end - start)).clamp(0.0, 1.0);
        final curve = Curves.easeOutCubic.transform(t);
        return Opacity(
          opacity: curve,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - curve)),
            child: child,
          ),
        );
      },
    );
  }

  static String _greeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 12) return l10n.dashboardGreetingMorning;
    if (hour < 17) return l10n.dashboardGreetingAfternoon;
    return l10n.dashboardGreetingEvening;
  }

  /// Localized "X ago" — picks the right unit based on duration.
  static String _formatAgo(AppLocalizations l10n, Duration diff) {
    final seconds = diff.inSeconds;
    if (seconds < 60) return l10n.commonJustNow;
    if (seconds < 3600) return l10n.commonAgoMinutes(diff.inMinutes);
    if (seconds < 86400) return l10n.commonAgoHours(diff.inHours);
    return l10n.commonAgoDays(diff.inDays);
  }

  /// Green = calm, orange = moderate (high sound), red = crying/alert.
  Color _statusBorderColor() {
    if (widget.alertState) return AppColors.destructive;
    if (widget.state.soundLevel >= 55) return AppColors.chartOrange;
    return const Color(0xFF22C55E); // green
  }

  String _signalLabel() {
    final l10n = AppLocalizations.of(context);
    final level = widget.state.soundLevel;
    if (level >= 70) return l10n.signalStrong;
    if (level >= 45) return l10n.signalMedium;
    return l10n.signalWeak;
  }

  bool get _isTeddyOnline {
    final lastAt = widget.state.lastEventAt;
    if (lastAt == null) return false;
    return _now.difference(lastAt).inMinutes < 18;
  }

  String _timeAgo(AppLocalizations l10n) {
    final diff = DateTime.now().difference(widget.lastUpdate).inSeconds;
    if (diff < 5) return l10n.liveNow;
    if (diff < 60) return l10n.liveSecondsAgo(diff);
    return l10n.liveMinutesAgo(diff ~/ 60);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(gradient: AppColors.dashboardGradient),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: StreamBuilder<Map<String, dynamic>>(
                    stream: widget.service.userProfileStream(),
                    builder: (context, profileSnap) {
                      final profile = profileSnap.data ?? {};
                      final fullName =
                          (profile['fullName'] as String?)?.trim() ?? '';
                      final parentName = fullName.isNotEmpty
                          ? fullName
                          : l10n.commonFallbackParent;
                      final profileBaby =
                          (profile['babyName'] as String?)?.trim() ?? '';
                      final childName = profileBaby.isNotEmpty
                          ? profileBaby
                          : (widget.state.babyName.trim().isNotEmpty
                              ? widget.state.babyName.trim()
                              : l10n.commonFallbackBaby);
                      final initials = _initials(parentName);

                      return RefreshIndicator(
                        color: AppColors.primary,
                        backgroundColor: Colors.white,
                        onRefresh: widget.onRefresh,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeader(context, parentName, childName, initials),
                              if (widget.alertState) _alertBanner(context, childName),
                              const SizedBox(height: 16),
                              _slideUp(_buildStatusCard(context), 0.0, 0.25),
                              const SizedBox(height: 16),
                              _slideUp(
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: _buildSoundCard(context)),
                                    const SizedBox(width: 12),
                                    Expanded(child: _buildLastCryCard(context)),
                                  ],
                                ),
                                0.1,
                                0.35,
                              ),
                              const SizedBox(height: 12),
                              _slideUp(_buildEnvironmentRow(context), 0.15, 0.4),
                              const SizedBox(height: 12),
                              _slideUp(_buildCareTipCard(context), 0.18, 0.43),
                              const SizedBox(height: 16),
                              _slideUp(_buildTeddyCard(context), 0.2, 0.45),
                              const SizedBox(height: 12),
                              _slideUp(_buildLiveIndicator(context), 0.3, 0.55),
                              const SizedBox(height: 14),
                              _slideUp(_buildQuickActionsRow(context), 0.35, 0.6),
                              const SizedBox(height: 16),
                              _slideUp(_buildSnapshotButton(context), 0.4, 0.65),
                              const SizedBox(height: 16),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                StreamBuilder<int>(
                  stream: widget.service.unreadAlertsCountStream(),
                  builder: (context, snap) => AppTabBar(
                    currentPath: widget.currentPath,
                    onTap: widget.onTabTap,
                    alertBadgeCount: snap.data ?? 0,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_showAlertModal)
          AlertModal(
            childName: widget.state.babyName.trim().isNotEmpty
                ? widget.state.babyName.trim()
                : l10n.commonFallbackBaby,
            cryDurationMinutes:
                (widget.state.cryDurationSeconds / 60).ceil().clamp(1, 999),
            onClose: () => setState(() => _showAlertModal = false),
          ),
      ],
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0].isEmpty ? '?' : parts[0].substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'.toUpperCase();
  }

  Widget _buildHeader(
    BuildContext context,
    String parentName,
    String childName,
    String initials,
  ) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_greeting(l10n)}, $parentName',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      letterSpacing: -0.3,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.dashboardWatchingChild(childName),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.mutedForeground,
                    ),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.4),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            initials,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _alertBanner(BuildContext context, String childName) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.destructive,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.destructive.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              l10n.dashboardAlertBannerCrying(childName),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _showAlertModal = true),
            child: Text(
              l10n.commonView,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCalm = !widget.alertState;
    final borderColor = _statusBorderColor();
    const radius = 26.0;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.muted.withValues(alpha: 0.5)),
        boxShadow: AppTokens.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 4,
              child: Container(
                decoration: BoxDecoration(
                  color: borderColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(radius),
                    topRight: Radius.circular(radius),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                children: [
                  AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) => Transform.scale(
                scale: _pulseAnimation.value,
                child: child,
              ),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isCalm
                      ? const Color(0xFFDCFCE7)
                      : AppColors.destructive.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  isCalm ? '😊' : '😭',
                  style: const TextStyle(fontSize: 40),
                ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            isCalm
                                ? l10n.dashboardStatusCalm
                                : l10n.dashboardStatusCryingDetected,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20,
                                ),
                          ),
                          if (isCalm) ...[
                            const SizedBox(width: 8),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF22C55E),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.dashboardAllWell,
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: const Color(0xFF22C55E),
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isCalm
                            ? l10n.dashboardCalmDescription
                            : l10n.dashboardAlertDescription,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.mutedForeground,
                              height: 1.35,
                            ),
                      ),
                    ],
                  ),
                ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSoundCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final level = widget.state.soundLevel.clamp(0, 100) / 100.0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.chartOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.mic_rounded, color: AppColors.chartOrange, size: 22),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.dashboardSoundLabel,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.mutedForeground,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            level < 0.3
                ? l10n.dashboardStatusCalm
                : (level < 0.6
                    ? l10n.dashboardLevelModerate
                    : l10n.dashboardLevelHigh),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          _SoundWaveform(level: level, animation: _waveformController),
        ],
      ),
    );
  }

  Widget _buildLastCryCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lastAt = widget.state.lastEventAt;
    final duration = widget.state.cryDurationSeconds;
    final timeAgo = lastAt == null
        ? '—'
        : _formatAgo(l10n, _now.difference(lastAt));
    final durationStr = duration > 0 ? '${duration}s' : '—';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.chartOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('🌙', style: TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.dashboardLastCryLabel,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.mutedForeground,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            timeAgo,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.dashboardDurationPrefix(durationStr),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedForeground,
                ),
          ),
        ],
      ),
    );
  }

  /// Bandeau compact des mesures capteurs publiées par la peluche
  /// (température, humidité, gaz, lumière). Lit directement les champs
  /// normalisés par [DashboardState.fromDetection].
  Widget _buildEnvironmentRow(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    final tempLabel = '${state.temperature}°';
    final humLabel = '${state.humidity}%';
    final gasLabel = state.gas > 0 ? '${state.gas}' : '—';
    final isDark = state.lightLabel == 'SOMBRE'; // 'SOMBRE' is the firmware slug
    final lightValue = isDark ? l10n.dashboardLightLow : l10n.dashboardLightHigh;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _envTile(
              context,
              icon: Icons.thermostat_rounded,
              color: AppColors.chartOrange,
              label: l10n.dashboardEnvTemp,
              value: tempLabel,
            ),
          ),
          _envDivider(),
          Expanded(
            child: _envTile(
              context,
              icon: Icons.water_drop_rounded,
              color: AppColors.blue,
              label: l10n.dashboardEnvHumidity,
              value: humLabel,
            ),
          ),
          _envDivider(),
          Expanded(
            child: _envTile(
              context,
              icon: Icons.air_rounded,
              color: AppColors.success,
              label: l10n.dashboardEnvAir,
              value: gasLabel,
            ),
          ),
          _envDivider(),
          Expanded(
            child: _envTile(
              context,
              icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              color: AppColors.chartPurple,
              label: l10n.dashboardEnvLight,
              value: lightValue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _envTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.mutedForeground,
              ),
        ),
      ],
    );
  }

  Widget _envDivider() {
    return Container(
      width: 1,
      height: 28,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: AppColors.muted.withValues(alpha: 0.6),
    );
  }

  Widget _buildCareTipCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = widget.state;
    final tips = <String>[];
    if (s.temperature > 28) tips.add(l10n.dashboardTipTooHot);
    if (s.temperature > 0 && s.temperature < 18) {
      tips.add(l10n.dashboardTipTooCold);
    }
    if (s.humidity > 65) tips.add(l10n.dashboardTipHumidHigh);
    if (s.humidity > 0 && s.humidity < 35) tips.add(l10n.dashboardTipHumidLow);
    if (s.gas > 700) tips.add(l10n.dashboardTipAirPoor);
    if (tips.isEmpty) tips.add(l10n.dashboardTipAllGood);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.muted.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.tips_and_updates_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.dashboardParentTip,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  tips.first,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedForeground,
                        height: 1.3,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsRow(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => widget.onTabTap('/history'),
            icon: const Icon(Icons.timeline_rounded, size: 18),
            label: Text(l10n.tabHistory),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => widget.onTabTap('/alerts'),
            icon: const Icon(Icons.notifications_active_rounded, size: 18),
            label: Text(l10n.tabAlerts),
          ),
        ),
      ],
    );
  }

  Widget _buildTeddyCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('🧸', style: TextStyle(fontSize: 28)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.dashboardTeddyLabel,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    l10n.dashboardTeddyConnectionStatus(_signalLabel()),
                    style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isTeddyOnline ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _isTeddyOnline ? l10n.commonOnline : l10n.commonOffline,
                  style: textTheme.bodySmall?.copyWith(
                    color: _isTeddyOnline ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveIndicator(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.isRefreshing ? Colors.orange : Colors.green,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            widget.isRefreshing
                ? l10n.liveRefreshing
                : l10n.dashboardLiveLabel(_timeAgo(l10n)),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedForeground,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildSnapshotButton(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _ScaleOnTap(
      onTap: () async {
        final messenger = ScaffoldMessenger.of(context);
        final failedMsg = l10n.dashboardSnapshotFailed;
        try {
          await widget.service.requestSnapshot();
          if (!mounted) return;
          widget.onCamera();
        } catch (_) {
          if (!mounted) return;
          messenger.showSnackBar(SnackBar(content: Text(failedMsg)));
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppDecorations.buttonRadius),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.camera_alt_rounded, size: 22, color: Colors.white),
            const SizedBox(width: 10),
            Text(
              l10n.dashboardTakeSnapshot,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated waveform bars driven by sound level (calm = low amplitude).
class _SoundWaveform extends StatelessWidget {
  const _SoundWaveform({required this.level, required this.animation});

  final double level;
  final AnimationController animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return SizedBox(
          height: 32,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (i) {
              final phase = (animation.value + i * 0.15) % 1.0;
              final baseHeight = 0.2 + 0.6 * level;
              final variation = 0.15 * math.sin(phase * math.pi * 2) + 0.85;
              final h = (baseHeight * variation * 32).clamp(4.0, 32.0);
              return Container(
                width: 4,
                height: h,
                decoration: BoxDecoration(
                  color: AppColors.chartOrange.withValues(alpha: 0.6 + 0.3 * level),
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

/// Wraps child and scales down slightly on tap.
class _ScaleOnTap extends StatefulWidget {
  const _ScaleOnTap({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  State<_ScaleOnTap> createState() => _ScaleOnTapState();
}

class _ScaleOnTapState extends State<_ScaleOnTap> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) => Transform.scale(
          scale: _scale.value,
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
