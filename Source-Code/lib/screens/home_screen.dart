import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../models/skill.dart';
import '../widgets/hero_banner.dart';
import '../widgets/skill_card.dart';
import '../widgets/stat_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.skills,
    required this.onLogSession,
    required this.onNavigateToSkills,
  });

  final List<Skill> skills;
  final ValueChanged<Skill> onLogSession;
  final VoidCallback onNavigateToSkills;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final totalMinutes = skills.fold<int>(0, (sum, s) => sum + s.completedMinutes);
    final totalTarget = skills.fold<int>(0, (sum, s) => sum + s.targetMinutes);
    final overallPercent = totalTarget > 0 ? ((totalMinutes / totalTarget) * 100).clamp(0, 100).round() : 0;
    final completedCount = skills.where((s) => s.isCompleted).length;
    final topSkills = skills.take(3).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.pagePadding,
          18,
          AppConstants.pagePadding,
          24,
        ),
        children: [
          Text(
            AppConstants.appName,
            style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            AppConstants.appTagline,
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          HeroBanner(
            totalMinutes: totalMinutes,
            overallProgressPercent: overallPercent,
            onExploreSkills: onNavigateToSkills,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Active Skills',
                  value: '${skills.length}',
                  icon: Icons.layers_rounded,
                  accentColor: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Minutes',
                  value: '$totalMinutes',
                  icon: Icons.schedule_rounded,
                  accentColor: AppColors.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatTile(
                  label: 'Completed',
                  value: '$completedCount',
                  icon: Icons.emoji_events_rounded,
                  accentColor: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Focus skills',
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: onNavigateToSkills,
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (topSkills.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.auto_stories_outlined, size: 36, color: colors.onSurfaceVariant),
                    const SizedBox(height: 10),
                    const Text('No skills yet. Add your first skill to get started!'),
                  ],
                ),
              ),
            )
          else
            ...topSkills.map(
              (skill) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SkillCard(
                  skill: skill,
                  onLogSession: () => onLogSession(skill),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
