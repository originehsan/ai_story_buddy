import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand Colors
  static const Color primary    = Color(0xFF6F2BC2);
  static const Color dark       = Color(0xFF36165E);

  // Background
  static const Color background = Color(0xFFF5F5F7);
  static const Color surface    = Color(0xFFFFFFFF);

  // Quiz States
  static const Color correct    = Color(0xFF22C55E);
  static const Color wrong      = Color(0xFFEF4444);
  static const Color unselected = Color(0xFFE8E8EE);

  // Word Highlight
  static const Color highlight      = Color(0xFF6F2BC2);
  static const Color highlightText  = Color(0xFFFFFFFF);

  // Text
  static const Color textDark   = Color(0xFF1A1A2E);
  static const Color textLight  = Color(0xFF6B7280);
  static const Color textWhite  = Color(0xFFFFFFFF);

  // Confetti Colors
  static const List<Color> confetti = [
    Color(0xFF6F2BC2),
    Color(0xFFFFD700),
    Color(0xFFFF6B6B),
    Color(0xFF4ECDC4),
    Color(0xFF45B7D1),
    Color(0xFF96CEB4),
  ];
}