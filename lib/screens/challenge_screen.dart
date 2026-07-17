import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/theme_provider.dart';
import '../models/achievement.dart';

class ChallengeScreen extends StatefulWidget {
  final Achievement achievement;

  const ChallengeScreen({
    super.key,
    required this.achievement,
  });

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _sendChallenge() async {
    if (_descriptionController.text.trim().isEmpty) return;

    setState(() => _isSending = true);

    // Симуляция отправки админу
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor:
            Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF1E1E1E)
                : Colors.white,
        title: Text(
          'Челлендж отправлен!',
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
          ),
        ),
        content: Text(
          'Ваш челлендж отправлен администратору на проверку.\n\n'
          'Статус: ожидает подтверждения',
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFFB3B3B3)
                : const Color(0xFF666666),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: Text(
              'Отлично!',
              style: TextStyle(color: ThemeProvider.accent(context)),
            ),
          ),
        ],
      ),
    );

    setState(() => _isSending = false);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.achievement;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final surfaceColor = isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight;
    final textColor = isDark ? AppTheme.textMain : AppTheme.textMainLight;
    final secondaryColor =
        isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          'Бросить челлендж',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Информация о достижении
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppTheme.getGradientForCategory(a.category),
                  ),
                  child: Center(
                    child: Text(
                      a.userName.isNotEmpty ? a.userName[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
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
                        a.userName,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        a.title,
                        style: TextStyle(color: secondaryColor, fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Описание челленджа
          Text(
            'Опишите челлендж',
            style: TextStyle(
              color: textColor,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Придумайте испытание, связанное с этим достижением. '
            'После отправки, администратор проверит и одобрит ваш челлендж.',
            style: TextStyle(color: secondaryColor, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 12),

          // Поле ввода
          Container(
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: _descriptionController,
              maxLines: 5,
              style: TextStyle(color: textColor, fontSize: 14),
              decoration: InputDecoration(
                hintText:
                    'Например: "Повторить марафон на 5 минут быстрее"\n\n'
                    'Требования к выполнению:\n'
                    '- Сделать фото/видео\n'
                    '- Приложить скриншот трекера\n'
                    '- ...',
                hintStyle: const TextStyle(
                    color: Color(0xFF666666), fontSize: 13, height: 1.5),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Правила
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline,
                    color: ThemeProvider.accent(context), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Как это работает',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '1. Вы предлагаете челлендж (испытание)\n'
                        '2. Администратор проверяет его корректность\n'
                        '3. После одобрения пользователь может принять вызов\n'
                        '4. Выполнивший челлендж получает отметку',
                        style: TextStyle(
                          color: secondaryColor,
                          fontSize: 12,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Кнопка отправки
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed:
                  _isSending ? null : _sendChallenge,
              style: ElevatedButton.styleFrom(
                backgroundColor: ThemeProvider.accent(context),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: _isSending
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.sports_kabaddi, size: 22),
                        SizedBox(width: 8),
                        Text(
                          'Отправить челлендж',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}