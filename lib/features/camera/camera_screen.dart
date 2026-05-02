import 'package:flutter/material.dart';
import '../../core/services/firebase_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/utils/firestore_helpers.dart';
import '../../core/widgets/tab_bar.dart';
import '../../l10n/app_localizations.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({
    super.key,
    required this.currentPath,
    required this.onBack,
    required this.onTabTap,
  });

  final String currentPath;
  final VoidCallback onBack;
  final void Function(String path) onTabTap;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  bool _requesting = false;

  Future<void> _requestSnapshot() async {
    if (_requesting) return;
    final l10n = AppLocalizations.of(context);
    final sentMsg = l10n.cameraRequestSent;
    final failedMsg = l10n.cameraRequestFailed;
    setState(() => _requesting = true);
    try {
      await FirebaseService.instance.requestSnapshot();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(sentMsg)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failedMsg)),
      );
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: FirebaseService.instance.snapshotsStream(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(l10n.cameraLoading),
                ],
              ),
            ),
          );
        }
        final rows = snap.data ?? const <Map<String, dynamic>>[];
        final times = rows
            .map((e) => formatShortTime(e['timestamp']))
            .where((s) => s != '—')
            .toList();
        final currentTime = times.isNotEmpty ? times.first : '—';
        final recentTimes = times.take(4).toList();
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(gradient: AppColors.dashboardGradient),
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 24, 16),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: widget.onBack,
                          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.card,
                            foregroundColor: AppColors.foreground,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l10n.cameraTitle,
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: -0.3,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.cameraSubtitle,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.mutedForeground,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AspectRatio(
                      aspectRatio: 4 / 3,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppDecorations.cardRadius),
                          boxShadow: AppDecorations.cardShadow,
                          gradient: AppColors.cameraPlaceholder,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Text('👶', style: TextStyle(fontSize: 80)),
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.6),
                                      Colors.transparent,
                                    ],
                                  ),
                                  borderRadius: const BorderRadius.only(
                                    bottomLeft: Radius.circular(24),
                                    bottomRight: Radius.circular(24),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.cameraLastSnapshot,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${l10n.cameraTodayPrefix} $currentTime',
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.8),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _requesting ? null : _requestSnapshot,
                      icon: _requesting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh, size: 20),
                      label: Text(
                        _requesting
                            ? l10n.cameraRequestInProgress
                            : l10n.cameraRefresh,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(l10n.cameraRecent, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    if (recentTimes.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.cameraEmpty,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.mutedForeground,
                              ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 100,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: recentTimes.length,
                          separatorBuilder: (context, index) => const SizedBox(width: 12),
                          itemBuilder: (context, i) {
                            final t = recentTimes[i];
                            return _SnapshotThumb(time: t, active: i == 0);
                          },
                        ),
                      ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(AppDecorations.cardRadius),
                        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
                        boxShadow: AppDecorations.cardShadow,
                      ),
                      child: RichText(
                        text: TextSpan(
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.foreground,
                              ),
                          children: [
                            const TextSpan(text: '📸 '),
                            TextSpan(
                              text: l10n.cameraPrivacyBold,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.foreground,
                                  ),
                            ),
                            TextSpan(text: l10n.cameraPrivacySuffix),
                          ],
                        ),
                      ),
                    ),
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
          ),
        );
      },
    );
  }
}

class _SnapshotThumb extends StatelessWidget {
  const _SnapshotThumb({required this.time, required this.active});

  final String time;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: active ? Border.all(color: AppColors.primary, width: 2) : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: const BoxDecoration(gradient: AppColors.cameraPlaceholder),
              child: const Center(child: Text('👶', style: TextStyle(fontSize: 36))),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: Colors.black54,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  time,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
