import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.burntOrange,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.burntOrange,
      onPrimary: AppColors.onBurntOrange,
      secondary: AppColors.softPeach,
      onSecondary: AppColors.onSoftPeach,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      outline: AppColors.outlineSubtle,
    ),
    scaffoldBackgroundColor: AppColors.surface,
    fontFamily: AppTypography.fontFamily,
    textTheme: AppTypography.textTheme.apply(
      bodyColor: AppColors.onSurface,
      displayColor: AppColors.onSurface,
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
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.burntOrange,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.burntOrange,
      onPrimary: AppColors.onBurntOrange,
      secondary: AppColors.darkSoftPeach,
      onSecondary: AppColors.darkOnSoftPeach,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkOnSurface,
    ),
    scaffoldBackgroundColor: AppColors.darkSurface,
    fontFamily: AppTypography.fontFamily,
    textTheme: AppTypography.textTheme.apply(
      bodyColor: AppColors.darkOnSurface,
      displayColor: AppColors.darkOnSurface,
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
