# VibeCheck — Micro-Habits & Reverse Streaks (Flutter + Firebase)

Supportive, energetic habit-tracking Android app built with Flutter and Firebase.

## Project Structure
- `pubspec.yaml` — Flutter & Firebase dependencies
- `firestore.rules` — Cloud Firestore security rules (user isolation + opt-in weekly leaderboard)
- `.github/workflows/build-apk.yml` — Automated GitHub Actions workflow that generates Android platform files and builds a debug `.apk`
- `lib/main.dart` — App entry point and onboarding/dashboard state router
- `lib/core/theme/app_theme.dart` — Dark neon-lime & electric-purple Material 3 theme
- `lib/core/security/habit_encryption.dart` — On-device AES-256 encryption via Android Keystore (`flutter_secure_storage`)
- `lib/models/habit_model.dart` — Unified Micro-Habit & Reverse-Streak data model
- `lib/services/firebase_habit_service.dart` — Firebase Auth, Firestore sync, point multipliers, and weekly leaderboard updates
- `lib/screens/onboarding/onboarding_flow.dart` — 4-step onboarding (Value Prop, First Move, Android Notification Primer, Squad & Privacy)
- `lib/screens/dashboard/dashboard_screen.dart` — Streak header, 7-day calendar strip, reverse-streak clocks, micro-habits, milestone badges, weekly leaderboard, and privacy controls

## Quick Start (Cloud APK Build via GitHub)
1. Unzip this archive and push all files (including `.github/workflows/build-apk.yml`) to a new GitHub repository (`main` branch).
2. Open the **Actions** tab in GitHub — the **Build Android APK** workflow will automatically bootstrap Android platform files, resolve dependencies, and compile `app-debug.apk`.
3. Download the `vibecheck-debug-apk` artifact and install it on your Android device.

## Connecting Live Firebase Sync
1. Create a project in the [Firebase Console](https://console.firebase.google.com/) and enable **Authentication** (Anonymous & Email/Password) and **Cloud Firestore**.
2. Install the FlutterFire CLI (`dart pub global activate flutterfire_cli`) and run `flutterfire configure` in the project root to generate `lib/firebase_options.dart` and `android/app/google-services.json`.
3. Uncomment `await Firebase.initializeApp();` in `lib/main.dart` and deploy `firestore.rules` via `firebase deploy --only firestore:rules`.
