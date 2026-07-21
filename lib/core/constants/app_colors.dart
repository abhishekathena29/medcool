import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------------
  // Minimalist monochrome identity: near-black ink on soft-white surfaces with
  // a single restrained blue accent. Semantic names are kept stable so every
  // existing screen adopts the new look without structural changes.
  // ---------------------------------------------------------------------------

  // Brand / ink — used for headings, dark cards and gradients. Both tones sit
  // close together so brand gradients read as a subtle near-black wash.
  static const Color brandDark = Color(0xFF111111);
  static const Color brandMid = Color(0xFF2C2C2C);

  // Single accent — a quiet blue, used sparingly for focus and highlights.
  static const Color accent = Color(0xFF2F6BFF);
  static const Color accentSoft = Color(0xFFEAF0FF);
  static const Color canvas = Color(0xFFFFFFFF);

  // Zone accents — kept meaningful (cold / cool / ambient) but slightly muted.
  static const Color zoneVLow = Color(0xFF2A7AB0);
  static const Color zoneVLowSoft = Color(0xFFEAF3FA);
  static const Color zoneLow = Color(0xFF2E7D32);
  static const Color zoneLowSoft = Color(0xFFECF4ED);
  static const Color zoneAmbient = Color(0xFF9A7B3A);
  static const Color zoneAmbientSoft = Color(0xFFF6F0E4);

  // Primary palette → ink. Buttons and primary emphasis are pure/near black.
  static const Color primary = Color(0xFF141414);
  static const Color primaryContainer = Color(0xFF000000);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFFEDEDED);
  static const Color primaryFixed = Color(0xFFE6E6E6);
  static const Color primaryFixedDim = Color(0xFFCFCFCF);

  // Secondary palette — reserved for status accents (kept warm for meaning).
  static const Color secondary = Color(0xFFB4540F);
  static const Color secondaryContainer = Color(0xFFEC7A2E);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryFixed = Color(0xFFFBE7D6);
  static const Color secondaryFixedDim = Color(0xFFF3C39C);

  // Tertiary palette — neutral ink tints.
  static const Color tertiary = Color(0xFF2B2B2B);
  static const Color tertiaryContainer = Color(0xFF3A3A3A);
  static const Color tertiaryFixed = Color(0xFFE8E8E8);
  static const Color tertiaryFixedDim = Color(0xFFCFCFCF);

  // Error palette
  static const Color error = Color(0xFFC0392B);
  static const Color errorContainer = Color(0xFFFBE3E0);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color onErrorContainer = Color(0xFF7A1A11);

  // Surface palette — soft-white page with white cards and light grey fills.
  static const Color surface = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF5F5F4);
  static const Color onSurface = Color(0xFF141414);
  static const Color onSurfaceVariant = Color(0xFF6B6B6B);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF7F7F6);
  static const Color surfaceContainer = Color(0xFFF2F2F1);
  static const Color surfaceContainerHigh = Color(0xFFEDEDEC);
  static const Color surfaceContainerHighest = Color(0xFFE7E7E6);
  static const Color surfaceVariant = Color(0xFFE7E7E6);
  static const Color surfaceDim = Color(0xFFE2E2E1);
  static const Color surfaceBright = Color(0xFFFFFFFF);

  // Outline
  static const Color outline = Color(0xFF9A9A9A);
  static const Color outlineVariant = Color(0xFFE2E2E1);

  // Inverse
  static const Color inverseSurface = Color(0xFF1A1A1A);
  static const Color inverseOnSurface = Color(0xFFF2F2F2);
  static const Color inversePrimary = Color(0xFFCFCFCF);
}
