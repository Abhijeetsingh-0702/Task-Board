import 'package:material_ui/material_ui.dart';

import 'style.dart';

class AppTheme {
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColor.primaryButtonEnd,
        brightness: Brightness.dark,
        surface: AppColor.bg6,
      ),
      scaffoldBackgroundColor: AppColor.bg6,
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: AppColor.textWhite),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColor.inputfill,
        hintStyle: const TextStyle(color: AppColor.textMuted),
        labelStyle: const TextStyle(color: AppColor.textMuted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColor.inputborder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColor.primaryButton),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColor.primaryButton,
          foregroundColor: AppColor.bg6,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColor.primaryButtonEnd,
          foregroundColor: AppColor.textWhite,
        ),
      ),
    );
  }
}
