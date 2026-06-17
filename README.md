# TouchSomeGrass (TSG)

![Version](https://img.shields.io/badge/version-1.5.0-blue.svg)
![Flutter](https://img.shields.io/badge/flutter->=3.0.0-02569B.svg?logo=flutter)

TouchSomeGrass is a comprehensive wellbeing and productivity application designed to help users step away from excessive screen time, maintain focus, and reconnect with nature. 

## 🌟 Key Features

- **Focus Timer (Pomodoro Inspired)**
  - Customizable focus sessions with ambient music integration (Lo-Fi, EDM, Jazz, etc.).
  - Eye-rest reminders (20-20-20 rule) and overload warnings.
  - Earn points based on focused duration.
- **Grassbook & Plant AI Recognition**
  - Built-in machine learning (TFLite) to identify plants and leaves using the device's camera.
  - A local database of plant species powered by `sqflite`.
- **Personal Album with Geolocation**
  - Capture and store your outdoor moments locally.
  - Automatic geolocation tagging (City, Region) for memories.
- **Community & Leaderboard**
  - Synchronized global leaderboard powered by Firebase.
  - Track user roles, points, and total focus minutes.
- **Authentication**
  - Secure and seamless Firebase Authentication integration.

## 🚀 Tech Stack

- **Framework**: Flutter (Dart)
- **Backend & Auth**: Firebase Authentication, Cloud Firestore
- **State Management**: Provider (`ChangeNotifier`)
- **Machine Learning**: TensorFlow Lite (`tflite_flutter`)
- **Local Storage**: `shared_preferences`, `sqflite`
- **Media**: `audioplayers`, `image_picker`, `youtube_player_flutter`
- **Location**: `geolocator`, `geocoding`

## 🛠️ Getting Started

### Prerequisites
- Flutter SDK (`>=3.0.0`)
- Android Studio / Xcode for emulators and building.
- Firebase project configured (ensure `google-services.json` or `GoogleService-Info.plist` is properly placed).

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-repo/touch_some_grass.git
   cd touch_some_grass
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase:**
   Make sure you have FlutterFire CLI installed and run:
   ```bash
   flutterfire configure
   ```

4. **Run the App:**
   ```bash
   flutter run
   ```

## 📄 Documentation

For technical details regarding the architecture, folder structure, and state management, please refer to the [Technical Documentation](lib/README.md).
