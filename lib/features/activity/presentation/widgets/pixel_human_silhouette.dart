import 'dart:math';
import 'package:flutter/material.dart';
import 'package:stamin/core/theme/app_colors.dart';

/// Estado visual del icono de pasos (Llama Pixelada).
enum StepActivityLevel {
  /// < 4000 pasos — Descansando (Llama azul/gris pequeña).
  resting,

  /// >= 4000 pasos — Activo (Llama naranja/roja media).
  active,

  /// >= 6000 pasos — Encendido (Llama enorme violeta/magenta/oro).
  onFire,
}

/// Determina el nivel de actividad según los pasos y el objetivo.
StepActivityLevel getActivityLevel(int steps, {int targetGoal = 6000}) {
  if (steps >= targetGoal) return StepActivityLevel.onFire;
  if (steps >= (targetGoal / 2)) return StepActivityLevel.active;
  return StepActivityLevel.resting;
}

/// Animación de Llama en Pixel Art puro — CustomPainter, sin assets.
/// Se adapta perfectamente a un diseño Fitness RPG ("Racha" o "Estamina" quemada).
class PixelHumanSilhouette extends StatefulWidget {
  final StepActivityLevel level;
  final double size;

  const PixelHumanSilhouette({super.key, required this.level, this.size = 48});

  @override
  State<PixelHumanSilhouette> createState() => _PixelHumanSilhouetteState();
}

class _PixelHumanSilhouetteState extends State<PixelHumanSilhouette>
    with TickerProviderStateMixin {
  late AnimationController _fireController;
  late AnimationController _bounceController;
  late Animation<double> _fireAnimation;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();

    // Loop continuo para darle "vida" a la llama
    _fireController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fireAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fireController, curve: Curves.easeInOut),
    );

    // Bounce al cambiar
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 0.95), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 40),
    ]).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeOut),
    );

    _fireController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant PixelHumanSilhouette oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.level != oldWidget.level) {
      _bounceController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _fireController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: Listenable.merge([_fireController, _bounceController]),
      builder: (context, _) {
        return Transform.scale(
          scale: _bounceAnimation.value,
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _DynamicFlamePainter(
              level: widget.level,
              flamePhase: _fireAnimation.value,
              isDark: isDark,
            ),
          ),
        );
      },
    );
  }
}

class _DynamicFlamePainter extends CustomPainter {
  final StepActivityLevel level;
  final double flamePhase;
  final bool isDark;

  final Paint _pixelPaint = Paint();
  final Paint _glowPaint = Paint();
  final _rng = Random(42);

  _DynamicFlamePainter({
    required this.level,
    required this.flamePhase,
    required this.isDark,
  });

  // 0 = vacío, 1 = Borde exterior, 2 = Capa media, 3 = Capa interior, 4 = Núcleo, 5 = Núcleo extremo
  // Matriz de 9x12 diseñada hermosamente
  static const _restingGrid = [
    [0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 1, 0, 0, 0, 0],
    [0, 0, 0, 1, 2, 1, 0, 0, 0],
    [0, 0, 1, 2, 3, 1, 1, 0, 0],
    [0, 0, 1, 2, 3, 2, 1, 0, 0],
    [0, 0, 0, 1, 2, 1, 1, 0, 0],
    [0, 0, 0, 0, 1, 1, 0, 0, 0],
  ];

  static const _activeGrid = [
    [0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 1, 0, 0, 0, 0],
    [0, 0, 0, 1, 2, 0, 0, 0, 0],
    [0, 0, 0, 1, 2, 1, 0, 0, 0],
    [0, 0, 1, 2, 3, 1, 0, 0, 0],
    [0, 1, 2, 3, 2, 1, 1, 0, 0],
    [0, 1, 2, 4, 3, 2, 1, 0, 0],
    [1, 2, 3, 4, 4, 3, 2, 1, 0],
    [1, 2, 3, 4, 3, 2, 1, 1, 0],
    [0, 1, 2, 3, 3, 2, 1, 0, 0],
    [0, 0, 1, 2, 2, 1, 0, 0, 0],
    [0, 0, 0, 1, 1, 1, 0, 0, 0],
  ];

