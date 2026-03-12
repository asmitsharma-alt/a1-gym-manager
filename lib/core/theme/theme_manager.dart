import 'package:flutter/material.dart';
import 'app_colors.dart';

enum AppTheme { darkPremium, darkBlue, lightMinimal, darkRed }

class ThemeManager {
  static void setTheme(AppTheme theme) {
    switch (theme) {
      case AppTheme.darkPremium:
        AppColors.primary = Color(0xFFD4AF35);
        AppColors.primaryDark = Color(0xFF9A7B1D);
        AppColors.backgroundDark = Color(0xFF1A1812);
        AppColors.cardDark = Color(0xFF1C1A14);
        AppColors.surfaceDark = Color(0xFF2A2618);
        AppColors.textPrimary = Color(0xFFF1F5F9);
        AppColors.textSecondary = Color(0xFF94A3B8);
        AppColors.textMuted = Color(0xFF64748B);
        break;
      case AppTheme.darkBlue:
        AppColors.primary = Color(0xFF3B82F6);
        AppColors.primaryDark = Color(0xFF1D4ED8);
        AppColors.backgroundDark = Color(0xFF0F172A);
        AppColors.cardDark = Color(0xFF1E293B);
        AppColors.surfaceDark = Color(0xFF334155);
        AppColors.textPrimary = Color(0xFFF8FAFC);
        AppColors.textSecondary = Color(0xFFCBD5E1);
        AppColors.textMuted = Color(0xFF94A3B8);
        break;
      case AppTheme.lightMinimal:
        AppColors.primary = Color(0xFF0F172A);
        AppColors.primaryDark = Color(0xFF000000);
        AppColors.backgroundDark = Color(0xFFF8FAFC);
        AppColors.cardDark = Color(0xFFFFFFFF);
        AppColors.surfaceDark = Color(0xFFF1F5F9);
        AppColors.textPrimary = Color(0xFF0F172A);
        AppColors.textSecondary = Color(0xFF475569);
        AppColors.textMuted = Color(0xFF94A3B8);
        break;
      case AppTheme.darkRed:
        AppColors.primary = Color(0xFFEF4444);
        AppColors.primaryDark = Color(0xFFB91C1C);
        AppColors.backgroundDark = Color(0xFF171717);
        AppColors.cardDark = Color(0xFF262626);
        AppColors.surfaceDark = Color(0xFF404040);
        AppColors.textPrimary = Color(0xFFFAFAFA);
        AppColors.textSecondary = Color(0xFFA3A3A3);
        AppColors.textMuted = Color(0xFF737373);
        break;
    }

    // Recompute surface variants
    AppColors.surface = AppColors.primary.withValues(alpha: 0.05);
    AppColors.borderColor = AppColors.primary.withValues(alpha: 0.10);
    AppColors.borderHover = AppColors.primary.withValues(alpha: 0.30);
  }

  static AppTheme fromString(String val) {
    return AppTheme.values.firstWhere(
      (e) => e.name == val,
      orElse: () => AppTheme.darkPremium,
    );
  }
}

