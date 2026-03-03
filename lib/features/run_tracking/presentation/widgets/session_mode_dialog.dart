import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/services/retro_sound_service.dart';
import 'package:stamin/core/widgets/pixel_icon.dart';

/// Modal de seleccion de modo de sesion.
/// Aparece al presionar PLAY, permitiendo elegir entre RECORRIDO y DOMINIO.
class SessionModeDialog extends StatelessWidget {
  const SessionModeDialog({super.key});

  /// Muestra el dialog y retorna el modo seleccionado ('RECORRIDO' | 'DOMINIO'),
  /// o null si se cierra sin elegir.
  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.75),
      builder: (_) => const SessionModeDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: AppColors.accent, width: 4),
          boxShadow: const [
            BoxShadow(color: AppColors.primary, offset: Offset(6, 6)), // Sombra solida amarilla (retro 3D)
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Titulo
            Text(
              'ELIGE TU',
              style: GoogleFonts.pressStart2p(
                fontSize: 16,
                color: textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'MISION',
              style: GoogleFonts.pressStart2p(
                fontSize: 22,
                color: AppColors.accent, // Titulo violeta
              ),
            ),
            const SizedBox(height: 32),

            Row(
              children: [
                // Opcion RECORRIDO
                Expanded(
                  child: _ModeOptionCard(
                    iconAsset: 'path',
                    fallbackIcon: Icons.route_rounded,
                    title: 'RECORRIDO',
                    subtitle: 'Registra tu ruta',
                    color: AppColors.success,
                    onTap: () {
                      RetroSoundService().playMenuSelect();
                      Navigator.of(context).pop('RECORRIDO');
                    },
                  ),
                ),

                const SizedBox(width: 16),

                // Opcion DOMINIO
                Expanded(
                  child: _ModeOptionCard(
                    iconAsset: 'shield',
                    fallbackIcon: Icons.shield_rounded,
                    title: 'DOMINIO',
                    subtitle: 'Conquista\nterritorio', // Multiline para que encaje mejor
                    color: AppColors.accent,
                    onTap: () {
                      RetroSoundService().playMenuSelect();
                      // Mostrar info de dominio antes de confirmar
                      _showDominioInfo(context);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDominioInfo(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 380),
          decoration: BoxDecoration(
            color: bgColor,
            border: Border.all(color: AppColors.accent, width: 4),
            boxShadow: const [
              BoxShadow(color: AppColors.primary, offset: Offset(6, 6)),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: AppColors.accent, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    'DIRECTRICES',
                    style: GoogleFonts.pressStart2p(
                      fontSize: 14,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _InfoLine(
                icon: Icons.my_location_rounded,
                text: 'Debes volver al punto de inicio para cerrar el dominio.',
              ),
              const SizedBox(height: 10),
              _InfoLine(
                icon: Icons.near_me_rounded,
                text: 'A menos de 10m del inicio podras finalizar exitosamente.',
              ),
              const SizedBox(height: 10),
              _InfoLine(
                icon: Icons.warning_amber_rounded,
                text: 'Si no cierras el area, se guardara como recorrido normal.',
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: Material(
                  color: AppColors.accent,
                  child: InkWell(
                    onTap: () {
                      RetroSoundService().playActionStart();
                      // Cerrar info dialog
                      Navigator.of(ctx).pop();
                      // Cerrar mode dialog con DOMINIO
                      Navigator.of(context).pop('DOMINIO');
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        'COMENZAR DOMINIO',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.pressStart2p(
                          fontSize: 11,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tarjeta de opcion de modo.
class _ModeOptionCard extends StatelessWidget {
  final String iconAsset;
  final IconData fallbackIcon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ModeOptionCard({
    required this.iconAsset,
    required this.fallbackIcon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitleColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            border: Border.all(color: color, width: 2),
            boxShadow: const [
              BoxShadow(color: Colors.black, offset: Offset(4, 4)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelIcon(
                assetName: iconAsset,
                fallbackIcon: fallbackIcon,
                size: 56, // Icono mucho mas grande y protagonista
                color: color,
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: GoogleFonts.pressStart2p(
                  fontSize: 14,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                style: GoogleFonts.pressStart2p(
                  fontSize: 9,
                  color: subtitleColor,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Linea informativa con icono en la pantalla de directrices.
class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.xpGold, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.pressStart2p(
              fontSize: 9, // Texto mas grande en directrices
              color: textColor,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}
