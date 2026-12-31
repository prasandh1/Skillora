import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF4F46E5);
  static const Color secondary = Color(0xFF7C3AED);
  static const Color accent = Color(0xFF0D9488);
  static const Color warning = Color(0xFFD97706);

  static const Color lightBackground = Color(0xFFF6F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color darkBackground = Color(0xFF0E1117);
  static const Color darkSurface = Color(0xFF161B22);

  static const Map<String, Color> categoryColors = {
    'Coding': Color(0xFF4F46E5),
    'Design': Color(0xFFDB2777),
    'Communication': Color(0xFF0D9488),
    'Languages': Color(0xFFD97706),
    'Productivity': Color(0xFF2563EB),
  };

  static Color forCategory(String category) {
    return categoryColors[category] ?? primary;
  }
}
