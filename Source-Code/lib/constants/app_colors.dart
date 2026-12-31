import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Modern Purple & White Brand Palette
  static const Color primary = Color(0xFF6D28D9); // Deep vibrant purple
  static const Color primaryLight = Color(0xFF8B5CF6);
  static const Color primaryDark = Color(0xFF4C1D95);
  static const Color secondary = Color(0xFFA855F7); // Lavender violet
  static const Color tertiary = Color(0xFFEC4899); // Soft magenta accent
  static const Color softLavender = Color(0xFFF3E8FF);
  static const Color softLavenderBorder = Color(0xFFE9D5FF);

  // Neutral Surfaces
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightBackground = Color(0xFFFAF8FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF3F0FA);
  static const Color darkBackground = Color(0xFF0F0B1A);
  static const Color darkSurface = Color(0xFF1A1429);

  // Semantic Colors
  static const Color success = Color(0xFF059669);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  // Text Colors
  static const Color textPrimary = Color(0xFF1F1635);
  static const Color textSecondary = Color(0xFF645B7A);

  // Category colors
  static const Map<String, Color> categoryColors = {
    'Technology': Color(0xFF6D28D9),
    'Education': Color(0xFF2563EB),
    'Cooking': Color(0xFFD97706),
    'Art and Design': Color(0xFFDB2777),
    'Home Repair': Color(0xFF0F766E),
    'Healthcare': Color(0xFFDC2626),
    'Sports': Color(0xFF059669),
    'Other': Color(0xFF64748B),
  };

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Color forCategory(String category) {
    return categoryColors[category] ?? primary;
  }
}
