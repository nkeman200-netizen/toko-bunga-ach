import 'package:material_ui/material_ui.dart';

/// Token warna tunggal Tunas Mekar Jaya (*Editorial Botani Halus* — `[DDR-2026-12-09]`).
class AppColors {
  AppColors._();

  // Mode Tema: Light-Only (tanpa Dark Mode pada v1)
  static const Color canvasPrimary = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFF5F8F5);
  static const Color surfaceWarmPaper = Color(0xFFFAFAF8);
  static const Color borderSubtle = Color(0xFFE5E5E5);

  // Tinta Teks (memenuhi kontras WCAG AA)
  static const Color inkPrimary = Color(0xFF20242A);
  static const Color inkMuted = Color(0xFF666666);

  // Brand & Status
  static const Color brandPrimary = Color(0xFF000000);
  static const Color brandSecondary = Color(0xFF067647);
  static const Color brandSoft = Color(0xFFE8F5E9);
  static const Color stateSuccess = Color(0xFF067647);
  static const Color stateWarning = Color(0xFFB54708);
  static const Color stateDanger = Color(0xFFB42318);
}
