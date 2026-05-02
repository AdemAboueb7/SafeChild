import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'core/constants/app_routes.dart';
import 'core/services/app_language_service.dart';
import 'core/services/firebase_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/wifi_gate.dart';
import 'features/splash/splash_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/login/login_screen.dart';
import 'features/login/sign_up_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/camera/camera_screen.dart';
import 'features/history/history_screen.dart';
import 'features/alerts/alerts_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/pairing/ble_pairing_screen.dart';
import 'features/success/success_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppLanguageService.instance.init();
  try {
    await Firebase.initializeApp();
    await NotificationService.instance.init();
  } catch (_) {
    // Firebase non configuré (google-services.json manquant) : l'app tourne en mode démo
  }
  runApp(const SafeChildApp());
}

class SafeChildApp extends StatelessWidget {
  const SafeChildApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLanguageService.instance.locale,
      builder: (context, locale, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  /// Transitions douces entre les écrans pour une meilleure UX.
  static PageRouteBuilder<T> _slideRoute<T>({
    required RouteSettings settings,
    required Widget Function(BuildContext) builder,
  }) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        final tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        );
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 280),
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final path = settings.name ?? AppRoutes.splash;

    switch (path) {
      case AppRoutes.splash:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) => SplashScreen(
            onGetStarted: () =>
                Navigator.pushReplacementNamed(context, AppRoutes.onboarding),
          ),
        );

      case AppRoutes.onboarding:
        return _slideRoute(
          settings: settings,
          builder: (context) => OnboardingScreen(
            onFinish: () =>
                Navigator.pushReplacementNamed(context, AppRoutes.login),
          ),
        );

      case AppRoutes.login:
        return _slideRoute(
          settings: settings,
          builder: (context) => LoginScreen(
            // Si le compte n'a pas encore lie de device (linkedDeviceId vide),
            // on envoie le parent vers le pairing BLE pour scoper les donnees
            // au nouveau compte (chaque compte = un appairage = un id de device).
            onSignIn: (paired) => Navigator.pushReplacementNamed(
              context,
              paired ? AppRoutes.dashboard : AppRoutes.pairing,
            ),
            onSignUpAndSetupDevice: () => Navigator.pushNamed(context, AppRoutes.signUp),
            onSetupDevice: () => Navigator.pushNamed(context, AppRoutes.pairing),
          ),
        );

      case AppRoutes.signUp:
        return _slideRoute(
          settings: settings,
          builder: (context) => SignUpScreen(
            onSignUpSuccess: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.pairing,
              (route) => false,
              arguments: <String, dynamic>{'fromSignUp': true},
            ),
            onBackToLogin: () => Navigator.pop(context),
          ),
        );

      case AppRoutes.dashboard:
      case AppRoutes.dashboardAlert:
        return _slideRoute(
          settings: settings,
          builder: (context) => WifiGate(
            child: DashboardScreen(
              alertState: path == AppRoutes.dashboardAlert,
              currentPath: AppRoutes.dashboard,
              onCamera: () => Navigator.pushNamed(context, AppRoutes.camera),
              onTabTap: (p) => Navigator.pushReplacementNamed(context, p),
            ),
          ),
        );

      case AppRoutes.camera:
        return _slideRoute(
          settings: settings,
          builder: (context) => CameraScreen(
            currentPath: _currentPath(context, path),
            onBack: () => Navigator.pop(context),
            onTabTap: (p) => Navigator.pushReplacementNamed(context, p),
          ),
        );

      case AppRoutes.history:
        return _slideRoute(
          settings: settings,
          builder: (context) => HistoryScreen(
            currentPath: _currentPath(context, path),
            onTabTap: (p) => Navigator.pushReplacementNamed(context, p),
          ),
        );

      case AppRoutes.alerts:
        return _slideRoute(
          settings: settings,
          builder: (context) => AlertsScreen(
            currentPath: _currentPath(context, path),
            onTabTap: (p) => Navigator.pushReplacementNamed(context, p),
          ),
        );

      case AppRoutes.settings:
        return _slideRoute(
          settings: settings,
          builder: (context) => SettingsScreen(
            currentPath: _currentPath(context, path),
            onTabTap: (p) => Navigator.pushReplacementNamed(context, p),
            onPairing: () => Navigator.pushNamed(context, AppRoutes.pairing),
            onSignOut: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.login,
              (route) => false,
            ),
          ),
        );

      case AppRoutes.pairing:
        final pairingArgs = settings.arguments is Map ? settings.arguments as Map<dynamic, dynamic> : null;
        final fromSignUp = pairingArgs?['fromSignUp'] == true;
        return _slideRoute(
          settings: settings,
          builder: (context) => BlePairingScreen(
            fromSignUp: fromSignUp,
            onSuccess: (wifiSsid) async {
              await FirebaseService.instance.setAllowedWifi(wifiSsid);
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, AppRoutes.success);
              }
            },
          ),
        );

      case AppRoutes.success:
        return _slideRoute(
          settings: settings,
          builder: (context) => SuccessScreen(
            onLetsGo: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.dashboard,
              (route) => false,
            ),
          ),
        );

      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (context) => SplashScreen(
            onGetStarted: () =>
                Navigator.pushReplacementNamed(context, AppRoutes.onboarding),
          ),
        );
    }
  }

  String _currentPath(BuildContext context, String path) => path;
}
