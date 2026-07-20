import 'package:flutter/material.dart';
import 'package:dostigai_flutter/core/theme.dart';
import 'package:dostigai_flutter/core/theme_provider.dart';
import 'package:dostigai_flutter/screens/splash_screen.dart';
import 'package:dostigai_flutter/widgets/animated_gradient_background.dart';

void main() {
  runApp(const DostigaiApp());
}

class DostigaiApp extends StatefulWidget {
  const DostigaiApp({super.key});

  @override
  State<DostigaiApp> createState() => _DostigaiAppState();
}

class _DostigaiAppState extends State<DostigaiApp> {
  ThemeModeSetting _themeMode = ThemeModeSetting.dark;
  AccentColors _accentColors = AccentColors.orange;

  void _changeTheme(ThemeModeSetting mode) {
    setState(() => _themeMode = mode);
  }

  void _changeAccentColors(AccentColors colors) {
    setState(() => _accentColors = colors);
  }

  @override
  Widget build(BuildContext context) {
    return ThemeProvider(
      themeMode: _themeMode,
      onThemeChanged: _changeTheme,
      accentColors: _accentColors,
      onAccentColorsChanged: _changeAccentColors,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Достигай',
        theme: applyAccentToTheme(
          AppTheme.lightTheme,
          _accentColors,
        ),
        darkTheme: applyAccentToTheme(
          AppTheme.darkTheme,
          _accentColors,
        ),
        themeMode: _themeMode == ThemeModeSetting.system
            ? ThemeMode.system
            : (_themeMode == ThemeModeSetting.dark ? ThemeMode.dark : ThemeMode.light),
        home: const SplashScreen(),
        builder: (context, child) {
          return AnimatedGradientBackground(
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}