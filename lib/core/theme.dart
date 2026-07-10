import 'package:flutter/material.dart';

class AppTheme {
  // Цвета в духе Яндекс Музыки (тёмная тема, насыщенные градиенты)
  static const Color primaryDark = Color(0xFF121212); // Почти чёрный фон
  static const Color surfaceDark = Color(0xFF1E1E1E); // Фон контейнеров
  static const Color textMain = Color(0xFFFFFFFF);    // Белый текст
  static const Color textSecondary = Color(0xFFB3B3B3); // Серый текст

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
}
