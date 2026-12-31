import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';

class SkilloraLogo extends StatelessWidget {
  const SkilloraLogo({
    super.key,
    this.size = 72,
    this.light = false,
    this.showLabel = true,
  });

  final double size;
  final bool light;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final badgeDecoration = light
        ? BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          )
        : BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: badgeDecoration,
          alignment: Alignment.center,
          child: Icon(
            Icons.hub_rounded,
            size: size * 0.54,
            color: light ? AppColors.primary : AppColors.white,
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 14),
          Text(
            AppConstants.appName,
            style: TextStyle(
              fontSize: size * 0.4,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: light ? AppColors.white : AppColors.textPrimary,
            ),
          ),
        ],
      ],
    );
  }
}
