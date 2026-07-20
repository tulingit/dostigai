import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/theme_provider.dart';
import '../data/goals_data.dart';
import '../models/goal.dart';

/// Экран выбора цели. Пользователь выбирает одну цель,
/// которая отображается в хедере ленты.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final GoalsRepository _repo = GoalsRepository();
  late Future<List<Goal>> _goalsFuture;
  String? _selectedGoalId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    _goalsFuture = _repo.getGoals();
    final id = await _repo.getSelectedGoalId();
    setState(() => _selectedGoalId = id);
  }

  Future<void> _selectGoal(Goal goal) async {
    await _repo.setSelectedGoalId(goal.id);
    setState(() => _selectedGoalId = goal.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Цель: ${goal.title}'),
          backgroundColor: const Color(0xFFFF5E00),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.textMain : AppTheme.textMainLight;
    final secondaryColor =
        isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight;

    return FutureBuilder<List<Goal>>(
      future: _goalsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: ThemeProvider.accent(context)),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
            child: Text('Нет целей', style: TextStyle(color: secondaryColor)),
          );
        }

        final goals = snapshot.data!;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Заголовок
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      ThemeProvider.accent(context),
                      ThemeProvider.accentSecondary(context),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.flag, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Мои цели',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Выберите цель, к которой будете стремиться',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Сетка целей
              ...goals.map((goal) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildGoalCard(goal, textColor, secondaryColor),
                  )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGoalCard(Goal goal, Color textColor, Color secondaryColor) {
    final isSelected = _selectedGoalId == goal.id;
    final accent = ThemeProvider.accent(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.cardSurface(context) : AppTheme.surfaceLight;

    return GestureDetector(
      onTap: () => _selectGoal(goal),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? accent : (isDark ? const Color(0xFF3A3A3A) : AppTheme.cardBorder(context)),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            // Иконка
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isSelected
                    ? ThemeProvider.primaryGradient(context)
                    : LinearGradient(
                        colors: [
                          isDark ? const Color(0xFF2A2A2A) : AppTheme.chipBackground(context),
                          isDark ? const Color(0xFF2A2A2A) : AppTheme.chipBackground(context),
                        ],
                      ),
              ),
              child: Icon(
                goal.iconType.iconData,
                color: isSelected ? Colors.white : (isDark ? const Color(0xFF666666) : AppTheme.textSecondaryLight),
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            // Текст
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    goal.title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    goal.description,
                    style: TextStyle(
                      color: secondaryColor,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // Чекбокс-индикатор
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? accent : Colors.transparent,
                border: Border.all(
                  color: isSelected ? accent : (isDark ? const Color(0xFF555555) : AppTheme.cardBorder(context)),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}