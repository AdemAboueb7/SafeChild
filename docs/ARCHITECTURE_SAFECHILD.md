# Analyse détaillée de l’architecture SafeChild

Ce document décrit l’**architecture cible** du système SafeChild (physique et logique) et comment l’**application Flutter** actuelle s’y intègre.

---

## 1. Architecture physique — Les 3 composantes

### 1.1 La peluche connectée (Connected Plush Toy)

**Cœur : ESP32-WROOM-32** (Wi-Fi + Bluetooth intégrés).

| Rôle | Composant | Rôle |
|------|-----------|------|
| **Capteurs** | Microphone (MAX9814) | Détection pleurs, cris, sons anormaux |
| | Caméra (ESP32-CAM) | Photos à la demande ou en alerte |
| | BME680 | Température, humidité, qualité air, COV |
| | BH1750 | Luminosité ambiante |
| **Actionneurs** | Moteur vibrant | Vibrations douces pour apaiser |
| | Haut-parleur | Berceuses, messages vocaux |
| | Écran OLED | État en temps réel, émoji, infos |
| | LEDs (WS2812B) | Lumières douces, effet “breathing” |

### 1.2 Les flux de communication

| Flux | Sens | Rôle |
|------|------|------|
| **Peluche → Cloud (MQTT ↑)** | Montant | ESP32 publie capteurs + événements vers le broker MQTT cloud. Temps quasi réel, protocole léger pour IoT. |
| **Peluche ↔ Smartphone (BLE)** | Bidirectionnel | Pairing initial et configuration. Paramétrage possible sans Internet. |
| **Cloud → Smartphone (MQTT ↓ + Push)** | Descendant | MQTT pour mises à jour continues ; Push pour alertes urgentes (pleurs prolongés, danger). |

### 1.3 Le cloud backend

- **API & Dashboard** : gestion et consultation des données, requêtes REST, accessible depuis l’app mobile (et éventuellement le web).
- **Event Database** : historique des événements (pleurs, alertes, snapshots) pour l’historique émotionnel.
- **Push Notifications Service** : envoi des alertes urgentes vers le smartphone, déclenché par les règles métier.

### 1.4 Le smartphone (application mobile)

- Reçoit les données via **MQTT** et **push notifications**.
- Communique avec la peluche en **BLE** pour la configuration.
- Permet de :
  - visualiser l’état émotionnel en temps réel ;
  - déclencher une vérification visuelle (caméra) ;
  - consulter l’historique des événements ;
  - configurer seuils d’alerte et réactions de la peluche.

---

## 2. Architecture logique — Les 6 étapes du flux

```
[Capteurs] 
   ↓ (1) Sensing
[Data Processing & AI]
   ↓ (2) Pré-traitement & analyse IA
[MQTT Cloud Broker] ←→ [Events Rules]  (3) Décision
   ↓
[MQTT Local Broker]
   ↓ (4) Réactions locales
[Actionneurs] (vibration, son, LEDs)
   +
[Cloud] → (5) Stockage alertes
   ↓
[API HTTPS / Dashboard]
   ↓ (6) Notifications
[Application mobile parent]
```

### Résumé des 6 étapes

| # | Étape | Où ça se passe | Rôle |
|---|--------|----------------|------|
| 1 | **Sensing** | Peluche (capteurs) | Acquisition continue des données (audio, image, environnement). |
| 2 | **Pré-traitement & IA** | Peluche / edge | Nettoyage, normalisation, modèles audio/vision, fusion → résultats publiés vers MQTT cloud. |
| 3 | **Décision** | Events Rules | Règles (calme / pleurs légers / pleurs prolongés / gaz / demande manuelle) → choix d’action. |
| 4 | **Réactions locales** | MQTT local → actionneurs | Contrôle vibration, speaker, LEDs en local (latence faible, possible hors ligne). |
| 5 | **Stockage alertes** | Cloud | Persistance des événements et alertes, alimentation du dashboard et envoi vers l’app. |
| 6 | **Notifications** | API HTTPS + app | App reçoit alertes/événements et envoie la config (seuils, réactions, déclenchement caméra). |

---

## 3. Double broker MQTT

| Broker | Rôle | Latence / Résilience |
|--------|------|----------------------|
| **MQTT local (ESP32)** | Contrôle en temps réel des actionneurs | Latence &lt; 100 ms, peut fonctionner hors ligne. |
| **MQTT cloud** | Publication des événements, stockage, envoi vers l’app | Scalabilité, historique, multi‑dispositifs. |

