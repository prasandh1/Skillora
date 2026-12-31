import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../models/practice_session.dart';
import '../models/skill.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.skills,
    required this.sessions,
  });

  final List<Skill> skills;
  final List<PracticeSession> sessions;

  String _formatTimestamp(DateTime dt) {
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-$month-$day  $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final minutesByCategory = <String, int>{};
    for (final skill in skills) {
      minutesByCategory.update(
        skill.category,
        (current) => current + skill.completedMinutes,
        ifAbsent: () => skill.completedMinutes,
      );
    }
    final totalMinutes = skills.fold<int>(0, (sum, s) => sum + s.completedMinutes);

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.pagePadding,
          8,
          AppConstants.pagePadding,
          24,
        ),
        children: [
          Text(
            'Time by category',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: minutesByCategory.isEmpty
                  ? Text(
                      'Add skills and log practice time to see your breakdown.',
                      style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    )
                  : Column(
                      children: minutesByCategory.entries.map((entry) {
                        final ratio = totalMinutes > 0 ? entry.value / totalMinutes : 0.0;
                        final color = AppColors.forCategory(entry.key);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    entry.key,
                                    style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    '${entry.value} min',
                                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: ratio.clamp(0.0, 1.0),
                                  minHeight: 8,
                                  backgroundColor: colors.surfaceContainerHighest,
                                  valueColor: AlwaysStoppedAnimation<Color>(color),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Recent sessions',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (sessions.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.history_rounded, size: 36, color: colors.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text(
                      'No sessions logged yet. Tap "+25m" on any skill to record one.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          else
            ...sessions.map(
              (session) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                      child: const Icon(Icons.timer_outlined, color: AppColors.primary),
                    ),
                    title: Text(
                      session.skillName,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(_formatTimestamp(session.timestamp)),
                    trailing: Text(
                      '+${session.minutes}m',
                      style: textTheme.titleSmall?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