  static const _onFireGrid = [
    [0, 0, 0, 1, 1, 0, 0, 0, 0],
    [0, 0, 1, 2, 2, 1, 0, 1, 0],
    [0, 0, 1, 2, 3, 2, 1, 2, 1],
    [0, 1, 2, 3, 4, 3, 2, 3, 1],
    [1, 2, 3, 4, 5, 4, 3, 2, 1],
    [1, 2, 4, 5, 5, 4, 3, 2, 1],
    [1, 3, 4, 5, 5, 4, 4, 3, 1],
    [1, 3, 4, 5, 5, 4, 3, 2, 1],
    [0, 1, 3, 4, 5, 4, 3, 1, 0],
    [0, 1, 2, 3, 4, 3, 2, 1, 0],
    [0, 0, 1, 2, 2, 2, 1, 0, 0],
    [0, 0, 0, 1, 1, 1, 0, 0, 0],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final grid = switch (level) {
      StepActivityLevel.resting => _restingGrid,
      StepActivityLevel.active => _activeGrid,
      StepActivityLevel.onFire => _onFireGrid,
    };

    final rows = grid.length;
    final cols = grid[0].length;

    final px = min(size.width / cols, size.height / rows);
    final offsetX = (size.width - (cols * px)) / 2;
    final offsetY = (size.height - (rows * px)) / 2;

    // Paletas de color por estado. El rojo a morado como pidió el user.
    // Resting: Grisáceo/Cyan apagado
    // Active: Rojo y Naranja
    // OnFire: Morado, Magenta, Dorado, Blanco
    Color c1, c2, c3, c4, c5;

    if (level == StepActivityLevel.resting) {
      c1 = isDark ? Colors.blueGrey[700]! : Colors.blueGrey[300]!;
      c2 = Colors.blueGrey[400]!;
      c3 = Colors.cyan[300]!;
      c4 = Colors.cyanAccent;
      c5 = Colors.white;
    } else if (level == StepActivityLevel.active) {
      c1 = const Color(0xFFC62828); // Rojo oscuro
      c2 = const Color(0xFFE53935); // Rojo vivo
      c3 = const Color(0xFFFF9800); // Naranja
      c4 = const Color(0xFFFFC107); // Amarillo
      c5 = Colors.white;
    } else {
      // On Fire
      c1 = const Color(0xFF4A148C); // Púrpura profundo
      c2 = AppColors.accent; // Violeta
      c3 = const Color(0xFFE91E63); // Magenta
      c4 = AppColors.xpGold; // Oro
      c5 = Colors.white; // Núcleo súper caliente
    }

    _rng.nextDouble(); // Reset seed sequence
    final rng = Random();

    // Glow solo en 'On Fire'
    if (level == StepActivityLevel.onFire) {
      final glowColor =
          Color.lerp(
            AppColors.accent.withValues(alpha: 0.2),
            AppColors.xpGold.withValues(alpha: 0.1),
            flamePhase,
          )!;
      final glowRect = Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: cols * px + 12,
        height: rows * px + 10,
      );
      canvas.drawRect(glowRect, _glowPaint..color = glowColor);
    }

    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        final value = grid[row][col];
        if (value == 0) continue;

        // Efecto llama: algunos píxeles en el borde o núcleo parpadean/se desplazan
        bool skipPixel = false;

        // Hacemos que la llama tenga un poco de entropía (partículas subiendo)
        int drawRow = row;
        if (value <= 2 && flamePhase > 0.5 && rng.nextDouble() > 0.8) {
          drawRow -= 1; // Un pixel del borde salta hacia arriba
          if (drawRow < 0) skipPixel = true;
        }

        if (skipPixel) continue;

        final rect = Rect.fromLTWH(
          offsetX + col * px,
          offsetY + drawRow * px,
          px,
          px,
        );

        Color pixelColor = Colors.transparent;
        switch (value) {
          case 1:
            pixelColor = c1;
            break;
          case 2:
            pixelColor = c2;
            break;
          case 3:
            pixelColor = c3;
            break;
          case 4:
            pixelColor = c4;
            break;
          case 5:
            pixelColor = c5;
            break;
        }

        // Animación de pulso para el centro
        if (value >= 3 && level != StepActivityLevel.resting) {
          pixelColor = Color.lerp(pixelColor, c5, flamePhase * 0.3)!;
        }

        canvas.drawRect(rect, _pixelPaint..color = pixelColor);
      }
    }
  }

  @override
  bool shouldRepaint(_DynamicFlamePainter oldDelegate) =>
      level != oldDelegate.level ||
      flamePhase != oldDelegate.flamePhase ||
      isDark != oldDelegate.isDark;
}
