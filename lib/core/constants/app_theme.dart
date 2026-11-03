import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bg1,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.gold,
      secondary: AppColors.accent,
      surface: AppColors.bg3,
      error: AppColors.danger,
    ),
    fontFamily: 'Nunito',
    textTheme: const TextTheme(
      displayLarge:  TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: AppColors.textPrimary, letterSpacing: -1),
      displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
      displaySmall:  TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
      headlineLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
      headlineMedium:TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
      headlineSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
      titleLarge:    TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
      titleMedium:   TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
      titleSmall:    TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
      bodyLarge:     TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
      bodyMedium:    TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.textSecondary),
      bodySmall:     TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.textMuted),
      labelLarge:    TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.bg0),
    ),
    cardTheme: CardThemeData(
      color: AppColors.bg3,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: EdgeInsets.zero,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: 'Nunito', fontWeight: FontWeight.w900,
        fontSize: 18, color: AppColors.textPrimary,
      ),
    ),
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
  );
}
