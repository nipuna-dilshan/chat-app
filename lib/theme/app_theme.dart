import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.burntOrange,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.burntOrange,
          onPrimary: AppColors.onBurntOrange,
          secondary: AppColors.softPeach,
          onSecondary: AppColors.onSoftPeach,
          surface: AppColors.surface,
          onSurface: AppColors.onSurface,
          onSurfaceVariant: AppColors.onSurfaceMuted,
          outline: AppColors.outlineSubtle,
        ),
    scaffoldBackgroundColor: AppColors.surface,
    fontFamily: AppTypography.fontFamily,
    textTheme: AppTypography.textTheme.apply(
      bodyColor: AppColors.onSurface,
      displayColor: AppColors.onSurface,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceCard,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      hintStyle: AppTypography.textTheme.bodyLarge?.copyWith(
        color: AppColors.onSurfaceMuted,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        borderSide: BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.burntOrange,
        foregroundColor: AppColors.onBurntOrange,
        elevation: 0,
        shape: const StadiumBorder(),
      ),
    ),
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.burntOrange,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.burntOrange,
          onPrimary: AppColors.onBurntOrange,
          secondary: AppColors.darkSoftPeach,
          onSecondary: AppColors.darkOnSoftPeach,
          surface: AppColors.darkSurface,
          onSurface: AppColors.darkOnSurface,
          onSurfaceVariant: AppColors.darkOnSurfaceMuted,
        ),
    scaffoldBackgroundColor: AppColors.darkSurface,
    fontFamily: AppTypography.fontFamily,
    textTheme: AppTypography.textTheme.apply(
      bodyColor: AppColors.darkOnSurface,
      displayColor: AppColors.darkOnSurface,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkSurfaceCard,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      hintStyle: AppTypography.textTheme.bodyLarge?.copyWith(
        color: AppColors.darkOnSurfaceMuted,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        borderSide: BorderSide.none,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.burntOrange,
        foregroundColor: AppColors.onBurntOrange,
        elevation: 0,
        shape: const StadiumBorder(),
      ),
    ),
  );
}
