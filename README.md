# Skillora – Community Skill Directory

Skillora is a Flutter Android application for discovering, sharing, and coordinating skills within a local neighbourhood. It uses a modern purple-and-white Material 3 interface backed by Firebase Authentication and Cloud Firestore.

See [Source-Code/README.md](Source-Code/README.md) for complete setup, Firebase configuration, testing, and Android build instructions.

## Quick Commands

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Security & Credentials

- No fake Firebase credentials are included. Add your own `Source-Code/android/app/google-services.json` (and optionally run `flutterfire configure` for `lib/firebase_options.dart`).
- Firestore security rules live at [Source-Code/firestore.rules](Source-Code/firestore.rules).
