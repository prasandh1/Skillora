import 'package:material_ui/material_ui.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';
import '../../models/skill.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/confirm_dialog.dart';

class SkillDetailScreen extends StatelessWidget {
  const SkillDetailScreen({
    super.key,
    required this.skill,
    required this.isOwner,
    this.onEdit,
    this.onDelete,
    this.onCallProvider,
    this.onEmailProvider,
  });

  final Skill skill;
  final bool isOwner;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onCallProvider;
  final VoidCallback? onEmailProvider;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final canCall = skill.allowPhoneContact && skill.providerPhone.trim().isNotEmpty && onCallProvider != null;
    final canEmail = skill.allowEmailContact && skill.providerEmail.trim().isNotEmpty && onEmailProvider != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skill Details'),
        actions: [
          if (isOwner && onEdit != null)
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit skill',
            ),
          if (isOwner && onDelete != null)
            IconButton(
              onPressed: () async {
                final confirmed = await ConfirmDialog.show(
                  context,
                  title: 'Delete skill?',
                  message:
                      'Are you sure you want to permanently remove "${skill.name}" from the community directory?',
                  confirmLabel: 'Delete',
                  isDestructive: true,
                );
                if (confirmed) {
                  onDelete!();
                }
              },
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              tooltip: 'Delete skill',
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.pagePadding,
            12,
            AppConstants.pagePadding,
            28,
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: CategoryBadge(categoryName: skill.category),
            ),
            const SizedBox(height: 12),
            Text(
              skill.name,
              style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Posted ${DateFormatter.formatShortDate(skill.createdAt)}',
              style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About this skill',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      skill.description,
                      style: textTheme.bodyMedium?.copyWith(height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.workspace_premium_outlined,
                    label: 'Experience',
                    value: skill.experienceLabel,
                  ),
                  const Divider(height: 1),
                  _DetailRow(
                    icon: Icons.schedule_outlined,
                    label: 'Availability',
                    value: skill.availability,
                  ),
                  const Divider(height: 1),
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Location',
                    value: skill.location.isNotEmpty ? skill.location : 'Local community',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Provider',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.softLavender,
                          child: Text(
                            skill.providerName.isNotEmpty
                                ? skill.providerName[0].toUpperCase()
                                : 'P',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                skill.providerName,
                                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                isOwner ? 'Listed by you' : 'Verified community member',
                                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (!isOwner && (canCall || canEmail)) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          if (canCall)
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: onCallProvider,
                                icon: const Icon(Icons.phone_outlined, size: 18),
                                label: const Text('Call'),
                              ),
                            ),
                          if (canCall && canEmail) const SizedBox(width: 10),
                          if (canEmail)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: onEmailProvider,
                                icon: const Icon(Icons.email_outlined, size: 18),
                                label: const Text('Email'),
                              ),
                            ),
                        ],
                      ),
                    ] else if (!isOwner) ...[
                      const SizedBox(height: 12),
                      Text(
                        'This provider has chosen not to share direct contact details publicly.',
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
      subtitle: Text(
        value,
        style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
