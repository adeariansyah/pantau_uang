import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'SpaceMono',
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        secondary: AppColors.income,
        onSecondary: AppColors.onPrimary,
        error: AppColors.expense,
        surface: AppColors.background,
        onSurface: AppColors.textPrimary,
      ),

      // Skala tipografi
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: .w700,
          color: AppColors.textPrimary,
          letterSpacing: -0.6,
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          fontWeight: .w700,
          color: AppColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: .w700,
          color: AppColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: .w400,
          color: AppColors.textPrimary,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: .w400,
          color: AppColors.textMuted,
        ),
        labelSmall: TextStyle(
          fontSize: 12,
          fontWeight: .w700,
          color: AppColors.textPrimary,
          letterSpacing: 1.8,
        ),
      ),

      // AppBar
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),

      // Primary button
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: const RoundedRectangleBorder(borderRadius: .zero),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: const TextStyle(
            fontFamily: 'SpaceMono',
            fontSize: 12,
            fontWeight: .w700,
            letterSpacing: 1.8,
          ),
        ),
      ),

      // secondary button
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1),
          shape: const RoundedRectangleBorder(borderRadius: .zero),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: const TextStyle(
            fontFamily: 'SpaceMono',
            fontSize: 12,
            fontWeight: .w700,
            letterSpacing: 1.8,
          ),
        ),
      ),

      // floating action button
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: .zero),
      ),

      // input
      inputDecorationTheme: const InputDecorationTheme(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 10),
        hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 14),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.primary, width: 1),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.expense, width: 1.5),
        ),
        focusedErrorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.expense, width: 2),
        ),
      ),

      // bottom navbar
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceContainer,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.income,
        unselectedItemColor: AppColors.textPrimary.withValues(alpha: 0.6),
        selectedLabelStyle: const TextStyle(
          fontFamily: 'SpaceMono',
          fontSize: 11,
          fontWeight: .w700,
          letterSpacing: 1.2,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'SpaceMono',
          fontSize: 11,
          fontWeight: .w400,
          letterSpacing: 1.2,
        ),
      ),

      // Modal bottom sheet
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: .zero),
      ),
    );
  }
}
