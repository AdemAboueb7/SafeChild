import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_tokens.dart';

/// Décorations Toys Time : cartes très arrondies, pills, ombre rose pâle.
abstract class AppDecorations {
  static const double cardRadius = 26;   // 24–28
  static const double inputRadius = 20;
  static const double buttonRadius = 9999; // pill

  static List<BoxShadow> get cardShadow => AppTokens.cardShadow;

  static BoxDecoration card({
    Color? color,
    BorderRadius? borderRadius,
    List<BoxShadow>? shadow,
    Border? border,
  }) =>
      BoxDecoration(
        color: color ?? AppColors.card,
        borderRadius: borderRadius ?? BorderRadius.circular(cardRadius),
        boxShadow: shadow ?? cardShadow,
        border: border,
      );

  static InputDecoration input({
    required String hintText,
    Widget? suffixIcon,
    Widget? prefixIcon,
    String? labelText,
  }) =>
      InputDecoration(
        hintText: hintText,
        labelText: labelText,
        filled: true,
        fillColor: AppColors.inputBackground,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: BorderSide(color: AppColors.muted),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      );
}
