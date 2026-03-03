import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/theme/app_text_styles.dart';
import 'package:stamin/core/theme/theme_provider.dart';
import 'package:stamin/core/services/retro_sound_service.dart';
import 'package:stamin/core/widgets/pixel_container.dart';
import 'package:stamin/features/settings/presentation/providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final isSoundEnabled = ref.watch(soundEnabledProvider);
    final stepGoal = ref.watch(stepGoalProvider);

    return Scaffold(
      appBar: AppBar(title: Text('SETTINGS', style: AppTextStyles.pixel14)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionTitle('GAMING PREFS'),
          const SizedBox(height: 8),
          
          // MODO OSCURO
          PixelContainer(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      isDark ? Icons.dark_mode : Icons.light_mode,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Dark Mode',
                      style: AppTextStyles.pixel10,
                    ),
                  ],
                ),
                _ArcadeToggle(
                  value: isDark,
                  onChanged: () {
                    RetroSoundService().playButtonPress();
                    ref.read(themeModeProvider.notifier).toggle();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          
          // SONIDOS
          PixelContainer(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      isSoundEnabled ? Icons.volume_up : Icons.volume_off,
                      color: AppColors.secondary,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Retro Sounds',
                      style: AppTextStyles.pixel10,
                    ),
                  ],
                ),
                _ArcadeToggle(
                  value: isSoundEnabled,
                  onChanged: () {
                    RetroSoundService().playButtonPress();
                    ref.read(soundEnabledProvider.notifier).toggle();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          const _SectionTitle('MISSION GOAL'),
          const SizedBox(height: 8),

          // META DE PASOS
          PixelContainer(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.directions_walk,
                      color: AppColors.xpGold,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Daily Steps',
                      style: AppTextStyles.pixel10,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _ArcadeGoalSelector(
                  value: stepGoal,
                  onDecrease: () {
                    RetroSoundService().playButtonPress();
                    ref.read(stepGoalProvider.notifier).decrementGoal(1000);
                  },
                  onIncrease: () {
                    RetroSoundService().playButtonPress();
                    ref.read(stepGoalProvider.notifier).incrementGoal(1000);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const _SectionTitle('SYSTEM INFO'),
          const SizedBox(height: 8),
          PixelContainer(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'STAMIN',
                  style: AppTextStyles.pixel16.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'v0.1.0',
                  style: AppTextStyles.pixel10.copyWith(
                    color: AppColors.textDisabled,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Tu companero fitness RPG',
                  style: AppTextStyles.inter10.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: AppTextStyles.pixel10.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ArcadeToggle extends StatelessWidget {
  final bool value;
  final VoidCallback onChanged;

  const _ArcadeToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onChanged,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: value ? AppColors.success.withAlpha(40) : AppColors.surfaceVariant,
          border: Border.all(
            color: value ? AppColors.success : Theme.of(context).dividerColor,
            width: 2,
          ),
        ),
        child: Text(
          value ? 'ON' : 'OFF',
          style: AppTextStyles.pixel10.copyWith(
            color: value ? AppColors.success : AppColors.textDisabled,
          ),
        ),
      ),
    );
  }
}

class _ArcadeGoalSelector extends StatelessWidget {
  final int value;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _ArcadeGoalSelector({
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: value > 1000 ? onDecrease : null,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              border: Border.all(color: Theme.of(context).dividerColor, width: 2),
            ),
            child: Icon(
              Icons.arrow_left,
              color: value > 1000 ? AppColors.primary : AppColors.textDisabled,
              size: 24,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Container(
          width: 100,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Colors.black.withAlpha(50),
            border: Border.all(color: AppColors.primary, width: 2),
          ),
          child: Text(
            value.toString(),
            style: AppTextStyles.pixel14.copyWith(color: AppColors.xpGold),
          ),
        ),
        const SizedBox(width: 16),
        GestureDetector(
          onTap: value < 50000 ? onIncrease : null,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              border: Border.all(color: Theme.of(context).dividerColor, width: 2),
            ),
            child: Icon(
              Icons.arrow_right,
              color: value < 50000 ? AppColors.primary : AppColors.textDisabled,
              size: 24,
            ),
          ),
        ),
      ],
    );
  }
}
