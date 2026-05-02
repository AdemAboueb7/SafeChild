# Guide détaillé : Relier SafeChild à Firebase pour la validation mobile

Ce guide permet de **connecter l’application mobile SafeChild à Firebase** pour valider la partie mobile (Sprint 1 – web et mobile, Semaine 6–7) **sans attendre le hardware** (Sprint 2 – IA & Hardware). Les données affichées dans l’app viendront de Firestore au lieu d’être en dur dans le code.

---

## 1. Objectifs de la validation mobile avec Firebase

| Objectif | Avec Firebase |
|----------|----------------|
| **Authentification** | Connexion / inscription réelle (Firebase Auth). |
| **Dashboard** | État émotionnel et capteurs lus depuis Firestore (données de test ou simulées). |
| **Historique** | Événements et graphiques depuis la collection `events` / `history`. |
| **Alertes** | Liste des alertes depuis Firestore (écran Alerts). |
| **Paramètres** | Sauvegarde des préférences (seuils, berceuse, etc.) dans Firestore. |
| **Preuve pour la soutenance** | Données persistées, temps réel possible, architecture prête pour le cloud. |

---

## 2. Créer le projet Firebase et enregistrer l’app Android

### 2.1 Créer un projet Firebase

1. Va sur [Firebase Console](https://console.firebase.google.com/).
2. **Ajouter un projet** (ou utiliser un projet existant).
3. Donne un nom (ex. `safechild-app`) et suis les étapes (Google Analytics optionnel).
4. Une fois le projet créé, ouvre-le.

### 2.2 Enregistrer l’application Android

1. Dans la console Firebase, clique sur l’icône **Android** (ou « Ajouter une application » → Android).
2. **ID du package Android** : tu dois utiliser exactement celui du projet Flutter.
   - Ouvre `android/app/build.gradle.kts` et note la valeur de `applicationId` (ex. `com.example.safechild`).
   - Saisis cet ID dans Firebase.
3. **Surnom de l’app** (optionnel) : ex. « SafeChild ».
4. **Certificat SHA-1** (optionnel pour la démo ; utile pour Auth plus tard) :
   - En ligne de commande :  
     `cd android && ./gradlew signingReport`  
     (ou sous Windows : `gradlew.bat signingReport`).
   - Copie le SHA-1 et ajoute-le dans Firebase (Paramètres du projet → Applications Android).
5. Clique sur **Enregistrer l’application**.
6. **Télécharge le fichier `google-services.json`** proposé par Firebase.
7. Place `google-services.json` dans le dossier **`android/app/`** du projet SafeChild (à la racine de `app`, à côté de `build.gradle.kts`).

### 2.3 Activer Firestore et Authentication

1. **Firestore Database**
   - Dans le menu gauche : **Build → Firestore Database**.
   - **Créer une base de données**.
   - Choisir **Mode test** pour la démo (règles permissives ; à restreindre plus tard).
   - Choisir une région (ex. `europe-west1`).

2. **Authentication**
   - **Build → Authentication → Commencer**.
   - Onglet **Sign-in method** : active **E-mail/Mot de passe** (et éventuellement **Anonyme** pour tester sans compte).

---

## 3. Installer les packages Flutter Firebase

Dans `pubspec.yaml`, ajoute les dépendances suivantes (versions récentes et compatibles) :

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  local_auth: ^2.3.0

  # Firebase
  firebase_core: ^3.8.1
  firebase_auth: ^5.3.3
  cloud_firestore: ^5.5.0
```

Puis exécute :

```bash
flutter pub get
```

### 3.1 Configurer Android pour Firebase

Le fichier **`android/build.gradle.kts`** (racine du projet Android) doit inclure le plugin Google Services. Ouvre `android/build.gradle.kts` et vérifie :

- Dans `plugins` : `id("com.google.gms.google-services")` (à la fin de la liste).
- Dans `dependencies` :  
  `classpath("com.google.gms:google-services:4.4.2")` (ou version plus récente).

Exemple (extrait) :

```kotlin
plugins {
    id("com.android.application") version "8.7.2" apply false
    id("org.jetbrains.kotlin.android") version "2.0.21" apply false
    id("dev.flutter.flutter-gradle-plugin") apply false
    id("com.google.gms.google-services") version "4.4.2" apply false
}
```

Le fichier **`android/app/build.gradle.kts`** doit appliquer le plugin en bas du fichier :

```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}
```

(Si ton projet utilise une structure différente, adapte en gardant `id("com.google.gms.google-services")`.)

---

## 4. Initialiser Firebase au démarrage de l’app

Dans **`lib/main.dart`**, initialise Firebase avant `runApp` :

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
// ... autres imports

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // généré par FlutterFire
  );
  runApp(const SafeChildApp());
}
```

