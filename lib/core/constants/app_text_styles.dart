import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// All text styles using Poppins from Google Fonts.
/// Font sizes tuned for children aged 6-10.
/// Only w400, w600 and w700 weights loaded to keep bundle size minimal.
abstract final class AppTextStyles {
  // App bar title
  static TextStyle get appBarTitle => GoogleFonts.poppins(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );

  // Story text — 18px minimum for young readers
  static TextStyle get storyText => GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    color: AppColors.textDark,
    height: 1.8,
  );

  // Highlighted word during TTS narration
  static TextStyle get storyTextHighlight => GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.highlightText,
    backgroundColor: AppColors.highlight,
    height: 1.8,
  );

  // Quiz question — larger and bolder for clarity
  static TextStyle get question => GoogleFonts.poppins(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
  );

  // Quiz option
  static TextStyle get option => GoogleFonts.poppins(
    fontSize: 17,
    fontWeight: FontWeight.w500,
    color: AppColors.textDark,
  );

  // Button label
  static TextStyle get button => GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textWhite,
  );

  // Loading and error messages
  static TextStyle get caption => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textLight,
  );

  // Success title
  static TextStyle get successTitle => GoogleFonts.poppins(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.correct,
  );

  // Success message
  static TextStyle get successMessage => GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textLight,
  );
}
