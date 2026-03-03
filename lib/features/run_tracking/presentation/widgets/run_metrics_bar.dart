import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/theme/theme_extensions.dart';
import 'package:stamin/features/run_tracking/presentation/controllers/tracking_controller.dart';

/// Barra de métricas flotante — Design v2.0 "Dark Glass Retro".
///
/// Panel Glassmorphism oscuro con blur real sobre el mapa.
/// Tipografía Inter Black para máxima legibilidad en movimiento.
/// Labels en Press Start 2P (identidad retro).
/// El metric PACE se resalta en Cyan Neón cuando está activo.
class RunMetricsBar extends StatelessWidget {
  final TrackingState state;

  const RunMetricsBar({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isPaused = state.status == TrackingStatus.paused;

    return ClipRRect(
      borderRadius: BorderRadius.zero,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: context.glassColor,
            borderRadius: BorderRadius.zero,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Badge de modo
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: state.isDominio
                      ? AppColors.accent.withValues(alpha: 0.2)
                      : AppColors.success.withValues(alpha: 0.2),
                  border: Border.all(
                    color: state.isDominio
                        ? AppColors.accent.withValues(alpha: 0.5)
                        : AppColors.success.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      state.isDominio ? Icons.shield_rounded : Icons.route_rounded,
                      color: state.isDominio ? AppColors.accent : AppColors.success,
                      size: 12,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      state.sessionMode,
                      style: GoogleFonts.pressStart2p(
                        fontSize: 7,
                        color: state.isDominio ? AppColors.accent : AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Metricas
              IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _MetricItem(
                      label: 'DIST',
                      value: state.distanceFormatted,
                      unit: 'KM',
                      accentColor: Theme.of(context).colorScheme.onSurface,
                      isLarge: true,
                    ),
                    _VerticalDivider(),
                    _MetricItem(
                      label: 'TIEMPO',
                      value: state.timeFormatted,
                      unit: '',
                      accentColor:
                          isPaused
                              ? AppColors.secondary
                              : Theme.of(context).colorScheme.onSurface,
                      isLarge: true,
                    ),
                    _VerticalDivider(),
                    _MetricItem(
                      label: 'RITMO',
                      value: state.paceFormatted,
                      unit: '/KM',
                      accentColor: AppColors.accent,
                      isLarge: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      color: context.glassBorderColor,
      margin: const EdgeInsets.symmetric(vertical: 4),
    );
  }
}

/// Ítem individual de métrica — legible a golpe de vista mientras se corre.
class _MetricItem extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color accentColor;
  final bool isLarge; // Distancia y Tiempo son más grandes

  const _MetricItem({
    required this.label,
    required this.value,
    required this.unit,
    required this.accentColor,
    required this.isLarge,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Label retro (Press Start 2P)
          Text(
            label,
            style: GoogleFonts.pressStart2p(
              fontSize: 7,
              color: AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          // Valor numérico — Inter Black, enorme, legible en movimiento
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: isLarge ? 32 : 24,
              fontWeight: FontWeight.w900,
              color: accentColor,
              letterSpacing: -1.0,
              height: 1.0,
            ),
          ),
          if (unit.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              unit,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
