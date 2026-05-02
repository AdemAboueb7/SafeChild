import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/firebase_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';

/// L’app ne fonctionne que sur le WiFi sélectionné dans Paramètres (et uniquement en LAN, pas en 4G).
class WifiGate extends StatefulWidget {
  const WifiGate({super.key, required this.child});

  final Widget child;

  @override
  State<WifiGate> createState() => _WifiGateState();
}

class _WifiGateState extends State<WifiGate> {
  bool _checking = true;
  bool _onWifi = false;
  bool _showWrongWifi = false;
  String? _allowedSsid;
  String? _currentSsid;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    if (!mounted) return;
    setState(() {
      _checking = true;
      _showWrongWifi = false;
    });
    final results = await Connectivity().checkConnectivity();
    final onWifi = results.any((r) =>
        r == ConnectivityResult.wifi || r == ConnectivityResult.ethernet);
    if (!onWifi) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _onWifi = false;
      });
      return;
    }
    final allowed = await FirebaseService.instance.getAllowedWifiSsid();
    String? current;
    try {
      current = await NetworkInfo().getWifiName();
      if (current != null && current.startsWith('"') && current.endsWith('"')) {
        current = current.substring(1, current.length - 1);
      }
    } catch (_) {}
    if (!mounted) return;
    final allowedNorm = allowed?.trim().toLowerCase();
    final currentNorm = current?.trim().toLowerCase();
    final mismatch = allowedNorm != null &&
        allowedNorm.isNotEmpty &&
        currentNorm != null &&
        currentNorm.isNotEmpty &&
        allowedNorm != currentNorm;
    setState(() {
      _checking = false;
      _onWifi = true;
      _showWrongWifi = mismatch;
      _allowedSsid = allowed;
      _currentSsid = current;
    });
  }

  Widget _buildCheckingBody(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.dashboardGradient),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.primary),
            const SizedBox(height: 16),
            Text(
              l10n.wifiGateChecking,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.mutedForeground),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoWifiBody(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.dashboardGradient),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wifi_off_rounded, size: 64, color: AppColors.chartOrange),
              const SizedBox(height: 24),
              Text(
                l10n.wifiGateConnectWifiTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.wifiGateConnectWifiBody,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _check,
                  icon: const Icon(Icons.refresh, size: 20),
                  label: Text(l10n.wifiGateRecheck),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDecorations.buttonRadius)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: openAppSettings,
                  icon: const Icon(Icons.settings, size: 20),
                  label: Text(l10n.wifiGateOpenSettings),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWrongWifiBody(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.dashboardGradient),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wifi_find_rounded, size: 64, color: AppColors.chartOrange),
              const SizedBox(height: 24),
              Text(
                l10n.wifiGateWrongWifiTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.wifiGateWrongWifiBody,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppDecorations.cardRadius),
                  boxShadow: AppDecorations.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.wifiGateAllowedLabel, style: Theme.of(context).textTheme.labelMedium),
                    Text(_allowedSsid!, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    if (_currentSsid != null && _currentSsid!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(l10n.wifiGateCurrentLabel, style: Theme.of(context).textTheme.labelMedium),
                      Text(_currentSsid!, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _check,
                  icon: const Icon(Icons.refresh, size: 20),
                  label: Text(l10n.wifiGateRecheck),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDecorations.buttonRadius)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: openAppSettings,
                  icon: const Icon(Icons.settings, size: 20),
                  label: Text(l10n.wifiGateOpenSettings),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Stable key per phase so Flutter creates a new subtree when body type changes.
  /// Prevents _dependents.isEmpty when switching from loading to child (e.g. Dashboard).
  String get _bodyPhaseKey {
    if (_checking) return 'checking';
    if (!_onWifi) return 'no-wifi';
    if (_showWrongWifi && _allowedSsid != null) return 'wrong-wifi';
    return 'ok';
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_checking) {
      body = _buildCheckingBody(context);
    } else if (!_onWifi) {
      body = _buildNoWifiBody(context);
    } else if (_showWrongWifi && _allowedSsid != null) {
      body = _buildWrongWifiBody(context);
    } else {
      body = widget.child;
    }
    return Scaffold(
      body: KeyedSubtree(
        key: ValueKey(_bodyPhaseKey),
        child: body,
      ),
    );
  }
}
