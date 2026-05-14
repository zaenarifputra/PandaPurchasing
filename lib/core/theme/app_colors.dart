import 'package:flutter/material.dart';

/// App color palette extracted from Figma design
class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFFAF101A); // Red primary
  static const Color primaryDark = Color(0xFF8C0D15);

  // Background Colors
  static const Color background = Color(0xFFFFF7F9); // Light pink background
  static const Color surface = Color(0xFFFFFFFF); // White

  // Text Colors
  static const Color textPrimary = Color(0xFF201A1A); // Dark text
  static const Color textSecondary = Color(0xFF534341); // Medium text
  static const Color textTertiary = Color(0xFFD8C2BF); // Light text/placeholder

  // Border Colors
  static const Color border = Color(0xFFD8C2BF);
  static const Color borderFocused = Color(0xFFAF101A);

  // Accent Colors
  static const Color accent = Color(0xFF715B2E); // Brown/gold accent
  static const Color avatarBackground = Color(0xFFF2EBEA);

  // Status Bar
  static const Color statusBarText = Color(0xFF534341);

  // Error/Success Colors
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  static const Color warning = Color(0xFFF57C00);
  static const Color info = Color(0xFF1976D2);
}
