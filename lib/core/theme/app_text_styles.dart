import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// App text styles using Lexend font family from Figma design
class AppTextStyles {
  AppTextStyles._();

  // Heading Styles
  static TextStyle get heading1 => GoogleFonts.lexend(
    fontSize: 30,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    letterSpacing: -0.5,
    height: 38 / 30,
  );

  static TextStyle get heading2 => GoogleFonts.lexend(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    color: AppColors.primary,
    height: 26 / 18,
  );

  // Body Styles
  static TextStyle get bodyLarge => GoogleFonts.lexend(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 24 / 16,
  );

  static TextStyle get bodyMedium => GoogleFonts.lexend(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    letterSpacing: 0.35,
    height: 21 / 14,
  );

  // Label Styles
  static TextStyle get labelSemiBold => GoogleFonts.lexend(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    letterSpacing: 0.1,
    height: 20 / 14,
  );

  static TextStyle get labelRegular => GoogleFonts.lexend(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.accent,
    letterSpacing: 0.1,
    height: 20 / 14,
  );

  // Input Styles
  static TextStyle get inputText => GoogleFonts.lexend(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static TextStyle get inputPlaceholder => GoogleFonts.lexend(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textTertiary,
  );

  // Button Styles
  static TextStyle get buttonLarge => GoogleFonts.lexend(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 28 / 20,
  );

  // Link Styles
  static TextStyle get linkPrimary => GoogleFonts.lexend(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
    letterSpacing: 0.1,
    height: 20 / 14,
  );

  // Additional Body Styles
  static TextStyle get bodyRegular => GoogleFonts.lexend(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 21 / 14,
  );
}
