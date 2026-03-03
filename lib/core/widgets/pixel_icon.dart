import 'package:flutter/material.dart';

/// Widget robusto para Iconos Pixel Art.
/// Permite usar un asset PNG con escalado "Nearest Neighbor" para mantener el look crisp.
/// Si el asset falla o no existe, hace fallback a un Icono Material estándar.
class PixelIcon extends StatelessWidget {
  final String assetName;
  final IconData? fallbackIcon;
  final double size;
  final Color? color;
  final bool forceFallback;

  const PixelIcon({
    super.key,
    required this.assetName,
    this.fallbackIcon,
    this.size = 24.0,
    this.color,
    this.forceFallback = false,
  });

  @override
  Widget build(BuildContext context) {
    if (forceFallback && fallbackIcon != null) {
      return Icon(fallbackIcon, size: size, color: color);
    }

    return Image.asset(
      'assets/pixel_icons/$assetName.png',
      width: size,
      height: size,
      color: color, // Aplica tinte si se provee
      filterQuality: FilterQuality.none, // CLAVE: Mantiene los pixeles duros
      errorBuilder: (context, error, stackTrace) {
        // Fallback seguro si el usuario aún no puso el archivo
        if (fallbackIcon != null) {
          return Icon(fallbackIcon, size: size, color: color);
        }
        // Placeholder transparente si no hay fallback
        return SizedBox(width: size, height: size);
      },
    );
  }
}
