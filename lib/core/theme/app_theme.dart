import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get darkTheme => _buildTheme(Brightness.dark);
  static ThemeData get lightTheme => _buildTheme(Brightness.light);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    
    final Color background = isDark ? AppColors.background : AppColors.lightBackground;
    final Color surface = isDark ? AppColors.surface : AppColors.lightSurface;
    final Color textPrimary = isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final Color textSecondary = isDark ? AppColors.textSecondary : AppColors.lightTextSecondary;
    final Color textTertiary = isDark ? AppColors.textTertiary : AppColors.lightTextTertiary;
    final Color surfaceSecondary = isDark ? AppColors.surfaceLight : AppColors.lightSurfaceSecondary;

    final baseTextTheme = (isDark ? ThemeData.dark() : ThemeData.light()).textTheme;
    final googleTextTheme = GoogleFonts.interTextTheme(baseTextTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.primaryLight,
        onSecondary: Colors.white,
        surface: surface,
        onSurface: textPrimary,
        error: AppColors.error,
        onError: Colors.white,
      ),
      textTheme: googleTextTheme.copyWith(
        displayLarge: googleTextTheme.displayLarge?.copyWith(fontSize: 32, fontWeight: FontWeight.bold, color: textPrimary),
        displayMedium: googleTextTheme.displayMedium?.copyWith(fontSize: 28, fontWeight: FontWeight.bold, color: textPrimary),
        displaySmall: googleTextTheme.displaySmall?.copyWith(fontSize: 24, fontWeight: FontWeight.bold, color: textPrimary),
        titleLarge: googleTextTheme.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w600, color: textPrimary),
        titleMedium: googleTextTheme.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w600, color: textPrimary),
        bodyLarge: googleTextTheme.bodyLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.normal, color: textPrimary),
        bodyMedium: googleTextTheme.bodyMedium?.copyWith(fontSize: 14, fontWeight: FontWeight.normal, color: textSecondary),
        bodySmall: googleTextTheme.bodySmall?.copyWith(fontSize: 12, fontWeight: FontWeight.normal, color: textTertiary),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textPrimary),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: surfaceSecondary.withOpacity(0.5), width: 1),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: TextStyle(color: textPrimary),
        menuStyle: MenuStyle(
          backgroundColor: MaterialStateProperty.all(surface),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceSecondary.withOpacity(0.5),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), 
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        labelStyle: TextStyle(color: textSecondary, fontSize: 14),
        hintStyle: TextStyle(color: textTertiary, fontSize: 14),
        floatingLabelStyle: const TextStyle(color: AppColors.primary),
      ),
    );
  }
}
