import 'package:dostigai_flutter/models/achievement.dart';
import 'package:flutter/material.dart';
import '../data/achievements_data.dart';
import '../widgets/achievement_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Achievement>> _achievementsFuture;
  final AchievementsRepository _repo = AchievementsRepository();

  @override
  void initState() {
    super.initState();
    _achievementsFuture = _repo.getAchievements();
  }

  // ИЗМЕНЕНИЕ 1: Добавляем async, чтобы тип стал Future<void> Function()
  Future<void> _refreshData() async {
    setState(() {
      _achievementsFuture = _repo.getAchievements();
    });
    // Возвращаем Future (пустой return здесь не обязателен, async сам делает это)
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      // ИЗМЕНЕНИЕ 2: Теперь тип совпадает, ошибка исчезнет
      onRefresh: _refreshData, 
      child: FutureBuilder<List<Achievement>>(
        future: _achievementsFuture,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final items = snapshot.data!;
            if (items.isEmpty) {
              return const Center(
                child: Text('Нет достижений', style: TextStyle(color: Colors.grey)),
              );
            }

            return ListView.builder(
              itemCount: items.length,
              padding: const EdgeInsets.only(top: 10, bottom: 80),
              itemBuilder: (context, index) {
                final item = items[index];
                return AchievementCard(
                  achievement: item,
                  onLike: () async {
                    final updatedList = await _repo.getAchievements();
                    final target = updatedList.firstWhere((a) => a.id == item.id);
                    target.likes++;
                    await _repo.saveAchievements(updatedList);
                    _refreshData(); // Можно вызывать и так, но лучше просто обновить Future
                  },
                  onComment: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Форма комментариев скоро будет!')),
                    );
                  },
                );
              },
            );
          }
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFFFF5E00)),
          );
        },
      ),
    );
  }
}
