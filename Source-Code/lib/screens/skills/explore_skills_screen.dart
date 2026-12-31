import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../models/skill.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/skill_card.dart';

class ExploreSkillsScreen extends StatelessWidget {
  const ExploreSkillsScreen({
    super.key,
    required this.skills,
    required this.currentUserId,
    required this.isLoading,
    this.errorMessage,
    required this.onSkillTap,
    required this.onAddSkill,
    this.onRefresh,
  });

  final List<Skill> skills;
  final String? currentUserId;
  final bool isLoading;
  final String? errorMessage;
  final ValueChanged<Skill> onSkillTap;
  final VoidCallback onAddSkill;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (isLoading && skills.isEmpty) {
      body = const LoadingIndicator(message: 'Loading community skills...');
    } else if (skills.isEmpty) {
      body = EmptyStateView(
        icon: Icons.explore_off_outlined,
        title: 'No skills listed yet',
        message: 'Be the first neighbour to share a skill in the directory.',
        actionLabel: 'Add Skill',
        onAction: onAddSkill,
      );
    } else {
      final list = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppConstants.pagePadding,
          12,
          AppConstants.pagePadding,
          28,
        ),
        itemCount: skills.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final skill = skills[index];
          return SkillCard(
            skill: skill,
            isOwner: skill.isOwnedBy(currentUserId),
            onTap: () => onSkillTap(skill),
          );
        },
      );
      body = onRefresh != null ? RefreshIndicator(onRefresh: onRefresh!, child: list) : list;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Explore Skills')),
      body: SafeArea(child: body),
    );
  }
}
