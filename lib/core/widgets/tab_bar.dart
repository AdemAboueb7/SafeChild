import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

/// Bottom tab bar — style Toys Time : fond blanc, bordure primary-light, actif en primary.
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.currentPath,
    required this.onTap,
    this.alertBadgeCount = 0,
  });

  final String currentPath;
  final void Function(String path) onTap;
  final int alertBadgeCount;

  static const List<_TabItem> _tabs = [
    _TabItem(icon: Icons.home_rounded, label: _TabLabel.home, path: '/dashboard'),
    _TabItem(icon: Icons.schedule_rounded, label: _TabLabel.history, path: '/history'),
    _TabItem(icon: Icons.notifications_rounded, label: _TabLabel.alerts, path: '/alerts'),
    _TabItem(icon: Icons.settings_rounded, label: _TabLabel.settings, path: '/settings'),
  ];

  static String _label(AppLocalizations l10n, _TabLabel label) {
    switch (label) {
      case _TabLabel.home:
        return l10n.tabHome;
      case _TabLabel.history:
        return l10n.tabHistory;
      case _TabLabel.alerts:
        return l10n.tabAlerts;
      case _TabLabel.settings:
        return l10n.tabSettings;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.card,
      elevation: 0,
      child: SafeArea(
        top: false,
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.primaryLight)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: _tabs.map((tab) {
              final isActive = currentPath == tab.path;
              final showBadge = tab.path == '/alerts' && alertBadgeCount > 0;
              return Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => onTap(tab.path),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(
                                tab.icon,
                                size: 26,
                                color: isActive
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                              ),
                              if (showBadge)
                                Positioned(
                                  top: -2,
                                  right: 6,
                                  child: Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: AppColors.danger,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.danger
                                              .withValues(alpha: 0.4),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      alertBadgeCount > 9
                                          ? '9+'
                                          : '$alertBadgeCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _label(l10n, tab.label),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  isActive ? FontWeight.w800 : FontWeight.w600,
                              color: isActive
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  const _TabItem(
      {required this.icon, required this.label, required this.path});
  final IconData icon;
  final _TabLabel label;
  final String path;
}

enum _TabLabel { home, history, alerts, settings }
