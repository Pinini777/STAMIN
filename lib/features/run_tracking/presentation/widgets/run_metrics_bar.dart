import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/features/run_tracking/presentation/controllers/tracking_controller.dart';

/// Barra de métricas que se muestra encima del mapa durante el tracking.
///
/// Muestra distancia, tiempo y ritmo en tiempo real
/// con tipografía monoespaciada para lectura rápida.
class RunMetricsBar extends StatelessWidget {
  /// Estado actual del tracking.
  final TrackingState state;

  /// Crea la barra de métricas.
  const RunMetricsBar({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _MetricItem(
            label: 'DISTANCE',
            value: state.distanceFormatted,
            unit: 'km',
          ),
          _divider(),
          _MetricItem(
            label: 'TIME',
            value: state.timeFormatted,
            unit: '',
          ),
          _divider(),
          _MetricItem(
            label: 'PACE',
            value: state.paceFormatted,
            unit: 'min/km',
          ),
        ],
      ),
    );
  }

  /// Separador vertical sutil.
  Widget _divider() {
    return Container(
      width: 1,
      height: 40,
      color: Colors.grey[200],
    );
  }
}

/// Ítem individual de métrica con label, valor grande y unidad.
class _MetricItem extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _MetricItem({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label superior (DIST, TIEMPO, RITMO).
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        // Valor numérico grande.
        Text(
          value,
          style: GoogleFonts.pressStart2p( 
            fontSize: 20, // Adjusted for pixel font width
            color: AppColors.textDark,
            letterSpacing: -1.0,
          ),
        ),
         if (unit.isNotEmpty) 
          Text(
            unit,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
      ],
    );
  }
}
