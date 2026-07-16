import 'package:flutter/material.dart';
import 'theme.dart';

/// Тип темы
enum ThemeModeSetting {
  system('Системная', Icons.settings_brightness),
  dark('Тёмная', Icons.dark_mode),
  light('Светлая', Icons.light_mode);

  final String label;
  final IconData icon;
  const ThemeModeSetting(this.label, this.icon);
}

/// Настраиваемая цветовая RGB-палитра
class AccentColors {
  final Color primary;
  final Color secondary;
  final Color gradientStart;
  final Color gradientEnd;

  const AccentColors({
    required this.primary,
    required this.secondary,
    required this.gradientStart,
    required this.gradientEnd,
  });

  /// Стандартный оранжевый
  static const orange = AccentColors(
    primary: Color(0xFFFF5E00),
    secondary: Color(0xFFFFAB00),
    gradientStart: Color(0xFFFF5E00),
    gradientEnd: Color(0xFFFFAB00),
  );

  /// Зелёный
  static const green = AccentColors(
    primary: Color(0xFF00C853),
    secondary: Color(0xFF69F0AE),
    gradientStart: Color(0xFF00C853),
    gradientEnd: Color(0xFF69F0AE),
  );

  /// Синий
  static const blue = AccentColors(
    primary: Color(0xFF2979FF),
    secondary: Color(0xFF82B1FF),
    gradientStart: Color(0xFF2979FF),
    gradientEnd: Color(0xFF82B1FF),
  );

  /// Розовый
  static const pink = AccentColors(
    primary: Color(0xFFFF4081),
    secondary: Color(0xFFFF80AB),
    gradientStart: Color(0xFFFF4081),
    gradientEnd: Color(0xFFFF80AB),
  );

  /// Фиолетовый
  static const purple = AccentColors(
    primary: Color(0xFFAA00FF),
    secondary: Color(0xFFD500F9),
    gradientStart: Color(0xFFAA00FF),
    gradientEnd: Color(0xFFD500F9),
  );

  /// Красный
  static const red = AccentColors(
    primary: Color(0xFFFF1744),
    secondary: Color(0xFFFF5252),
    gradientStart: Color(0xFFFF1744),
    gradientEnd: Color(0xFFFF5252),
  );

  /// Все предустановки
  static const List<AccentColors> presets = [
    orange,
    green,
    blue,
    pink,
    purple,
    red,
  ];

  /// Создать из RGB
  factory AccentColors.fromRGB(int r, int g, int b) {
    final primary = Color.fromARGB(255, r.clamp(0, 255), g.clamp(0, 255), b.clamp(0, 255));
    // Вторичный: светлее на 30%
    final hr = (r + (255 - r) * 0.6).round().clamp(0, 255);
    final hg = (g + (255 - g) * 0.6).round().clamp(0, 255);
    final hb = (b + (255 - b) * 0.6).round().clamp(0, 255);
    final secondary = Color.fromARGB(255, hr, hg, hb);
    return AccentColors(
      primary: primary,
      secondary: secondary,
      gradientStart: primary,
      gradientEnd: secondary,
    );
  }

  Map<String, dynamic> toJson() => {
        'r': primary.r.toInt(),
        'g': primary.g.toInt(),
        'b': primary.b.toInt(),
      };

  factory AccentColors.fromJson(Map<String, dynamic> json) =>
      AccentColors.fromRGB(json['r'] as int, json['g'] as int, json['b'] as int);
}

/// InheritedWidget для доступа к смене темы и цвета из любого места
class ThemeProvider extends InheritedWidget {
  final ThemeModeSetting themeMode;
  final ValueChanged<ThemeModeSetting> onThemeChanged;
  final AccentColors accentColors;
  final ValueChanged<AccentColors> onAccentColorsChanged;

  const ThemeProvider({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
    required this.accentColors,
    required this.onAccentColorsChanged,
    required super.child,
  });

  static ThemeProvider? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ThemeProvider>();
  }

  /// Главный акцентный цвет (например для кнопок)
  static Color accent(BuildContext context) {
    return of(context)?.accentColors.primary ?? AppTheme.accent;
  }

  /// Вторичный акцентный
  static Color accentSecondary(BuildContext context) {
    return of(context)?.accentColors.secondary ?? AppTheme.accentSecondary;
  }

  /// Старт градиента
  static Color gradientStart(BuildContext context) {
    return of(context)?.accentColors.gradientStart ?? AppTheme.accent;
  }

  /// Конец градиента
  static Color gradientEnd(BuildContext context) {
    return of(context)?.accentColors.gradientEnd ?? AppTheme.accentSecondary;
  }

  /// Градиент из акцентных цветов
  static LinearGradient primaryGradient(BuildContext context) {
    return LinearGradient(
      colors: [accent(context), accentSecondary(context)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  @override
  bool updateShouldNotify(ThemeProvider oldWidget) =>
      themeMode != oldWidget.themeMode ||
      accentColors.primary.toARGB32() != oldWidget.accentColors.primary.toARGB32();
}

/// Получить ThemeData по настройке темы
ThemeData getThemeDataFromMode(ThemeModeSetting mode) {
  switch (mode) {
    case ThemeModeSetting.light:
      return AppTheme.lightTheme;
    case ThemeModeSetting.system:
    case ThemeModeSetting.dark:
      return AppTheme.darkTheme;
  }
}

/// Применить акцентные цвета к теме
ThemeData applyAccentToTheme(ThemeData theme, AccentColors colors) {
  return theme.copyWith(
    colorScheme: theme.colorScheme.copyWith(
      primary: colors.primary,
      secondary: colors.secondary,
    ),
  );
}