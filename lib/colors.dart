import 'dart:ui' show Color;

/// The colours of the app. It has a dark theme only.
abstract final class AppColors {
  static const background = Color(0xFF0D1826);

  /// Cards and sheets.
  static const surface = Color(0xFF162335);

  /// Controls on top of a card.
  static const surfaceElevated = Color(0xFF1E2E44);

  /// Borders and disabled icons.
  static const secondary = Color(0xFF2C4260);

  /// Everything that can be tapped.
  static const accent = Color(0xFF22BFE0);

  /// Text and icons on top of [accent] and the status colours.
  static const primary = Color(0xFF06212A);

  static const textPrimary = Color(0xFFE0E6ED);
  static const textSecondary = Color(0xFFA3B0C2);
  static const textMuted = Color(0xFF8593A6);

  static const success = Color(0xFF4CC38A);
  static const warning = Color(0xFFF2C063);
  static const error = Color(0xFFF07F7F);

  static const teamA = Color(0xFF22BFE0);
  static const teamB = Color(0xFFE8846A);
}

Color teamColor(int team) => team == 0 ? AppColors.teamA : AppColors.teamB;
