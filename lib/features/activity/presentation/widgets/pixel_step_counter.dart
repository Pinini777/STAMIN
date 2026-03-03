import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/theme/app_text_styles.dart';
import 'package:stamin/core/widgets/pixel_container.dart';
import 'package:stamin/features/activity/presentation/providers/activity_provider.dart';
import 'package:stamin/features/activity/presentation/widgets/pixel_human_silhouette.dart';

import 'package:stamin/features/settings/presentation/providers/settings_provider.dart';

class PixelStepCounter extends ConsumerWidget {
  const PixelStepCounter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stepsAsync = ref.watch(dailyStepsProvider);
    final goal = ref.watch(stepGoalProvider);
    final steps = stepsAsync.asData?.value ?? 0;
    final level = getActivityLevel(steps, targetGoal: goal);

    return PixelContainer(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Silueta Pixel Art dinámica (7×12 grid, ~4px por celda)
          PixelHumanSilhouette(level: level, size: 48),
          const SizedBox(width: 12),

          // Texto
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _getLevelLabel(level),
                style: AppTextStyles.pixel7.copyWith(
                  color: _getLevelColor(level).withValues(alpha: 0.7),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                stepsAsync.when(
                  data: (s) => _formatSteps(s),
                  loading: () => '...',
                  error: (_, __) => '---',
                ),
                style: AppTextStyles.pixel14.copyWith(
                  color: _getLevelColor(level),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getLevelLabel(StepActivityLevel level) {
    return switch (level) {
      StepActivityLevel.resting => 'RESTING',
      StepActivityLevel.active => 'ACTIVE',
      StepActivityLevel.onFire => 'ON FIRE!',
    };
  }

  Color _getLevelColor(StepActivityLevel level) {
    return switch (level) {
      StepActivityLevel.resting => const Color(0xFF6E6E73),
      StepActivityLevel.active => AppColors.primary,
      StepActivityLevel.onFire => AppColors.secondary,
    };
  }

  String _formatSteps(int steps) {
    if (steps >= 10000) {
      return '${(steps / 1000).toStringAsFixed(1)}K';
    }
    return '$steps';
  }
}
