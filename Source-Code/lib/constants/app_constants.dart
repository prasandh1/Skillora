import '../models/skill.dart';

abstract final class AppConstants {
  static const String appName = 'Skillora';
  static const String appTagline = 'Build lasting skills, one session at a time';
  static const String appVersion = '1.0.0';

  // Local storage keys
  static const String skillsStorageKey = 'skillora_skills_v1';
  static const String sessionsStorageKey = 'skillora_sessions_v1';
  static const String themeModeStorageKey = 'skillora_theme_mode_v1';

  // Layout tokens
  static const double pagePadding = 20;
  static const double cardRadius = 20;
  static const double heroRadius = 24;
  static const int defaultPracticeMinutes = 25;

  // Skill categories
  static const List<String> categories = [
    'Coding',
    'Design',
    'Communication',
    'Languages',
    'Productivity',
  ];

  // Starter skills seeded on first launch
  static List<Skill> defaultSkills() {
    final now = DateTime.now();
    return [
      Skill(
        id: 'skill-flutter',
        name: 'Flutter UI Craft',
        category: 'Coding',
        description: 'Build responsive Material 3 layouts and custom widgets.',
        completedMinutes: 90,
        targetMinutes: 180,
        sessionsCount: 3,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      Skill(
        id: 'skill-design',
        name: 'UI/UX Fundamentals',
        category: 'Design',
        description: 'Practice spacing, hierarchy, contrast, and typography.',
        completedMinutes: 45,
        targetMinutes: 120,
        sessionsCount: 2,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      Skill(
        id: 'skill-speaking',
        name: 'Technical Speaking',
        category: 'Communication',
        description: 'Present projects clearly with concise storytelling.',
        completedMinutes: 30,
        targetMinutes: 90,
        sessionsCount: 1,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }
}
