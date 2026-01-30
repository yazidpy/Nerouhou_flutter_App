# Nerouhou - Application de Covoiturage

Une application mobile Flutter de covoiturage qui connecte les conducteurs et les passagers pour des trajets partagés.

## 🚗 Description du Projet

Nerouhou est une application complète de covoiturage développée avec Flutter qui permet aux utilisateurs de :

- **En tant que passager** : Rechercher des trajets disponibles, réserver des places, consulter ses réservations et communiquer avec les conducteurs
- **En tant que conducteur** : Proposer des trajets, gérer ses véhicules, accepter/refuser les réservations et consulter les messages des passagers

## 📋 Fonctionnalités Principales

### 🔐 Authentification & Gestion de Profil
- Inscription et connexion des utilisateurs
- Vérification par email
- Mot de passe oublié
- Gestion complète du profil utilisateur
- Téléversement de documents (carte d'identité, permis de conduire)

### 🗺️ Gestion des Trajets
- Recherche de trajets par ville de départ et d'arrivée
- Affichage des trajets sur carte intégrée
- Création de nouveaux trajets par les conducteurs
- Détails complets des trajets (prix, places disponibles, horaires)

### 🚗 Gestion des Véhicules (Conducteurs)
- Ajout/suppression/modification de véhicules
- Informations détaillées (marque, modèle, immatriculation, nombre de places)

### 💬 Système de Messagerie
- Messagerie interne entre passagers et conducteurs
- Notifications de nouveaux messages

### 📅 Réservations
- Réservation de places par les passagers
- Gestion des réservations par les conducteurs
- Historique des réservations
- Annulation de réservations

### 💡 Conseils & Sécurité
- Section de conseils pour les conducteurs et passagers
- Informations sur les bonnes pratiques du covoiturage

## 🛠️ Stack Technique

### Frontend
- **Flutter** (Dart) - Framework de développement multiplateforme
- **Material Design** - Interface utilisateur moderne

### Packages Principaux
- `http: ^1.2.1` - Communication avec l'API
- `google_maps_flutter: ^2.5.0` - Intégration des cartes Google
- `flutter_map: ^6.1.0` - Cartes alternatives
- `geolocator: ^14.0.0` - Géolocalisation
- `file_picker: ^10.1.2` - Sélection de fichiers
- `shared_preferences: ^2.5.3` - Stockage local
- `url_launcher: ^6.3.1` - Ouverture de liens externes
- `animated_text_kit: ^4.2.2` - Animations textuelles

### Backend
- **API REST** hébergée sur `https://nerouhou2025.alwaysdata.net/flutter_api/api/`
- Base de données pour la gestion des utilisateurs, trajets, véhicules et réservations

## 📱 Plateformes Supportées

- **Android** - Compatible avec les versions récentes d'Android

## 🚀 Installation

### Prérequis
1. **Flutter SDK** (version 3.7.0 ou supérieure)
2. **Dart SDK** (inclus avec Flutter)
3. **Android Studio** ou **VS Code** avec extensions Flutter
4. **Git** pour cloner le repository

### Étapes d'Installation

1. **Cloner le repository**
   ```bash
   git clone <repository-url>
   cd nerouhou
   ```

2. **Installer les dépendances**
   ```bash
   flutter pub get
   ```

3. **Vérifier la configuration**
   ```bash
   flutter doctor
   ```

4. **Lancer l'application**
   
   Pour Android :
   ```bash
   flutter run
   ```
   
   Pour un émulateur spécifique :
   ```bash
   flutter run -d <device-id>
   ```

   Pour la version web :
   ```bash
   flutter run -d chrome
   ```

### Configuration Spécifique

#### Android
- Assurez-vous d'avoir configuré un émulateur Android ou un appareil physique
- Activez le "Developer Mode" sur votre appareil si nécessaire

#### iOS
- Nécessite un Mac avec Xcode installé
- Configurez un simulateur iOS ou un appareil physique

#### Web
- Aucune configuration supplémentaire nécessaire
- Lance simplement avec `flutter run -d chrome`

## 📁 Structure du Projet

```
lib/
├── main.dart                    # Point d'entrée de l'application
├── splash_screen.dart           # Écran de chargement
├── onboarding_screen.dart       # Écran d'introduction
├── auth/                        # Gestion authentification
│   ├── login_page.dart
│   ├── register_page.dart
│   ├── forgot_password_page.dart
│   └── email_verification_page.dart
├── home/                        # Écrans principaux
│   ├── passenger_home.dart      # Accueil passager
│   └── driver_home.dart         # Accueil conducteur
├── rides/                       # Gestion des trajets
│   ├── ride_list_home.dart
│   ├── ride_details_page.dart
│   ├── add_ride_dialog.dart
│   └── search_dialog.dart
├── vehicles/                    # Gestion des véhicules
│   └── vehicle_list_page.dart
├── reservations/                # Gestion des réservations
│   ├── my_reservations_page.dart
│   └── reservation_list_widget.dart
├── messages/                    # Messagerie
│   ├── messages_page.dart
│   ├── messages_list_page.dart
│   └── message_service.dart
├── profile/                     # Gestion du profil
│   └── profile_page.dart
├── services/                    # Services et API
│   ├── api_service.dart         # Communication avec l'API
│   └── message_service.dart     # Service de messagerie
└── utils/                       # Utilitaires
    ├── _trajet_detail_dialog.dart
    ├── custom_message_dialog.dart
    ├── map_picker_dialog.dart
    └── conseils_section.dart
```

## 🔧 Configuration de l'API

L'application communique avec une API REST hébergée à l'adresse :
```
https://nerouhou2025.alwaysdata.net/flutter_api/api/
```

Les endpoints principaux incluent :
- `login.php` - Authentification
- `register.php` - Inscription
- `get_ride.php` - Récupération des trajets
- `add_ride.php` - Création de trajets
- `reservation.php` - Gestion des réservations
- `get_vehicle.php` - Gestion des véhicules

## 🎨 Personnalisation

### Thème et Couleurs
Le thème utilise `Colors.deepPurple` comme couleur primaire. Vous pouvez le modifier dans `lib/main.dart` :

```dart
theme: ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.votreCouleur),
),
```

### Icône de l'Application
L'icône se trouve dans `assets/icons_app.png` et est configurée dans `pubspec.yaml`.

### Langues
L'application supporte le français et l'anglais. Les traductions peuvent être ajoutées via le package `flutter_localizations`.

## 🐛 Dépannage

### Problèmes Communs

1. **Erreur de dépendances**
   ```bash
   flutter clean
   flutter pub get
   ```

2. **Problème de build Android**
   ```bash
   cd android
   ./gradlew clean
   cd ..
   flutter run
   ```

3. **Erreur de connexion à l'API**
   - Vérifiez votre connexion internet
   - Assurez-vous que l'URL de l'API est correcte dans `api_service.dart`

4. **Problème de géolocalisation**
   - Assurez-vous d'avoir autorisé l'accès à la localisation
   - Vérifiez que le GPS est activé sur votre appareil

## 📝 Notes de Développement

- L'application utilise une architecture basée sur les widgets Flutter
- La gestion d'état est assurée par `setState` pour les besoins actuels
- Les données utilisateur sont stockées localement avec `shared_preferences`
- La communication avec l'API utilise le package `http`