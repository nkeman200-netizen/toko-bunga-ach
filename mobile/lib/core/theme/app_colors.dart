import 'package:material_ui/material_ui.dart';

/// Token warna tunggal Tunas Mekar Jaya sesuai `.agents/rules/DESIGN.md`.
class AppColors {
  AppColors._();

  // Mode Tema: Light-Only (tanpa Dark Mode pada v1)
  static const Color canvasPrimary = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFF5F8F5);
  static const Color borderSubtle = Color(0xFFE2E8E4);

  // Tinta Teks (memenuhi kontras WCAG AA)
  static const Color inkPrimary = Color(0xFF1A241E);
  static const Color inkMuted = Color(0xFF5F6F65);

  // Brand & Status
  static const Color brandPrimary = Color(0xFF2E7D32);
  static const Color brandSoft = Color(0xFFE8F5E9);
  static const Color stateSuccess = Color(0xFF2E7D32);
  static const Color stateWarning = Color(0xFFED6C02);
  static const Color stateDanger = Color(0xFFC62828);
}
