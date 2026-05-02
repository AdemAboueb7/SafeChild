import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wifi_scan/wifi_scan.dart';

import '../../core/constants/app_routes.dart';
import '../../core/services/firebase_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/theme/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';

class BlePairingScreen extends StatefulWidget {
  static const String serviceUuid = '12345678-1234-1234-1234-123456789abc';
  static const String charDeviceIdUuid = '12345678-1234-1234-1234-123456789ab1';
  static const String charWifiUuid = '12345678-1234-1234-1234-123456789ab2';
  static const String charStatusUuid = '12345678-1234-1234-1234-123456789ab3';

  const BlePairingScreen({
    super.key,
    required this.onSuccess,
    this.fromSignUp = false,
  });

  /// Nom BLE visible (GAP) côté ESP32 — identique sur `safechild_pairing` et `2emeCartebabycry`.
  static const String pairingGapName = 'SafeChild-Pair';

  /// Sur Android, [BluetoothDevice.platformName] est souvent vide pendant le scan ; le nom
  /// complet est dans les données d’annonce ([AdvertisementData.advName]).
  static String resolvedAdvertisedName(ScanResult r) {
    final p = r.device.platformName.trim();
    if (p.isNotEmpty) return p;
    final adv = r.advertisementData.advName.trim();
    if (adv.isNotEmpty) return adv;
    return '';
  }

  /// Périphérique d’appairage SafeChild : service UUID annoncé ou nom commençant par SafeChild.
  static bool scanResultIsPairingPeripheral(ScanResult r) {
    final target = Guid(serviceUuid);
    for (final u in r.advertisementData.serviceUuids) {
      if (u == target) return true;
    }
    final n = resolvedAdvertisedName(r);
    return n.toLowerCase().startsWith('safechild');
  }

  /// Appelé avec le nom du WiFi sélectionné lors de la création de compte (un seul WiFi autorisé).
  final void Function(String wifiSsid) onSuccess;
  /// True si on arrive depuis l'inscription (flux "Create account & setup device").
  final bool fromSignUp;

  @override
  State<BlePairingScreen> createState() => _BlePairingScreenState();
}

enum PairingStep { intro, bluetooth, device, wifi }

class _BlePairingScreenState extends State<BlePairingScreen> with WidgetsBindingObserver {
  PairingStep _step = PairingStep.intro;
  /// After intro, show "Interface 2" (Get ready) before Bluetooth step.
  bool _showInterface2 = false;
  final _wifiNameController = TextEditingController();
  final _wifiPasswordController = TextEditingController();

  bool _bluetoothEnabled = false;
  bool _permissionGranted = false;
  bool _isScanning = false;
  /// Tous les appareils détectés pendant le scan (accumulés par ID pour ne rien perdre).
  final Map<String, ScanResult> _discoveredDevices = {};
  List<ScanResult> get _scanResults {
    final list = _discoveredDevices.values.toList();
    list.sort((a, b) => b.rssi.compareTo(a.rssi)); // Meilleur signal en premier
    return list;
  }
  DateTime? _lastScanEndTime;
  static const int _scanCooldownSeconds = 6; // Android throttle: "scanning too frequently"
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<bool>? _isScanningSubscription;
  StreamSubscription<BluetoothAdapterState>? _adapterSubscription;
  StreamSubscription<List<int>>? _statusNotifySubscription;
  BluetoothDevice? _selectedDevice;
  String? _deviceIdFromBle;
  bool _pairingBusy = false;

