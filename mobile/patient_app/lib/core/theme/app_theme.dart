import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Builds the app-wide [ThemeData]. Every widget reads its colours, shapes
/// and text styles from here, so screens stay visually consistent.
abstract final class AppTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      primary: AppColors.blue,
      secondary: AppColors.teal,
      tertiary: AppColors.green,
      error: AppColors.emergency,
    );

    return ThemeData(
      colorScheme: colorScheme,
      appBarTheme: AppBarThemeData(
        centerTitle: true,
        backgroundColor: colorScheme.surface,
        foregroundColor: AppColors.navy,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          // 52 dp tall, full width: easy to hit for elderly or stressed users
          // (accessibility guidelines require at least 48 dp).
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: const InputDecorationThemeData(
        border: OutlineInputBorder(),
      ),
    );
  }
}