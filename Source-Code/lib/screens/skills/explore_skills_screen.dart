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
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onSkillTap,
    required this.onAddSkill,
    this.onRefresh,
  });

  final List<Skill> skills;
  final String? currentUserId;
  final bool isLoading;
  final String? errorMessage;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<Skill> onSkillTap;
  final VoidCallback onAddSkill;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    Widget listContent;
    if (isLoading && skills.isEmpty) {
      listContent = const LoadingIndicator(message: 'Loading community skills...');
    } else if (skills.isEmpty) {
      listContent = EmptyStateView(
        icon: searchQuery.trim().isNotEmpty
            ? Icons.search_off_rounded
            : Icons.explore_off_outlined,
        title: searchQuery.trim().isNotEmpty ? 'No matching skills' : 'No skills listed yet',
        message: searchQuery.trim().isNotEmpty
            ? 'Try searching by a different skill name, category, provider, or area.'
            : 'Be the first neighbour to share a skill in the directory.',
        actionLabel: searchQuery.trim().isNotEmpty ? 'Clear search' : 'Add Skill',
        onAction: searchQuery.trim().isNotEmpty ? () => onSearchChanged('') : onAddSkill,
      );
    } else {
      final list = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppConstants.pagePadding,
          4,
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
      listContent =
          onRefresh != null ? RefreshIndicator(onRefresh: onRefresh!, child: list) : list;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Explore Skills')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.pagePadding,
                4,
                AppConstants.pagePadding,
                10,
              ),
              child: TextField(
                onChanged: onSearchChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search skill, category, provider, or area...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () => onSearchChanged(''),
                          icon: const Icon(Icons.clear_rounded),
                          tooltip: 'Clear search',
                        )
                      : null,
                ),
              ),
            ),
            Expanded(child: listContent),
          ],
        ),
      ),
    );
  }
}
