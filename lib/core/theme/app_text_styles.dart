import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Estilos de texto cacheados para evitar crear nuevas instancias en cada build.
///
/// Cada campo `static final` se inicializa UNA sola vez.
/// Para cambiar color dinámicamente: `AppTextStyles.pixel10.copyWith(color: x)`
abstract final class AppTextStyles {
  // ── Press Start 2P — pixel retro flavor ────────────────
  static final pixel5 = GoogleFonts.pressStart2p(fontSize: 5);
  static final pixel6 = GoogleFonts.pressStart2p(fontSize: 6);
  static final pixel7 = GoogleFonts.pressStart2p(fontSize: 7);
  static final pixel8 = GoogleFonts.pressStart2p(fontSize: 8);
  static final pixel10 = GoogleFonts.pressStart2p(fontSize: 10);
  static final pixel12 = GoogleFonts.pressStart2p(fontSize: 12);
  static final pixel13 = GoogleFonts.pressStart2p(fontSize: 13);
  static final pixel14 = GoogleFonts.pressStart2p(fontSize: 14);
  static final pixel16 = GoogleFonts.pressStart2p(fontSize: 16);
  static final pixel18 = GoogleFonts.pressStart2p(fontSize: 18);
  static final pixel22 = GoogleFonts.pressStart2p(fontSize: 22);

  // ── Inter — datos y lectura ────────────────────────────
  static final inter10 = GoogleFonts.inter(fontSize: 10);
  static final inter12 = GoogleFonts.inter(fontSize: 12);
  static final inter14 = GoogleFonts.inter(fontSize: 14);
  static final inter7w600 = GoogleFonts.inter(
    fontSize: 7,
    fontWeight: FontWeight.w600,
  );
  static final inter10w600 = GoogleFonts.inter(
    fontSize: 10,
    fontWeight: FontWeight.w600,
  );

  // ── Roboto Mono — cifras monoespacio ───────────────────
  static final mono14 = GoogleFonts.robotoMono(fontSize: 14);
  static final mono26Bold = GoogleFonts.robotoMono(
    fontSize: 26,
    fontWeight: FontWeight.bold,
  );
}
