import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  // ============================================================
  // LIGHT THEME
  // ============================================================

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,

    brightness: Brightness.light,

    // ==========================================================
    // APP BACKGROUND
    // ==========================================================

    scaffoldBackgroundColor:
        AppColors.background,

    // ==========================================================
    // COLOR SCHEME
    // ==========================================================

    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,

      primaryContainer: AppColors.mint,
      onPrimaryContainer: AppColors.primary,

      secondary: AppColors.accent,
      onSecondary: Colors.white,

      secondaryContainer: AppColors.mint,
      onSecondaryContainer: AppColors.primary,

      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,

      error: AppColors.error,
    ),

    // ==========================================================
    // APP BAR
    // ==========================================================

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,

      elevation: 0,

      centerTitle: false,

      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),

    // ==========================================================
    // CARD THEME
    // ==========================================================

    cardTheme: CardThemeData(
      color: AppColors.surface,

      elevation: 0,

      margin: EdgeInsets.zero,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(20),
        ),
        side: BorderSide(
          color: AppColors.border,
        ),
      ),
    ),

    // ==========================================================
    // INPUT / SEARCH FIELD
    // ==========================================================

    inputDecorationTheme:
        InputDecorationTheme(
      filled: true,

      fillColor: AppColors.surface,

      contentPadding:
          const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 16,
      ),

      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(18),

        borderSide:
            const BorderSide(
          color: AppColors.border,
        ),
      ),

      enabledBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(18),

        borderSide:
            const BorderSide(
          color: AppColors.border,
        ),
      ),

      focusedBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(18),

        borderSide:
            const BorderSide(
          color: AppColors.accent,
          width: 2,
        ),
      ),

      errorBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(18),

        borderSide:
            const BorderSide(
          color: AppColors.error,
        ),
      ),

      focusedErrorBorder:
          OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(18),

        borderSide:
            const BorderSide(
          color: AppColors.error,
          width: 2,
        ),
      ),

      hintStyle:
          const TextStyle(
        color: AppColors.textMuted,
        fontSize: 14,
      ),

      prefixIconColor:
          AppColors.textSecondary,

      suffixIconColor:
          AppColors.textSecondary,
    ),

    // ==========================================================
    // ELEVATED BUTTON
    // ==========================================================

    elevatedButtonTheme:
        ElevatedButtonThemeData(
      style:
          ElevatedButton.styleFrom(
        backgroundColor:
            AppColors.accent,

        foregroundColor:
            Colors.white,

        elevation: 0,

        minimumSize:
            const Size(
          double.infinity,
          52,
        ),

        padding:
            const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),

        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(16),
        ),

        textStyle:
            const TextStyle(
          fontSize: 15,
          fontWeight:
              FontWeight.w700,
        ),
      ),
    ),

    // ==========================================================
    // FILLED BUTTON
    // ==========================================================

    filledButtonTheme:
        FilledButtonThemeData(
      style:
          FilledButton.styleFrom(
        backgroundColor:
            AppColors.accent,

        foregroundColor:
            Colors.white,

        minimumSize:
            const Size(
          double.infinity,
          52,
        ),

        padding:
            const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),

        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(16),
        ),

        textStyle:
            const TextStyle(
          fontSize: 15,
          fontWeight:
              FontWeight.w700,
        ),
      ),
    ),

    // ==========================================================
    // OUTLINED BUTTON
    // ==========================================================

    outlinedButtonTheme:
        OutlinedButtonThemeData(
      style:
          OutlinedButton.styleFrom(
        foregroundColor:
            AppColors.primary,

        minimumSize:
            const Size(
          double.infinity,
          52,
        ),

        side:
            const BorderSide(
          color: AppColors.primary,
        ),

        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(16),
        ),

        textStyle:
            const TextStyle(
          fontSize: 15,
          fontWeight:
              FontWeight.w700,
        ),
      ),
    ),

    // ==========================================================
    // CHIP THEME
    // ==========================================================

    chipTheme:
        ChipThemeData(
      backgroundColor:
          AppColors.surface,

      selectedColor:
          AppColors.primary,

      disabledColor:
          AppColors.borderLight,

      labelStyle:
          const TextStyle(
        fontSize: 13,
        color:
            AppColors.textPrimary,
      ),

      secondaryLabelStyle:
          const TextStyle(
        color: Colors.white,
        fontWeight:
            FontWeight.w600,
      ),

      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),

      shape:
          RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(30),

        side:
            const BorderSide(
          color: AppColors.border,
        ),
      ),
    ),

    // ==========================================================
    // MATERIAL 3 NAVIGATION BAR
    // ==========================================================

    navigationBarTheme:
        NavigationBarThemeData(
      backgroundColor:
          Colors.white,

      elevation: 8,

      height: 72,

      indicatorColor:
          AppColors.mint,

      labelTextStyle:
          WidgetStateProperty
              .resolveWith<TextStyle?>(
        (states) {
          if (states.contains(
            WidgetState.selected,
          )) {
            return const TextStyle(
              fontSize: 11,
              fontWeight:
                  FontWeight.w700,
              color:
                  AppColors.primary,
            );
          }

          return const TextStyle(
            fontSize: 11,
            fontWeight:
                FontWeight.w500,
            color:
                AppColors.textMuted,
          );
        },
      ),

      iconTheme:
          WidgetStateProperty
              .resolveWith<IconThemeData?>(
        (states) {
          if (states.contains(
            WidgetState.selected,
          )) {
            return const IconThemeData(
              color:
                  AppColors.primary,
              size: 24,
            );
          }

          return const IconThemeData(
            color:
                AppColors.textMuted,
            size: 23,
          );
        },
      ),
    ),

    // ==========================================================
    // DIVIDERS
    // ==========================================================

    dividerTheme:
        const DividerThemeData(
      color:
          AppColors.borderLight,

      thickness: 1,
      space: 1,
    ),

    // ==========================================================
    // ICON THEME
    // ==========================================================

    iconTheme:
        const IconThemeData(
      color:
          AppColors.textPrimary,

      size: 24,
    ),

    // ==========================================================
    // TEXT THEME
    // ==========================================================

    textTheme:
        const TextTheme(
      // --------------------------------------------------------
      // HEADLINES
      // --------------------------------------------------------

      headlineLarge:
          TextStyle(
        fontSize: 32,
        fontWeight:
            FontWeight.w800,
        color:
            AppColors.textPrimary,
        height: 1.15,
      ),

      headlineMedium:
          TextStyle(
        fontSize: 26,
        fontWeight:
            FontWeight.w800,
        color:
            AppColors.textPrimary,
        height: 1.2,
      ),

      headlineSmall:
          TextStyle(
        fontSize: 22,
        fontWeight:
            FontWeight.w700,
        color:
            AppColors.textPrimary,
        height: 1.2,
      ),

      // --------------------------------------------------------
      // TITLES
      // --------------------------------------------------------

      titleLarge:
          TextStyle(
        fontSize: 20,
        fontWeight:
            FontWeight.w700,
        color:
            AppColors.textPrimary,
      ),

      titleMedium:
          TextStyle(
        fontSize: 16,
        fontWeight:
            FontWeight.w700,
        color:
            AppColors.textPrimary,
      ),

      titleSmall:
          TextStyle(
        fontSize: 14,
        fontWeight:
            FontWeight.w700,
        color:
            AppColors.textPrimary,
      ),

      // --------------------------------------------------------
      // BODY
      // --------------------------------------------------------

      bodyLarge:
          TextStyle(
        fontSize: 16,
        color:
            AppColors.textPrimary,
        height: 1.4,
      ),

      bodyMedium:
          TextStyle(
        fontSize: 14,
        color:
            AppColors.textSecondary,
        height: 1.4,
      ),

      bodySmall:
          TextStyle(
        fontSize: 12,
        color:
            AppColors.textMuted,
        height: 1.4,
      ),

      // --------------------------------------------------------
      // LABELS
      // --------------------------------------------------------

      labelLarge:
          TextStyle(
        fontSize: 14,
        fontWeight:
            FontWeight.w700,
        color:
            AppColors.textPrimary,
      ),

      labelMedium:
          TextStyle(
        fontSize: 12,
        fontWeight:
            FontWeight.w600,
        color:
            AppColors.textSecondary,
      ),

      labelSmall:
          TextStyle(
        fontSize: 11,
        fontWeight:
            FontWeight.w500,
        color:
            AppColors.textMuted,
      ),
    ),
  );
}