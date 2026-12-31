import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../widgets/responsive_container.dart';
import '../widgets/stat_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.userName,
    required this.totalSkills,
    required this.totalProviders,
    required this.openRequests,
    required this.completedRequests,
    required this.recentSkillsSection,
    required this.onExploreSkills,
    required this.onAddSkill,
    required this.onOpenRequests,
    this.onRefresh,
  });

  final String userName;
  final int totalSkills;
  final int totalProviders;
  final int openRequests;
  final int completedRequests;
  final Widget recentSkillsSection;
  final VoidCallback onExploreSkills;
  final VoidCallback onAddSkill;
  final VoidCallback onOpenRequests;
  final Future<void> Function()? onRefresh;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final firstName = userName.trim().isEmpty
        ? 'Neighbour'
        : userName.trim().split(RegExp(r'\s+')).first;

    final content = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppConstants.pagePadding,
        16,
        AppConstants.pagePadding,
        28,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_greeting()}, $firstName',
                    style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Discover skills in your local community',
                    style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              onPressed: onOpenRequests,
              icon: const Icon(Icons.forum_outlined),
              tooltip: 'Community requests',
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(AppConstants.heroRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'COMMUNITY DIRECTORY',
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.8),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Share what you know, find help nearby.',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: onExploreSkills,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.primary,
                    ),
                    icon: const Icon(Icons.search_rounded, size: 18),
                    label: const Text('Explore Skills'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onAddSkill,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.white,
                      side: BorderSide(color: AppColors.white.withValues(alpha: 0.7)),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Share a Skill'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Skills Listed',
                value: '$totalSkills',
                icon: Icons.handyman_outlined,
                color: AppColors.primary,
                onTap: onExploreSkills,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                label: 'Providers',
                value: '$totalProviders',
                icon: Icons.people_outline_rounded,
                color: AppColors.secondary,
                onTap: onExploreSkills,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Open Needs',
                value: '$openRequests',
                icon: Icons.pending_actions_rounded,
                color: AppColors.warning,
                onTap: onOpenRequests,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                label: 'Resolved',
                value: '$completedRequests',
                icon: Icons.task_alt_rounded,
                color: AppColors.success,
                onTap: onOpenRequests,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Quick Actions',
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickActionChip(
                icon: Icons.add_circle_outline_rounded,
                label: 'Add Skill',
                onTap: onAddSkill,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionChip(
                icon: Icons.campaign_outlined,
                label: 'Requests',
                onTap: onOpenRequests,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent Skills',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: onExploreSkills,
              child: const Text('View all'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        recentSkillsSection,
      ],
    );

    return Scaffold(
      body: SafeArea(
        child: ResponsiveContainer(
          child: onRefresh != null
              ? RefreshIndicator(onRefresh: onRefresh!, child: content)
              : content,
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
