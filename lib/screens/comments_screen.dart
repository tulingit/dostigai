import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/theme_provider.dart';
import '../models/achievement.dart';
import '../data/achievements_data.dart';
import '../screens/user_profile_screen.dart';

class CommentsScreen extends StatefulWidget {
  final Achievement achievement;
  final VoidCallback onRefresh;

  const CommentsScreen({
    super.key,
    required this.achievement,
    required this.onRefresh,
  });

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final TextEditingController _commentController = TextEditingController();
  final AchievementsRepository _repo = AchievementsRepository();
  late List<Comment> _comments;

  @override
  void initState() {
    super.initState();
    _comments = List.from(widget.achievement.comments);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _addComment(String text) async {
    if (text.trim().isEmpty) return;

    final newComment = Comment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: 'user1',
      userName: 'Михаил',
      text: text.trim(),
      date: DateTime.now(),
    );

    final updatedList = await _repo.getAchievements();
    if (!mounted) return;
    final target = updatedList.firstWhere((a) => a.id == widget.achievement.id);
    target.comments = List.from(target.comments)..add(newComment);
    await _repo.saveAchievements(updatedList);

    if (!mounted) return;
    setState(() {
      _comments.add(newComment);
      widget.achievement.comments = List.from(_comments);
    });
    _commentController.clear();
    widget.onRefresh();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final surfaceColor = AppTheme.cardSurface(context);
    final textColor = isDark ? AppTheme.textMain : AppTheme.textMainLight;
    final secondaryColor =
        isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          'Комментарии',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          // Список комментариев
          Expanded(
            child: _comments.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline,
                            size: 64, color: AppTheme.cardBorder(context)),
                        const SizedBox(height: 16),
                        Text(
                          'Нет комментариев',
                          style: TextStyle(
                              color: textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Будьте первым, кто оставит комментарий',
                          style:
                              TextStyle(color: secondaryColor, fontSize: 13),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _comments.length,
                    itemBuilder: (context, index) {
                      final c = _comments[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.chipBackground(context),
                              ),
                              child: Center(
                                child: Text(
                                  c.userName.isNotEmpty
                                      ? c.userName[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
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
                                  Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) => UserProfileScreen(userName: c.userName),
                                            ),
                                          );
                                        },
                                        child: Text(
                                          c.userName,
                                          style: TextStyle(
                                            color: textColor,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        _formatDate(c.date),
                                        style: TextStyle(
                                          color: secondaryColor,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    c.text,
                                    style: TextStyle(
                                      color: secondaryColor,
                                      fontSize: 13,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // Поле ввода
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            decoration: BoxDecoration(
              color: surfaceColor,
              border: Border(
                top: BorderSide(
                  color: AppTheme.cardBorder(context).withValues(alpha: 0.5),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    style: TextStyle(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Написать комментарий...',
                      hintStyle: TextStyle(color: secondaryColor, fontSize: 14),
                      filled: true,
                      fillColor: AppTheme.inputFill(context),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(
                            color: ThemeProvider.accent(context), width: 1),
                      ),
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (value) => _addComment(value),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _addComment(_commentController.text),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ThemeProvider.accent(context),
                    ),
                    child: const Icon(
                      Icons.send,
                      color: Colors.white,
                      size: 18,
                    ),
                ),
                ),
              ],
            ),
          ),
        ],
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