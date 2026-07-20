import 'package:flutter/material.dart';
import 'package:dostigai_flutter/core/theme_provider.dart';
import 'package:dostigai_flutter/screens/home_screen.dart';
import 'package:dostigai_flutter/screens/my_achievements_screen.dart';
import 'package:dostigai_flutter/screens/create_screen.dart';
import 'package:dostigai_flutter/screens/goals_screen.dart';
import 'package:dostigai_flutter/screens/profile_screen.dart';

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
    MyAchievementsScreen(),
    GoalsScreen(),
    CreateScreen(),
    ProfileScreen(),
  ];

  static const List<_NavItem> _navItems = [
    _NavItem(icon: Icons.explore_outlined, activeIcon: Icons.explore, label: 'Лента'),
    _NavItem(icon: Icons.emoji_events_outlined, activeIcon: Icons.emoji_events, label: 'Мои'),
    _NavItem(icon: Icons.flag_outlined, activeIcon: Icons.flag, label: 'Цели'),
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

  double _itemWidth(BuildContext context) {
    return MediaQuery.of(context).size.width / _navItems.length;
  }

  @override
  Widget build(BuildContext context) {
    const navHeight = 80.0;
    final itemWidth = _itemWidth(context);
    const circleSize = 56.0;
    const activeCircleSize = 64.0;

    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            physics: const BouncingScrollPhysics(),
            pageSnapping: false,
            children: _screens,
          ),

          // Нижняя панель с кнопками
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
              child: Row(
                children: List.generate(_navItems.length, (index) {
                  final isSelected = _currentIndex == index;
                  return SizedBox(
                    width: itemWidth,
                    height: navHeight,
                    child: Center(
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
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}