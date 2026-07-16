import 'package:flutter/material.dart';
import '../models/achievement.dart'; // Убедись, что модель Achievement есть
import '../core/theme.dart';

typedef OnLikeCallback = Future<void> Function();
typedef OnCommentCallback = VoidCallback;

class AchievementCard extends StatelessWidget {
  final Achievement achievement;
  final OnLikeCallback onLike;
  final OnCommentCallback onComment;

  const AchievementCard({
    super.key,
    required this.achievement,
    required this.onLike,
    required this.onComment,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = AppTheme.getGradientForCategory(achievement.category);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0x30000000),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Градиентная подложка
            Container(
              decoration: BoxDecoration(gradient: gradient),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x80000000), // Полупрозрачный чёрный сверху
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Контент поверх градиента
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          achievement.category.toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        '${achievement.rarityPercent.toStringAsFixed(0)}% редкости',
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    achievement.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatDate(achievement.date),
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                  ),
                  const Spacer(),
                  // Строка взаимодействия
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.favorite,
                          color: achievement.likes > 0 ? Colors.red : Colors.white.withValues(alpha: 0.6),
                          size: 24,
                        ),
                        onPressed: () => onLike(),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${achievement.likes}',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.comment_outlined, color: Colors.white, size: 24),
                        onPressed: () => onComment(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Сегодня';
    } else if (difference.inDays == 1) {
      return 'Вчера';
    }
    return '${difference.inDays} дн. назад';
  }
}
