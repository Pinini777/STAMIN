import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stamin/core/theme/app_colors.dart';

/// Un botón estilo Pixel Art / Retro Gaming de 8-bit.
///
/// Características:
/// - Bordes duros (Radius 0).
/// - Borde grueso (3px).
/// - Sombra dura desplazada (4px, sin blur).
/// - Fuente "Press Start 2P".
class PixelButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color color;
  final Color textColor;
  final IconData? icon;
  final double fontSize;
  final double height;
  final bool isLoading;

  const PixelButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.color = AppColors.primaryOrange,
    this.textColor = Colors.white,
    this.icon,
    this.fontSize = 12,
    this.height = 56,
    this.isLoading = false,
  });

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    // Cuando se presiona, la sombra desaparece y el botón se mueve.
    final double offset = _isPressed ? 4.0 : 0.0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: [
            // Sombra dura (Bottom Layer)
            if (!_isPressed)
              Positioned(
                top: 4,
                left: 4,
                right: 0,
                bottom: 0,
                child: Container(
                  color: Colors.black,
                ),
              ),
            
            // Botón Principal (Top Layer)
            Positioned(
              top: offset,
              left: offset,
              right: _isPressed ? 0 : 4,
              bottom: _isPressed ? 0 : 4,
              child: Container(
                decoration: BoxDecoration(
                  color: widget.color,
                  border: Border.all(color: Colors.black, width: 3),
                ),
                child: Center(
                  child: widget.isLoading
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
                            if (widget.icon != null) ...[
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
