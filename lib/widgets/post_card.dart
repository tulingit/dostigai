import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/theme_provider.dart';
import '../models/achievement.dart';
import '../screens/comments_screen.dart';
import '../screens/challenge_screen.dart';
import '../screens/user_profile_screen.dart';
import '../core/page_transitions.dart';

class PostCard extends StatefulWidget {
  final Achievement achievement;
  final Future<void> Function() onLike;
  final VoidCallback onRefresh;

  const PostCard({
    super.key,
    required this.achievement,
    required this.onLike,
    required this.onRefresh,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _liked = false;
  bool _isLiking = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.achievement;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight;
    final textColor = isDark ? AppTheme.textMain : AppTheme.textMainLight;
    final secondaryColor =
        isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight;
    
    // Определяем уровень редкости
    final rarityLevel = AppTheme.getRarityLevel(a.rarityPercent);
    final gradient = rarityLevel == RarityLevel.normal
        ? AppTheme.getGradientForCategory(a.category)
        : AppTheme.getGradientForRarity(rarityLevel);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(20),
        border: rarityLevel != RarityLevel.normal
            ? Border.all(
                color: _getRarityColor(rarityLevel),
                width: 2,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          if (rarityLevel == RarityLevel.gold)
            BoxShadow(
              color: AppTheme.rarityGold.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 0),
            ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(a, gradient, textColor, secondaryColor, rarityLevel),
              _buildImage(a.imageUrl),
              _buildDescription(a, textColor, secondaryColor),
              _buildStats(a, secondaryColor),
              _buildActions(a, secondaryColor),
              if (a.comments.isNotEmpty)
                _buildCommentPreviews(a, textColor, secondaryColor, surfaceColor),
              if (a.comments.length > 2)
                _buildViewAllComments(a, textColor, secondaryColor),
            ],
          ),
          if (rarityLevel == RarityLevel.gold)
            Positioned(
              top: 12,
              right: 12,
              child: _GoldGlowEffect(),
            ),
        ],
      ),
    );
  }

  Color _getRarityColor(RarityLevel level) {
    switch (level) {
      case RarityLevel.gold:
        return AppTheme.rarityGold;
      case RarityLevel.silver:
        return AppTheme.raritySilver;
      case RarityLevel.bronze:
        return AppTheme.rarityBronze;
      default:
        return Colors.transparent;
    }
  }

  Widget _buildHeader(
    Achievement a,
    LinearGradient gradient,
    Color textColor,
    Color secondaryColor,
    RarityLevel rarityLevel,
  ) {
    return InkWell(
      onTap: () => _openUserProfile(context, a.userName),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: gradient,
              ),
              child: Center(
                child: Text(
                  a.userName.isNotEmpty ? a.userName[0].toUpperCase() : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    a.userName,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDate(a.date),
                    style: TextStyle(color: secondaryColor, fontSize: 11),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                a.category.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openUserProfile(BuildContext context, String userName) {
    Navigator.of(context).push(
      SmoothPageTransitions.fadeSlide(
        page: UserProfileScreen(userName: userName),
      ),
    );
  }

  Widget _buildImage(String url) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final imageBg = isDark ? const Color(0xFF2A2A2A) : AppTheme.chipBackground(context);
    
    return Container(
      height: 220,
      width: double.infinity,
      decoration: BoxDecoration(
        color: imageBg,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(0),
        child: Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [imageBg, AppTheme.cardSurface(context)],
              ),
            ),
            child: const Center(
              child: Icon(Icons.image_outlined, color: Color(0xFF666666), size: 48),
            ),
          ),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
                color: const Color(0xFFFF5E00),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDescription(
    Achievement a,
    Color textColor,
    Color secondaryColor,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            a.title,
            style: TextStyle(
              color: textColor,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (a.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              a.description,
              style: TextStyle(color: secondaryColor, fontSize: 13, height: 1.4),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStats(Achievement a, Color secondaryColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          Icon(Icons.favorite, size: 14, color: a.likes > 0 ? Colors.red : secondaryColor),
          const SizedBox(width: 4),
          Text('${a.likes}', style: TextStyle(color: secondaryColor, fontSize: 12)),
          const SizedBox(width: 16),
          Icon(Icons.comment_outlined, size: 14, color: secondaryColor),
          const SizedBox(width: 4),
          Text('${a.comments.length}', style: TextStyle(color: secondaryColor, fontSize: 12)),
          const Spacer(),
          Icon(Icons.whatshot, size: 14, color: const Color(0xFFFF5E00)),
          const SizedBox(width: 4),
          Text('${a.rarityPercent.toStringAsFixed(1)}%', style: TextStyle(color: secondaryColor, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildActions(
    Achievement a,
    Color secondaryColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _actionButton(
            icon: _liked ? Icons.favorite : Icons.favorite_outline,
            label: _liked ? 'Вам понравилось' : 'Нравится',
            color: _liked ? Colors.red : secondaryColor,
            onTap: () async {
              if (_isLiking) return;
              final wasLiked = _liked;
              setState(() {
                _isLiking = true;
                _liked = !_liked;
                // Обновляем счётчик лайков локально
                if (_liked) {
                  a.likes++;
                } else {
                  a.likes--;
                }
              });
              await widget.onLike();
              if (!mounted) return;
              setState(() => _isLiking = false);
              
              // Показываем уведомление если убрали лайк
              if (wasLiked && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Лайк убран'),
                    backgroundColor: Colors.grey,
                    duration: const Duration(seconds: 1),
                  ),
                );
              }
            },
          ),
          _actionButton(
            icon: Icons.comment_outlined,
            label: 'Коммент.',
            color: secondaryColor,
            onTap: () => _openComments(context, a),
          ),
          _actionButton(
            icon: Icons.sports_kabaddi,
            label: 'Челлендж',
            color: secondaryColor,
            onTap: () => _openChallenge(context, a),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentPreviews(
    Achievement a,
    Color textColor,
    Color secondaryColor,
    Color surfaceColor,
  ) {
    final previewComments = a.comments.take(2).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final commentAvatarBg = isDark ? const Color(0xFF3A3A3A) : AppTheme.chipBackground(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(
        children: previewComments.map((c) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: commentAvatarBg,
                  ),
                  child: Center(
                    child: Text(
                      c.userName.isNotEmpty ? c.userName[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '${c.userName} ',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(
                          text: c.text,
                          style: TextStyle(
                            color: secondaryColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildViewAllComments(
    Achievement a,
    Color textColor,
    Color secondaryColor,
  ) {
    return GestureDetector(
      onTap: () => _openComments(context, a),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: Text(
          'Посмотреть все комментарии (${a.comments.length})',
          style: TextStyle(
            color: ThemeProvider.accent(context),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  void _openComments(BuildContext context, Achievement achievement) {
    Navigator.of(context).push(
      SmoothPageTransitions.fadeScale(
        page: CommentsScreen(
          achievement: achievement,
          onRefresh: widget.onRefresh,
        ),
      ),
    );
  }

  void _openChallenge(BuildContext context, Achievement achievement) {
    Navigator.of(context).push(
      SmoothPageTransitions.fadeScale(
        page: ChallengeScreen(
          achievement: achievement,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'только что';
    if (diff.inMinutes < 60) return '${diff.inMinutes} мин. назад';
    if (diff.inHours < 24) return '${diff.inHours} ч. назад';
    if (diff.inDays == 1) return 'вчера';
    if (diff.inDays < 7) return '${diff.inDays} дн. назад';
    return '${date.day}.${date.month}.${date.year}';
  }
}

/// Эффект сияния для золотых достижений
class _GoldGlowEffect extends StatefulWidget {
  @override
  State<_GoldGlowEffect> createState() => _GoldGlowEffectState();
}

class _GoldGlowEffectState extends State<_GoldGlowEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 0.8).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.rarityGold.withValues(alpha: _animation.value),
            boxShadow: [
              BoxShadow(
                color: AppTheme.rarityGold.withValues(alpha: _animation.value * 0.5),
                blurRadius: 12,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(
            Icons.star,
            color: Colors.white,
            size: 16,
          ),
        );
      },
    );
  }
}
