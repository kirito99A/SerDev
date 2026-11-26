import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Text theme ported from SNS.Web's `_typography.css`: Manrope for Latin
/// script, Tajawal for Arabic — matching `--font-family-base` /
/// `--font-family-arabic`.
class AppTypography {
  AppTypography._();

  static TextTheme textTheme(String languageCode, Color color) {
    final base = languageCode == 'ar'
        ? GoogleFonts.tajawalTextTheme()
        : GoogleFonts.manropeTextTheme();

    return base
        .apply(bodyColor: color, displayColor: color)
        .copyWith(
          headlineLarge: base.headlineLarge?.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: color,
          ),
          headlineMedium: base.headlineMedium?.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: color,
          ),
          headlineSmall: base.headlineSmall?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: color,
          ),
          titleLarge: base.titleLarge?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: color,
          ),
          titleMedium: base.titleMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: color,
          ),
          bodyLarge: base.bodyLarge?.copyWith(
            fontSize: 16,
            height: 1.5,
            color: color,
          ),
          bodyMedium: base.bodyMedium?.copyWith(
            fontSize: 14,
            height: 1.4,
            color: color,
          ),
          bodySmall: base.bodySmall?.copyWith(
            fontSize: 12,
            height: 1.4,
            color: color,
          ),
          labelLarge: base.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        );
  }
}
