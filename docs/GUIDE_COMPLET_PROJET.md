# Guide complet du projet SafeChild – de A à Z

## Préciser : Flutter vs Flutter Flow

- **Flutter** = framework Google pour créer des apps mobiles (et desktop) en **code** (langage **Dart**). C’est ce que tu utilises ici : tout le projet est en Dart/Flutter.
- **Flutter Flow** = outil en ligne (no-code / low-code) qui génère du code Flutter à partir de designs. Tu **n’es pas** dans Flutter Flow : ton app SafeChild est un **projet Flutter classique** (fichiers `.dart`, `pubspec.yaml`, etc.).

Ce guide décrit donc **ton projet Flutter** (structure, écrans, boutons, navigation).

---

## 1. Structure du projet

```
SafeChild/
├── lib/                          # Code principal de l’app
│   ├── main.dart                 # Point d’entrée + routes (navigation)
│   ├── core/                     # Partagé (thème, constantes, widgets communs)
│   │   ├── constants/app_routes.dart   # Noms des routes (/login, /dashboard...)
│   │   ├── theme/                # Couleurs, thème
│   │   └── widgets/              # TabBar, ancienne StatusBar
│   └── features/                 # Un dossier = un “écran” ou une fonctionnalité
│       ├── splash/
│       ├── login/
│       ├── dashboard/
│       ├── camera/
│       ├── history/
│       ├── alerts/
│       ├── settings/
│       ├── pairing/
│       └── success/
├── android/                      # Projet Android (build APK)
├── ios/                          # Projet iOS (si tu compiles pour iPhone)
├── pubspec.yaml                  # Dépendances (packages) du projet
└── test/                         # Tests
```

- **`main.dart`** : lance l’app, définit le thème et **toutes les routes** (quel écran pour quelle URL interne).
- **`app_routes.dart`** : constantes comme `AppRoutes.login`, `AppRoutes.dashboard`, etc.
- Chaque **feature** contient au moins un écran (ex. `login_screen.dart`) et éventuellement des widgets (ex. `dashboard/widgets/alert_modal.dart`).

---

## 2. Les routes (URLs internes de l’app)

| Route              | Écran affiché        | Quand on y arrive |
|--------------------|----------------------|-------------------|
| `/`                | **Splash**           | Au démarrage de l’app |
| `/login`           | **Login**           | Après "Get Started" ou depuis Quick Nav |
| `/dashboard`       | **Dashboard (calme)** | Après connexion ou "Let's go!" |
| `/dashboard/alert` | **Dashboard (alerte)** | Quick Nav "Dashboard (Alert)" |
| `/camera`          | **Camera**          | Depuis Dashboard "Camera" ou TabBar (si on était sur Camera) |
| `/history`         | **History**         | Onglet History de la barre du bas |
| `/alerts`          | **Alerts**          | Onglet Alerts |
| `/settings`        | **Settings**        | Onglet Settings |
| `/pairing`         | **BLE Pairing**     | "Setup New Device" (Login) ou "Add Another Device" (Settings) |
| `/success`         | **Success**         | Après "Connect Teddy" sur l’étape WiFi du pairing |

La **navigation** se fait soit par **boutons/liens** (qui appellent `Navigator.pushNamed`, `pushReplacementNamed`, etc.), soit par la **TabBar** en bas (Home, History, Alerts, Settings).

---

## 3. Scénarios utilisateur (parcours)

### Scénario 1 : Premier lancement (connexion classique)
1. **Splash** → l’utilisateur clique **Get Started**
2. → **Login** → il remplit email/mot de passe et clique **Sign In**
3. → **Dashboard** (écran d’accueil principal)

### Scénario 2 : Connexion biométrique
1. **Splash** → **Get Started** → **Login**
2. Sur **Login**, clic sur **Biometric Login** → dialogue empreinte/Face ID du téléphone
3. Si succès → **Dashboard** (comme Sign In)

### Scénario 3 : Configurer un nouveau Teddy (pairing)
1. **Login** → clic sur **Setup New Device**
2. → **Pairing** (étape 1 : liste des appareils) → **Select Device**
3. → **Pairing** (étape 2 : WiFi) → remplir réseau + mot de passe → **Connect Teddy**
4. → **Success** → saisir le prénom du bébé → **Let's go!**
5. → **Dashboard** (et la pile de navigation est vidée : pas de “retour” vers Success)

### Scénario 4 : Utilisation quotidienne (depuis le Dashboard)
- **Dashboard** → **Camera** (bouton “Camera”) → écran caméra ; retour par **flèche retour** → Dashboard.
- **Dashboard** → **History** (onglet du bas) → liste + graphique.
- **Dashboard** → **Alerts** (onglet) → centre d’alertes.
- **Dashboard** → **Settings** (onglet) → réglages ; **Add Another Device** → **Pairing** comme au scénario 3.

