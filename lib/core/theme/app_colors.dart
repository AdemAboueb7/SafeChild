import 'package:flutter/material.dart';

/// SafeChild — design system "Toys Time" (magasin de peluches, ambiance chaleureuse).
/// Couleurs : crème/pêche, rose pâle, jaune doux, bleu ciel, corail pastel.
abstract class AppColors {
  // --- Background & surfaces ---
  static const Color bg = Color(0xFFFEF9F2); // crème très doux / pêche clair
  static const Color card = Color(0xFFFFFFFF);

  // --- Primary (corail/rose doux — boutons, actif, liens) ---
  static const Color primary = Color(0xFFFF9AA2);
  static const Color primaryDark = Color(0xFFF4727F);
  static const Color primaryLight = Color(0xFFFFEDEF);

  // --- Accents joyeux ---
  static const Color happyYellow = Color(0xFFFFD166); // jaune chaleureux, badges promo
  static const Color happyLight = Color(0xFFFFF4E6);

  // --- Bleu ciel doux (liens secondaires, infos) ---
  static const Color calmBlue = Color(0xFFA5D8FF);
  static const Color calmBlueLight = Color(0xFFE8F4FD);

  // --- Feedback ---
  static const Color success = Color(0xFFB2F2BB);
  static const Color successDark = Color(0xFF69DB7C);
  static const Color danger = Color(0xFFFF9999); // rouge doux
  static const Color dangerDark = Color(0xFFF4727F);

  // --- Text ---
  static const Color textPrimary = Color(0xFF2D1F16);   // brun-gris chaleureux
  static const Color textSecondary = Color(0xFF6B5E4F);
  static const Color textMuted = Color(0xFFA89C8F);

  // --- Legacy / aliases (compatibilité code existant) ---
  static const Color blue = primary;
  static const Color blueLight = primaryLight;
  static const Color dangerRed = danger;
  static const Color calmGreen = success;
  static const Color primaryForeground = Color(0xFFFFFFFF);
  static const Color secondary = happyYellow;
  static const Color secondaryForeground = textPrimary;
  static const Color background = bg;
  static const Color foreground = textPrimary;
  static const Color muted = Color(0xFFE8E4DF);
  static const Color mutedForeground = textSecondary;
  static const Color border = Color(0x1A2D1F16);
  static const Color inputBackground = Color(0xFFFDF8F3);
  static const Color ring = primary;
  static const Color destructive = danger;
  static const Color destructiveForeground = Color(0xFFFFFFFF);
  static const Color accent = happyLight;
  static const Color chartOrange = happyYellow;
  static const Color chartPurple = Color(0xFFB197FC);
  static const Color cardRead = Color(0xFFFDF8F3);

  // --- Dégradés (style Toys Time : doux, pastel) ---
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFEF9F2),
      Color(0xFFFFF4E6),
      Color(0xFFE8F4FD),
    ],
  );
  static const LinearGradient dashboardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFEF9F2),
      Color(0xFFFFF4E6),
      Color(0xFFFDF0F2),
    ],
  );
  static const LinearGradient cameraPlaceholder = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFE8F4FD),
      Color(0xFFFFF4E6),
    ],
  );
}
