import 'package:material_ui/material_ui.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../constants/skill_categories.dart';
import '../../models/skill.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/error_state_view.dart';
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
    required this.selectedCategory,
    required this.selectedAvailability,
    required this.locationFilter,
    required this.availableLocations,
    required this.onSearchChanged,
    required this.onCategoryChanged,
    required this.onAvailabilityChanged,
    required this.onLocationChanged,
    required this.onClearFilters,
    required this.onSkillTap,
    required this.onAddSkill,
    this.onRefresh,
  });

  final List<Skill> skills;
  final String? currentUserId;
  final bool isLoading;
  final String? errorMessage;
  final String searchQuery;
  final String selectedCategory;
  final String selectedAvailability;
  final String locationFilter;
  final List<String> availableLocations;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onAvailabilityChanged;
  final ValueChanged<String> onLocationChanged;
  final VoidCallback onClearFilters;
  final ValueChanged<Skill> onSkillTap;
  final VoidCallback onAddSkill;
  final Future<void> Function()? onRefresh;

  bool get _hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      selectedCategory != 'All' ||
      selectedAvailability != 'All' ||
      locationFilter.trim().isNotEmpty;

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Filter Skills',
                      style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        onClearFilters();
                        Navigator.of(sheetContext).pop();
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Availability',
                  style: Theme.of(sheetContext).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ['All', ...AppConstants.availabilityOptions].map((option) {
                    return ChoiceChip(
                      label: Text(option),
                      selected: selectedAvailability == option,
                      onSelected: (_) {
                        onAvailabilityChanged(option);
                        Navigator.of(sheetContext).pop();
                      },
                    );
                  }).toList(),
                ),
                if (availableLocations.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    'Neighbourhood / Area',
                    style: Theme.of(sheetContext).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['', ...availableLocations].map((location) {
                      final label = location.isEmpty ? 'All areas' : location;
                      return ChoiceChip(
                        label: Text(label),
                        selected: locationFilter == location,
                        onSelected: (_) {
                          onLocationChanged(location);
                          Navigator.of(sheetContext).pop();
                        },
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryItems = ['All', ...SkillCategories.names];

    Widget listContent;
    if (isLoading && skills.isEmpty) {
      listContent = const LoadingIndicator(message: 'Loading community skills...');
    } else if (errorMessage != null && skills.isEmpty) {
      listContent = ErrorStateView(
        message: errorMessage!,
        onRetry: onRefresh != null ? () => onRefresh!() : null,
      );
    } else if (skills.isEmpty) {
      listContent = EmptyStateView(
        icon: _hasActiveFilters ? Icons.filter_list_off_rounded : Icons.explore_off_outlined,
        title: _hasActiveFilters ? 'No matching skills' : 'No skills listed yet',
        message: _hasActiveFilters
            ? 'Adjust your search or filters to see more community skills.'
            : 'Be the first neighbour to share a skill in the directory.',
        actionLabel: _hasActiveFilters ? 'Clear filters' : 'Add Skill',
        onAction: _hasActiveFilters ? onClearFilters : onAddSkill,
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
      appBar: AppBar(
        title: const Text('Explore Skills'),
        actions: [
          IconButton(
            onPressed: () => _showFilterSheet(context),
            icon: Badge(
              isLabelVisible: selectedAvailability != 'All' || locationFilter.trim().isNotEmpty,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.tune_rounded),
            ),
            tooltip: 'Filter skills',
          ),
        ],
      ),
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
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppConstants.pagePadding),
                scrollDirection: Axis.horizontal,
                itemCount: categoryItems.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final name = categoryItems[index];
                  return CategoryFilterChip(
                    label: name,
                    selected: selectedCategory == name,
                    onSelected: (_) => onCategoryChanged(name),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: listContent),
          ],
        ),
      ),
    );
  }
}