### Scénario 5 : Alerte bébé qui pleure (mode démo)
1. Depuis **Splash**, ouvrir **Quick Navigation** et choisir **Dashboard (Alert)**.
2. → **Dashboard en mode alerte** (bannière rouge “Emma crying…”, bouton **View**).
3. Clic **View** → **modal** “Emma is crying!” avec **Open Camera**, **Play Lullaby**, **I'm on my way**, **Dismiss** (tous ferment la modal ; Open Camera pourrait à l’avenir naviguer vers Camera).

### Scénario 6 : Démo rapide (Quick Navigation)
- Sur **Splash**, clic sur **Quick Navigation** pour déplier la liste.
- Chaque lien envoie directement vers un écran : Dashboard (calme ou alerte), Camera, History, Alerts, Settings, Pairing, Success.
- Utile pour tester sans refaire tout le parcours.

---

## 4. Interface par interface – boutons et navigation

### 4.1 Écran Splash (`/`)

| Élément            | Type        | Action au clic | Où on va / Effet |
|--------------------|------------|----------------|-------------------|
| **Get Started**    | Bouton bleu | Connexion      | **Login** (`/login`) |
| **Quick Navigation** | Lien texte | Ouvre une liste | Affiche les liens ci‑dessous |
| **Dashboard (Calm)**  | Lien       | Navigation     | **Dashboard** (`/dashboard`) |
| **Dashboard (Alert)** | Lien       | Navigation     | **Dashboard alerte** (`/dashboard/alert`) |
| **Camera**         | Lien       | Navigation     | **Camera** (`/camera`) |
| **History**        | Lien       | Navigation     | **History** (`/history`) |
| **Alerts**         | Lien       | Navigation     | **Alerts** (`/alerts`) |
| **Settings**       | Lien       | Navigation     | **Settings** (`/settings`) |
| **BLE Pairing**    | Lien       | Navigation     | **Pairing** (`/pairing`) |
| **Success**        | Lien       | Navigation     | **Success** (`/success`) |

---

### 4.2 Écran Login (`/login`)

| Élément              | Type        | Action au clic / utilisation | Où on va / Effet |
|----------------------|------------|------------------------------|-------------------|
| **Sign In**          | Bouton bleu | Connexion (email/mot de passe) | **Dashboard** ; SnackBar “Welcome back!” |
| **Biometric Login**  | Bouton contour bleu | Ouvre biométrique appareil | Si succès → **Dashboard** ; sinon message d’erreur |
| **Forgot password?** | Lien       | Aucune action (démo)         | Rien |
| **Setup New Device** | Lien       | Configuration d’un Teddy    | **Pairing** (`/pairing`) |
| Œil à côté du mot de passe | Icône   | Afficher / masquer le mot de passe | Pas de navigation |

---

### 4.3 Écran Dashboard (`/dashboard` ou `/dashboard/alert`)

| Élément           | Type        | Action au clic | Où on va / Effet |
|-------------------|------------|----------------|-------------------|
| **View** (bannière rouge, si alerte) | Bouton | Ouvre la modal alerte | Modal “Emma is crying!” |
| **Camera** (carte Quick Action) | Carte cliquable | Ouvre la caméra | **Camera** (`/camera`) |
| **Lullaby**       | Carte      | Aucune (démo)  | Rien |
| **Night mode**    | Carte      | Aucune (démo)  | Rien |
| **Speak**         | Carte      | Aucune (démo)  | Rien |
| **Home** (TabBar) | Onglet     | Déjà sur Dashboard | Reste sur Dashboard |
| **History** (TabBar) | Onglet  | Change d’onglet | **History** (`/history`) |
| **Alerts** (TabBar) | Onglet   | Change d’onglet | **Alerts** (`/alerts`) |
| **Settings** (TabBar) | Onglet | Change d’onglet | **Settings** (`/settings`) |

**Modal “Emma is crying!”** (affichée après **View** ou au chargement si route `/dashboard/alert`) :

| Bouton            | Action   | Où on va / Effet |
|-------------------|----------|-------------------|
| **Open Camera**   | Ferme la modal | Modal se ferme (plus tard : aller vers Camera) |
| **Play Lullaby**  | Ferme la modal | Modal se ferme |
| **I'm on my way** | Ferme la modal | Modal se ferme |
| **Dismiss**       | Ferme la modal | Modal se ferme |

---

### 4.4 Écran Camera (`/camera`)

| Élément      | Type        | Action au clic | Où on va / Effet |
|--------------|------------|----------------|-------------------|
| **Flèche retour** (en haut à gauche) | Icône | Retour | **Écran précédent** (souvent Dashboard) |
| **Refresh Snapshot** | Bouton bleu | Rafraîchir (démo) | Aucune navigation, action simulée |
| **Onglets TabBar** (Home, History, Alerts, Settings) | Onglets | Changer d’écran | Même comportement que sur Dashboard (remplace l’écran actuel par History, Alerts ou Settings). |

---

### 4.5 Écran History (`/history`)

| Élément   | Type     | Action au clic | Où on va / Effet |
|-----------|----------|----------------|-------------------|
| Filtres (All, Crying, Alerts, Calm) | Chips | Filtrer la liste (démo) | Change le filtre affiché, pas de navigation |
| **TabBar** (Home, History, Alerts, Settings) | Onglets | Navigation | Home → **Dashboard**, Alerts → **Alerts**, Settings → **Settings**. |

