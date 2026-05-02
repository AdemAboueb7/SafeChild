import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/alert_model.dart';
import '../models/dashboard_state.dart';
import '../models/event_model.dart';
import '../utils/firestore_helpers.dart';

/// Service central pour Firebase Auth et Firestore.
///
/// Il s'aligne sur le schéma réellement produit par la partie embarquée
/// SafeChild (collections `detections`, `alerts`, `sensors`, `users`,
/// `settings`) tel qu'observé dans `firebase_exports/`.
class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  bool get _isInitialized => Firebase.apps.isNotEmpty;

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  String? get userId => currentUser?.uid;

  /// Limite raisonnable pour ne pas charger toute la collection Firestore
  /// côté client lors du tri en mémoire (utile tant que l'embarqué ne
  /// publie pas de `createdAt` serveur exploitable pour `orderBy`).
  static const int _maxDocsPerStream = 100;

  // ---------------------------------------------------------------------------
  // Auth
  // ---------------------------------------------------------------------------

  Future<void> signInWithEmailPassword(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  /// Crée un compte (Auth) et enregistre le profil dans `users/{uid}`.
  Future<void> signUpWithEmailPassword({
    required String email,
    required String password,
    required String fullName,
    String? babyName,
    String? phone,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;
    if (user == null) return;
    if (_isInitialized) {
      await _firestore.collection('users').doc(user.uid).set({
        'email': email.trim(),
        'fullName': fullName.trim(),
        if (babyName != null && babyName.trim().isNotEmpty) 'babyName': babyName.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = currentUser;
    if (!_isInitialized || user == null || user.email == null) {
      throw FirebaseAuthException(
        code: 'no-user',
        message: 'No authenticated user.',
      );
    }
    final cred = EmailAuthProvider.credential(
      email: user.email!.trim(),
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(cred);
    await user.updatePassword(newPassword);
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // ---------------------------------------------------------------------------
  // Profil utilisateur
  // ---------------------------------------------------------------------------

  Future<void> updateUserProfile({String? fullName, String? babyName, String? phone}) async {
    final uid = userId;
    if (!_isInitialized || uid == null) return;
    final data = <String, dynamic>{};
    if (fullName != null && fullName.trim().isNotEmpty) data['fullName'] = fullName.trim();
    if (babyName != null && babyName.trim().isNotEmpty) data['babyName'] = babyName.trim();
    if (phone != null && phone.trim().isNotEmpty) data['phone'] = phone.trim();
    if (data.isEmpty) return;
    await _firestore.collection('users').doc(uid).set(data, SetOptions(merge: true));
  }

  Future<void> setAllowedWifi(String ssid) async {
    final uid = userId;
    if (!_isInitialized || uid == null || ssid.trim().isEmpty) return;
    await _firestore.collection('users').doc(uid).set(
      {'allowedWifiSsid': ssid.trim()},
      SetOptions(merge: true),
    );
    await sendHardwareCommand(
      'SET_ALLOWED_WIFI',
      payload: {'ssid': ssid.trim(), 'uid': uid},
    );
  }

  Future<String?> getAllowedWifiSsid() async {
    final uid = userId;
    if (!_isInitialized || uid == null) return null;
    final doc = await _firestore.collection('users').doc(uid).get();
    final ssid = doc.data()?['allowedWifiSsid'];
    return ssid is String && ssid.trim().isNotEmpty ? ssid.trim() : null;
  }

  Stream<Map<String, dynamic>> userProfileStream() {
    final uid = userId;
    if (!_isInitialized || uid == null) return Stream.value({});
    return _firestore.collection('users').doc(uid).snapshots().map((s) => s.data() ?? {});
  }

  Future<void> saveFcmToken(String token) async {
    final uid = userId;
    if (!_isInitialized || uid == null || token.trim().isEmpty) return;
    await _firestore.collection('users').doc(uid).set(
      {
        'fcmToken': token.trim(),
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// True si ce compte a déjà terminé le pairing BLE (peluche liée).
  Future<bool> isPaired() async {
    final uid = userId;
    if (!_isInitialized || uid == null) return false;
    final doc = await _firestore.collection('users').doc(uid).get();
    final id = doc.data()?['linkedDeviceId'];
    return id is String && id.trim().isNotEmpty;
  }

  /// Après credentials Wi‑Fi reçus par la peluche via BLE : lie le device au parent.
  Future<void> linkDevice(String deviceId, String ssid) async {
    final uid = userId;
    if (!_isInitialized || uid == null || deviceId.trim().isEmpty || ssid.trim().isEmpty) return;
    final did = deviceId.trim();
    final s = ssid.trim();
    await _firestore.collection('users').doc(uid).set(
      {
        'linkedDeviceId': did,
        'allowedWifiSsid': s,
      },
      SetOptions(merge: true),
    );
    await _firestore.collection('devices').doc(did).set(
      {
        'deviceId': did,
        'userId': uid,
        'allowedWifiSsid': s,
        'online': true,
        'linkedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    await sendHardwareCommand(
      'SET_ALLOWED_WIFI',
      payload: {'ssid': s, 'uid': uid},
    );
  }

  // ---------------------------------------------------------------------------
  // Dashboard temps réel
  // ---------------------------------------------------------------------------

  /// Construit une requête Firestore scopée au compte parent courant.
  /// La peluche (firmware `2emeCartebabycry`) tague chaque document avec
  /// `fields/uid/stringValue` = UID Firebase du parent — voir BLE pairing.
  /// Sans UID (mode démo / non connecté), on renvoie une requête vide.
  Query<Map<String, dynamic>> _scopedCollection(String name) {
    final uid = userId;
    if (uid == null) {
      // Filtre impossible (uid == 'never'): la requête ne renverra rien et le stream
      // restera vide tant que l'utilisateur n'est pas connecté.
      return _firestore.collection(name).where('uid', isEqualTo: '__none__').limit(1);
    }
    return _firestore
        .collection(name)
        .where('uid', isEqualTo: uid)
        .limit(_maxDocsPerStream);
  }

  /// État courant du bébé, dérivé de la dernière `detections` enrichie
  /// publiée par la peluche pour le compte courant uniquement.
  Stream<DashboardState> dashboardStream() {
    if (!_isInitialized) return Stream.value(const DashboardState());
    return _scopedCollection('detections').snapshots().map((snap) {
      final docs = snap.docs.map((d) => d.data()).toList();
      final enriched = docs.where((d) {
        final hasType = FirestoreParse.toStr(d['type']) != null;
        return hasType;
      }).toList()
        ..sort(FirestoreParse.compareByRecencyDesc);
      if (enriched.isEmpty) return const DashboardState();
      return DashboardState.fromDetection(enriched.first);
    });
  }

  // ---------------------------------------------------------------------------
  // Historique (timeline)
  // ---------------------------------------------------------------------------

  /// Liste chronologique d'événements pour la timeline `History`,
  /// scopée au compte parent courant (filtrage Firestore par `uid`).
  Stream<List<EventModel>> eventsStream() {
    if (!_isInitialized) return Stream.value(const []);
    return _scopedCollection('detections').snapshots().map((snap) {
      final docs = snap.docs
          .map((d) => MapEntry(d.id, d.data()))
          .toList()
        ..sort((a, b) => FirestoreParse.compareByRecencyDesc(a.value, b.value));
      final events = <EventModel>[];
      for (final entry in docs) {
        final ev = EventModel.fromDetection(entry.key, entry.value);
        if (ev != null) events.add(ev);
        if (events.length >= 50) break;
      }
      return events;
    });
  }

  // ---------------------------------------------------------------------------
  // Alertes
  // ---------------------------------------------------------------------------

  Stream<List<AlertModel>> alertsStream() {
    if (!_isInitialized) return Stream.value(const []);
    return _scopedCollection('alerts').snapshots().map((snap) {
      final docs = snap.docs
          .map((d) => MapEntry(d.id, d.data()))
          .where((e) => FirestoreParse.toStr(e.value['alert']) != null)
          .toList()
        ..sort((a, b) => FirestoreParse.compareByRecencyDesc(a.value, b.value));
      final alerts = <AlertModel>[];
      for (final entry in docs) {
        final a = AlertModel.fromFirestore(entry.key, entry.value);
        if (a != null) alerts.add(a);
        if (alerts.length >= 50) break;
      }
      return alerts;
    });
  }

  /// Nombre d'alertes non lues, utile pour badge global dans la tab bar.
  Stream<int> unreadAlertsCountStream() {
    return alertsStream()
        .map((alerts) => alerts.where((a) => a.unread).length)
        .distinct();
  }

  Future<void> markAlertAsRead(String alertId) async {
    if (!_isInitialized || alertId.isEmpty) return;
    await _firestore.collection('alerts').doc(alertId).set(
      {'read': true},
      SetOptions(merge: true),
    );
  }

  Future<void> markAlertsAsRead(List<String> alertIds) async {
    if (!_isInitialized || alertIds.isEmpty) return;
    for (final id in alertIds) {
      if (id.isEmpty) continue;
      await _firestore.collection('alerts').doc(id).set(
        {'read': true},
        SetOptions(merge: true),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Intégration hardware (Firestore command bridge)
  // ---------------------------------------------------------------------------

  /// Envoie une commande générique au système embarqué via Firestore.
  ///
  /// Contrat proposé (à consommer côté firmware/backend bridge):
  /// `commands/{autoId}` = {
  ///   type: "REQUEST_SNAPSHOT" | "SYNC_SETTINGS" | ...,
  ///   payload: map_data,
  ///   userId: uid,
  ///   createdAt: serverTimestamp,
  ///   source: "mobile_app",
  ///   status: "pending"
  /// }
  Future<void> sendHardwareCommand(
    String type, {
    Map<String, dynamic>? payload,
  }) async {
    if (!_isInitialized || type.trim().isEmpty) return;
    await _firestore.collection('commands').add({
      'type': type.trim(),
      'payload': payload ?? <String, dynamic>{},
      'userId': userId,
      'source': 'mobile_app',
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Demande explicite d'un snapshot caméra au device.
  Future<void> requestSnapshot() async {
    await sendHardwareCommand(
      'REQUEST_SNAPSHOT',
      payload: {'requestedAt': DateTime.now().toIso8601String()},
    );
  }

  /// Flux snapshots si le firmware/backend publie la collection `snapshots`.
  /// Sinon, la liste revient vide et l'UI garde son fallback.
  Stream<List<Map<String, dynamic>>> snapshotsStream() {
    if (!_isInitialized) return Stream.value(const []);
    return _firestore
        .collection('snapshots')
        .limit(20)
        .snapshots()
        .map((snap) {
      final rows = snap.docs.map((d) => <String, dynamic>{
            'id': d.id,
            ...d.data(),
          }).toList()
        ..sort(FirestoreParse.compareByRecencyDesc);
      return rows;
    });
  }

  // ---------------------------------------------------------------------------
  // Settings utilisateur
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> getSettings() async {
    final uid = userId;
    if (!_isInitialized || uid == null) return {};
    final doc = await _firestore.collection('settings').doc(uid).get();
    return doc.data() ?? {};
  }

  Stream<Map<String, dynamic>> settingsStream() {
    final uid = userId;
    if (!_isInitialized || uid == null) return Stream.value({});
    return _firestore.collection('settings').doc(uid).snapshots().map((snap) {
      return snap.data() ?? {};
    });
  }

  Future<void> updateSettings(Map<String, dynamic> data) async {
    final uid = userId;
    if (!_isInitialized || uid == null) return;
    await _firestore.collection('settings').doc(uid).set(
          data,
          SetOptions(merge: true),
        );
    // Propage les changements vers l'embarqué via file de commandes.
    await sendHardwareCommand(
      'SYNC_SETTINGS',
      payload: {
        'settings': data,
        'uid': uid,
      },
    );
  }
}
