import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/services/retro_sound_service.dart';

/// Dialog de advertencia cuando el usuario intenta finalizar un DOMINIO
/// sin haber cerrado el area (lejos del punto de inicio).
class DomainWarningDialog extends StatelessWidget {
  final double distanceToStart;

  const DomainWarningDialog({
    super.key,
    required this.distanceToStart,
  });

  /// Muestra el dialog.
  /// Retorna `true` si el usuario decide terminar igual (como RECORRIDO),
  /// `false` si decide seguir caminando.
  static Future<bool> show(BuildContext context, {required double distanceToStart}) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (_) => DomainWarningDialog(distanceToStart: distanceToStart),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final distStr = distanceToStart.toStringAsFixed(0);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border.all(color: AppColors.secondary, width: 3),
          boxShadow: const [
            BoxShadow(color: Colors.black, offset: Offset(4, 4)),
            BoxShadow(color: AppColors.secondary, offset: Offset(-2, -2), blurRadius: 20),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icono de alerta
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.secondary,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),

            // Titulo
            Text(
              'DOMINIO',
              style: GoogleFonts.pressStart2p(
                fontSize: 14,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'NO CERRADO',
              style: GoogleFonts.pressStart2p(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 20),

            // Distancia info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.1),
                border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.near_me_rounded, color: AppColors.secondary, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'A ${distStr}m DEL INICIO',
                    style: GoogleFonts.pressStart2p(
                      fontSize: 9,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Mensaje
            Text(
              'Si finalizas ahora, la sesion se guardara como RECORRIDO normal y no se calculara el dominio.',
              textAlign: TextAlign.center,
              style: GoogleFonts.pressStart2p(
                fontSize: 7,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),

            // Boton: Seguir caminando
            SizedBox(
              width: double.infinity,
              child: Material(
                color: AppColors.success,
                child: InkWell(
                  onTap: () {
                    RetroSoundService().playButtonPress();
                    Navigator.of(context).pop(false);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'SEGUIR CAMINANDO',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.pressStart2p(
                        fontSize: 9,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Boton: Terminar igual
            SizedBox(
              width: double.infinity,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    RetroSoundService().playActionStop();
                    Navigator.of(context).pop(true);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.secondary.withValues(alpha: 0.5)),
                    ),
                    child: Text(
                      'TERMINAR IGUAL',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.pressStart2p(
                        fontSize: 9,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
