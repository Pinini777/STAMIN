import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/widgets/pixel_button.dart';
import 'package:stamin/features/run_tracking/presentation/controllers/tracking_controller.dart';
import 'package:stamin/core/services/retro_sound_service.dart';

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
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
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
              color: isPaused ? AppColors.secondary : AppColors.primary,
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
                  onPressed: () {
                    if (isPaused) {
                      RetroSoundService().playActionStart();
                      onResume();
                    } else {
                      RetroSoundService().playActionStop();
                      onPause();
                    }
                  },
                  color: isPaused ? AppColors.success : AppColors.primary,
                  textColor: Colors.white,
                  icon:
                      isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  height: 64,
                ),
              ),

              // Botón Secundario: FINALIZAR (Solo visible en Pausa)
              if (isPaused) ...[
                const SizedBox(width: 16),
                Expanded(
                  child: PixelButton(
                    text: 'FINALIZAR',
                    onPressed: () {
                      RetroSoundService().playSuccess();
                      onStop();
                    },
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
