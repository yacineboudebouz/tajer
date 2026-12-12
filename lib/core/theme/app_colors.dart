import 'package:flutter/material.dart';

class AppColors {
  static const Color primarySeed = Color(0xFF2E7D32);

  /// Text-safe green: 5.13:1 on white, clears WCAG AA for body and large text.
  /// Used for app bars, money, and primary text/icons.
  static const Color lightPrimary = Color(0xFF2E7D32);

  /// Bright brand green kept for large non-text fills (indicators, accents).
  static const Color lightBrand = Color(0xFF4CAF50);

  static const Color lightOnPrimary = Colors.white;
  static const Color lightPrimaryContainer = Color(0xFFA5D6A7);
  static const Color lightOnPrimaryContainer = Color(0xFF1B5E20);

  /// Favourite heart. A named token so the one red in a green app stays
  /// deliberate instead of a literal sprinkled in a widget.
  static const Color favorite = Color(0xFFA85B4A);

  static const Color lightSecondary = Color(0xFF00796B);
  static const Color lightOnSecondary = Colors.white;
  static const Color lightSecondaryContainer = Color(0xFFB2DFDB);
  static const Color lightOnSecondaryContainer = Color(0xFF004D40);

  static const Color lightSurface = Color(0xFFFAFAFA);
  static const Color lightOnSurface = Color(0xFF212121);
  static const Color lightSurfaceVariant = Color(0xFFE0E0E0);
  static const Color lightOnSurfaceVariant = Color(0xFF616161);

  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightOnBackground = Color(0xFF212121);

  static const Color lightError = Color(0xFFD32F2F);
  static const Color lightOnError = Colors.white;

  static const Color darkPrimary = Color(0xFF81C784);
  static const Color darkOnPrimary = Color(0xFF1B5E20);
  static const Color darkPrimaryContainer = Color(0xFF2E7D32);
  static const Color darkOnPrimaryContainer = Color(0xFFA5D6A7);

  static const Color darkSecondary = Color(0xFF4DB6AC);
  static const Color darkOnSecondary = Color(0xFF004D40);
  static const Color darkSecondaryContainer = Color(0xFF00695C);
  static const Color darkOnSecondaryContainer = Color(0xFFB2DFDB);

  static const Color darkSurface = Color(0xFF303030);
  static const Color darkOnSurface = Color(0xFFE0E0E0);
  static const Color darkSurfaceVariant = Color(0xFF424242);
  static const Color darkOnSurfaceVariant = Color(0xFFBDBDBD);

  static const Color darkBackground = Color(0xFF121212);
  static const Color darkOnBackground = Color(0xFFE0E0E0);

  static const Color darkError = Color(0xFFEF5350);
  static const Color darkOnError = Color(0xFF212121);

  // ---- Warm editorial palette (redesigned dashboard) ----
  static const Color paper = Color(0xFFFAF7F1);
  static const Color paperCard = Color(0xFFFFFCF7);
  static const Color paperBorder = Color(0xFFECE4D6);
  static const Color ink = Color(0xFF1D1A16);
  static const Color warmMuted = Color(0xFF8B8578);
  static const Color deltaGreen = Color(0xFF5E8F5A);
  static const Color chipMint = Color(0xFFDFEFE3);
  static const Color chipPeach = Color(0xFFF7E4D2);
  static const Color chipAmber = Color(0xFFF8EDD3);
  static const Color chipGray = Color(0xFFE9E6DF);
  static const Color navPill = Color(0xFFD9EDDD);
  static const Color navPillDark = Color(0xFF2C3E33);
  static const Color stepperTrack = Color(0xFFF1EEE7);
  static const Color stepperTrackDark = Color(0xFF2A2621);
  static const Color favoriteBg = Color(0xFFF9E8DD);
  static const Color favoriteBgDark = Color(0xFF3E2F28);
  static const Color shimmerBase = Color(0xFFECE7DB);
  static const Color shimmerHighlight = Color(0xFFFAF6EE);
  static const Color shimmerBaseDark = Color(0xFF2C2823);
  static const Color shimmerHighlightDark = Color(0xFF38332C);
  static const Color paperDark = Color(0xFF171512);
  static const Color paperCardDark = Color(0xFF201D19);
  static const Color paperBorderDark = Color(0xFF37322B);
  static const Color inkDark = Color(0xFFF2EDE3);
  static const Color warmMutedDark = Color(0xFFA79F92);

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color info = Color(0xFF2196F3);
}
