# Skillora (`Source-Code/`)

The **Skillora** Flutter application lives here. All `flutter` commands run from this folder.

## Folder Structure

```text
lib/
├── main.dart                     # Application entry point
├── app.dart                      # Root MaterialApp, navigation shell & state coordination
├── constants/                    # Brand colors, theme, spacing tokens & defaults
│   ├── app_colors.dart
│   ├── app_constants.dart
│   └── app_theme.dart
├── models/                       # Data models & JSON serialization
│   ├── practice_session.dart
│   └── skill.dart
├── screens/                      # Top-level app screens
│   ├── home_screen.dart
│   ├── skills_screen.dart
│   ├── progress_screen.dart
│   └── profile_screen.dart
├── services/                     # Local persistence & data services
│   └── skill_storage_service.dart
└── widgets/                      # Reusable UI components & dialogs
    ├── add_skill_dialog.dart
    ├── hero_banner.dart
    ├── skill_card.dart
    └── stat_tile.dart
```

## Run & Verify

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run                # Run on a connected Android device or emulator
flutter build apk --release
```
