import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/theme_provider.dart';
import '../models/achievement.dart';
import '../data/achievements_data.dart';

class UserProfileScreen extends StatefulWidget {
  final String userName;
  final String? userId;

  const UserProfileScreen({
    super.key,
    required this.userName,
    this.userId,
  });

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  late Future<List<Achievement>> _userAchievementsFuture;
  final AchievementsRepository _repo = AchievementsRepository();

  @override
  void initState() {
    super.initState();
    _loadUserAchievements();
  }

  void _loadUserAchievements() {
    _userAchievementsFuture = _repo.getAchievements().then((all) {
      return all.where((a) => a.userName == widget.userName).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.textMain : AppTheme.textMainLight;
    final secondaryColor =
        isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight;
    final bgColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      body: FutureBuilder<List<Achievement>>(
        future: _userAchievementsFuture,
        builder: (context, snapshot) {
          final achievements = snapshot.data ?? [];
          final userLocation = achievements
              .where((a) => a.location != null && a.location!.isNotEmpty)
              .map((a) => a.location!)
              .toSet()
              .toList();
          
          return Stack(
            children: [
              // Основной контент
              CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // Шапка с обложкой
                  _buildCoverHeader(textColor),
                  
                  // Контент
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        const SizedBox(height: 70), // Отступ для аватара
                        
                        // Имя и основная информация
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            children: [
                              Text(
                                widget.userName,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (userLocation.isNotEmpty)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.location_on, 
                                         color: ThemeProvider.accent(context), 
                                         size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      userLocation.first,
                                      style: TextStyle(
                                        color: secondaryColor,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              const SizedBox(height: 12),
                              Text(
                                'Участник сообщества',
                                style: TextStyle(
                                  color: secondaryColor,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Кнопки действий (как в Telegram/VK)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    // TODO: Открыть чат
                                  },
                                  icon: const Icon(Icons.message_outlined, size: 20),
                                  label: const Text('Написать'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: ThemeProvider.accent(context),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                        decoration: BoxDecoration(
                          color: AppTheme.chipBackground(context),
                          shape: BoxShape.circle,
                        ),
                                child: IconButton(
                                  onPressed: () {
                                    // TODO: Поделиться профилем
                                  },
                                  icon: Icon(Icons.share_outlined, 
                                       color: ThemeProvider.accent(context), 
                                       size: 20),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Статистика
                        _buildStatsSection(textColor, secondaryColor),
                        const SizedBox(height: 20),
                        
                        // Локации
                        if (userLocation.length > 1)
                          _buildLocationsSection(textColor, secondaryColor, userLocation),
                        const SizedBox(height: 20),
                        
                        // Достижения
                        _buildAchievementsSection(textColor, secondaryColor),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
              
              // Аватарка поверх шапки
              Positioned(
                top: 120,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          ThemeProvider.accent(context),
                          ThemeProvider.accentSecondary(context),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: bgColor, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        widget.userName.isNotEmpty ? widget.userName[0].toUpperCase() : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCoverHeader(Color textColor) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: false,
      floating: false,
      stretch: true,
      backgroundColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                ThemeProvider.accent(context),
                ThemeProvider.accentSecondary(context).withValues(alpha: 0.8),
                const Color(0xFF121212).withValues(alpha: 0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.4, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Декоративные круги
              Positioned(
                top: -40,
                right: -20,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        ThemeProvider.accent(context).withValues(alpha: 0.15),
                        Colors.transparent,
                      ],
                      begin: Alignment.center,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 20,
                left: -30,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        ThemeProvider.accentSecondary(context).withValues(alpha: 0.1),
                        Colors.transparent,
                      ],
                      begin: Alignment.center,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSection(Color textColor, Color secondaryColor) {
    return FutureBuilder<List<Achievement>>(
      future: _userAchievementsFuture,
      builder: (context, snapshot) {
        final achievements = snapshot.data ?? [];
        final totalLikes = achievements.fold<int>(0, (sum, a) => sum + a.likes);
        final categories = achievements.map((a) => a.category).toSet().length;
        
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.cardSurface(context),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                icon: Icons.emoji_events,
                value: '${achievements.length}',
                label: 'Достижений',
                textColor: textColor,
              ),
              _buildStatItem(
                icon: Icons.favorite,
                value: '$totalLikes',
                label: 'Лайков',
                textColor: textColor,
              ),
              _buildStatItem(
                icon: Icons.category,
                value: '$categories',
                label: 'Категорий',
                textColor: textColor,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color textColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryColor = isDark ? const Color(0xFF666666) : AppTheme.textSecondaryLight;
    
    return Column(
      children: [
        Icon(icon, color: ThemeProvider.accent(context), size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: secondaryColor,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildLocationsSection(Color textColor, Color secondaryColor, List<String> locations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Где участвовал',
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardSurface(context),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(Icons.location_on, color: ThemeProvider.accent(context), size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: locations
                      .map((loc) => Chip(
                            label: Text(loc, style: const TextStyle(fontSize: 12)),
                            backgroundColor: ThemeProvider.accent(context).withValues(alpha: 0.15),
                            labelStyle: TextStyle(color: ThemeProvider.accent(context)),
                          ))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementsSection(Color textColor, Color secondaryColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Достижения',
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<Achievement>>(
          future: _userAchievementsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(color: Color(0xFFFF5E00)),
                ),
              );
            }

            final achievements = snapshot.data ?? [];

            if (achievements.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: AppTheme.cardSurface(context),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.emoji_events_outlined,
                          size: 48, color: AppTheme.cardBorder(context)),
                      const SizedBox(height: 12),
                      Text(
                        'Пока нет достижений',
                        style: TextStyle(color: secondaryColor, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Сортируем по редкости
            final sorted = List<Achievement>.from(achievements)
              ..sort((a, b) => b.rarityPercent.compareTo(a.rarityPercent));

            return Column(
              children: [
                // Самые редкие
                if (sorted.length >= 3)
                  _buildRarestAchievements(sorted.take(3).toList(), textColor, secondaryColor),
                const SizedBox(height: 12),
                
                // Все достижения
                ...sorted.map((achievement) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _AchievementTile(achievement: achievement),
                    )),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildRarestAchievements(List<Achievement> achievements, Color textColor, Color secondaryColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ThemeProvider.accent(context).withValues(alpha: 0.2),
            ThemeProvider.accentSecondary(context).withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ThemeProvider.accent(context).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.star, color: ThemeProvider.accent(context), size: 20),
              const SizedBox(width: 8),
              Text(
                'Самые редкие',
                style: TextStyle(
                  color: ThemeProvider.accent(context),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...achievements.map((a) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppTheme.getGradientForCategory(a.category),
                      ),
                      child: Center(
                        child: Text(
                          a.title[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.title,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${a.rarityPercent.toStringAsFixed(0)}% редкость',
                            style: TextStyle(
                              color: secondaryColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.whatshot, color: ThemeProvider.accent(context), size: 18),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  final Achievement achievement;

  const _AchievementTile({required this.achievement});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.textMain : AppTheme.textMainLight;
    final secondaryColor =
        isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.getGradientForCategory(achievement.category),
            ),
            child: Center(
              child: Text(
                achievement.title[0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  achievement.description,
                  style: TextStyle(
                    color: secondaryColor,
                    fontSize: 13,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(Icons.favorite, color: ThemeProvider.accent(context), size: 16),
              Text(
                '${achievement.likes}',
                style: TextStyle(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}