import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:stamin/core/theme/app_colors.dart';

/// Tema principal de STAMIN.
///
/// Implementa la filosofía "Pixel-Clean Hybrid":
/// - Base limpia y oscura (como apps financieras premium).
/// - Tipografía doble: sans-serif moderna para datos + pixel para flavor.
/// - Botones con personalidad (esquinas "mordidas", sombras suaves).
abstract final class AppTheme {
  /// Tema oscuro (principal) de la aplicación.
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      // --- Esquema de colores ---
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryOrange,
        secondary: AppColors.accentViolet,
        surface: AppColors.surfaceLight,
        error: Color(0xFFB00020),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textDark,
        onError: Colors.white,
      ),

      // --- Fondo ---
      scaffoldBackgroundColor: Colors.white,

      // --- Tipografía ---
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.light().textTheme,
      ).copyWith(
        // Títulos específicos (manteniendo un poco de identidad Pixel)
        displayLarge: GoogleFonts.inter(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: AppColors.textDark,
          letterSpacing: -0.5,
        ),
        // Nivel / Stats Header
        displayMedium: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
        // Datos numéricos grandes
        headlineLarge: GoogleFonts.inter(
          fontSize: 48,
          fontWeight: FontWeight.w900,
          color: AppColors.textDark,
          letterSpacing: -1.0,
        ),
        // Datos numéricos medianos
        headlineMedium: GoogleFonts.inter(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
          letterSpacing: -0.5,
        ),
        // Cuerpo
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          color: AppColors.textDark,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          color: Color(0xFF666666),
        ),
        // Etiquetas
        labelLarge: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
          letterSpacing: 0.5,
        ),
      ),

      // --- AppBar ---
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.textDark,
        ),
      ),

      // --- Botones ---
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryOrange,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30), // Redondeados (no pixel)
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // --- Tarjetas ---
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),

      // --- FAB ---
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 4,
        shape: CircleBorder(),
      ),

      // --- Input Fields ---
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
        hintStyle: GoogleFonts.inter(color: Colors.grey),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      // --- Iconos ---
      iconTheme: const IconThemeData(
        color: AppColors.textSecondary,
        size: 24,
      ),
      // --- Divider ---
      dividerTheme: const DividerThemeData(
        color: AppColors.surfaceVariant,
        thickness: 1,
        space: 0,
      ),
    );
  }
}
