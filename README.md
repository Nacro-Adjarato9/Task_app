# Task App — Gestion de tâches personnelles

Application Flutter de gestion de tâches avec authentification Firebase et synchronisation temps réel via Firestore.  
Projet réalisé dans le cadre d'un test technique (Clean Architecture + Bloc).

## Fonctionnalités

- Authentification email / mot de passe (Firebase Auth)
- CRUD complet sur les tâches (Firestore)
- Mise à jour en temps réel de la liste
- Isolation des données par utilisateur (`users/{uid}/tasks/{taskId}`)
- États gérés : chargement, liste vide, erreur réseau, validation du formulaire

## Stack technique

| Couche | Technologies |
|--------|-------------|
| UI / État | Flutter, **flutter_bloc** |
| Backend | Firebase Auth, Cloud Firestore |
| Architecture | Clean Architecture (3 couches) |

## Structure du projet

```
lib/
├── core/                 # Erreurs, validateurs (transversal)
├── domain/               # Cœur métier (indépendant de Firebase)
│   ├── entities/         # AppUser, Task
│   ├── repositories/     # Interfaces AuthRepository, TaskRepository
│   └── usecases/         # SignIn, CreateTask, WatchTasks, etc.
├── data/                 # Implémentations concrètes
│   ├── datasources/      # Appels Firebase Auth & Firestore
│   ├── models/           # TaskModel + mapping entité
│   └── repositories/     # AuthRepositoryImpl, TaskRepositoryImpl
├── presentation/         # UI + Bloc
│   ├── bloc/
│   ├── pages/
│   └── widgets/
├── app.dart              # Injection de dépendances + routing auth
├── main.dart
└── firebase_options.dart
```

### Flux de dépendances

```
Presentation (Bloc/UI)
        ↓ appelle
    Domain (Use Cases)
        ↓ utilise
Domain (Repository interfaces)
        ↑ implémenté par
    Data (Firebase)
```

La couche **Presentation** n'importe jamais Firebase directement.  
La couche **Domain** ne connaît ni Flutter ni Firebase.

## Choix techniques

1. **Sous-collection Firestore** `users/{userId}/tasks` pour garantir l'isolation des données côté base et simplifier les règles de sécurité.
2. **Stream Firestore** (`snapshots()`) pour l'affichage temps réel sans polling.
3. **Mapping explicite** `TaskModel ↔ Task` pour séparer le modèle persistance du modèle métier.
4. **Failures / Exceptions** : exceptions côté data sources, failures métier remontées jusqu'aux Blocs.
5. **Injection manuelle** dans `AppDependencies` (sans get_it) pour rester lisible sur un petit projet.

## Prérequis

- Flutter SDK ≥ 3.11
- Compte Firebase avec **Authentication (Email/Password)** et **Cloud Firestore** activés
- FlutterFire CLI (`dart pub global activate flutterfire_cli`)

## Installation et lancement

```bash
# 1. Cloner le dépôt
git clone <url-du-repo>
cd task_app

# 2. Installer les dépendances
flutter pub get

# 3. Configurer Firebase (si firebase_options.dart absent)
flutterfire configure

# 4. Déployer les règles Firestore (depuis la console Firebase ou CLI)
# Le fichier firestore.rules est fourni à la racine du projet.

# 5. Lancer l'application
flutter run
```

### Configuration Firebase

Dans la [console Firebase](https://console.firebase.google.com/) :

1. Activer **Authentication → Sign-in method → Email/Password**
2. Créer une base **Cloud Firestore**
3. Publier les règles de sécurité (`firestore.rules`) :

```
match /users/{userId}/tasks/{taskId} {
  allow read, write: if request.auth != null && request.auth.uid == userId;
}
```

## Utilisation

1. Créer un compte via « Créer un compte »
2. Se connecter avec email / mot de passe
3. Ajouter une tâche avec le bouton **+**
4. Cocher pour marquer comme terminée, appuyer pour modifier, glisser vers la gauche pour supprimer
5. Se déconnecter via l'icône en haut à droite

## Cas limites couverts

| Cas | Comportement |
|-----|-------------|
| Titre vide | Message d'erreur de validation |
| Perte réseau | Écran d'erreur + bouton « Réessayer », pas de crash |
| Liste vide | Message « Aucune tâche » |
| Requêtes en cours | Indicateur de chargement (connexion, mutations) |

## Entretien technique — points clés à connaître

- Pourquoi séparer **Entity** et **Model** ?
- Comment le **Stream** Firestore remonte jusqu'à l'UI via le repository et le Bloc ?
- Où placer une nouvelle règle métier (ex. titre max 100 caractères) ? → Domain / validator + use case
- Comment tester le domaine sans Firebase ? → mocks des interfaces repository

## Licence

Projet à usage éducatif / test technique.
