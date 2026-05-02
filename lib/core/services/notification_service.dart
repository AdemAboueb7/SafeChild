import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import '../utils/firestore_helpers.dart';
import 'firebase_service.dart';

const AndroidNotificationChannel _safeChildChannel = AndroidNotificationChannel(
  'safechild_alerts',
  'SafeChild Alerts',
  description: 'Notifications for critical baby events.',
  importance: Importance.max,
);

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage _) async {
  await Firebase.initializeApp();
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _alertsSub;
  bool _alertsPrimed = false;
  final Map<String, DateTime> _recentAlertNotifAt = {};

  Future<void> init() async {
    if (_initialized) return;

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _localNotifications.initialize(initSettings);

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_safeChildChannel);

    if (Platform.isAndroid) {
      await Permission.notification.request();
    }

    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    await FirebaseMessaging.instance.setAutoInitEnabled(true);
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen((_) {});

    await _syncTokenToFirestore();

    _messaging.onTokenRefresh.listen((_) => _syncTokenToFirestore());
    _bindAuthAndAlerts();

    _initialized = true;
  }

  void _bindAuthAndAlerts() {
    _authSub?.cancel();
    _authSub = FirebaseAuth.instance.authStateChanges().listen((_) {
      unawaited(_onAuthChanged());
    });
  }

  Future<void> _onAuthChanged() async {
    await _syncTokenToFirestore();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && Firebase.apps.isNotEmpty) {
      _listenForNewFirestoreAlerts();
    } else {
      await _alertsSub?.cancel();
      _alertsSub = null;
      _alertsPrimed = false;
    }
  }

  /// Notif locale quand un nouveau doc `alerts` arrive (ne remplace pas FCM quand l'app est tuée).
  void _listenForNewFirestoreAlerts() {
    _alertsSub?.cancel();
    _alertsSub = null;
    _alertsPrimed = false;

    _alertsSub = FirebaseFirestore.instance
        .collection('alerts')
        .snapshots()
        .listen((snapshot) {
      if (!_alertsPrimed) {
        _alertsPrimed = true;
        return;
      }
      for (final change in snapshot.docChanges) {
        if (change.type != DocumentChangeType.added) continue;
        final data = change.doc.data();
        if (data == null) continue;
        final code = FirestoreParse.toStr(data['alert']);
        if (code == null) continue;
        if (!_shouldShowAlertNotif(change.doc.id)) continue;
        final title = alertTitleFromCode(code);
        final body = alertDescriptionFromCode(code, data);
        unawaited(
          _showLocalNotification(
            notificationId: change.doc.id.hashCode,
            title: title,
            body: body,
          ),
        );
      }
    });
  }

  /// Évite doublon FCM + listener Firestore pour la même alerte (~15 s).
  bool _shouldShowAlertNotif(String alertDocId) {
    final now = DateTime.now();
    _recentAlertNotifAt.removeWhere(
      (_, t) => now.difference(t) > const Duration(seconds: 30),
    );
    final last = _recentAlertNotifAt[alertDocId];
    if (last != null && now.difference(last) < const Duration(seconds: 15)) {
      return false;
    }
    _recentAlertNotifAt[alertDocId] = now;
    return true;
  }

  /// À appeler après connexion si les notifications ont été refusées puis réactivées dans les réglages Android.
  Future<void> refreshTokenIfPossible() async {
    if (Platform.isAndroid) {
      final granted = await Permission.notification.isGranted;
      if (!granted) return;
    }
    await _syncTokenToFirestore();
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final aid = message.data['alertId'] ?? '';
    if (aid.isNotEmpty && !_shouldShowAlertNotif(aid)) return;

    final notification = message.notification;
    final title = notification?.title ?? 'SafeChild';
    final body = notification?.body ?? 'New baby alert detected.';

    await _showLocalNotification(
      notificationId: message.hashCode,
      title: title,
      body: body,
    );
  }

  Future<void> _showLocalNotification({
    required int notificationId,
    required String title,
    required String body,
  }) async {
    if (Platform.isAndroid) {
      final granted = await Permission.notification.isGranted;
      if (!granted) return;
    }

    await _localNotifications.show(
      notificationId,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'safechild_alerts',
          'SafeChild Alerts',
          channelDescription: 'Notifications for critical baby events.',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> _syncTokenToFirestore() async {
    try {
      final token = await _messaging.getToken();
      if (token == null || token.isEmpty) return;
      await FirebaseService.instance.saveFcmToken(token);
    } catch (e, st) {
      debugPrint('SafeChild FCM token sync failed: $e\n$st');
    }
  }
}