Synchronisation entre les deux pour garder cohérence et résilience.

---

## 4. Correspondance avec l’application Flutter actuelle

L’app SafeChild que tu as dans ce dépôt correspond à la partie **“User App” / smartphone** de l’architecture. Voici ce qui est **déjà en place** (UI + flux démo) et ce qui **reste à brancher** sur le système réel.

### 4.1 Ce que l’app fait aujourd’hui (démo statique)

| Écran / fonction | Dans l’architecture | État actuel |
|------------------|---------------------|-------------|
| **Dashboard** (état calme / alerte) | Affiche l’état émotionnel en temps réel (étape 6 – réception) | Données **fixes** (ex. “Calm”, 42 dB, 22°C, 55 %). Pas de MQTT ni API. |
| **Camera** (snapshots, “Refresh”) | Déclenchement manuel vérification visuelle (étape 6 – envoi config) | Placeholder visuel, pas de vraie caméra ni commande ESP32. |
| **History** | Consultation historique des événements (étape 5 + 6) | Liste et graphique **statiques** en dur. |
| **Alerts** | Réception des alertes (étape 5 → 6, push/MQTT) | Liste d’alertes **statiques**. |
| **Settings** (seuils, berceuse, LEDs, notifs) | Config de la peluche et des seuils (étape 6 – envoi config) | Réglages **locaux** uniquement (sliders, options), rien envoyé au cloud ni à la peluche. |
| **Pairing (BLE)** | Peluche ↔ Smartphone (flux BLE) | UI des 2 étapes (scan → WiFi), **pas de vrai BLE** ni envoi WiFi à l’ESP32. |
| **Login / Biometric** | Authentification parent (hors schéma physique) | Login local + biométrique device ; pas de compte cloud. |

En résumé : **toute l’interface et la navigation** sont prêtes ; **aucune connexion** encore aux vrais flux (MQTT, API HTTPS, BLE, push).

### 4.2 Ce qu’il faudra ajouter pour coller à l’architecture

Pour que l’app devienne le vrai “tableau de bord” du schéma :

| Objectif | À ajouter côté app (Flutter) |
|----------|------------------------------|
| **État en temps réel (étape 6)** | Client MQTT (ou WebSocket) pour recevoir les événements/états publiés par le cloud. |
| **Alertes urgentes** | Intégration push (Firebase FCM ou équivalent) + traitement des payloads (alerte pleurs, danger, etc.). |
| **Historique réel** | Appels à l’**API HTTPS** (REST) pour récupérer l’historique des événements (remplacer les listes statiques). |
| **Config peluche & seuils** | Appels API REST pour envoyer la config (seuils, berceuse, LEDs, etc.) au backend, qui la refile à la peluche / MQTT. |
| **Déclencher la caméra** | Commande envoyée au backend (ou MQTT) pour “snapshot” → ESP32-CAM. |
| **Pairing et config WiFi** | Vraie stack **BLE** (ex. `flutter_blue_plus`) : scan, connexion à l’ESP32, envoi des identifiants WiFi. |

Côté **peluche** et **cloud** (ESP32, brokers MQTT, API, base de données, push), c’est décrit dans ton analyse physique et logique ; l’app Flutter sera le client “User App” de ce schéma.

---

## 5. Points forts de l’architecture (rappel)

| Point fort | Explication |
|------------|-------------|
| Double broker MQTT | Réactions locales rapides et résilientes + portée et historique dans le cloud. |
| Séparation des responsabilités | Capteurs → traitement → règles → actionneurs / stockage / app, chacun avec un rôle clair. |
| IA centralisée | Décision après pré-traitement et fusion (audio + vision + env). |
| Bidirectionnalité | Le parent pilote la config et les actions (ex. caméra) depuis l’app. |
| HTTPS pour l’API | Sécurité des échanges avec le dashboard et les services cloud. |

---

## 6. Où se situe le projet Flutter dans tout ça

- **Architecture physique** : l’app est le **smartphone** (bloc “User App”) ; la peluche = ESP32 + capteurs + actionneurs ; le cloud = MQTT + API + DB + Push.
- **Architecture logique** : l’app est le bout de chaîne **“Notifications (User App)”** (étape 6) : elle **reçoit** alertes et données (Get Alerts) et **envoie** la configuration (Config) vers l’API HTTPS / dashboard.

Une fois les vrais flux (MQTT, API REST, BLE, push) branchés dans l’app, le comportement décrit dans ton analyse (physique + logique) sera reflété de bout en bout, avec l’app comme interface unique pour le parent.
