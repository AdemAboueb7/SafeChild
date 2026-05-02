import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Design tokens Toys Time : typo, formes, espacements, ombres.
abstract class AppTokens {
  // --- Spacing & shape ---
  static const double screenPaddingHorizontal = 20;
  static const double mainCardRadius = 26;   // 24–28
  static const double miniCardRadius = 18;
  static const double buttonRadiusPill = 9999;
  static const double rowHeight = 64;

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screenPaddingHorizontal,
  );

  /// Ombre rose pâle (cohérente site jouets)
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.12),
          blurRadius: 32,
          offset: const Offset(0, 8),
        ),
      ];

  // --- Typography (Nunito, arrondie et amicale) ---
  /// Title écrans : 24–26px, weight 800–900
  static TextStyle get titleStyle => GoogleFonts.nunito(
        fontSize: 25,
        fontWeight: FontWeight.w900,
        color: AppColors.textPrimary,
      );

  /// Section label : 12px, weight 800, uppercase, letterSpacing 1
  static TextStyle get sectionLabelStyle => GoogleFonts.nunito(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
        color: AppColors.textMuted,
      );

  /// Card title : 16–17px, weight 800
  static TextStyle get cardTitleStyle => GoogleFonts.nunito(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      );

  /// Body / description : 14px, weight 600
  static TextStyle get bodyStyle => GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  /// Small / meta : 12px, weight 600, muted
  static TextStyle get metaStyle => GoogleFonts.nunito(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      );
}