---

### 4.6 Écran Alerts (`/alerts`)

| Élément | Type    | Action au clic | Où on va / Effet |
|---------|---------|----------------|-------------------|
| **TabBar** | Onglets | Navigation | Home → **Dashboard**, History → **History**, Settings → **Settings**. |

Pas d’autres boutons de navigation sur cet écran (liste d’alertes en lecture seule pour la démo).

---

### 4.7 Écran Settings (`/settings`)

| Élément                | Type        | Action au clic | Où on va / Effet |
|------------------------|------------|----------------|-------------------|
| **Icône lune/soleil** (en haut à droite) | Bouton | Basculer thème (démo) | Change un état visuel local, pas de navigation |
| **Lullaby** (menu déroulant) | Dropdown | Choisir une berceuse | Pas de navigation |
| **Vibration** (off / gentle / strong) | Boutons | Choisir le mode | Pas de navigation |
| **LED** (off / auto / always) | Boutons | Choisir le mode | Pas de navigation |
| **Push notifications** / **Silent hours** | Switch | Activer/désactiver | Pas de navigation |
| **+ Add Another Device** | Bouton     | Ajouter un Teddy | **Pairing** (`/pairing`) |
| **TabBar**              | Onglets    | Navigation | Home → **Dashboard**, History → **History**, Alerts → **Alerts**. |

---

### 4.8 Écran BLE Pairing (`/pairing`)

**Étape 1 – Liste des appareils**

| Élément           | Type        | Action au clic | Où on va / Effet |
|-------------------|------------|----------------|-------------------|
| **Select Device** | Bouton bleu | Passe à l’étape WiFi | Reste sur **Pairing**, affichage **étape 2** (WiFi). |

**Étape 2 – WiFi**

| Élément            | Type        | Action au clic | Où on va / Effet |
|--------------------|------------|----------------|-------------------|
| **Connect Teddy**  | Bouton bleu | Teddy connecté (démo) | **Success** (`/success`) |
| **Back**           | Bouton contour | Retour étape 1 | Reste sur **Pairing**, affichage **étape 1**. |

---

### 4.9 Écran Success (`/success`)

| Élément     | Type        | Action au clic | Où on va / Effet |
|-------------|------------|----------------|-------------------|
| **Let's go!** | Bouton bleu | Terminer la configuration | **Dashboard** ; la pile de navigation est vidée (plus de retour vers Success). SnackBar “Welcome, [prénom]!”. |
| Champ “Baby’s name” | Champ texte | Saisie du prénom | Pas de navigation. |

---

## 5. Récapitulatif des navigations (schéma simple)

```
Splash
  ├─ Get Started ──────────────────► Login
  └─ Quick Nav ──► Dashboard (calme/alerte), Camera, History, Alerts, Settings, Pairing, Success

Login
  ├─ Sign In / Biometric (succès) ─► Dashboard
  └─ Setup New Device ─────────────► Pairing

Dashboard
  ├─ Camera (carte) ────────────────► Camera
  ├─ TabBar Home ───────────────────► (reste Dashboard)
  ├─ TabBar History ────────────────► History
  ├─ TabBar Alerts ─────────────────► Alerts
  └─ TabBar Settings ────────────────► Settings

Camera
  ├─ Flèche retour ─────────────────► Écran précédent (souvent Dashboard)
  └─ TabBar ────────────────────────► Dashboard, History, Alerts, Settings

History / Alerts / Settings
  └─ TabBar ────────────────────────► Dashboard, History, Alerts, Settings

Settings
  └─ Add Another Device ────────────► Pairing

Pairing (étape 1)
  └─ Select Device ─────────────────► Pairing (étape 2)

Pairing (étape 2)
  ├─ Connect Teddy ─────────────────► Success
  └─ Back ──────────────────────────► Pairing (étape 1)

Success
  └─ Let's go! ─────────────────────► Dashboard (pile vidée)
```

---

## 6. Données et logique (mode démo / statique)

- **Login** : aucun serveur ; Sign In et Biometric réussis mènent toujours au Dashboard.
- **Dashboard** : températures, humidité, dB, statut “Calm”/“Crying” sont des **valeurs fixes** (ex. 22°C, 55%, 42 dB).
- **Camera** : image et “snapshots” sont des **placeholders** (pas de vraie caméra).
- **History / Alerts** : listes et graphiques **en dur** dans le code.
- **Settings** : sliders et options modifient uniquement l’**état local** (rien n’est envoyé à un serveur ni à un Teddy).
- **Pairing** : pas de vrai BLE ni WiFi ; “Select Device” et “Connect Teddy” font uniquement avancer l’UI jusqu’à Success.

Tout est conçu pour que tu puisses **parcourir l’app de A à Z** et comprendre chaque bouton et chaque écran sans avoir de backend ni de matériel.

Si tu veux, on peut ensuite détailler un seul écran (par exemple uniquement le Dashboard ou uniquement le Login) avec le code Flutter correspondant ligne par ligne.
