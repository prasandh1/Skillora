import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';

class HeroBanner extends StatelessWidget {
  const HeroBanner({
    super.key,
    required this.totalMinutes,
    required this.overallProgressPercent,
    required this.onExploreSkills,
  });

  final int totalMinutes;
  final int overallProgressPercent;
  final VoidCallback onExploreSkills;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.heroRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'KEEP BUILDING MOMENTUM',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$overallProgressPercent% overall goal complete',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$totalMinutes total practice minutes logged on this device.',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (overallProgressPercent / 100).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onExploreSkills,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
            ),
            icon: const Icon(Icons.bolt_rounded),
            label: const Text('Log a session'),
          ),
        ],
      ),
    );
  }
}
