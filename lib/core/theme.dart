import 'package:flutter/material.dart';

class AppTheme {
  // Цвета в духе Яндекс Музыки (тёмная тема, насыщенные градиенты)
  static const Color primaryDark = Color(0xFF121212); // Почти чёрный фон
  static const Color surfaceDark = Color(0xFF1E1E1E); // Фон контейнеров
  static const Color textMain = Color(0xFFFFFFFF);    // Белый текст
  static const Color textSecondary = Color(0xFFB3B3B3); // Серый текст

  // Цвета для светлой темы
  static const Color primaryLight = Color(0xFFF5F5F5);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textMainLight = Color(0xFF121212);
  static const Color textSecondaryLight = Color(0xFF666666);

  // Универсальные цвета плашек/карточек, зависящие от темы
  static Color cardSurface(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFFFFFF);
  }

  static Color cardBorder(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE8E8E8);
  }

  static Color inputFill(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5);
  }

  static Color chipBackground(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF2A2A2A) : const Color(0xFFEEEEEE);
  }

  // Акцентный цвет (оранжевый)
  static const Color accent = Color(0xFFFF5E00);
  static const Color accentSecondary = Color(0xFFFFAB00);

  // Градиенты для карточек (как переливы в Яндекс Музыке)
  static LinearGradient gradientSport = const LinearGradient(
    colors: [Color(0xFF00C8FF), Color(0xFF4A90E2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient gradientExtreme = const LinearGradient(
    colors: [Color(0xFFFF5E00), Color(0xFFFFAB00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient gradientLife = const LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF56CDFA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Получаем градиент по категории
  static LinearGradient getGradientForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'sport':
        return gradientSport;
      case 'extreme':
        return gradientExtreme;
      default:
        return gradientLife;
    }
  }

  /// Тёмная тема Material
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: primaryDark,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accentSecondary,
        surface: surfaceDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      dividerColor: const Color(0xFF2A2A2A),
    );
  }

  /// Светлая тема Material
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: primaryLight,
      colorScheme: const ColorScheme.light(
        primary: accent,
        secondary: accentSecondary,
        surface: surfaceLight,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      dividerColor: const Color(0xFFE0E0E0),
    );
  }
}