**Option sans FlutterFire CLI** : si tu n’utilises pas `flutterfire configure`, tu peux initialiser sans `DefaultFirebaseOptions` tant que `google-services.json` est bien dans `android/app/` :

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const SafeChildApp());
}
```

---

## 5. Structure Firestore proposée pour la validation

Une structure simple pour valider Dashboard, Historique, Alertes et Paramètres :

```
firestore/
├── users/{userId}                    # Profil parent (optionnel)
│   ├── email
│   ├── displayName
│   └── babyName
│
├── devices/{deviceId}                # Un Teddy par document
│   ├── name (ex. "SafeChild #001")
│   ├── userId
│   ├── connected: true/false
│   └── lastSeen (timestamp)
│
├── dashboard/{deviceId}              # État temps réel du Teddy (1 doc par device)
│   ├── status: "calm" | "crying"
│   ├── soundLevel: 42                 # dB
│   ├── temperature: 22
│   ├── humidity: 55
│   ├── light: 8
│   ├── airQuality: "Good"
│   ├── updatedAt (timestamp)
│   └── babyName: "Emma"
│
├── events/{eventId}                  # Historique des événements
│   ├── deviceId
│   ├── type: "alert" | "warning" | "calm"
│   ├── title: "Intense crying"
│   ├── details: "78 dB • 2 min"
│   ├── time (string ou timestamp)
│   ├── createdAt (timestamp)
│   └── emoji / color (optionnel)
│
├── alerts/{alertId}                  # Alertes pour l’écran Alerts
│   ├── deviceId
│   ├── title: "Intense crying detected"
│   ├── description: "Emma crying for 2 minutes at 78 dB"
│   ├── time (string)
│   ├── type: "critical" | "warning" | "info"
│   ├── read: true/false
│   └── createdAt (timestamp)
│
└── settings/{userId}                 # Préférences par utilisateur
    ├── cryingDuration: 60
    ├── soundLevel: 65
    ├── tempThreshold: 30
    ├── pushEnabled: true
    ├── silentHours: true
    ├── lullaby: "Twinkle Twinkle"
    ├── vibration: "gentle"
    └── ledMode: "auto"
```

Tu peux créer ces collections et quelques documents à la main dans la console Firestore pour la validation, ou les créer depuis l’app (écran Settings, etc.).

---

## 6. Connexion avec Firebase Auth (Login)

### 6.1 Créer un utilisateur de test

- Dans Firebase Console → **Authentication → Users**, ajoute un utilisateur (e-mail + mot de passe) pour les tests.

### 6.2 Dans l’app : remplacer le “Sign In” simulé

- Au clic sur **Sign In**, appeler `FirebaseAuth.instance.signInWithEmailAndPassword(email, password)`.
- En cas de succès : afficher le SnackBar puis naviguer vers le Dashboard (comme aujourd’hui).
- En cas d’erreur : afficher un message (ex. SnackBar) avec `e.message` ou un texte utilisateur.
- Pour **Biometric Login** : garder la logique actuelle (biométrique du device) puis, après succès biométrique, faire un `signInWithEmailAndPassword` avec les identifiants stockés localement (ex. SecureStorage) ou un compte anonyme pour la démo.

Pour la **validation mobile uniquement**, un flux simple est : email/mot de passe → Auth → Dashboard. L’UID Firebase (`FirebaseAuth.instance.currentUser?.uid`) servira pour `settings/{userId}` et pour filtrer `devices` et `alerts` par utilisateur si tu le prévois.

---

## 7. Lire les données Firestore (Dashboard, History, Alerts)

### 7.1 Dashboard

- Référence du document : `FirebaseFirestore.instance.collection('dashboard').doc(deviceId)`.
- Pour la démo, utilise un `deviceId` fixe (ex. `device_001`) ou le premier device du user.
- Écouter en temps réel : `doc(deviceId).snapshots()`.
- Dans le `StreamBuilder`, afficher : `status`, `soundLevel`, `temperature`, `humidity`, `light`, `airQuality`, `babyName`.
- Si le document n’existe pas, garder des valeurs par défaut (comme actuellement en statique) pour ne pas casser l’écran.

### 7.2 History

- Collection : `events`.
- Requête : `collection('events').orderBy('createdAt', descending: true).limit(50)`.
- Filtrer par `deviceId` si tu gères plusieurs Teddy : `.where('deviceId', isEqualTo: deviceId)`.
- Afficher les champs dans la liste (title, details, time, type/color).
- Pour le graphique “Crying Episodes This Week”, tu peux agréger côté client à partir des `events` ou ajouter un document/collection dédiée “weekly stats” plus tard.

### 7.3 Alerts

- Collection : `alerts`.
- Requête : `collection('alerts').orderBy('createdAt', descending: true).limit(50)`.
- Filtrer par `deviceId` si besoin.
- Afficher title, description, time, type, read.
- Optionnel : marquer comme lu en mettant à jour le champ `read: true` dans Firestore.

---

## 8. Écrire dans Firestore (Settings, simulation d’alertes)

### 8.1 Settings

- Document : `settings/{userId}` avec `userId = FirebaseAuth.instance.currentUser?.uid`.
- Au changement d’un slider/option (crying duration, sound level, lullaby, etc.) : `set` ou `update` le champ correspondant dans `settings/{userId}`.
- Au chargement de l’écran Settings : lire `settings/{userId}` et initialiser les contrôleurs avec ces valeurs (ou valeurs par défaut si le document n’existe pas).

### 8.2 Données de test pour la démo

- Depuis la **console Firestore**, crée manuellement :
  - Un document `dashboard/device_001` avec status, soundLevel, temperature, etc.
  - Quelques documents dans `events` et `alerts`.
- Ou écris un petit script (Dart ou autre) ou un bouton “Seed data” dans l’app qui crée ces documents une fois, pour faciliter la validation en soutenance.

---

## 9. Ordre d’intégration recommandé (pour la validation)

1. **Firebase Core + `google-services.json`**  
   → Vérifier que l’app démarre sans erreur.

2. **Firebase Auth**  
   → Login avec email/mot de passe réel ; après connexion, aller au Dashboard.

3. **Firestore : Dashboard**  
   → Lire un document `dashboard/device_001` (ou équivalent) et afficher les champs à la place des valeurs en dur.

4. **Firestore : History**  
   → Lire la collection `events` et afficher la liste (et si tu veux, le graphique à partir de ces données).

5. **Firestore : Alerts**  
   → Lire la collection `alerts` et afficher la liste.

6. **Firestore : Settings**  
   → Lire/écrire `settings/{userId}` pour persister les préférences.

7. **Optionnel**  
   → Règles Firestore en mode “test” puis, pour la soutenance, expliquer comment les restreindre (par `userId`, `deviceId`).

---

## 10. Règles Firestore (mode test puis sécurisé)

**Mode test (démo uniquement)** :

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.time < timestamp.date(2026, 12, 31);
    }
  }
}
```

