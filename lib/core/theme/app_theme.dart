import 'package:flutter/material.dart';

/// Placeholder application theme definitions.
/// Visual tokens, typography, and component themes will be added during UI implementation.
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
      );
}
