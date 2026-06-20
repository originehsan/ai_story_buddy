import 'package:flutter/material.dart';

/// Brand colors sourced from Peblo's official style guide.
/// Warm palette chosen for child psychology — cream background
/// feels safe and cozy, avoiding clinical cold greys.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF6F2BC2);
  static const Color dark = Color(0xFF36165E);

  // Warm background — cream feels safe and inviting for children
  static const Color background = Color(0xFFFFF8F0);
  static const Color surface = Color(0xFFFFFFFF);
  // Add after successGold

  // Quiz feedback
 static const Color correct = Color(0xFF2ECC71);
  static const Color wrong = Color(0xFFFF6B6B);
  static const Color unselected = Color(0xFFEEE8F8);

  // Word highlight during TTS narration
  static const Color highlight = Color(0xFF6F2BC2);
  static const Color highlightText = Color(0xFFFFFFFF);

  // Text
  static const Color textDark = Color(0xFF1A1A2E);
  static const Color textLight = Color(0xFF6B7280);
  static const Color textWhite = Color(0xFFFFFFFF);

  // New additions to app_colors.dart
  static const Color headerTop = Color(0xFF36165E); // night sky
  static const Color headerBottom = Color(0xFF6F2BC2); // purple
  static const Color buddyGlow = Color(0xFFE8D5FF); // spotlight
  static const Color successGold = Color(0xFFFFD166); // reward
  // Add after successGold
static const Color successGoldText = Color(0xFF7A4F00);
  static const Color optionA = Color(0xFFEDE0FF); // lavender
  static const Color optionB = Color(0xFFFFE8CC); // warm orange
  static const Color optionC = Color(0xFFE0F5EA); // mint
  static const Color optionD = Color(0xFFFFE4F0); // pink
  static const Color optionABorder = Color(0xFF6F2BC2);
  static const Color optionBBorder = Color(0xFFE8943A);
  static const Color optionCBorder = Color(0xFF2ECC71);
  static const Color optionDBorder = Color(0xFFE84393);

  // Confetti particle colors — vibrant and celebratory
  static const List<Color> confetti = [
    Color(0xFF6F2BC2),
    Color(0xFFFFD700),
    Color(0xFFFF6B6B),
    Color(0xFF4ECDC4),
    Color(0xFF45B7D1),
    Color(0xFF96CEB4),
  ];
}
