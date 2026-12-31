import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography definitions for the AERA Neo-Swiss Modular Card design system.
///
/// Uses four Google Fonts:
/// - Wix Madefor Display: brand wordmark, headlines, card titles.
/// - Noto Naskh Arabic: Arabic dua text (RTL, 1.85 line height).
/// - Instrument Sans: UI copy, transliteration, translations, labels.
/// - Red Hat Mono: card counters, audio timestamps, source references.
abstract final class AppTypography {
  static TextStyle headlineLg({Color color = AppColors.deepInk}) =>
      GoogleFonts.wixMadeforDisplay(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 34 / 28,
        letterSpacing: -0.4,
        color: color,
      );

  static TextStyle headlineMd({Color color = AppColors.deepInk}) =>
      GoogleFonts.wixMadeforDisplay(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 26 / 20,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle headlineSm({Color color = AppColors.deepInk}) =>
      GoogleFonts.wixMadeforDisplay(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 22 / 17,
        letterSpacing: -0.1,
        color: color,
      );

  static TextStyle arabicDisplay({
    Color color = AppColors.deepInk,
    double scale = 1.0,
  }) =>
      GoogleFonts.notoNaskhArabic(
        fontSize: 26 * scale,
        fontWeight: FontWeight.w600,
        height: 1.85,
        color: color,
      );

  static TextStyle arabicLg({
    Color color = AppColors.deepInk,
    double scale = 1.0,
  }) =>
      GoogleFonts.notoNaskhArabic(
        fontSize: 22 * scale,
        fontWeight: FontWeight.w600,
        height: 1.85,
        color: color,
      );

  static TextStyle bodyLg({
    Color color = AppColors.deepInk,
    double scale = 1.0,
    FontStyle fontStyle = FontStyle.normal,
  }) =>
      GoogleFonts.instrumentSans(
        fontSize: 15 * scale,
        fontWeight: FontWeight.w400,
        height: 23 / 15,
        color: color,
        fontStyle: fontStyle,
      );

  static TextStyle bodyMd({
    Color color = AppColors.deepInk,
    FontWeight fontWeight = FontWeight.w400,
    FontStyle fontStyle = FontStyle.normal,
  }) =>
      GoogleFonts.instrumentSans(
        fontSize: 14,
        fontWeight: fontWeight,
        height: 20 / 14,
        color: color,
        fontStyle: fontStyle,
      );

  static TextStyle bodySm({
    Color color = AppColors.mutedSlate,
    FontWeight fontWeight = FontWeight.w400,
    FontStyle fontStyle = FontStyle.normal,
  }) =>
      GoogleFonts.instrumentSans(
        fontSize: 13,
        fontWeight: fontWeight,
        height: 18 / 13,
        color: color,
        fontStyle: fontStyle,
      );

  static TextStyle labelMd({
    Color color = AppColors.deepInk,
    FontWeight fontWeight = FontWeight.w600,
  }) =>
      GoogleFonts.instrumentSans(
        fontSize: 12,
        fontWeight: fontWeight,
        height: 16 / 12,
        letterSpacing: 0.2,
        color: color,
      );

  static TextStyle monoSm({
    Color color = AppColors.mutedSlate,
    FontWeight fontWeight = FontWeight.w500,
  }) =>
      GoogleFonts.redHatMono(
        fontSize: 12,
        fontWeight: fontWeight,
        height: 16 / 12,
        letterSpacing: 0.3,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle monoXs({
    Color color = AppColors.mutedSlate,
    FontWeight fontWeight = FontWeight.w500,
  }) =>
      GoogleFonts.redHatMono(
        fontSize: 11,
        fontWeight: fontWeight,
        height: 14 / 11,
        letterSpacing: 0.4,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
