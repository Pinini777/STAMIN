import 'package:flutter/material.dart';

/// Paleta de colores de STAMIN — "Arcade Quest".
///
/// Amarillo arcade como identidad principal. Deep Navy para modo oscuro.
/// Fusión retro-moderna: vibrante sin ser neón, cálido sin ser genérico.
abstract final class AppColors {
  // ═══════════════════════════════════════════════════
  // BRAND IDENTITY
  // ═══════════════════════════════════════════════════

  /// Amarillo Arcade — color de marca principal.
  /// Evoca marquesinas de arcade, monedas, power-ups.
  static const Color primary = Color(0xFFFFCA28);

  /// Carmesí Arcade — urgencia, pausa, detener.
  static const Color secondary = Color(0xFFE63946);

  /// Violeta Power — XP, niveles, logros, gamificación.
  static const Color accent = Color(0xFF7B2FBE);

  /// Verde Victoria — éxito, completado, reanudar.
  static const Color success = Color(0xFF2ECC71);

  /// Dorado XP — barras de experiencia, medallas.
  static const Color xpGold = Color(0xFFFFD700);

  // ═══════════════════════════════════════════════════
  // LIGHT MODE (Default)
  // ═══════════════════════════════════════════════════

  /// Off-white cálido — fondo general (no estéril).
  static const Color backgroundLight = Color(0xFFFAFAF8);

  /// Blanco puro — tarjetas, contenedores.
  static const Color surfaceLight = Color(0xFFFFFFFF);

  /// Tintado cálido — inputs, chips no seleccionados.
  static const Color surfaceVariantLight = Color(0xFFF2F0EC);

  /// Negro Apple — texto principal.
  static const Color textPrimaryLight = Color(0xFF1D1D1F);

  /// Gris medio — etiquetas secundarias.
  static const Color textSecondaryLight = Color(0xFF6E6E73);

  /// Gris claro — placeholders, iconos inactivos.
  static const Color textDisabledLight = Color(0xFFAEAEB2);

  /// Separadores light.
  static const Color dividerLight = Color(0xFFE5E5EA);

  // ═══════════════════════════════════════════════════
  // DARK MODE (Arcane Purple — complementario violeta)
  // ═══════════════════════════════════════════════════

  /// Obsidian Violet — fondo principal oscuro profundo.
  static const Color backgroundDark = Color(0xFF110B1F);

  /// Nebula Purple — tarjetas, contenedores elevados.
  static const Color surfaceDark = Color(0xFF1E1235);

  /// Dim Amethyst — inputs, chips no seleccionados.
  static const Color surfaceVariantDark = Color(0xFF2A1B4D);

  /// Arcade Yellow — texto principal (máximo contraste sobre púrpura).
  static const Color textPrimaryDark = Color(0xFFFFCA28);

  /// Muted Gold — etiquetas secundarias.
  static const Color textSecondaryDark = Color(0xFFC4A265);

  /// Dusty Lavender — placeholders, iconos inactivos.
  static const Color textDisabledDark = Color(0xFF4A3B6B);

  /// Separadores dark violeta.
  static const Color dividerDark = Color(0xFF2E1F50);

  // ═══════════════════════════════════════════════════
  // LEGACY ALIASES (compatibilidad con código existente)
  // ═══════════════════════════════════════════════════

  static const Color primaryOrange = primary;
  static const Color accentViolet = accent;
  static const Color accentTurquoise = Color(0xFF0F3460);
  static const Color successGreen = success;
  static const Color surfaceVariant = surfaceVariantLight;
  static const Color textDark = textPrimaryLight;
  static const Color textPrimary = textPrimaryLight;
  static const Color textSecondary = textSecondaryLight;
  static const Color textDisabled = textDisabledLight;

  // ═══════════════════════════════════════════════════
  // GRADIENTS
  // ═══════════════════════════════════════════════════

  /// Quest Gradient: Amarillo → Violeta (CTA principal, épico).
  static const LinearGradient questGradient = LinearGradient(
    colors: [Color(0xFFFFCA28), Color(0xFF7B2FBE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Sunset Gradient: Amarillo → Carmesí (acciones premium).
  static const LinearGradient sunsetGradient = LinearGradient(
    colors: [Color(0xFFFFCA28), Color(0xFFE63946)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Alias legacy.
  static const LinearGradient adidasGradient = sunsetGradient;
}
