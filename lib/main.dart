import 'package:flutter/material.dart';
import 'package:dostigai_flutter/core/theme.dart';
import 'package:dostigai_flutter/core/theme_provider.dart';
import 'package:dostigai_flutter/screens/home_screen.dart';
import 'package:dostigai_flutter/screens/profile_screen.dart';
import 'package:dostigai_flutter/screens/create_screen.dart';

void main() {
  runApp(const DostigaiApp());
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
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
        home: const BottomNav(),
      ),
    );
  }
}

class BottomNav extends StatefulWidget {
  const BottomNav({super.key});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  late PageController _pageController;
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    CreateScreen(),
    ProfileScreen(),
  ];

  static const List<_NavItem> _navItems = [
    _NavItem(icon: Icons.explore_outlined, activeIcon: Icons.explore, label: 'Лента'),
    _NavItem(icon: Icons.add_circle_outline, activeIcon: Icons.add_circle, label: 'Создать'),
    _NavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Профиль'),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0, viewportFraction: 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentIndex = index);
  }

  void _onNavTap(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const navHeight = 80.0;
    const circleSize = 56.0;
    const activeCircleSize = 64.0;
    const spacing = 24.0;

    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            children: _screens,
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: navHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.5),
                    Theme.of(context).scaffoldBackgroundColor,
                  ],
                ),
              ),
              child: _buildCarousel(
                size: size,
                navHeight: navHeight,
                circleSize: circleSize,
                activeCircleSize: activeCircleSize,
                spacing: spacing,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarousel({
    required Size size,
    required double navHeight,
    required double circleSize,
    required double activeCircleSize,
    required double spacing,
  }) {
    final centerX = size.width / 2;

    return Stack(
      clipBehavior: Clip.none,
      children: List.generate(_navItems.length, (index) {
        final offset = (index - _currentIndex).toDouble();
        final isSelected = offset == 0;

        double pos;
        if (offset >= 2) {
          pos = offset - 3;
        } else if (offset <= -2) {
          pos = offset + 3;
        } else {
          pos = offset;
        }

        final double left = centerX -
            activeCircleSize / 2 +
            pos * (activeCircleSize + spacing);

        return AnimatedPositioned(
          key: ValueKey(index),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOutCubic,
          left: left,
          top: (navHeight - (isSelected ? activeCircleSize : circleSize)) / 2,
          child: GestureDetector(
            onTap: () => _onNavTap(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOutCubic,
              width: isSelected ? activeCircleSize : circleSize,
              height: isSelected ? activeCircleSize : circleSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isSelected
                    ? ThemeProvider.primaryGradient(context)
                    : null,
                color: isSelected ? null : const Color(0xFF2A2A2A),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: ThemeProvider.accent(context).withValues(alpha: 0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isSelected ? _navItems[index].activeIcon : _navItems[index].icon,
                    color: isSelected ? Colors.white : const Color(0xFF666666),
                    size: isSelected ? 28 : 22,
                  ),
                  if (isSelected) ...[
                    const SizedBox(height: 2),
                    Text(
                      _navItems[index].label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}