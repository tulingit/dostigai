import 'package:flutter/material.dart';
import 'package:dostigai_flutter/core/theme.dart';
import 'package:dostigai_flutter/screens/home_screen.dart';
import 'package:dostigai_flutter/screens/profile_screen.dart';
import 'package:dostigai_flutter/screens/create_screen.dart';

void main() {
  runApp(const DostigaiApp());
}

class DostigaiApp extends StatelessWidget {
  const DostigaiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Достигай',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppTheme.primaryDark,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Colors.white,
        ),
      ),
      home: const BottomNav(), // Теперь это точно видно, потому что класс ниже
    );
  }
}

// 👇 Вот он, тот самый BottomNav, но теперь он прямо здесь, в main.dart
class BottomNav extends StatefulWidget {
  const BottomNav({super.key});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  int _currentIndex = 0;
  final List<Widget> _screens = [
    const HomeScreen(),
    const ProfileScreen(),
    const CreateScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        backgroundColor: AppTheme.surfaceDark,
        selectedItemColor: Colors.white,
        unselectedItemColor: AppTheme.textSecondary,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Лента'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Профиль'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle), label: 'Создать'),
        ],
      ),
    );
  }
}
