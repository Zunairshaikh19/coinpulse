import 'package:material_ui/material_ui.dart';

/// Central palette for CoinPulse. Dark-first, high-contrast fintech look.
abstract final class AppColors {
  static const background = Color(0xFF0B0E14);
  static const surface = Color(0xFF141922);
  static const surfaceHigh = Color(0xFF1C2330);
  static const border = Color(0xFF252D3B);

  static const primary = Color(0xFF6C5CE7);
  static const primarySoft = Color(0xFF8E80FF);

  static const gain = Color(0xFF22C55E);
  static const loss = Color(0xFFEF4444);

  static const textPrimary = Color(0xFFF2F4F8);
  static const textSecondary = Color(0xFF8A94A6);
  static const textMuted = Color(0xFF5B6475);

  static Color change(double value) => value >= 0 ? gain : loss;
}
