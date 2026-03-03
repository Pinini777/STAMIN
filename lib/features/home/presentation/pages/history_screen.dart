import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/theme/app_text_styles.dart';
import 'package:stamin/core/widgets/pixel_container.dart';
import 'package:stamin/core/widgets/pixel_icon.dart';
import 'package:stamin/features/run_tracking/domain/entities/run_session.dart';
import 'package:stamin/features/run_tracking/presentation/providers/tracking_providers.dart';

// ─────────────────────────────────────────────────────────────
// Historial de Sesiones — Diseño con personalidad por actividad
// ─────────────────────────────────────────────────────────────

/// Pantalla de historial de sesiones completadas.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(sessionsListProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('QUEST LOG', style: AppTextStyles.pixel13),
        centerTitle: true,
        elevation: 0,
      ),
      body: sessionsAsync.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return _EmptyState(isDark: isDark);
          }

          // Calcular resumen global
          final totalKm = sessions.fold<double>(
            0,
            (sum, s) => sum + s.totalDistanceMeters / 1000,
          );
          final totalXp = sessions.fold<int>(0, (sum, s) => sum + s.xpEarned);
          final totalTime = sessions.fold<int>(
            0,
            (sum, s) => sum + s.elapsedSeconds,
          );

          return CustomScrollView(
            slivers: [
              // ── Resumen global ─────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: PixelContainer(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _SummaryStat(
                          label: 'SESIONES',
                          value: '${sessions.length}',
                          color: AppColors.primary,
                        ),
                        _SummaryStat(
                          label: 'KM',
                          value: totalKm.toStringAsFixed(1),
                          color: AppColors.success,
                        ),
                        _SummaryStat(
                          label: 'HORAS',
                          value: (totalTime / 3600).toStringAsFixed(1),
                          color: AppColors.secondary,
                        ),
                        _SummaryStat(
                          label: 'XP',
                          value: '$totalXp',
                          color: AppColors.xpGold,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Lista de sesiones con animación staggered ──
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final session = sessions[index];
                    return _AnimatedSessionCard(
                      session: session,
                      index: index,
                      isDark: isDark,
                    );
                  }, childCount: sessions.length),
                ),
              ),
            ],
          );
        },
        loading:
            () => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
        error:
            (err, stack) => Center(
              child: Text(
                'Error: $err',
                style: const TextStyle(color: Colors.red),
              ),
            ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// RESUMEN STAT
// ═══════════════════════════════════════════════════════════════

class _SummaryStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: AppTextStyles.pixel12.copyWith(color: color)),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppTextStyles.pixel6.copyWith(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// EMPTY STATE
// ═══════════════════════════════════════════════════════════════

class _EmptyState extends StatelessWidget {
  final bool isDark;
  const _EmptyState({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PixelIcon(
              assetName: 'history',
              size: 48,
              color:
                  isDark
                      ? AppColors.textDisabledDark
                      : AppColors.textDisabledLight,
            ),
            const SizedBox(height: 24),
            Text(
              'NO QUESTS YET',
              style: AppTextStyles.pixel12.copyWith(
                color:
                    isDark
                        ? AppColors.textDisabledDark
                        : AppColors.textDisabledLight,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Sal a explorar para completar\ntu primera misión',
              textAlign: TextAlign.center,
              style: AppTextStyles.inter14.copyWith(
                color:
                    isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// STAGGERED ANIMATION WRAPPER
// ═══════════════════════════════════════════════════════════════

class _AnimatedSessionCard extends StatefulWidget {
  final RunSession session;
  final int index;
  final bool isDark;

  const _AnimatedSessionCard({
    required this.session,
    required this.index,
    required this.isDark,
  });

  @override
  State<_AnimatedSessionCard> createState() => _AnimatedSessionCardState();
}

class _AnimatedSessionCardState extends State<_AnimatedSessionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    final delay = (widget.index * 60).clamp(0, 300);
    final curved = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(curved);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(curved);

    Future.delayed(Duration(milliseconds: delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: _SessionCard(session: widget.session, isDark: widget.isDark),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// SESSION CARD — Personalidad por actividad
// ═══════════════════════════════════════════════════════════════

/// Datos visuales por tipo de actividad.
class _ActivityVisuals {
  final Color accentColor;
  final String iconAsset;
  final String title;
  final IconData fallback;

  const _ActivityVisuals({
    required this.accentColor,
    required this.iconAsset,
    required this.title,
    required this.fallback,
  });

  static _ActivityVisuals fromType(String type) {
    return switch (type.toUpperCase()) {
      'WALK' => const _ActivityVisuals(
        accentColor: AppColors.primary, // Amarillo arcade
        iconAsset: 'walk',
        title: 'WALKER',
        fallback: Icons.directions_walk,
      ),
      'BIKE' || 'CYCLE' => const _ActivityVisuals(
        accentColor: AppColors.accent, // Violeta power
        iconAsset: 'bike',
        title: 'BIKER',
        fallback: Icons.directions_bike,
      ),
      _ => const _ActivityVisuals(
        accentColor: AppColors.secondary, // Carmesí arcade
        iconAsset: 'run',
        title: 'RUNNER',
        fallback: Icons.directions_run,
      ),
    };
  }
}

class _SessionCard extends StatelessWidget {
  final RunSession session;
  final bool isDark;

  const _SessionCard({required this.session, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final vis = _ActivityVisuals.fromType(session.activityType);
    final surfaceColor = Theme.of(context).colorScheme.surface;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PixelContainer(
        padding: EdgeInsets.zero,
        backgroundColor: surfaceColor,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Acento lateral de color ────────────────
              Container(width: 4, color: vis.accentColor),

              // ── Icono de actividad ─────────────────────
              Container(
                width: 56,
                alignment: Alignment.center,
                color: vis.accentColor.withValues(alpha: isDark ? 0.15 : 0.08),
                child: PixelIcon(
                  assetName: vis.iconAsset,
                  fallbackIcon: vis.fallback,
                  size: 28,
                  color: vis.accentColor,
                ),
              ),

              // ── Contenido principal ────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Fila superior: badge + fecha
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: ShapeDecoration(
                              color: vis.accentColor,
                              shape: const BeveledRectangleBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(2),
                                ),
                              ),
                            ),
                            child: Text(
                              vis.title,
                              style: AppTextStyles.pixel6.copyWith(
                                color:
                                    vis.accentColor == AppColors.primary
                                        ? Colors.black
                                        : Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _formatDate(session.startTime),
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color:
                                    isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Fila de métricas principales
                      Row(
                        children: [
                          _MetricChip(
                            icon: Icons.straighten,
                            value: '${session.distanceFormatted} km',
                            color: vis.accentColor,
                          ),
                          const SizedBox(width: 10),
                          _MetricChip(
                            icon: Icons.timer_outlined,
                            value: session.timeFormatted,
                            color: vis.accentColor,
                          ),
                          const SizedBox(width: 10),
                          // Stat especial por tipo
                          _buildSpecialStat(session, vis),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ── XP Column ──────────────────────────────
              Container(
                width: 64,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '+${session.xpEarned}',
                      style: AppTextStyles.pixel10.copyWith(
                        color: AppColors.xpGold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'XP',
                      style: AppTextStyles.pixel7.copyWith(
                        color: AppColors.xpGold.withValues(alpha: 0.6),
                      ),
                    ),
                    if (session.areaSqM > 0) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${session.areaSqM.round()} m²',
                        style: AppTextStyles.inter10w600.copyWith(
                          fontSize: 9,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Stat especial basado en el tipo de actividad:
  /// Runner → ritmo, Biker → velocidad, Walker → calorías aprox.
  Widget _buildSpecialStat(RunSession s, _ActivityVisuals vis) {
    final type = s.activityType.toUpperCase();
    if (type == 'WALK') {
      // Pasos estimados (~1300 pasos/km)
      final steps = (s.totalDistanceMeters / 1000 * 1300).round();
      return _MetricChip(
        icon: Icons.do_not_step,
        value: '$steps',
        color: vis.accentColor,
      );
    } else if (type == 'BIKE' || type == 'CYCLE') {
      return _MetricChip(
        icon: Icons.speed,
        value: '${s.avgSpeedKmh.toStringAsFixed(1)} km/h',
        color: vis.accentColor,
      );
    } else {
      // Runner → ritmo
      return _MetricChip(
        icon: Icons.speed,
        value: '${s.paceFormatted} /km',
        color: vis.accentColor,
      );
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'ENE',
      'FEB',
      'MAR',
      'ABR',
      'MAY',
      'JUN',
      'JUL',
      'AGO',
      'SEP',
      'OCT',
      'NOV',
      'DIC',
    ];
    final month = months[date.month - 1];
    return '${date.day} $month ${date.year} · '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}

// ═══════════════════════════════════════════════════════════════
// METRIC CHIP — mini stat con icono
// ═══════════════════════════════════════════════════════════════

class _MetricChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _MetricChip({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color.withValues(alpha: 0.7)),
        const SizedBox(width: 3),
        Text(
          value,
          style: GoogleFonts.robotoMono(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
