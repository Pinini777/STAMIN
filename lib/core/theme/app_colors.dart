import 'package:flutter/material.dart';

/// Paleta de colores de STAMIN.
///
/// Filosofía: "Solarpunk" — degradados de atardecer y cielo,
/// con modo oscuro profundo como base principal.
/// Evitamos neones saturados; buscamos calidez y claridad.
abstract final class AppColors {
  // --- Fondo (Dark Mode) ---
  /// Negro profundo para el fondo principal.
  static const Color backgroundDark = Color(0xFF0D0D0D);

  /// Gris muy oscuro para tarjetas/superficies elevadas.
  static const Color surfaceDark = Color(0xFF1A1A2E);

  /// Gris oscuro para elementos secundarios.
  static const Color surfaceVariant = Color(0xFF16213E);

  // --- Acentos Solarpunk ---
  /// Naranja atardecer cálido — color principal de acción.
  static const Color primaryOrange = Color(0xFFE94560);

  /// Violeta profundo — secundario, ligas y ranking.
  static const Color accentViolet = Color(0xFF7B2D8E);

  /// Turquesa cielo — para XP, progreso y health.
  static const Color accentTurquoise = Color(0xFF0F3460);

  /// Verde esmeralda — para éxito, completado, victorias.
  static const Color successGreen = Color(0xFF00C853);

  /// Amarillo cálido — para warnings, XP ganado.
  static const Color xpGold = Color(0xFFFFD700);

  // --- Clean Theme (Light) ---
  static const Color backgroundLight = Colors.white;
  static const Color surfaceLight = Colors.white;
  static const Color textDark = Color(0xFF1D1D1F); // Apple-style dark grey

  // --- Gradients ---
  static const LinearGradient sunsetGradient = LinearGradient(
    colors: [Color(0xFFE94560), Color(0xFF7B2D8E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Nuevo Gradiente "Adidas style": Naranja a Rosa.
  static const LinearGradient adidasGradient = LinearGradient(
    colors: [Color(0xFFFF512F), Color(0xFFDD2476)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // --- Texto ---
  /// Blanco puro (legacy dark mode).
  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFF9E9E9E);
  static const Color textDisabled = Color(0xFF616161);
}
