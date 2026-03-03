import 'package:flutter/material.dart';

/// Extensiones de [BuildContext] para acceder a tokens de tema
/// específicos de STAMIN sin imports repetitivos.
extension StaminThemeExtensions on BuildContext {
  // ─── Mapa ───────────────────────────────────────────

  /// URL de tiles según el tema activo.
  ///
  /// - Light → CartoDB Voyager (limpio, calles legibles).
  /// - Dark  → CartoDB Dark Matter (oscuro, alto contraste).
  String get mapTileUrl {
    final isDark = Theme.of(this).brightness == Brightness.dark;
    return isDark
        ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png'
        : 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png';
  }

  /// Tinte violeta profundo para el mapa oscuro.
  ///
  /// Se usa como overlay con [ColorFiltered] sobre los tiles dark
  /// para cambiar de "negro puro" a "violeta profundo".
  ColorFilter? get mapDarkTintFilter {
    final isDark = Theme.of(this).brightness == Brightness.dark;
    if (!isDark) return null;
    return const ColorFilter.mode(
      Color(0x40110B1F), // Obsidian Violet al ~25%
      BlendMode.overlay,
    );
  }

  // ─── Glass Effect (Metrics Bar) ─────────────────────

  /// Color de fondo "glass" para paneles flotantes sobre el mapa.
  Color get glassColor {
    final isDark = Theme.of(this).brightness == Brightness.dark;
    return isDark
        ? const Color(0xFF1E1235).withValues(alpha: 0.88)
        : Colors.white.withValues(alpha: 0.88);
  }

  /// Color de borde para paneles glass.
  Color get glassBorderColor {
    final isDark = Theme.of(this).brightness == Brightness.dark;
    return isDark
        ? const Color(0xFFFFCA28).withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.06);
  }
}
