# Skillora – Community Skill Directory

A Flutter Android application for discovering, sharing, and coordinating skills within a local community, powered by **Firebase Authentication** and **Cloud Firestore**.

---

## Features

- **Modern Purple & White Material 3 Theme:** Light and dark mode support with a clean, responsive layout.
- **Firebase Authentication:** Email/password sign-in, registration (name, email, phone), persistent auth state, and password recovery.
- **Home Dashboard:** Personalized greeting, live directory statistics (listed skills, providers, open requests, resolved requests), quick actions, and recent skills.
- **Community Skill Directory:** 8 categories (*Technology, Education, Cooking, Art and Design, Home Repair, Healthcare, Sports, Other*), search (name, category, provider, location), and filters (category, availability, area).
- **Full Skill CRUD:** Create, inspect details, edit (owner only), and delete with confirmation dialog (owner only).
- **Consent-Based Contact:** Call (`tel:`) and email (`mailto:`) actions only shown when providers opt in.
- **Community Requests:** Submit neighbourhood requests and track status (*Pending*, *In Progress*, *Completed*).
- **Profile & Settings:** Manage profile details, photo URL, contact preferences, theme mode, privacy notes, and sign out.
- **Security & Validation:** Client-side form validation, database write validation, centralized error mapping, and owner-scoped `firestore.rules`.

---

## Project Structure (`Source-Code/`)

```text
Source-Code/
├── android/                  # Android configuration & Gradle files
├── firestore.rules           # Cloud Firestore security rules
├── firebase.json             # Firestore rules config (add project via flutterfire)
├── pubspec.yaml              # Flutter & Firebase dependencies
├── lib/
│   ├── main.dart             # App initialization & MultiProvider setup
│   ├── app.dart              # SkilloraApp shell, routes, & live state wiring
│   ├── constants/            # Colors, constants, strings, theme, categories
│   ├── models/               # UserProfile, Skill, CommunityRequest
│   ├── providers/            # AuthProvider, SkillProvider, RequestProvider, SettingsProvider
│   ├── routes/               # AppRoutes & AppRouter
│   ├── screens/              # Auth, Home, Skills, Requests, Profile, Settings
│   ├── services/             # FirebaseBootstrap, AuthService, UserService, SkillService, RequestService, ContactService
│   ├── utils/                # Validators, DatabaseValidator, AppError, DateFormatter
│   └── widgets/              # Reusable cards, buttons, inputs, dialogs, empty/error/loading states
└── test/                     # Unit and widget tests
```

---

## Prerequisites

- **Flutter SDK** (`>= 3.47.0`, Dart `>= 3.14.3`)
- **Android Studio / Android SDK** and **JDK 17**
- **Firebase Project** (for Authentication & Cloud Firestore)

---

## Firebase Configuration (Required Before Live Backend Use)

No fake Firebase credentials are committed to this repository. To connect Skillora to your own Firebase project:

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication → Sign-in method → Email/Password**.
3. Create a **Cloud Firestore** database.
4. Register an Android app with package name **`com.example.skillora`**.
5. Download `google-services.json` and place it at:
   ```text
   Source-Code/android/app/google-services.json
   ```
6. Install the FlutterFire CLI and generate `lib/firebase_options.dart` (optional if using `google-services.json` alone):
   ```powershell
   dart pub global activate flutterfire_cli
   cd Source-Code
   flutterfire configure
   ```
7. Deploy the included Firestore security rules:
   ```powershell
   firebase deploy --only firestore:rules
   ```

---

## Run, Test & Build Android APK

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run                     # Run on connected Android device or emulator
flutter build apk --release     # Output: build/app/outputs/flutter-apk/app-release.apk
```
