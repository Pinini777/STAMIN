import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stamin/core/theme/app_colors.dart';
import 'package:stamin/core/widgets/pixel_border.dart';
import 'package:stamin/core/services/retro_sound_service.dart';

/// Un botón estilo Pixel Art / Retro Gaming de 8-bit.
///
/// Características:
/// - Esquinas con pixel-notch (estilo panel RPG).
/// - Sombra dura desplazada (4px, sin blur).
/// - Soporte para degradados y colores sólidos.
/// - Fuente "Press Start 2P".
class PixelButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color color;
  final Gradient? gradient;
  final Color textColor;
  final IconData? icon;
  final Widget? iconWidget;
  final double fontSize;
  final double height;
  final bool isLoading;
  final double notchSize;

  const PixelButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.color = AppColors.primary,
    this.gradient,
    this.textColor = const Color(0xFF1A1A1A),
    this.icon,
    this.iconWidget,
    this.fontSize = 12,
    this.height = 56,
    this.isLoading = false,
    this.notchSize = 6,
  });

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final double offset = _isPressed ? 4.0 : 0.0;

    return GestureDetector(
      onTapDown: (_) {
        RetroSoundService().playButtonPress();
        setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            // Sombra dura con pixel-notch (Bottom Layer)
            if (!_isPressed)
              Positioned(
                top: 4,
                left: 4,
                right: 0,
                bottom: 0,
                child: ClipPath(
                  clipper: PixelNotchClipper(notchSize: widget.notchSize),
                  child: Container(color: Colors.black.withValues(alpha: 0.7)),
                ),
              ),

            // Botón Principal con pixel-notch (Top Layer)
            Positioned(
              top: offset,
              left: offset,
              right: _isPressed ? 0 : 4,
              bottom: _isPressed ? 0 : 4,
              child: CustomPaint(
                painter: PixelBorderPainter(
                  fillColor: widget.gradient == null ? widget.color : null,
                  gradient: widget.gradient,
                  borderColor: Colors.transparent,
                  borderWidth: 0,
                  notchSize: widget.notchSize,
                ),
                child: Center(
                  child:
                      widget.isLoading
                          ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: widget.textColor,
                              strokeWidth: 3,
                            ),
                          )
                          : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.iconWidget != null) ...[
                                widget.iconWidget!,
                                const SizedBox(width: 12),
                              ] else if (widget.icon != null) ...[
                                Icon(
                                  widget.icon,
                                  color: widget.textColor,
                                  size: widget.fontSize * 1.5,
                                ),
                                const SizedBox(width: 12),
                              ],
                              Text(
                                widget.text.toUpperCase(),
                                style: GoogleFonts.pressStart2p(
                                  color: widget.textColor,
                                  fontSize: widget.fontSize,
                                ),
                              ),
                            ],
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
