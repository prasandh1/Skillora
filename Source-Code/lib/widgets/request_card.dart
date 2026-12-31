import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../models/community_request.dart';
import '../utils/date_formatter.dart';
import 'category_chip.dart';

class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.request,
    required this.isOwner,
    this.onStatusChanged,
    this.onDelete,
  });

  final CommunityRequest request;
  final bool isOwner;
  final ValueChanged<RequestStatus>? onStatusChanged;
  final VoidCallback? onDelete;

  static Color statusColor(RequestStatus status) {
    return switch (status) {
      RequestStatus.pending => AppColors.warning,
      RequestStatus.inProgress => AppColors.info,
      RequestStatus.completed => AppColors.success,
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final badgeColor = statusColor(request.status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CategoryBadge(categoryName: request.category, compact: true),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    request.status.label,
                    style: TextStyle(
                      color: badgeColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              request.title,
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              request.description,
              style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.person_outline_rounded, size: 15, color: colors.onSurfaceVariant),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${request.authorName} · ${request.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
                Text(
                  DateFormatter.formatRelative(request.createdAt),
                  style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
            if (isOwner && (onStatusChanged != null || onDelete != null)) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (onStatusChanged != null)
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: RequestStatus.values.map((status) {
                          return ChoiceChip(
                            label: Text(
                              status.label,
                              style: const TextStyle(fontSize: 11),
                            ),
                            selected: request.status == status,
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) => onStatusChanged!(status),
                          );
                        }).toList(),
                      ),
                    ),
                  if (onDelete != null)
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                      tooltip: 'Delete request',
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

extension RequestCardStyle on RequestCard {
  static double get borderRadius => AppConstants.cardRadius;
}
