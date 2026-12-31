import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Application theme implementing the AERA Neo-Swiss Modular Card design system.
abstract final class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.porcelain,
        colorScheme: const ColorScheme.light(
          primary: AppColors.electricCobalt,
          onPrimary: AppColors.white,
          primaryContainer: AppColors.primaryContainer,
          onPrimaryContainer: AppColors.deepCobalt,
          surface: AppColors.porcelain,
          onSurface: AppColors.deepInk,
          surfaceContainerLowest: AppColors.white,
          surfaceContainerLow: AppColors.surfaceLow,
          surfaceContainer: AppColors.white,
          onSurfaceVariant: AppColors.mutedSlate,
          outline: AppColors.deepInk,
          outlineVariant: AppColors.subtleBorder,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.porcelain,
          foregroundColor: AppColors.deepInk,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.subtleBorder,
          thickness: 1,
          space: 1,
        ),
        textTheme: TextTheme(
          headlineLarge: AppTypography.headlineLg(),
          headlineMedium: AppTypography.headlineMd(),
          headlineSmall: AppTypography.headlineSm(),
          bodyLarge: AppTypography.bodyLg(),
          bodyMedium: AppTypography.bodyMd(),
          bodySmall: AppTypography.bodySm(),
          labelMedium: AppTypography.labelMd(),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.electricCobalt,
            foregroundColor: AppColors.white,
            elevation: 0,
            shape: const StadiumBorder(),
            textStyle: AppTypography.labelMd(color: AppColors.white, fontWeight: FontWeight.w600),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.deepInk,
            backgroundColor: AppColors.white,
            side: const BorderSide(color: AppColors.deepInk, width: 1),
            shape: const StadiumBorder(),
            textStyle: AppTypography.labelMd(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.deepInk, width: 1),
          ),
        ),
      );

  /// Kept aligned with the light Neo-Swiss system until dark design tokens are finalized.
  static ThemeData get dark => light;
}
