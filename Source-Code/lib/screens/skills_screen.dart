import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../models/skill.dart';
import '../widgets/add_skill_dialog.dart';
import '../widgets/skill_card.dart';

class SkillsScreen extends StatefulWidget {
  const SkillsScreen({
    super.key,
    required this.skills,
    required this.onAddSkill,
    required this.onDeleteSkill,
    required this.onLogSession,
  });

  final List<Skill> skills;
  final ValueChanged<Skill> onAddSkill;
  final ValueChanged<Skill> onDeleteSkill;
  final ValueChanged<Skill> onLogSession;

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  String _selectedCategory = 'All';

  Future<void> _openAddDialog() async {
    final skill = await showDialog<Skill>(
      context: context,
      builder: (_) => const AddSkillDialog(),
    );
    if (skill != null) {
      widget.onAddSkill(skill);
    }
  }

  Future<void> _confirmDelete(Skill skill) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete skill?'),
        content: Text('Remove "${skill.name}" from your skill list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete ?? false) {
      widget.onDeleteSkill(skill);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filterOptions = ['All', ...AppConstants.categories];
    final filteredSkills = _selectedCategory == 'All'
        ? widget.skills
        : widget.skills.where((s) => s.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Skills')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add skill'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.pagePadding),
              scrollDirection: Axis.horizontal,
              itemCount: filterOptions.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = filterOptions[index];
                final isSelected = _selectedCategory == category;
                return FilterChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedCategory = category),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filteredSkills.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _selectedCategory == 'All'
                            ? 'No skills yet. Tap "Add skill" to create one.'
                            : 'No skills in $_selectedCategory yet.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.pagePadding,
                      4,
                      AppConstants.pagePadding,
                      96,
                    ),
                    itemCount: filteredSkills.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final skill = filteredSkills[index];
                      return SkillCard(
                        skill: skill,
                        onLogSession: () => widget.onLogSession(skill),
                        onDelete: () => _confirmDelete(skill),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
