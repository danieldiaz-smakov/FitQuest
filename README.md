# FitQuest

A fitness tracker mobile app with RPG progression mechanics. Built with Flutter (iOS), backed by a .NET REST API.

## Features

- **Sign In / Register** — JWT authentication, secure token storage
- **Character progression** — XP, levels, and ranks (Rookie → Mr. Olympia)
- **Personalized program** — workout plan based on your goal and experience
- **Workout tracking** — log sets, swipe to delete, finish to earn XP
- **Workout history** — view past sessions
- **Exercise library** — 14 exercises with descriptions, technique, and common mistakes
- **Favorites** — save exercises with offline cache, badge on tab
- **Dark / light theme** — persists across restarts

## Screenshots

| Sign In | Home | Exercises |
|---------|------|-----------|
| ![Login](assets/screenshots/login.png) | ![Home](assets/screenshots/home.png) | ![Exercises](assets/screenshots/exercises.png) |

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Mobile | Flutter 3.x, Dart 3.x |
| State | `provider` + `ChangeNotifier` |
| Navigation | `go_router` |
| HTTP | `http` |
| Secure storage | `flutter_secure_storage` |
| Local cache | `shared_preferences` |
| Backend | ASP.NET Core, PostgreSQL |

## Dependencies

```yaml
provider: ^6.1.2
go_router: ^14.6.3
http: ^1.2.2
shared_preferences: ^2.3.3
flutter_secure_storage: ^9.2.4
```

## Running the App

### 1. Start the backend

```bash
# From the backend repository root
docker compose up -d db
cd backend/IronQuest.Api
dotnet run
# API available at http://localhost:5080
# Swagger UI at http://localhost:5080/swagger
```

Demo account: `demo@ironquest.local` / `DemoPass123`

### 2. Run the Flutter app

```bash
# iOS Simulator only
flutter run -d <simulator-id>

# List available simulators
xcrun simctl list devices available
```

### Requirements

- Flutter 3.x with Xcode 15+
- iOS Simulator (iPhone 16 or similar)
- Docker (for PostgreSQL)
- .NET 10 SDK

## Project Structure

```
lib/
├── main.dart           # App entry point, provider setup
├── router.dart         # go_router configuration
├── models/             # Data classes with fromJson
├── providers/          # ChangeNotifier state management
├── services/           # HTTP client with error handling
├── screens/            # One file per screen
└── widgets/            # Shared widgets (LoadingBody)
```

## Backend Repository

[IronQuest API](https://github.com/danielsmakov/IronQuest) — ASP.NET Core REST API with JWT auth, PostgreSQL, and domain-driven design.
