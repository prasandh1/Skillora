abstract final class AppConstants {
  static const String appName = 'Skillora';
  static const String appTagline = 'Your local community skill directory';
  static const String appVersion = '1.0.0';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String skillsCollection = 'skills';
  static const String requestsCollection = 'requests';

  // Local storage keys
  static const String skillsStorageKey = 'skillora_skills_v1';
  static const String sessionsStorageKey = 'skillora_sessions_v1';
  static const String themeModeStorageKey = 'skillora_theme_mode_v1';

  // Layout tokens
  static const double pagePadding = 20;
  static const double sectionSpacing = 24;
  static const double itemSpacing = 12;
  static const double cardRadius = 18;
  static const double buttonRadius = 14;
  static const double inputRadius = 14;
  static const double heroRadius = 24;
  static const double maxContentWidth = 720;

  // Validation limits
  static const int minPasswordLength = 6;
  static const int maxNameLength = 60;
  static const int maxTitleLength = 80;
  static const int maxDescriptionLength = 600;
  static const int maxLocationLength = 100;
  static const int maxNoteLength = 240;
  static const int defaultPracticeMinutes = 25;

  // Availability options
  static const List<String> availabilityOptions = [
    'Weekdays',
    'Weekends',
    'Evenings',
    'Flexible',
  ];
}
