import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../models/practice_session.dart';
import '../models/skill.dart';

class SkillStorageService {
  Future<List<Skill>> loadSkills() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.skillsStorageKey);
    if (raw == null || raw.isEmpty) {
      final defaults = AppConstants.defaultSkills();
      await saveSkills(defaults);
      return defaults;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return AppConstants.defaultSkills();
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Skill.fromJson)
          .where((skill) => skill.id.isNotEmpty && skill.name.isNotEmpty)
          .toList();
    } on FormatException {
      return AppConstants.defaultSkills();
    }
  }

  Future<void> saveSkills(List<Skill> skills) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(skills.map((skill) => skill.toJson()).toList());
    await prefs.setString(AppConstants.skillsStorageKey, encoded);
  }

  Future<List<PracticeSession>> loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.sessionsStorageKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        return [];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(PracticeSession.fromJson)
          .where((session) => session.id.isNotEmpty)
          .toList();
    } on FormatException {
      return [];
    }
  }

  Future<void> saveSessions(List<PracticeSession> sessions) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(sessions.map((session) => session.toJson()).toList());
    await prefs.setString(AppConstants.sessionsStorageKey, encoded);
  }

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.themeModeStorageKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(AppConstants.themeModeStorageKey, value);
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.skillsStorageKey);
    await prefs.remove(AppConstants.sessionsStorageKey);
    await prefs.remove(AppConstants.themeModeStorageKey);
  }
}
