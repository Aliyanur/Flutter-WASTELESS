import 'package:flutter/material.dart';

/// Хранит общие цвета, отступы и оформление экранов приложения.
abstract final class AppColors {
  static const forest = Color(0xFF176B4D);
  static const fresh = Color(0xFF48C78E);
  static const lime = Color(0xFFC7F36B);
  static const coral = Color(0xFFFF8066);
  static const cream = Color(0xFFF8F7F0);
  static const dark = Color(0xFF102B23);
  static const white = Colors.white;
}

abstract final class AppSpacing {
  static const small = 8.0;
  static const medium = 16.0;
  static const large = 24.0;
  static const radius = 24.0;
}

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.forest,
          brightness: brightness,
        ).copyWith(
          primary: isDark ? AppColors.fresh : AppColors.forest,
          secondary: AppColors.lime,
          surface: isDark ? AppColors.dark : AppColors.cream,
          onSurface: isDark ? AppColors.white : AppColors.dark,
        );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius),
    );
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: base.textTheme.copyWith(
        headlineLarge: base.textTheme.headlineLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        shape: shape,
        color: isDark ? const Color(0xFF193C30) : AppColors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
