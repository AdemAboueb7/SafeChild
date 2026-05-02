import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/models/event_model.dart';
import '../../core/services/firebase_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/tab_bar.dart';
import '../../l10n/app_localizations.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.currentPath,
    required this.onTabTap,
  });

  final String currentPath;
  final void Function(String path) onTabTap;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with TickerProviderStateMixin {
  String _dateFilter = 'today';
  int _visibleCount = 10;
  static const int _pageSize = 10;
  static const List<String> _dateFilters = ['today', 'yesterday', 'week', 'month'];

  late AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  Widget _slideUp(Widget child, double start, double end) {
    return AnimatedBuilder(
      animation: _entranceController,
      builder: (context, _) {
        final t =
            ((_entranceController.value - start) / (end - start)).clamp(0.0, 1.0);
        final curve = Curves.easeOutCubic.transform(t);
        return Opacity(
          opacity: curve,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - curve)),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<Map<String, dynamic>>(
      stream: FirebaseService.instance.userProfileStream(),
      builder: (context, profileSnap) {
        if (profileSnap.connectionState == ConnectionState.waiting &&
            !profileSnap.hasData) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(l10n.historyLoadingProfile),
                ],
              ),
            ),
          );
        }
        final profile = profileSnap.data ?? const <String, dynamic>{};
        final fullBabyName =
            (profile['babyName'] as String?)?.trim() ?? '';
        final babyName = fullBabyName.isNotEmpty
            ? fullBabyName
            : l10n.commonFallbackBaby;
        return StreamBuilder<List<EventModel>>(
      stream: FirebaseService.instance.eventsStream(),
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
                  Text(l10n.historyLoading),
                ],
              ),
            ),
          );
        }
        final events = snapshot.data ?? const <EventModel>[];
        final filtered = _applyDateFilter(events);
        final fullList = filtered;
        final list = fullList.take(_visibleCount).toList();
        final stats = _computeStats(events);
        final summary = stats.episodes == 0 && events.isEmpty
            ? l10n.historySummaryEmpty
            : l10n.historySummaryStats(
                stats.episodes,
                stats.longest,
                stats.ratio,
              );

        return Scaffold(
          backgroundColor: AppColors.bg,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(context, babyName),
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
                              _slideUp(_buildDateTabs(context), 0, 0.2),
                              const SizedBox(height: 16),
                              _slideUp(
                                _buildSummaryBanner(context, summary),
                                0.05,
                                0.3,
                              ),
                              const SizedBox(height: 16),
                              _slideUp(_buildParentStatsCard(context, events), 0.1, 0.35),
                              const SizedBox(height: 24),
                              _buildTimelineList(context, list),
                              const SizedBox(height: 24),
                              if (fullList.length > list.length)
                                _slideUp(
                                  _buildLoadMoreButton(
                                    context,
                                    remaining: fullList.length - list.length,
                                  ),
                                  0.3,
                                  0.5,
                                ),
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
      },
        );
      },
    );
  }

  /// Filtre les événements selon la pill de date sélectionnée
  /// (Today / Yesterday / This week / This month).
  List<EventModel> _applyDateFilter(List<EventModel> events) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return events.where((e) {
      final dt = e.createdAt;
      // Les événements instantanés embarqués peuvent arriver avec un timestamp
      // non absolu (uptime). On les garde visibles dans les vues "récentes".
      if (dt == null) {
        return _dateFilter == 'today' ||
            _dateFilter == 'week' ||
            _dateFilter == 'month';
      }
      final eventDay = DateTime(dt.year, dt.month, dt.day);
      switch (_dateFilter) {
        case 'today':
          return eventDay == today;
        case 'yesterday':
          return today.difference(eventDay).inDays == 1;
        case 'week':
          return now.difference(dt).inDays <= 7;
        case 'month':
          return dt.year == now.year && dt.month == now.month;
        default:
          return true;
      }
    }).toList();
  }

  Widget _buildHeader(BuildContext context, String babyName) {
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
          const Text('🧸', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.historyTitle, style: AppTokens.titleStyle),
                const SizedBox(height: 4),
                Text(
                  '${l10n.historySubtitlePrefix} $babyName',
                  style: AppTokens.metaStyle.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              HapticFeedback.selectionClick();
              setState(() {
                _dateFilter = 'today';
                _visibleCount = _pageSize;
              });
            },
            icon: const Icon(Icons.filter_list_rounded),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primaryLight,
              foregroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTokens.miniCardRadius),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTabs(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _dateFilters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final value = _dateFilters[i];
          final selected = _dateFilter == value;
          final label = switch (value) {
            'today' => l10n.historyFilterToday,
            'yesterday' => l10n.historyFilterYesterday,
            'week' => l10n.historyFilterWeek,
            _ => l10n.historyFilterMonth,
          };
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() {
                _dateFilter = value;
                _visibleCount = _pageSize;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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

  /// Stats derivees des evenements reels :
  /// - [episodes] : nombre de pleurs (warning + alert)
  /// - [longest] : plus longue duree formatee ('—' si aucune)
  /// - [ratio] : pourcentage de calme sur le total
  ({int episodes, String longest, int ratio}) _computeStats(
      List<EventModel> events) {
    final episodes =
        events.where((e) => e.type == 'warning' || e.type == 'alert').length;
    int longestSec = 0;
    for (final e in events) {
      final match = RegExp(r'(\d+)s').firstMatch(e.details);
      if (match != null) {
        final v = int.tryParse(match.group(1) ?? '');
        if (v != null && v > longestSec) longestSec = v;
      }
    }
    final calmCount = events.where((e) => e.type == 'calm').length;
    final ratio =
        events.isEmpty ? 0 : (calmCount * 100 / events.length).round();
    final longestStr = longestSec == 0
        ? '—'
        : (longestSec >= 60
            ? '${longestSec ~/ 60}m ${(longestSec % 60).toString().padLeft(2, '0')}s'
            : '${longestSec}s');
    return (episodes: episodes, longest: longestStr, ratio: ratio);
  }

  Widget _buildSummaryBanner(BuildContext context, String summary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppTokens.mainCardRadius),
        border: const Border(
          left: BorderSide(color: AppColors.primary, width: 4),
        ),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Row(
        children: [
          const Text('🌈', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(summary, style: AppTokens.bodyStyle),
          ),
        ],
      ),
    );
  }

  /// Section "charte graphique" demandée pour les parents :
  /// - répartition des états (calm / crying / high alert)
  /// - activité récente (barres) pour visualiser la tendance.
  Widget _buildParentStatsCard(BuildContext context, List<EventModel> events) {
    final l10n = AppLocalizations.of(context);
    final total = events.length;
    final calmCount = events.where((e) => e.type == 'calm').length;
    final cryingCount = events.where((e) => e.type == 'warning').length;
    final highCount = events.where((e) => e.type == 'alert').length;

    final calmPct = total == 0 ? 0.0 : calmCount / total;
    final cryingPct = total == 0 ? 0.0 : cryingCount / total;
    final highPct = total == 0 ? 0.0 : highCount / total;

    final bins = _buildHourlyBins(events);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppTokens.mainCardRadius),
        boxShadow: AppTokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.historyParentInsights,
            style: AppTokens.cardTitleStyle.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.historyVisualStats,
            style: AppTokens.metaStyle,
          ),
          const SizedBox(height: 14),
          _stackedStatusBar(calmPct, cryingPct, highPct),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _legendItem(
                  color: const Color(0xFF22C55E),
                  label: l10n.historyStatusCalm,
                  value: '${(calmPct * 100).round()}%',
                ),
              ),
              Expanded(
                child: _legendItem(
                  color: AppColors.chartOrange,
                  label: l10n.historyStatusCrying,
                  value: '${(cryingPct * 100).round()}%',
                ),
              ),
              Expanded(
                child: _legendItem(
                  color: AppColors.destructive,
                  label: l10n.historyStatusHighAlert,
                  value: '${(highPct * 100).round()}%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            l10n.historyRecentTrend,
            style: AppTokens.cardTitleStyle.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 8),
          _miniBarsChart(bins),
        ],
      ),
    );
  }

  List<int> _buildHourlyBins(List<EventModel> events) {
    final now = DateTime.now();
    // 6 fenêtres de 4h couvrant les dernières 24h
    final bins = List<int>.filled(6, 0);
    for (final e in events) {
      final t = e.createdAt;
      if (t == null) continue;
      final diff = now.difference(t).inHours;
      if (diff < 0 || diff > 24) continue;
      final idx = (diff / 4).floor().clamp(0, 5);
      bins[5 - idx] += (e.type == 'alert') ? 3 : (e.type == 'warning' ? 2 : 1);
    }
    return bins;
  }

  Widget _stackedStatusBar(double calmPct, double cryingPct, double highPct) {
    final calm = (calmPct.isNaN ? 0.0 : calmPct).clamp(0.0, 1.0);
    final crying = (cryingPct.isNaN ? 0.0 : cryingPct).clamp(0.0, 1.0);
    final high = (highPct.isNaN ? 0.0 : highPct).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 12,
        child: Row(
          children: [
            if (calm > 0)
              Expanded(
                flex: (calm * 1000).round(),
                child: Container(color: const Color(0xFF22C55E)),
              ),
            if (crying > 0)
              Expanded(
                flex: (crying * 1000).round(),
                child: Container(color: AppColors.chartOrange),
              ),
            if (high > 0)
              Expanded(
                flex: (high * 1000).round(),
                child: Container(color: AppColors.destructive),
              ),
            if (calm == 0 && crying == 0 && high == 0)
              const Expanded(child: SizedBox.shrink()),
          ],
        ),
      ),
    );
  }

  Widget _legendItem({
    required Color color,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '$label $value',
            style: AppTokens.metaStyle.copyWith(fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _miniBarsChart(List<int> bins) {
    final maxVal = math.max(1, bins.fold<int>(0, (p, e) => e > p ? e : p));
    return SizedBox(
      height: 80,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(bins.length, (i) {
          final v = bins[i];
          final h = 12 + (v / maxVal) * 52;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: h,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(i * 4)}h',
                    style: AppTokens.metaStyle.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTimelineList(BuildContext context, List<EventModel> list) {
    return Column(
      children: List.generate(list.length * 2 - 1, (index) {
        if (index.isOdd) {
          return _buildTimelineConnector(list[(index - 1) ~/ 2].color);
        }
        final i = index ~/ 2;
        return _slideUp(
          _TimelineEventCard(
            event: list[i],
            index: i,
            isLast: i == list.length - 1,
          ),
          0.1 + i * 0.08,
          0.3 + i * 0.08,
        );
      }),
    );
  }

  Widget _buildTimelineConnector(Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 23),
      child: SizedBox(
        width: 2,
        height: 8,
        child: Container(
          color: color.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  Widget _buildLoadMoreButton(BuildContext context, {required int remaining}) {
    final l10n = AppLocalizations.of(context);
    final showCount = remaining >= _pageSize ? _pageSize : remaining;
    return Center(
      child: TextButton.icon(
        onPressed: () {
          HapticFeedback.selectionClick();
          setState(() => _visibleCount += _pageSize);
        },
        icon: const Icon(Icons.expand_more_rounded, size: 20),
        label: Text(
          '${l10n.historyLoadMorePrefix} $showCount ${l10n.historyLoadMoreSuffix}',
        ),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📋', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 20),
            Text(
              l10n.historyEmpty,
              style: AppTokens.cardTitleStyle.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => widget.onTabTap('/dashboard'),
              icon: const Icon(Icons.dashboard_rounded, size: 18),
              label: Text(l10n.historyEmptyCta),
            ),
          ],
        ),
      ),
    );
  }

}

class _TimelineEventCard extends StatefulWidget {
  const _TimelineEventCard({
    required this.event,
    required this.index,
    required this.isLast,
  });

  final EventModel event;
  final int index;
  final bool isLast;

  @override
  State<_TimelineEventCard> createState() => _TimelineEventCardState();
}

class _TimelineEventCardState extends State<_TimelineEventCard> {
  ({String label, Color color, String guidance}) _parentInsight(
      AppLocalizations l10n, EventModel e) {
    switch (e.type) {
      case 'alert':
        return (
          label: l10n.historyLabelHighPriority,
          color: AppColors.destructive,
          guidance: l10n.historyGuidanceHigh,
        );
      case 'warning':
        return (
          label: l10n.historyLabelAttention,
          color: AppColors.chartOrange,
          guidance: l10n.historyGuidanceAttention,
        );
      default:
        return (
          label: l10n.historyLabelStable,
          color: const Color(0xFF22C55E),
          guidance: l10n.historyGuidanceStable,
        );
    }
  }

  String _temperatureHint(AppLocalizations l10n, String details) {
    final match = RegExp(r'(\d+(?:\.\d+)?)°C').firstMatch(details);
    if (match == null) return l10n.historyTempUnavailable;
    final temp = double.tryParse(match.group(1) ?? '');
    if (temp == null) return l10n.historyTempUnavailable;
    if (temp < 18) return l10n.historyTempCold;
    if (temp > 26) return l10n.historyTempHot;
    return l10n.historyTempOk;
  }

  String _humidityHint(AppLocalizations l10n, String details) {
    final match = RegExp(r'(\d+(?:\.\d+)?)%').firstMatch(details);
    if (match == null) return l10n.historyHumidityUnavailable;
    final hum = double.tryParse(match.group(1) ?? '');
    if (hum == null) return l10n.historyHumidityUnavailable;
    if (hum < 30) return l10n.historyHumidityDry;
    if (hum > 60) return l10n.historyHumidityHumid;
    return l10n.historyHumidityOk;
  }

  void _openDetails() {
    final l10n = AppLocalizations.of(context);
    final e = widget.event;
    final insight = _parentInsight(l10n, e);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return SafeArea(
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
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: e.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(e.emoji, style: const TextStyle(fontSize: 22)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          e.displayTitle,
                          style: AppTokens.cardTitleStyle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: insight.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: insight.color, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        insight.label,
                        style: AppTokens.bodyStyle.copyWith(
                          color: insight.color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                  _detailRow(l10n.historyDetailWhen, '${e.day} · ${e.time}'),
                  _detailRow(l10n.historyDetailDetails, e.details),
                  if (e.rawType != null)
                    _detailRow(l10n.historyDetailType, e.rawType!),
                const SizedBox(height: 4),
                Text(
                  l10n.dashboardParentTip,
                  style: AppTokens.cardTitleStyle.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 6),
                Text(insight.guidance, style: AppTokens.bodyStyle),
                const SizedBox(height: 10),
                Text(
                  l10n.historyRoomComfort,
                  style: AppTokens.cardTitleStyle.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 6),
                _detailBullet(_temperatureHint(l10n, e.details)),
                _detailBullet(_humidityHint(l10n, e.details)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(l10n.commonClose),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              '$label:',
              style: AppTokens.metaStyle.copyWith(color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(value, style: AppTokens.bodyStyle),
          ),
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

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
      child: _ScaleOnTap(
        scaleDown: 0.98,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Timeline: connector above + colored bar + icon + connector below
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.index > 0)
                    Container(
                      width: 4,
                      height: 8,
                      color: e.color.withValues(alpha: 0.4),
                    ),
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: e.color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: e.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(e.emoji, style: const TextStyle(fontSize: 20)),
                  ),
                  if (!widget.isLast)
                    Container(
                      width: 4,
                      height: 12,
                      color: e.color.withValues(alpha: 0.3),
                    )
                  else
                    const SizedBox(height: 16),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(24),
                    border: Border(
                      left: BorderSide(color: e.color, width: 4),
                    ),
                    boxShadow: AppTokens.cardShadow,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _openDetails,
                      borderRadius: BorderRadius.circular(24),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.displayTitle,
                                    style: AppTokens.cardTitleStyle,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${e.day} · ${e.time}',
                                    style: AppTokens.metaStyle,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    e.details,
                                    style: AppTokens.metaStyle,
                                  ),
                                ],
                              ),
                            ),
                            Material(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(999),
                              child: InkWell(
                                onTap: _openDetails,
                                borderRadius: BorderRadius.circular(999),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  child: Text(
                                    AppLocalizations.of(context).historyView,
                                    style: GoogleFonts.nunito(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScaleOnTap extends StatefulWidget {
  const _ScaleOnTap({required this.scaleDown, required this.child});

  final double scaleDown;
  final Widget child;

  @override
  State<_ScaleOnTap> createState() => _ScaleOnTapState();
}

class _ScaleOnTapState extends State<_ScaleOnTap>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1, end: widget.scaleDown).animate(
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
