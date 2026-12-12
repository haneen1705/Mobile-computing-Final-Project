import 'package:flutter/material.dart';

/// Every color in the app, taken from the Figma variables.

class AppColors {
  // Brand (green)
  static const Color primary = Color(0xFF05543F); // Bg/Brand/default, buttons
  static const Color primaryDark = Color(0xFF022219); // Text/Brand/Primary
  static const Color primaryMedium = Color(0xFF044332); // Text/Brand/Tertiary
  static const Color primaryLight = Color(0xFFCDDDD9); // Bg/Brand/Secondary-alt
  static const Color primarySoft = Color(0xFFE6EEEC); // Bg/Card product/Primary
  static const Color primary300 = Color(0xFF69988C);

  // Gradients (Splash background, Onboarding top glow)
  static const Color splashTop = Color(0xFF0BA67B);
  static const Color splashBottom = Color(0xFF05543F);
  static const Color onboardingTop = Color(0xFFA1DCBD);

  // Accents
  static const Color accent = Color(0xFF0D833D); // Text/Accent (In stock)
  static const Color accentSoft = Color(0xFFD0F8E0);
  static const Color offerCard = Color(0xFFE8F8D7); // Offers today card
  static const Color yellow = Color(0xFFFBC01A); // stars, icons
  static const Color yellowSolid = Color(0xFFC99A15); // quantity counter "+"
  static const Color aiCard = Color(0xFFFFF9E8);

  // Error / favorite
  static const Color error = Color(0xFFCC2F26); // favorite heart, errors
  static const Color errorDark = Color(0xFF99231D); // discount badge text
  static const Color errorSoft = Color(0xFFFFEBEA);

  // Text
  static const Color textPrimary = Color(0xFF181D27);
  static const Color textSecondary = Color(0xFF414651);
  static const Color textTertiary = Color(0xFF535862);
  static const Color textHint = Color(0xFFA4A7AE); // Text/Quaternary

  // Backgrounds and borders
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFAFAFA); // Bg/Active
  static const Color surfaceGrey = Color(0xFFF5F5F5); // Bg/Tertiary
  static const Color border = Color(0xFFD5D7DA);
  static const Color pattern = Color(0xFFE9EAEB);
}
