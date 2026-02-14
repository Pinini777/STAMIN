import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/widgets/pixel_button.dart';
import 'package:stamin/features/run_tracking/presentation/controllers/tracking_controller.dart';

class RunControls extends StatelessWidget {
  final TrackingState state;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onStop;

  const RunControls({
    super.key,
    required this.state,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final isPaused = state.status == TrackingStatus.paused;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Mensaje de estado
          Text(
            isPaused ? 'PAUSADO' : 'EN MARCHA',
            style: GoogleFonts.pressStart2p(
              fontSize: 12,
              color: isPaused ? AppColors.accentViolet : AppColors.primaryOrange,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 24),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Botón Principal: PAUSA / REANUDAR
              Expanded(
                child: PixelButton(
                  text: isPaused ? 'REANUDAR' : 'PAUSAR',
                  onPressed: isPaused ? onResume : onPause,
                  color: isPaused ? Colors.green : AppColors.primaryOrange,
                  textColor: Colors.white,
                  icon: isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  height: 64,
                ),
              ),

              // Botón Secundario: FINALIZAR (Solo visible en Pausa)
              if (isPaused) ...[
                const SizedBox(width: 16),
                Expanded(
                  child: PixelButton(
                    text: 'FINALIZAR',
                    onPressed: onStop,
                    color: const Color(0xFFFF512F), // Rojo intenso
                    textColor: Colors.white,
                    icon: Icons.stop_rounded,
                    height: 64,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
