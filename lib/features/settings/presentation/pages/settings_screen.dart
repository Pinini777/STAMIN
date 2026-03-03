import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/theme/app_text_styles.dart';
import 'package:stamin/core/theme/theme_provider.dart';
import 'package:stamin/core/services/retro_sound_service.dart';
import 'package:stamin/core/widgets/pixel_container.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: Text('SETTINGS', style: AppTextStyles.pixel14)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionTitle('APARIENCIA'),
          const SizedBox(height: 8),
          PixelContainer(
            child: Row(
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    isDark ? Icons.dark_mode : Icons.light_mode,
                    key: ValueKey(isDark),
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Modo oscuro',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                Switch.adaptive(
                  value: isDark,
                  activeColor: AppColors.primary,
                  onChanged: (_) {
                    RetroSoundService().playButtonPress();
                    ref.read(themeModeProvider.notifier).toggle();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('ACERCA DE'),
          const SizedBox(height: 8),
          PixelContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tu compañero fitness RPG',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
    return Text(
      title,
      style: AppTextStyles.pixel10.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
