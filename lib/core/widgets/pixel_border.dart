import 'package:flutter/material.dart';

/// Clipper que genera un path con muescas pixeladas en las esquinas.
///
/// Cada esquina tiene un "notch" cuadrado recortado, dando la apariencia
/// de un panel de RPG / interfaz de 8-bit.
class PixelNotchClipper extends CustomClipper<Path> {
  final double notchSize;

  const PixelNotchClipper({this.notchSize = 6});

  @override
  Path getClip(Size size) {
    final n = notchSize;
    final w = size.width;
    final h = size.height;

    return Path()
      // Top-left notch
      ..moveTo(n, 0)
      ..lineTo(w - n, 0) // Top edge
      // Top-right notch
      ..lineTo(w - n, 0)
      ..lineTo(w, n)
      ..lineTo(w, h - n) // Right edge
      // Bottom-right notch
      ..lineTo(w, h - n)
      ..lineTo(w - n, h)
      ..lineTo(n, h) // Bottom edge
      // Bottom-left notch
      ..lineTo(n, h)
      ..lineTo(0, h - n)
      ..lineTo(0, n) // Left edge
      // Close back to top-left
      ..lineTo(n, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant PixelNotchClipper oldClipper) =>
      notchSize != oldClipper.notchSize;
}

/// Painter que dibuja el relleno (color sólido o gradiente) y un borde
/// opcional siguiendo la misma geometría de [PixelNotchClipper].
class PixelBorderPainter extends CustomPainter {
  final Color? fillColor;
  final Gradient? gradient;
  final Color borderColor;
  final double borderWidth;
  final double notchSize;

  const PixelBorderPainter({
    this.fillColor,
    this.gradient,
    this.borderColor = Colors.transparent,
    this.borderWidth = 0,
    this.notchSize = 6,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final n = notchSize;
    final w = size.width;
    final h = size.height;

    final path =
        Path()
          ..moveTo(n, 0)
          ..lineTo(w - n, 0)
          ..lineTo(w, n)
          ..lineTo(w, h - n)
          ..lineTo(w - n, h)
          ..lineTo(n, h)
          ..lineTo(0, h - n)
          ..lineTo(0, n)
          ..close();

    // Fill
    final fillPaint = Paint()..style = PaintingStyle.fill;
    if (gradient != null) {
      fillPaint.shader = gradient!.createShader(Rect.fromLTWH(0, 0, w, h));
    } else if (fillColor != null) {
      fillPaint.color = fillColor!;
    }
    canvas.drawPath(path, fillPaint);

    // Border
    if (borderWidth > 0 && borderColor != Colors.transparent) {
      final borderPaint =
          Paint()
            ..style = PaintingStyle.stroke
            ..color = borderColor
            ..strokeWidth = borderWidth;
      canvas.drawPath(path, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant PixelBorderPainter oldDelegate) =>
      fillColor != oldDelegate.fillColor ||
      gradient != oldDelegate.gradient ||
      borderColor != oldDelegate.borderColor ||
      borderWidth != oldDelegate.borderWidth ||
      notchSize != oldDelegate.notchSize;
}
