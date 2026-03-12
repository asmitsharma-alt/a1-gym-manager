import 'package:flutter/material.dart';

class AppColors {
  // Primary
  static Color primary = Color(0xFFD4AF35);
  static Color primaryDark = Color(0xFF9A7B1D);

  // Backgrounds
  static Color backgroundDark = Color(0xFF1A1812);
  static Color cardDark = Color(0xFF1C1A14);
  static Color surfaceDark = Color(0xFF2A2618);

  // Surface variants
  static Color surface = primary.withValues(alpha: 0.05);
  static Color borderColor = primary.withValues(alpha: 0.10);
  static Color borderHover = primary.withValues(alpha: 0.30);

  // Status colors
  static Color success = Color(0xFF10B981);
  static Color warning = Color(0xFFF59E0B);
  static Color error = Color(0xFFF43F5E);

  // Text
  static Color textPrimary = Color(0xFFF1F5F9);
  static Color textSecondary = Color(0xFF94A3B8);
  static Color textMuted = Color(0xFF64748B);
}