**À terme (exemple sécurisé)** : restreindre par utilisateur connecté et par `userId` / `deviceId` dans les documents.

---

## 11. Où placer le code dans le projet

- **Services / Répositories** : ex. `lib/core/services/firebase_auth_service.dart`, `lib/core/services/firestore_service.dart` (ou `dashboard_repository.dart`, `alerts_repository.dart`, etc.).
- **Modèles** : `lib/core/models/dashboard_state.dart`, `event.dart`, `alert.dart` pour typer les données lues depuis Firestore.
- Les écrans (Dashboard, History, Alerts, Settings, Login) appellent ces services et affichent les données (StreamBuilder ou FutureBuilder selon besoin).

---

## 12. Résumé pour la soutenance (validation mobile)

- **Sprint 1 – Mobile** : l’app est connectée à Firebase (Auth + Firestore).
- **Données** : état du Teddy, historique, alertes et paramètres sont lus/écrits dans Firestore.
- **Sans hardware** : les valeurs peuvent être saisies manuellement dans la console ou par un script pour simuler le comportement.
- **Suite (Sprint 2)** : le nœud (ESP32) et la gateway pourront publier dans le même Firestore (ou via Cloud Functions) pour alimenter `dashboard`, `events` et `alerts` en temps réel.

---

## 13. Déjà fait dans le projet (prêt pour la suite)

- **`pubspec.yaml`** : dépendances `firebase_core`, `firebase_auth`, `cloud_firestore` ajoutées.
- **`android/settings.gradle.kts`** : plugin `com.google.gms.google-services` déclaré.
- **`android/app/build.gradle.kts`** : plugin Google Services appliqué.
- **`lib/main.dart`** : `Firebase.initializeApp()` appelé au démarrage (si `google-services.json` est absent, l’app démarre quand même en mode démo).

**À faire de ton côté :**

1. Créer le projet Firebase et enregistrer l’app Android (package `com.example.safechild`).
2. Télécharger **`google-services.json`** et le placer dans **`android/app/`**.
3. Activer **Firestore** et **Authentication (E-mail/Mot de passe)** dans la console.
4. Lancer `flutter pub get` puis `flutter run` : Firebase sera initialisé.
5. Suivre les sections 5 à 9 du guide pour brancher Auth, Firestore (Dashboard, History, Alertes, Settings).

---

Ce guide te permet de relier l’application à Firebase de manière détaillée et d’utiliser cette connexion comme base pour la **validation de la partie mobile** du projet SafeChild.
