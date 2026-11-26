import 'package:flutter/material.dart';

/// Color tokens ported from the SNS.Web reference design system
/// (`shared/design-system/styles/_colors.css`) so the Flutter app and the
/// web client share one visual identity.
class AppColors {
  AppColors._();

  // Exact match to SNS.Web's `_colors.css` `:root` block — pixel parity
  // takes priority over the earlier navy/green logo rebrand (explicitly
  // confirmed).
  static const primary = Color(0xFF428177);
  static const secondary = Color(0xFF6B1F2A);
  static const accent = Color(0xFF988561);

  static const success = Color(0xFF054239);
  static const warning = Color(0xFFB9A779);
  static const error = Color(0xFFCA3342);
  static const info = Color(0xFF428177);

  static const secondaryHover = Color(0xFF4A151E);
  static const accentHover = Color(0xFFB9A779);

  static const primaryHoverLight = Color(0xFF054239);
  static const primaryHoverDark = Color(0xFF54A08F);

  static const light = AppColorScheme(
    bgMain: Color(0xFFFFFFFF),
    bgSurface: Color(0xFFEDEBE0),
    bgSecondary: Color(0xFFF4F5F6),
    bgCard: Color(0xFFFFFFFF),
    bgHover: Color(0xFFEDEBE0),
    border: Color(0xFFB9A779),
    textPrimary: Color(0xFF161616),
    textSecondary: Color(0xFF3D3A3B),
    textMuted: Color(0xFF988561),
    textInverse: Color(0xFFFFFFFF),
    primaryHover: primaryHoverLight,
  );

  // Reference also swaps `--accent-color`/semantic hues per-theme in dark
  // mode (`.dark-mode` block); kept as the light-mode values above for
  // now to avoid restructuring `AppColorScheme`'s shape app-wide — only
  // the backgrounds/text/border/primary-hover below are per-theme here.
  static const dark = AppColorScheme(
    bgMain: Color(0xFF161616),
    bgSurface: Color(0xFF1D1D1D),
    bgSecondary: Color(0xFF262626),
    bgCard: Color(0xFF202020),
    bgHover: Color(0x0DFFFFFF),
    border: Color(0xFF363636),
    textPrimary: Color(0xFFF7F7F7),
    textSecondary: Color(0xFFCFCFCF),
    textMuted: Color(0xFF9A9A9A),
    textInverse: Color(0xFF161616),
    primaryHover: primaryHoverDark,
  );
}

class AppColorScheme {
  const AppColorScheme({
    required this.bgMain,
    required this.bgSurface,
    required this.bgSecondary,
    required this.bgCard,
    required this.bgHover,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textInverse,
    required this.primaryHover,
  });

  final Color bgMain;
  final Color bgSurface;
  final Color bgSecondary;
  final Color bgCard;
  final Color bgHover;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textInverse;
  final Color primaryHover;
}
