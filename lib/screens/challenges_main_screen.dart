import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/theme_provider.dart';
import '../data/challenges_data.dart';
import '../models/challenge.dart';

/// Экран челленджей с вкладками: Полученные / Отправленные
class ChallengesMainScreen extends StatefulWidget {
  const ChallengesMainScreen({super.key});

  @override
  State<ChallengesMainScreen> createState() => _ChallengesMainScreenState();
}

class _ChallengesMainScreenState extends State<ChallengesMainScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ChallengesRepository _repo = ChallengesRepository();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.textMain : AppTheme.textMainLight;
    final secondaryColor =
        isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Челленджи',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: ThemeProvider.accent(context),
          labelColor: ThemeProvider.accent(context),
          unselectedLabelColor: secondaryColor,
          tabs: const [
            Tab(text: 'Полученные'),
            Tab(text: 'Отправленные'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildChallengeList(
            future: _repo.getReceivedChallenges(),
            emptyText: 'Нет полученных челленджей',
            isReceived: true,
          ),
          _buildChallengeList(
            future: _repo.getSentChallenges(),
            emptyText: 'Нет отправленных челленджей',
            isReceived: false,
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeList({
    required Future<List<Challenge>> future,
    required String emptyText,
    required bool isReceived,
  }) {
    return FutureBuilder<List<Challenge>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              color: ThemeProvider.accent(context),
            ),
          );
        }

        final challenges = snapshot.data ?? [];

        if (challenges.isEmpty) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.sports_kabaddi,
                  size: 72,
                  color: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFCCCCCC),
                ),
                const SizedBox(height: 16),
                Text(
                  emptyText,
                  style: TextStyle(
                    color:
                        isDark ? const Color(0xFF666666) : const Color(0xFF999999),
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: challenges.length,
            itemBuilder: (context, index) {
              return _buildChallengeCard(challenges[index], isReceived);
            },
          ),
        );
      },
    );
  }

  Widget _buildChallengeCard(Challenge challenge, bool isReceived) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? AppTheme.textMain : AppTheme.textMainLight;
    final secondaryColor =
        isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE8E8E8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Заголовок + статус
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                challenge.status.icon,
                color: challenge.status.color,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      challenge.title,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.person_outline,
                            size: 14, color: secondaryColor),
                        const SizedBox(width: 4),
                        Text(
                          isReceived
                              ? 'От: ${challenge.creatorName}'
                              : 'Для: ${challenge.creatorName}',
                          style:
                              TextStyle(color: secondaryColor, fontSize: 12),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.access_time, size: 14, color: secondaryColor),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(challenge.createdAt),
                          style:
                              TextStyle(color: secondaryColor, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Описание
          Text(
            challenge.description,
            style: TextStyle(
              color: secondaryColor,
              fontSize: 13,
              height: 1.4,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 12),

          // Плашка статуса
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: challenge.status.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  challenge.status.icon,
                  size: 16,
                  color: challenge.status.color,
                ),
                const SizedBox(width: 6),
                Text(
                  challenge.status.label,
                  style: TextStyle(
                    color: challenge.status.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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
    if (diff.inDays == 0) return 'Сегодня';
    if (diff.inDays == 1) return 'Вчера';
    if (diff.inDays < 7) return '${diff.inDays} дн. назад';
    if (diff.inDays < 30) return '${(diff.inDays / 7).round()} нед. назад';
    return '${diff.inDays ~/ 30} мес. назад';
  }
}