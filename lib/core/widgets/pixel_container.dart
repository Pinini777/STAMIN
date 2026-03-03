import 'package:flutter/material.dart';
import 'package:stamin/core/widgets/pixel_border.dart';

/// Contenedor con bordes pixelados estilo RPG.
///
/// Usa [PixelNotchClipper] para dar forma a las esquinas.
/// NO usa Border.all() ni BorderRadius — la identidad visual
/// viene de la muesca pixelada + sombra sólida offset.
class PixelContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double notchSize;
  final Color? backgroundColor;

  const PixelContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.notchSize = 4,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? Theme.of(context).colorScheme.surface;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shadowColor =
        isDark
            ? Colors.black.withValues(alpha: 0.4)
            : Colors.black.withValues(alpha: 0.08);

    return Padding(
      // Reserve space on right/bottom for the pixel shadow
      padding: const EdgeInsets.only(right: 3, bottom: 3),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Shadow layer (offset by 3px)
          Positioned(
            top: 3,
            left: 3,
            right: -3,
            bottom: -3,
            child: ClipPath(
              clipper: PixelNotchClipper(notchSize: notchSize),
              child: ColoredBox(color: shadowColor),
            ),
          ),
          // Main content layer
          ClipPath(
            clipper: PixelNotchClipper(notchSize: notchSize),
            child: Container(color: bgColor, padding: padding, child: child),
          ),
        ],
      ),
    );
  }
}
