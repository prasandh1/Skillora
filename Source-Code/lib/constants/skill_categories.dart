import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class SkillCategory {
  const SkillCategory({
    required this.name,
    required this.icon,
    required this.color,
    required this.description,
  });

  final String name;
  final IconData icon;
  final Color color;
  final String description;
}

abstract final class SkillCategories {
  static const List<SkillCategory> all = [
    SkillCategory(
      name: 'Technology',
      icon: Icons.computer_rounded,
      color: Color(0xFF6D28D9),
      description: 'Coding, device setup, troubleshooting, and digital literacy.',
    ),
    SkillCategory(
      name: 'Education',
      icon: Icons.menu_book_rounded,
      color: Color(0xFF2563EB),
      description: 'Tutoring, exam coaching, languages, and mentoring.',
    ),
    SkillCategory(
      name: 'Cooking',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFD97706),
      description: 'Baking, meal prep, regional recipes, and nutrition tips.',
    ),
    SkillCategory(
      name: 'Art and Design',
      icon: Icons.palette_rounded,
      color: Color(0xFFDB2777),
      description: 'Illustration, graphic design, crafts, and photography.',
    ),
    SkillCategory(
      name: 'Home Repair',
      icon: Icons.home_repair_service_rounded,
      color: Color(0xFF0F766E),
      description: 'Plumbing, electrical checks, carpentry, and gardening.',
    ),
    SkillCategory(
      name: 'Healthcare',
      icon: Icons.medical_services_outlined,
      color: Color(0xFFDC2626),
      description: 'First aid basics, wellness guidance, and elder support.',
    ),
    SkillCategory(
      name: 'Sports',
      icon: Icons.sports_soccer_rounded,
      color: Color(0xFF059669),
      description: 'Fitness coaching, yoga, swimming, and local team sports.',
    ),
    SkillCategory(
      name: 'Other',
      icon: Icons.category_outlined,
      color: Color(0xFF64748B),
      description: 'Unique community skills and local neighbourhood help.',
    ),
  ];

  static List<String> get names => all.map((category) => category.name).toList();

  static SkillCategory findByName(String name) {
    return all.firstWhere(
      (category) => category.name.toLowerCase() == name.trim().toLowerCase(),
      orElse: () => SkillCategory(
        name: name.isEmpty ? 'Other' : name,
        icon: Icons.category_outlined,
        color: AppColors.forCategory(name),
        description: 'Community skill',
      ),
    );
  }
}