  List<WiFiAccessPoint> _wifiNetworks = [];
  bool _wifiScanning = false;
  String? _selectedWifiSsid;
  /// Raison pour laquelle le scan WiFi a échoué (ex. localisation désactivée).
  CanStartScan? _wifiScanBlockReason;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final paired = await FirebaseService.instance.isPaired();
      if (!mounted) return;
      if (paired) {
        Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
      }
    });
    _checkBluetoothState();
    _checkPermissions();
    _adapterSubscription = FlutterBluePlus.adapterState.listen((state) {
      if (mounted) setState(() => _bluetoothEnabled = state == BluetoothAdapterState.on);
    });
    // Souscription unique aux résultats de scan (comme l’exemple officiel) pour recevoir tous les appareils.
    _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
      if (!mounted || _step != PairingStep.device) return;
      for (final r in results) {
        if (!BlePairingScreen.scanResultIsPairingPeripheral(r)) continue;
        _discoveredDevices[r.device.remoteId.str] = r;
      }
      setState(() {});
    });
    _isScanningSubscription = FlutterBluePlus.isScanning.listen((value) {
      if (!mounted) return;
      setState(() {
        _isScanning = value;
        if (!value) _lastScanEndTime = DateTime.now();
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAlreadyPaired());
  }

  Future<void> _checkAlreadyPaired() async {
    final paired = await FirebaseService.instance.isPaired();
    if (!mounted) return;
    if (paired) {
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _statusNotifySubscription?.cancel();
    final d = _selectedDevice;
    if (d != null) unawaited(d.disconnect());
    _adapterSubscription?.cancel();
    _scanSubscription?.cancel();
    _isScanningSubscription?.cancel();
    FlutterBluePlus.stopScan();
    _wifiNameController.dispose();
    _wifiPasswordController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        // Stop scan and avoid native callbacks on a closed channel (fixes "tried to call method on closed channel: OnDetachedFromEngine").
        try {
          FlutterBluePlus.stopScan();
        } catch (_) {}
        return;
      case AppLifecycleState.resumed:
        if (!mounted) return;
        _checkBluetoothState();
        _checkPermissions();
        // Defer heavy work to next frame to reduce "Skipped N frames" when resuming.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (_step == PairingStep.device && !_isScanning && _scanResults.isEmpty) {
            Future.delayed(const Duration(seconds: _scanCooldownSeconds), () {
              if (mounted && _step == PairingStep.device && !_isScanning) _startScan();
            });
          }
        });
        return;
      default:
        return;
    }
  }

  Future<void> _checkPermissions() async {
    final scan = await Permission.bluetoothScan.status;
    final connect = await Permission.bluetoothConnect.status;
    if (mounted) {
      setState(() => _permissionGranted = scan.isGranted && connect.isGranted);
    }
  }

  Future<void> _checkBluetoothState() async {
    final state = await FlutterBluePlus.adapterState.first;
    if (mounted) {
      setState(() => _bluetoothEnabled = state == BluetoothAdapterState.on);
    }
  }

  Future<void> _requestPermissions() async {
    await Permission.bluetoothScan.request();
    await Permission.bluetoothConnect.request();
    if (mounted) await _checkPermissions();
  }

  Future<void> _ensureBluetoothEnabled() async {
    final l10n = AppLocalizations.of(context);
    final state = await FlutterBluePlus.adapterState.first;
    if (state != BluetoothAdapterState.on && mounted) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.pairingBluetoothTitle),
          content: Text(l10n.pairingBtDialogContent),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.commonOk),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);
                await openAppSettings();
              },
              child: Text(l10n.pairingOpenBtSettings),
            ),
          ],
        ),
      );
      await _checkBluetoothState();
      return;
    }
    if (mounted) setState(() => _bluetoothEnabled = true);
  }

  static const _settingsChannel = MethodChannel('com.example.safechild/settings');

  Future<void> _openSystemBluetoothSettings() async {
    final l10n = AppLocalizations.of(context);
    if (!Platform.isAndroid) return;
    try {
      await _settingsChannel.invokeMethod<bool>('openBluetoothSettings');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.pairingPcHintSnackbar),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.pairingOpenBtSettingsError}: ${e.message}'), backgroundColor: Colors.red.shade700),
        );
      }
    }
  }

  Future<void> _startScan() async {
    final l10n = AppLocalizations.of(context);
    if (_isScanning) return;
    if (_lastScanEndTime != null) {
      final elapsed = DateTime.now().difference(_lastScanEndTime!).inSeconds;
      if (elapsed < _scanCooldownSeconds) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${l10n.pairingScanWait} (${_scanCooldownSeconds - elapsed}s)'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
        return;
      }
    }
    setState(() {
      _discoveredDevices.clear();
      _selectedDevice = null;
      _deviceIdFromBle = null;
    });
    try {
      if (Platform.isAndroid) {
        final loc = await Permission.locationWhenInUse.status;
        if (!loc.isGranted) await Permission.locationWhenInUse.request();
      }
      // Ne pas filtrer uniquement par `withServices` : selon les piles / réponse de scan,
      // l’app peut ne rien recevoir ; le filtre logiciel (UUID + nom SafeChild) suffit.
      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 15),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.pairingScanError}: ${e.toString().replaceFirst(RegExp(r'^Exception:?\\s*'), '')}'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  /// Sur Android, connecter pendant un scan actif provoque souvent GATT **133**.
  Future<void> _stopBleScanBeforeConnect() async {
    try {
      if (FlutterBluePlus.isScanningNow) {
        await FlutterBluePlus.stopScan();
      }
    } catch (_) {}
    // Délai post-scan : 650 ms suffit sur iOS ; Android a souvent besoin de ~1 s.
    final ms = Platform.isAndroid ? 1100 : 450;
    await Future<void>.delayed(Duration(milliseconds: ms));
  }

  bool _isAndroidGatt133(Object e) {
    final s = e.toString();
    return s.contains('133') || s.contains('ANDROID_SPECIFIC');
  }

  Future<void> _connectDeviceWithGatt133Workaround(BluetoothDevice dev) async {
    await _stopBleScanBeforeConnect();
    if (dev.isConnected) {
      try {
        await dev.disconnect();
      } catch (_) {}
      await Future<void>.delayed(Duration(milliseconds: Platform.isAndroid ? 850 : 400));
    }
    // Android 133 : pas de négociation MTU au connect (mtu:null, voir FBP). Dernières
    // tentatives avec autoConnect (plus lent, parfois seul mode fiable Samsung / signal faible).
    for (var attempt = 0; attempt < 5; attempt++) {
      try {
        final useAuto = Platform.isAndroid && attempt >= 3;
        await dev.connect(
          timeout: const Duration(seconds: 28),
          mtu: null,
          autoConnect: useAuto,
        );
        if (dev.isConnected) return;
      } catch (e) {
        if (attempt == 4 || !_isAndroidGatt133(e)) rethrow;
        try {
          await dev.disconnect();
        } catch (_) {}
        await Future<void>.delayed(Duration(milliseconds: 500 + 450 * attempt));
        await _stopBleScanBeforeConnect();
      }
    }
  }

  /// Resoud la caracteristique d'ecriture WiFi sur la connexion GATT actuelle. A re-appeler
  /// apres chaque reconnect car les BluetoothCharacteristic deviennent invalides apres disconnect.
  Future<BluetoothCharacteristic> _resolveWifiCharOnConnectedDevice(BluetoothDevice dev) async {
    final services = await dev.discoverServices();
    final svc = services.firstWhere(
      (s) => s.uuid == Guid(BlePairingScreen.serviceUuid),
      orElse: () => throw StateError('service'),
    );
    return svc.characteristics.firstWhere(
      (c) => c.uuid == Guid(BlePairingScreen.charWifiUuid),
      orElse: () => throw StateError('wifi-char'),
    );
  }

  /// Idem pour la caracteristique de status (notifications WiFi OK/FAIL).
  Future<BluetoothCharacteristic> _resolveStatusCharOnConnectedDevice(BluetoothDevice dev) async {
    final services = await dev.discoverServices();
    final svc = services.firstWhere(
      (s) => s.uuid == Guid(BlePairingScreen.serviceUuid),
      orElse: () => throw StateError('service'),
    );
    return svc.characteristics.firstWhere(
      (c) => c.uuid == Guid(BlePairingScreen.charStatusUuid),
      orElse: () => throw StateError('status-char'),
    );
  }

  /// Detecte les erreurs Android GATT typiques d'un lien BLE qui saute pendant une operation
  /// (UNKNOWN_GATT_ERROR=239, GATT_ERROR generique, peripherique deconnecte, link supervision timeout).
  bool _isBleLinkLost(Object e) {
    final s = e.toString();
    return s.contains('239') ||
        s.contains('UNKNOWN_GATT') ||
        s.contains('GATT_ERROR') ||
        s.contains('disconnected') ||
        s.contains('Device is disconnected');
  }

  /// Ecrit le payload BLE WiFi avec un retry automatique en cas de GATT 239 / link drop.
  /// Sur retry : disconnect propre, re-connect (workaround GATT 133), re-discoverServices,
  /// re-resolve characteristic, write a nouveau. Une seule retry suffit dans la pratique.
  Future<void> _writeWifiWithGattRetry(BluetoothDevice dev, List<int> payload) async {
    Object? lastErr;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        if (dev.isDisconnected) {
          await _connectDeviceWithGatt133Workaround(dev);
        }
        final wifiChar = await _resolveWifiCharOnConnectedDevice(dev);
        await wifiChar.write(payload, allowLongWrite: true);
        return;
      } catch (e) {
        lastErr = e;
        if (attempt == 1 || !_isBleLinkLost(e)) rethrow;
        // Lien BLE perdu pendant le write : reconnecte propre puis retente une fois.
        try {
          await dev.disconnect();
        } catch (_) {}
        await Future<void>.delayed(const Duration(milliseconds: 700));
        await _connectDeviceWithGatt133Workaround(dev);
      }
    }
    if (lastErr != null) throw lastErr;
  }

  Future<void> _scanWifiNetworks() async {
    final l10n = AppLocalizations.of(context);
    if (_wifiScanning) return;
    setState(() {
      _wifiScanning = true;
      _wifiScanBlockReason = null;
    });
    try {
      if (Platform.isAndroid) {
        final loc = await Permission.locationWhenInUse.status;
        if (!loc.isGranted) await Permission.locationWhenInUse.request();
      }
      final canStart = await WiFiScan.instance.canStartScan(askPermissions: true);
      if (canStart != CanStartScan.yes && mounted) {
        setState(() {
          _wifiScanning = false;
          _wifiScanBlockReason = canStart;
        });
        return;
      }
      await WiFiScan.instance.startScan();
      await Future.delayed(const Duration(milliseconds: 1500));
      final canGet = await WiFiScan.instance.canGetScannedResults(askPermissions: true);
      if (canGet != CanGetScannedResults.yes || !mounted) {
        setState(() => _wifiScanning = false);
        return;
      }
      final list = await WiFiScan.instance.getScannedResults();
      if (mounted) {
        setState(() {
          _wifiNetworks = list;
          _wifiScanning = false;
          _wifiScanBlockReason = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _wifiScanning = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.pairingScanFailed}: $e'), backgroundColor: Colors.red.shade700),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_step == PairingStep.intro && _showInterface2) return _buildInterface2(context);
    if (_step == PairingStep.intro) return _buildIntro(context);
    if (_step == PairingStep.bluetooth) return _buildBluetoothStep(context);
    if (_step == PairingStep.device) return _buildDeviceListStep(context);
    return _buildWifiStep(context);
  }

  /// Étape 0 : Étapes de création et de pairing (avant le pairing).
  Widget _buildIntro(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              _pairingProgressHeader(2),
              const SizedBox(height: 12),
              Center(child: const Text('🧸', style: TextStyle(fontSize: 56))),
              const SizedBox(height: 16),
              Text(
                l10n.pairingIntroTitle,
                style: AppTokens.titleStyle.copyWith(fontSize: 22),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                widget.fromSignUp
                    ? l10n.pairingIntroSubtitleSignup
                    : l10n.pairingIntroSubtitleDefault,
                style: AppTokens.bodyStyle.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppTokens.mainCardRadius),
                  boxShadow: AppTokens.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.pairingStepsTitle,
                      style: AppTokens.cardTitleStyle.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    _introStep(1, l10n.pairingIntroStep1, Icons.person_add_rounded, widget.fromSignUp, null),
                    _introStep(2, l10n.pairingIntroStep2, Icons.power_rounded, false, l10n.pairingIntroStep2Hint),
                    _introStep(3, l10n.pairingIntroStep3, Icons.bluetooth_rounded, false, l10n.pairingIntroStep3Hint),
                    _introStep(4, l10n.pairingIntroStep4, Icons.devices_rounded, false, l10n.pairingIntroStep4Hint),
                    _introStep(5, l10n.pairingIntroStep5, Icons.wifi_rounded, false, l10n.pairingIntroStep5Hint),
                    _introStep(6, l10n.pairingIntroStep6, Icons.check_circle_rounded, false, l10n.pairingIntroStep6Hint),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => setState(() => _showInterface2 = true),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: Text(
                    l10n.pairingIntroStart,
                    style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Interface 2: shown after "Start pairing" — quick checklist before Bluetooth step.
  Widget _buildInterface2(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => setState(() => _showInterface2 = false),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _pairingProgressHeader(2),
              const SizedBox(height: 20),
              Center(child: const Text('🧸', style: TextStyle(fontSize: 48))),
              const SizedBox(height: 20),
              Text(
                l10n.pairingBeforeStart,
                style: AppTokens.titleStyle.copyWith(fontSize: 22),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.pairingBeforeStartSubtitle,
                style: AppTokens.bodyStyle.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppTokens.mainCardRadius),
                  boxShadow: AppTokens.cardShadow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.pairingChecklistTitle,
                      style: AppTokens.cardTitleStyle.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    _interface2Item(Icons.power_rounded, l10n.pairingChecklistPowerOn),
                    _interface2Item(Icons.bluetooth_rounded, l10n.pairingChecklistBtNext),
                    _interface2Item(Icons.near_me_rounded, l10n.pairingChecklistStayClose),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => setState(() {
                    _showInterface2 = false;
                    _step = PairingStep.bluetooth;
                  }),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: Text(
                    l10n.pairingContinue,
                    style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _interface2Item(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.blueLight,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 20, color: AppColors.blue),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                text,
                style: AppTokens.bodyStyle.copyWith(fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _introStep(int n, String text, IconData icon, bool isDone, String? hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isDone ? AppColors.calmGreen : AppColors.blue,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isDone ? AppColors.calmGreen : AppColors.blue).withValues(alpha: 0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: isDone
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                : Text(
                    '$n',
                    style: GoogleFonts.nunito(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Icon(icon, size: 20, color: isDone ? AppColors.calmGreen : AppColors.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: AppTokens.bodyStyle.copyWith(
                    color: isDone ? AppColors.textMuted : AppColors.textPrimary,
                    decoration: isDone ? TextDecoration.lineThrough : null,
                    decorationColor: AppColors.textMuted,
                  ),
                ),
                if (hint != null && !isDone) ...[
                  const SizedBox(height: 4),
                  Text(
                    hint,
                    style: AppTokens.metaStyle.copyWith(fontSize: 12, height: 1.3),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Pill "Step X of 6" and compact 6-step progress dots.
  Widget _pairingProgressHeader(int currentStep) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.blueLight,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
            ),
            child: Text(
              l10n.pairingStepOfTotal(currentStep, 6),
              style: GoogleFonts.nunito(
                color: AppColors.blue,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < 6; i++) ...[
              if (i > 0)
                Container(
                  width: 16,
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: i < currentStep ? AppColors.calmGreen : AppColors.textMuted.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              _progressDot(i + 1, currentStep),
            ],
          ],
        ),
      ],
    );
  }

  Widget _progressDot(int step, int currentStep) {
    final done = step < currentStep;
    final active = step == currentStep;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: done ? AppColors.calmGreen : (active ? AppColors.blue : AppColors.textMuted.withValues(alpha: 0.2)),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: done
          ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
          : Text(
              '$step',
              style: GoogleFonts.nunito(
                color: active ? Colors.white : AppColors.textMuted,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
    );
  }

  /// Étape 1 (Step 3 of 6) : Autorisation Bluetooth + activer Bluetooth si désactivé.
  Widget _buildBluetoothStep(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => setState(() => _step = PairingStep.intro),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _pairingProgressHeader(3),
              const SizedBox(height: 24),
              Text(
                l10n.pairingBluetoothTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.3,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.pairingBluetoothNeededSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.mutedForeground,
                    ),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: AppDecorations.card(),
                child: Column(
                  children: [
                    Icon(
                      _bluetoothEnabled ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                      size: 56,
                      color: _bluetoothEnabled ? AppColors.primary : AppColors.mutedForeground,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _bluetoothEnabled
                          ? l10n.pairingBtEnabled
                          : l10n.pairingBtDisabled,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _bluetoothEnabled
                          ? l10n.pairingBtEnabledHint
                          : l10n.pairingBtDisabledHint,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.mutedForeground,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    if (!_permissionGranted)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await _requestPermissions();
                          },
                          icon: const Icon(Icons.security),
                          label: Text(l10n.pairingBtPermission),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    if (!_bluetoothEnabled) ...[
                      if (_permissionGranted) const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await _ensureBluetoothEnabled();
                            await _checkBluetoothState();
                          },
                          icon: const Icon(Icons.bluetooth, size: 22),
                          label: Text(l10n.pairingOpenBtSettings),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: (_bluetoothEnabled && _permissionGranted)
                      ? () {
                          setState(() => _step = PairingStep.device);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) _startScan();
                          });
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: Text(
                    _permissionGranted && _bluetoothEnabled
                        ? l10n.pairingSearchDevices
                        : l10n.onboardingNext,
                    style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  /// Étape 2 (Step 4 of 6) : Afficher tous les appareils, puis choisir l'appareil à coupler.
  Widget _buildDeviceListStep(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => setState(() => _step = PairingStep.bluetooth),
        ),
        title: Text(
          l10n.pairingSelectDevice,
          style: AppTokens.cardTitleStyle.copyWith(fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              _pairingProgressHeader(4),
              const SizedBox(height: 12),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.warning_amber_rounded, color: AppColors.primary, size: 26),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.pairingBleWrongPlaceBanner,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.foreground,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_isScanning)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    children: [
                      const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                      const SizedBox(width: 12),
                      Text(l10n.pairingScanningDevices, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground)),
                    ],
                  ),
                ),
              Text(
                l10n.pairingPcPairHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedForeground,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.pairingDevicesDetected,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedForeground,
                    ),
              ),
              Text(
                l10n.pairingAllDetectedHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedForeground,
                    ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  children: [
                    if (_scanResults.isEmpty && !_isScanning)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          l10n.pairingNoDeviceDetectedHint,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.mutedForeground,
                              ),
                        ),
                      )
                    else
                      ...List.generate(_scanResults.length, (index) {
                        final result = _scanResults[index];
                        final device = result.device;
                        final advertised = BlePairingScreen.resolvedAdvertisedName(result);
                        final name = advertised.isNotEmpty
                            ? advertised
                            : '${l10n.pairingDevice} ${device.remoteId.str.substring(0, 8)}';
                        final isSelected = _selectedDevice?.remoteId == device.remoteId;
                        final rssi = result.rssi;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => setState(() {
                                _selectedDevice = device;
                                _deviceIdFromBle = null;
                              }),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: AppDecorations.card(
                                  borderRadius: BorderRadius.circular(16),
                                  border: isSelected ? Border.all(color: AppColors.primary, width: 2) : null,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.bluetooth,
                                      size: 28,
                                      color: isSelected ? AppColors.primary : AppColors.mutedForeground,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name,
                                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                          Text(
                                            '${device.remoteId.str.length > 12 ? "${device.remoteId.str.substring(0, 12)}…" : device.remoteId.str} • ${rssi > -60 ? l10n.pairingSignalStrong : rssi > -80 ? l10n.pairingSignalGood : l10n.pairingSignalWeak}',
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                  color: rssi > -60 ? AppColors.secondary : AppColors.mutedForeground,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isSelected) const Icon(Icons.check_circle, color: AppColors.primary),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (Platform.isAndroid)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async { await _openSystemBluetoothSettings(); },
                      icon: const Icon(Icons.settings_bluetooth, size: 22),
                      label: Text(l10n.pairingOpenBtSettings),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _isScanning ? null : () async { await _startScan(); },
                  icon: Icon(_isScanning ? Icons.hourglass_empty : Icons.refresh, size: 20),
                  label: Text(_isScanning
                      ? l10n.pairingScanInProgress
                      : l10n.pairingScanAgain),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_selectedDevice != null && !_pairingBusy)
                      ? () async {
                          await _connectReadDeviceIdAndOpenWifi();
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _pairingBusy
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.pairingContinueSelectedDevice),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _connectReadDeviceIdAndOpenWifi() async {
    final dev = _selectedDevice;
    if (dev == null) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _pairingBusy = true);
    try {
      await _connectDeviceWithGatt133Workaround(dev);
      if (!mounted) return;
      if (!dev.isConnected) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.pairingScanError), backgroundColor: Colors.red.shade700),
        );
        return;
      }
      final services = await dev.discoverServices();
      final svcGuid = Guid(BlePairingScreen.serviceUuid);
      BluetoothService? svc;
      for (final s in services) {
        if (s.uuid == svcGuid) {
          svc = s;
          break;
        }
      }
      if (svc == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.pairingScanError), backgroundColor: Colors.red.shade700),
        );
        return;
      }
      final didGuid = Guid(BlePairingScreen.charDeviceIdUuid);
      BluetoothCharacteristic? didChar;
      for (final c in svc.characteristics) {
        if (c.uuid == didGuid) {
          didChar = c;
          break;
        }
      }
      if (didChar == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.pairingScanError), backgroundColor: Colors.red.shade700),
        );
        return;
      }
      final raw = await didChar.read();
      final id = utf8.decode(raw).trim();
      if (id.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.pairingScanError), backgroundColor: Colors.red.shade700),
        );
        return;
      }
      if (!mounted) return;
      setState(() {
        _deviceIdFromBle = id;
        _step = PairingStep.wifi;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _step == PairingStep.wifi && _wifiNetworks.isEmpty && !_wifiScanning) {
          _scanWifiNetworks();
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.pairingScanError}: $e'), backgroundColor: Colors.red.shade700),
      );
    } finally {
      if (mounted) setState(() => _pairingBusy = false);
    }
  }

  Future<void> _submitWifiPairingToBle() async {
    final dev = _selectedDevice;
    final l10n = AppLocalizations.of(context);
    final ssid = _selectedWifiSsid ?? _wifiNameController.text.trim();
    final password = _wifiPasswordController.text;
    if (dev == null || ssid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pairingSelectNetworkFirst), backgroundColor: Colors.orange),
      );
      return;
    }
    final did = _deviceIdFromBle;
    if (did == null || did.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pairingScanError), backgroundColor: Colors.red.shade700),
      );
      return;
    }
    setState(() => _pairingBusy = true);
    await _statusNotifySubscription?.cancel();
    _statusNotifySubscription = null;
    try {
      if (dev.isDisconnected) {
        await _connectDeviceWithGatt133Workaround(dev);
      }
      if (!mounted) return;
      // Pousse l'UID Firebase du parent : la peluche le persiste en NVS et tague chaque
      // document Firestore (`detections`, `alerts`, `devices/{id}`) avec ce uid pour
      // que l'app filtre les donnees au compte courant uniquement.
      final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
      final payload = utf8.encode(jsonEncode({
        'ssid': ssid,
        'password': password,
        if (uid.isNotEmpty) 'uid': uid,
      }));
      // 1) Write avec retry auto sur GATT 239 / disconnect : le lien BLE peut sauter pendant
      //    le writeCharacteristic (radio shared avec Wi-Fi/TLS sur ESP32). Une reconnexion +
      //    re-resolve + re-write suffit dans 99% des cas.
      await _writeWifiWithGattRetry(dev, payload);
      if (!mounted) return;
      // 2) On souscrit aux notifications status APRES le write : la peluche met plusieurs
      //    secondes a tenter le WiFi.begin(), donc on a largement le temps de se preparer.
      //    Avantage : si le write a fait un retry (reconnect), on resoud la char sur la NEW connexion.
      final statusChar = await _resolveStatusCharOnConnectedDevice(dev);
      final completer = Completer<String>();
      await statusChar.setNotifyValue(true);
      _statusNotifySubscription = statusChar.onValueReceived.listen((value) {
        final st = utf8.decode(value).trim();
        if (st.startsWith('OK') || st.startsWith('FAIL')) {
          if (!completer.isCompleted) completer.complete(st);
        }
      });
      final result = await completer.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () => 'TIMEOUT',
      );
      await statusChar.setNotifyValue(false);
      await _statusNotifySubscription?.cancel();
      _statusNotifySubscription = null;
      if (!mounted) return;
      if (result.startsWith('OK')) {
        await FirebaseService.instance.linkDevice(did, ssid);
        if (!mounted) return;
        widget.onSuccess(ssid);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.pairingConnectPlush}: $result'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${l10n.pairingScanError}: $e'), backgroundColor: Colors.red.shade700),
      );
    } finally {
      if (mounted) setState(() => _pairingBusy = false);
    }
  }

  /// Étape 3 (Step 5 of 6) : WiFi — liste de réseaux au lieu de saisie manuelle.
  Widget _buildWifiStep(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => setState(() => _step = PairingStep.device),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              _pairingProgressHeader(5),
              const SizedBox(height: 20),
              Text(
                l10n.pairingWifiConnectTitle,
                style: AppTokens.titleStyle.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.pairingWifiSubtitle,
                style: AppTokens.bodyStyle.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              _progressSteps(),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l10n.pairingNetworks, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  TextButton.icon(
                    onPressed: _wifiScanning ? null : () => _scanWifiNetworks(),
                    icon: Icon(_wifiScanning ? Icons.hourglass_empty : Icons.refresh, size: 20),
                    label: Text(_wifiScanning ? l10n.pairingScanInProgress : l10n.pairingScan),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_wifiScanning)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_wifiNetworks.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: _wifiScanBlockReason == CanStartScan.noLocationServiceDisabled
                      ? Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.orange.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.location_off, size: 28, color: Colors.orange.shade700),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      l10n.pairingEnableLocationForWifi,
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: Colors.orange.shade900,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.pairingWifiGpsRequired,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.orange.shade900),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: () async {
                                    await openAppSettings();
                                  },
                                  icon: const Icon(Icons.settings, size: 20),
                                  label: Text(l10n.pairingOpenSettings),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.orange.shade700,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Text(
                          l10n.pairingWifiScanHint,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
                          textAlign: TextAlign.center,
                        ),
                )
              else
                SizedBox(
                  height: 220,
                  child: ListView.builder(
                    itemCount: _wifiNetworks.length,
                    itemBuilder: (context, index) {
                      final ap = _wifiNetworks[index];
                      final ssid = ap.ssid.isNotEmpty ? ap.ssid : l10n.pairingHiddenNetwork;
                      final isSelected = _selectedWifiSsid == ap.ssid;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _selectedWifiSsid = ap.ssid;
                                _wifiNameController.text = ap.ssid;
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: AppColors.inputBackground,
                                borderRadius: BorderRadius.circular(12),
                                border: isSelected ? Border.all(color: AppColors.primary, width: 2) : null,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.wifi,
                                    size: 24,
                                    color: isSelected ? AppColors.primary : AppColors.mutedForeground,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          ssid,
                                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          l10n.pairingWifiSignalDbm(ap.level),
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: AppColors.mutedForeground,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected) const Icon(Icons.check_circle, color: AppColors.primary, size: 22),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              if (_selectedWifiSsid != null || _wifiNameController.text.trim().isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(l10n.pairingPassword, style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: _wifiPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    hintText: '••••••••',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _pairingBusy
                    ? null
                    : () async {
                        await _submitWifiPairingToBle();
                      },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _pairingBusy
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.pairingConnectPlush),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => setState(() => _step = PairingStep.device),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(l10n.commonBack),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _progressSteps() {
    final step3Active = _step == PairingStep.wifi;
    return Row(
      children: [
        _stepDot(1, true, false),
        _stepLine(true),
        _stepDot(2, true, false),
        _stepLine(true),
        _stepDot(3, false, step3Active),
      ],
    );
  }

  Widget _stepDot(int step, bool done, bool active) {
    final labels = [
      AppLocalizations.of(context).pairingStepScan,
      AppLocalizations.of(context).pairingStepDevice,
      AppLocalizations.of(context).pairingStepWifi,
    ];
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: done ? AppColors.secondary : (active ? AppColors.primary : AppColors.muted),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: done
              ? const Icon(Icons.check, color: Colors.white, size: 20)
              : Text('$step', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 8),
        Text(
          labels[step - 1],
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: done ? AppColors.secondary : (active ? AppColors.primary : AppColors.mutedForeground),
          ),
        ),
      ],
    );
  }

  Widget _stepLine(bool done) {
    return Expanded(
      child: Container(
        height: 4,
        margin: const EdgeInsets.only(bottom: 28),
        color: done ? AppColors.primary : AppColors.muted,
      ),
    );
  }
}
