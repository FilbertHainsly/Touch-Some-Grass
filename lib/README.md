# Technical Architecture Overview

This directory contains the core source code for the **TouchSomeGrass** application. The project strictly adheres to a structured separation of concerns, heavily utilizing the **Provider** package for state management.

## 📁 Directory Structure

```text
lib/
├── core/         # Core utilities, constants, and app-wide configurations (e.g., AppTheme, AppColors)
├── models/       # Data transfer objects (DTOs) and domain models (e.g., UserModel, PlantData)
├── providers/    # ViewModels and State Management handlers (ChangeNotifier)
├── screens/      # UI Layer: Separated by feature (Auth, Home, Profile, Album, Grassbook)
├── services/     # External integrations (Firebase, TFLite, SQLite, Geolocator, Notifications)
├── widgets/      # Reusable UI components and global navigation components
└── main.dart     # Application entry point and MultiProvider setup
```

## 🧠 State Management

The application uses the `provider` package to manage state globally and locally.

- **`MultiProvider` Injection**: All global providers are injected at the root level in `main.dart`.
- **ProxyProviders**: We utilize `ChangeNotifierProxyProvider` to handle dependencies between providers. For example, `AlbumProvider` listens to `AuthProvider` to dynamically switch local storage keys (`SharedPreferences`) based on the currently authenticated `uid`, ensuring local album isolation.
- **Separation of Concerns**: Providers do not interact directly with raw APIs. Instead, they call classes in `lib/services/` (e.g., `FirestoreService`) and update their state variables before calling `notifyListeners()`.

## ⚙️ Core Services

- **`FirestoreService`**: Encapsulates all interactions with Firebase. Handles user creation, points updating, leaderboard fetching, and role calculations.
- **`MLService`**: Wraps the TensorFlow Lite interpreter. It loads the `.tflite` model and labels from `assets/models/`, handles image preprocessing (resizing, byte conversion), and runs inferences to predict plant species.
- **`PlantDatabaseService`**: Manages the local SQLite database (`sqflite`). Pre-loads essential plant data if the database is empty, and handles fast offline queries.
- **`NotificationService`**: Uses `awesome_notifications` to schedule background reminders (e.g., 20-20-20 eye-rest rule, long break warnings) tied directly to the `TimerProvider`'s lifecycle.

## 💾 Storage Mechanisms

1. **Cloud Data**: User credentials, points, total focus minutes, and roles are synchronized using **Cloud Firestore**.
2. **Local User Data**: Photos taken within the Album feature are saved locally to the Application Documents Directory. Their metadata (file paths, geolocation, twibbon data) are serialized and saved via **SharedPreferences**, using a composite key `tsg_photo_entries_v2_{UID}` to isolate data per user.
3. **Static Data**: App assets, music samples, and TFLite models are bundled directly via `pubspec.yaml` assets.

## 🎨 UI & Theming

- **`AppTheme` (`lib/core/theme.dart`)**: Serves as the single source of truth for Typography (`TextTheme`), Colors (`AppColors`), and Component Themes (e.g., `AppBarTheme`, `ElevatedButtonTheme`).
- **Responsive Design**: Critical screens (like `HomeScreen`) utilize `CustomScrollView` wrapped in `ConstrainedBox` to ensure UI integrity across different form factors, including Web/Desktop window resizing.
