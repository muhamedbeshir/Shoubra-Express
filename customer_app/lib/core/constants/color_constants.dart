import 'package:flutter/material.dart';

export 'app_decoration.dart';

class AppColors {
  AppColors._();

  // Brand Colors
  static const Color primary = Color(0xFF0F766E);
  static const Color primaryLight = Color(0xFF14B8A6);
  static const Color primaryDark = Color(0xFF0B5E57);
  static const Color secondary = Color(0xFF10B981);
  static const Color accent = Color(0xFFF97316);

  // Background & Surface
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);

  // Text
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);
  static const Color textHint = Color(0xFF9CA3AF);

  // Status
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Container variants (Material 3 style)
  static const Color primaryContainer = Color(0xFFCCFBF1);
  static const Color secondaryContainer = Color(0xFFD1FAE5);
  static const Color accentContainer = Color(0xFFFFEDD5);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color successContainer = Color(0xFFD1FAE5);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoContainer = Color(0xFFDBEAFE);
  static const Color tertiary = Color(0xFF7C3AED);
  static const Color tertiaryContainer = Color(0xFFEDE9FE);

  // Borders
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderLight = Color(0xFFF3F4F6);
  static const Color outline = Color(0xFFD1D5DB);
  static const Color outlineVariant = Color(0xFFE5E7EB);

  // Shadows
  static const Color shadow = Color(0xFF000000);
  static const Color shadowMedium = Color(0xFF000000);

  // Misc
  static const Color white = Color(0xFFFFFFFF);

  // Shimmer
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);

  // Star
  static const Color starGold = Color(0xFFF59E0B);
  static const Color discountRed = Color(0xFFEF4444);

  // Gradients
  static const List<Color> primaryGradient = [
    Color(0xFF0F766E),
    Color(0xFF14B8A6),
  ];
  static const List<Color> promoGradient = [
    Color(0xFF0F766E),
    Color(0xFF10B981),
  ];

  // Category Colors
  static const Color catGreen = Color(0xFF22C55E);
  static const Color catBlue = Color(0xFF3B82F6);
  static const Color catOrange = Color(0xFFF97316);
  static const Color catRed = Color(0xFFEF4444);
  static const Color catYellow = Color(0xFFF59E0B);
  static const Color catTeal = Color(0xFF0D9488);
  static const Color catPink = Color(0xFFEC4899);
  static const Color catCyan = Color(0xFF06B6D4);
  static const Color catPurple = Color(0xFF8B5CF6);

  // Chip
  static const Color chipActiveBg = Color(0xFFCCFBF1);
}
