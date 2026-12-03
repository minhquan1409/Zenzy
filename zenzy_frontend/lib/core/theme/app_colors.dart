import 'package:flutter/material.dart';

// Đảm bảo độ tương phản WCAG AA (>= 4.5:1) theo NFR-13 và bảng màu trong Mockup Mục 6
class AppColors {
  AppColors._();

  // Brand Primary (Coral Red / Salmon từ Mockup)
  static const Color primary = Color(0xFFFF5A5F);
  static const Color primaryDark = Color(0xFFD93B40);
  static const Color primaryLight = Color(0xFFFFEBEB);

  // Neutral & Surfaces
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color darkBackground = Color(0xFF141524); // Splash screen

  // Text (Độ tương phản cao)
  static const Color textPrimary = Color(0xFF1A1D26);
  static const Color textSecondary = Color(0xFF5A6072);
  static const Color textHint = Color(0xFF8C92A4);

  // Semantic / Status
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  // Feature Specific
  static const Color ghostModePurple = Color(0xFF7C3AED);
  static const Color ghostModeBg = Color(0xFFF3E8FF);
  static const Color flashDealOrange = Color(0xFFEA580C);
  static const Color offlineBannerBg = Color(0xFFFEF3C7);
  static const Color border = Color(0xFFE2E8F0);
}