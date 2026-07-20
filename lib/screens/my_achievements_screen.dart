import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/theme_provider.dart';
import '../models/achievement.dart';
import '../data/achievements_data.dart';
import '../widgets/post_card.dart';

class MyAchievementsScreen extends StatefulWidget {
  const MyAchievementsScreen({super.key});

  @override
  State<MyAchievementsScreen> createState() => _MyAchievementsScreenState();
}

class _MyAchievementsScreenState extends State<MyAchievementsScreen> {
  late Future<List<Achievement>> _achievementsFuture;
  final AchievementsRepository _repo = AchievementsRepository();

  @override
  void initState() {
    super.initState();
    _achievementsFuture = _repo.getAchievements();
  }

  Future<void> _refreshData() async {
    setState(() {
      _achievementsFuture = _repo.getAchievements();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Achievement>>(
      future: _achievementsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: ThemeProvider.accent(context)),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(
            child: Text('Нет данных', style: TextStyle(color: Color(0xFF666666))),
          );
        }

        final allAchievements = snapshot.data!;
        // Показываем только свои достижения (текущего пользователя)
        final achievements = allAchievements.where((a) => a.userId == 'user1').toList();

        if (achievements.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: _refreshData,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              final item = achievements[index];
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: Duration(milliseconds: 300 + (index * 50)),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: 0.95 + (0.05 * value),
                    child: Opacity(
                      opacity: value,
                      child: child,
                    ),
                  );
                },
                child: PostCard(
                  achievement: item,
                  onLike: () async {
                    final updatedList = await _repo.getAchievements();
                    final target = updatedList.firstWhere((a) => a.id == item.id);
                    target.likes++;
                    await _repo.saveAchievements(updatedList);
                    setState(() {});
                  },
                  onRefresh: _refreshData,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.textMain : AppTheme.textMainLight;
    final secondaryColor = isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight;
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 72,
              color: const Color(0xFF3A3A3A),
            ),
            const SizedBox(height: 20),
            Text(
              'Пока нет достижений',
              style: TextStyle(
                color: textColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Добавьте своё первое достижение\nи начните собирать коллекцию!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: secondaryColor,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}