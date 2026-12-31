import 'package:flutter/material.dart';

/// AERA Neo-Swiss Modular Card color tokens.
abstract final class AppColors {
  // Core brand & accent edges
  static const Color emeraldMint = Color(0xFF78FBBB);
  static const Color marigold = Color(0xFFFEB700);
  static const Color vermilionCoral = Color(0xFFFF5637);
  static const Color electricCobalt = Color(0xFF0047FF);
  static const Color deepCobalt = Color(0xFF0035C5);
  static const Color primaryContainer = Color(0xFFEBF0FF);

  // Neutrals & structural borders
  static const Color deepInk = Color(0xFF191B25);
  static const Color porcelain = Color(0xFFFBF8FF);
  static const Color surfaceLow = Color(0xFFF4F0FA);
  static const Color white = Color(0xFFFFFFFF);
  static const Color mutedSlate = Color(0xFF5C5E6A);
  static const Color subtleBorder = Color(0xFFE1E1F0);

  /// Returns a consistent AERA accent color for a category label.
  static Color accentForCategory(String? category) {
    final key = (category ?? '').toLowerCase();
    if (key.contains('morning') || key.contains('sleep') || key.contains('remembrance')) {
      return marigold;
    }
    if (key.contains('forgiveness') || key.contains('difficult') || key.contains('distress')) {
      return vermilionCoral;
    }
    if (key.contains('travel')) {
      return primaryContainer;
    }
    if (key.contains('quran') ||
        key.contains('protection') ||
        key.contains('guidance') ||
        key.contains('worship') ||
        key.contains('trust')) {
      return emeraldMint;
    }
    return emeraldMint;
  }
}
