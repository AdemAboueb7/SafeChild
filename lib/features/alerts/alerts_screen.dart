import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/models/alert_model.dart';
import '../../core/services/firebase_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/tab_bar.dart';
import '../../l10n/app_localizations.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({
    super.key,
    required this.currentPath,
    required this.onTabTap,
  });

  final String currentPath;
  final void Function(String path) onTabTap;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen>
    with TickerProviderStateMixin {
  String _typeFilter = 'all';
  static const List<String> _typeFilters = [
    'all',
    'crying',
    'danger',
    'connection',
    'system',
  ];

  final Set<String> _expandedIds = {};
  late AnimationController _pulseController;

  static bool _matchesFilter(AlertModel a, String filter) {
    if (filter == 'all') return true;
    switch (filter) {
      case 'crying':
        return a.normalizedType == 'crying';
      case 'danger':
        return a.normalizedType == 'danger';
      case 'connection':
        return a.normalizedType == 'connection';
      case 'system':
        return a.normalizedType == 'system';
      default:
        return true;
    }
  }

  Future<void> _requestSnapshotFromAlert() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final sentMsg = l10n.alertsSnapshotSent;
    final failedMsg = l10n.alertsSnapshotFailed;
    HapticFeedback.lightImpact();
    try {
      await FirebaseService.instance.requestSnapshot();
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(sentMsg)));
    } catch (_) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(failedMsg)));
    }
  }

  Future<void> _openAlertDetails(AlertModel alert) async {
    HapticFeedback.lightImpact();
    if (alert.unread) {
      await FirebaseService.instance.markAlertAsRead(alert.id);
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppTokens.cardShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: alert.stripColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(alert.emoji, style: const TextStyle(fontSize: 22)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(alert.title, style: AppTokens.cardTitleStyle),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _riskBanner(alert),
                const SizedBox(height: 12),
                _detailRow(l10n.alertsDetailWhen, alert.time),
                _detailRow(l10n.alertsDetailCategory, alert.type),
                _detailRow(l10n.alertsDetailDescription, alert.description),
                if (alert.code != null)
                  _detailRow(l10n.alertsDetailCode, alert.code!),
                const SizedBox(height: 4),
                Text(
                  l10n.alertsParentTip,
                  style: AppTokens.cardTitleStyle.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 6),
                Text(_parentGuidance(l10n, alert), style: AppTokens.bodyStyle),
                const SizedBox(height: 10),
                Text(
                  l10n.alertsRecommendedActions,
                  style: AppTokens.cardTitleStyle.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 6),
                ..._recommendedActions(l10n, alert).map(_detailBullet),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (alert.hasSnapshot) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _requestSnapshotFromAlert,
                          icon: const Icon(Icons.camera_alt_rounded, size: 18),
                          label: Text(l10n.alertsRequestSnapshot),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(l10n.commonClose),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              '$label:',
              style: AppTokens.metaStyle.copyWith(color: AppColors.textMuted),
            ),
          ),
          Expanded(child: Text(value, style: AppTokens.bodyStyle)),
        ],
      ),
    );
  }

  Widget _detailBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7),
            child: Icon(Icons.circle, size: 6, color: AppColors.textMuted),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: AppTokens.bodyStyle)),
        ],
      ),
    );
  }

  Widget _riskBanner(AlertModel alert) {
    final (label, color) = _riskLabel(AppLocalizations.of(context), alert);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: AppTokens.bodyStyle.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  (String, Color) _riskLabel(AppLocalizations l10n, AlertModel alert) {
    if (alert.normalizedType == 'danger') {
      return (l10n.alertsRiskHigh, AppColors.destructive);
    }
    if (alert.normalizedType == 'crying') {
      return (l10n.alertsRiskAttention, AppColors.chartOrange);
    }
    return (l10n.alertsRiskInfo, AppColors.primary);
  }

  String _parentGuidance(AppLocalizations l10n, AlertModel alert) {
    final code = (alert.code ?? '').toUpperCase();
    if (code == 'ALERT_CRY_HIGH') return l10n.alertsGuidanceCryHigh;
    if (code == 'ALERT_CRY_MILD') return l10n.alertsGuidanceCryMild;
    if (code == 'ALERT_TEMP_CHAUD') return l10n.alertsGuidanceTempHot;
    if (code == 'ALERT_TEMP_FROID') return l10n.alertsGuidanceTempCold;
    if (code == 'ALERT_HUM_HUMIDE' || code == 'ALERT_HUM_SEC') {
      return l10n.alertsGuidanceHumidity;
    }
    if (code == 'ALERT_GAZ') return l10n.alertsGuidanceGas;
    return l10n.alertsGuidanceDefault;
  }

  List<String> _recommendedActions(AppLocalizations l10n, AlertModel alert) {
    final code = (alert.code ?? '').toUpperCase();
    if (code.startsWith('ALERT_CRY')) {
      return [
        l10n.alertsActionCry1,
        l10n.alertsActionCry2,
        l10n.alertsActionCry3,
      ];
    }
    if (code.startsWith('ALERT_TEMP') || code.startsWith('ALERT_HUM')) {
      return [
        l10n.alertsActionEnv1,
        l10n.alertsActionEnv2,
        l10n.alertsActionEnv3,
      ];
    }
    if (code == 'ALERT_GAZ') {
      return [
        l10n.alertsActionGas1,
        l10n.alertsActionGas2,
        l10n.alertsActionGas3,
      ];
    }
    return [
      l10n.alertsActionDefault1,
      l10n.alertsActionDefault2,
      l10n.alertsActionDefault3,
    ];
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<List<AlertModel>>(
      stream: FirebaseService.instance.alertsStream(),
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
                  Text(l10n.alertsLoading),
                ],
              ),
            ),
          );
        }
        final alerts = snapshot.data ?? [];
        final list = alerts;
        final filtered =
            list.where((a) => _matchesFilter(a, _typeFilter)).toList();
        final unread =
            filtered.where((a) => a.unread).toList();
        final read =
            filtered.where((a) => !a.unread).toList();
        final unreadCount = list.where((a) => a.unread).length;

        return Scaffold(
          backgroundColor: AppColors.bg,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, unreadCount, list),
                Expanded(
                  child: list.isEmpty
                      ? _buildEmptyState(context)
                      : SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            AppTokens.screenPaddingHorizontal,
                            0,
                            AppTokens.screenPaddingHorizontal,
                            24,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFilterPills(context),
                              const SizedBox(height: 20),
                              if (unread.isNotEmpty) ...[
                                _sectionLabel(l10n.alertsSectionUnread),
                                const SizedBox(height: 10),
                                ...unread.map((a) => _AlertCard(
                                      alert: a,
                                      isExpanded: _expandedIds.contains(a.id),
                                      onTap: () async {
                                        await _openAlertDetails(a);
                                        if (!mounted) return;
                                        setState(() {
                                          if (_expandedIds.contains(a.id)) {
                                            _expandedIds.remove(a.id);
                                          } else {
                                            _expandedIds.add(a.id);
                                          }
                                        });
                                      },
                                      onViewSnapshot: _requestSnapshotFromAlert,
                                      pulseAnimation: _pulseController,
                                    )),
                                const SizedBox(height: 24),
                              ],
                              if (read.isNotEmpty) ...[
                                _sectionLabel(l10n.alertsSectionOlder),
                                const SizedBox(height: 10),
                                ...read.map((a) => _AlertCard(
                                      alert: a,
                                      isExpanded: _expandedIds.contains(a.id),
                                      onTap: () async {
                                        await _openAlertDetails(a);
                                        if (!mounted) return;
                                        setState(() {
                                          if (_expandedIds.contains(a.id)) {
                                            _expandedIds.remove(a.id);
                                          } else {
                                            _expandedIds.add(a.id);
                                          }
                                        });
                                      },
                                      onViewSnapshot: _requestSnapshotFromAlert,
                                      pulseAnimation: _pulseController,
                                    )),
                              ],
                              if (unread.isEmpty && read.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 28),
                                  child: Center(
                                    child: Text(
                                      l10n.alertsFilterEmpty,
                                      style: AppTokens.bodyStyle.copyWith(
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                ),
                AppTabBar(
                  currentPath: widget.currentPath,
                  onTap: widget.onTabTap,
                  alertBadgeCount: unreadCount,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(
      BuildContext context, int unreadCount, List<AlertModel> allAlerts) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppTokens.screenPaddingHorizontal,
        20,
        AppTokens.screenPaddingHorizontal,
        16,
      ),
      child: Row(
        children: [
          const Text('🔔', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.alertsTitle, style: AppTokens.titleStyle),
                const SizedBox(height: 4),
                Text(
                  l10n.alertsNeedsAttention(unreadCount),
                  style: AppTokens.metaStyle
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          if (unreadCount > 0)
            TextButton(
              onPressed: () async {
                HapticFeedback.mediumImpact();
                final ids = allAlerts
                    .where((a) => a.unread)
                    .map((a) => a.id)
                    .toList();
                await FirebaseService.instance.markAlertsAsRead(ids);
              },
              child: Text(
                l10n.alertsMarkAllRead,
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterPills(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _typeFilters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final value = _typeFilters[i];
          final selected = _typeFilter == value;
          final label = switch (value) {
            'all' => l10n.alertsFilterAll,
            'crying' => l10n.alertsFilterCrying,
            'danger' => l10n.alertsFilterDanger,
            'connection' => l10n.alertsFilterConnection,
            _ => l10n.alertsFilterSystem,
          };
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _typeFilter = value);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.card,
                borderRadius: BorderRadius.circular(999),
                border: selected
                    ? null
                    : Border.all(color: AppColors.muted, width: 1),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : AppColors.textMuted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(text, style: AppTokens.sectionLabelStyle);
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔕', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 20),
            Text(
              l10n.alertsEmptyTitle,
              style: AppTokens.cardTitleStyle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.alertsEmptySubtitle,
              style: AppTokens.bodyStyle.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => widget.onTabTap('/dashboard'),
              icon: const Icon(Icons.dashboard_rounded, size: 18),
              label: Text(l10n.alertsEmptyCta),
            ),
          ],
        ),
      ),
    );
  }

}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.alert,
    required this.isExpanded,
    required this.onTap,
    required this.onViewSnapshot,
    required this.pulseAnimation,
  });

  final AlertModel alert;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback onViewSnapshot;
  final Animation<double> pulseAnimation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isUnread = alert.unread;
    final bgColor = isUnread
        ? AppColors.card
        : AppColors.primaryLight.withValues(alpha: 0.4);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ValueKey(alert.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: AlignmentDirectional.centerEnd,
          padding: const EdgeInsetsDirectional.only(end: 24),
          decoration: BoxDecoration(
            color: AppColors.danger,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(
            l10n.alertsHide,
            style: GoogleFonts.nunito(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),
        confirmDismiss: (direction) async {
          HapticFeedback.lightImpact();
          await FirebaseService.instance.markAlertAsRead(alert.id);
          return false;
        },
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: isUnread ? AppTokens.cardShadow : null,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4,
                    height: 56,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: alert.stripColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: alert.stripColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(alert.emoji, style: const TextStyle(fontSize: 22)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                alert.title,
                                style: AppTokens.cardTitleStyle,
                              ),
                            ),
                            Text(
                              alert.time,
                              style: AppTokens.metaStyle,
                            ),
                            if (isUnread) ...[
                              const SizedBox(width: 6),
                              _PulsingDot(animation: pulseAnimation),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          alert.description,
                          style: AppTokens.bodyStyle.copyWith(color: AppColors.textSecondary),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          child: isExpanded
                              ? _buildExpandedContent(context)
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedContent(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (alert.aiConfidence != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                l10n.alertsAiConfidence(alert.aiConfidence!),
                style: AppTokens.bodyStyle,
              ),
            ),
          if (alert.plushReaction != null && alert.plushReaction!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                l10n.alertsPlushReaction(alert.plushReaction!),
                style: AppTokens.metaStyle,
              ),
            ),
          if (alert.hasSnapshot)
            Material(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: onViewSnapshot,
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.camera_alt_rounded,
                          size: 18, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        l10n.alertsViewSnapshot,
                        style: GoogleFonts.nunito(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PulsingDot extends StatelessWidget {
  const _PulsingDot({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final scale = 0.85 + 0.15 * animation.value;
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
