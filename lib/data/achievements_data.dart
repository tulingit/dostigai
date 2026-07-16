import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/achievement.dart';

class AchievementsRepository {
  static const String _key = 'achievements_list';

  // Демо-данные (чтобы приложение не было пустым)
  static List<Achievement> getDemoData() {
    return [
      Achievement(
        id: '1',
        userId: 'user1',
        userName: 'Михаил',
        title: 'Финиш марафона "Белые ночи"',
        description: 'Пробежал 42.2 км по ночному Санкт-Петербургу! Это было невероятно сложно, но я справился. Спасибо всем за поддержку!',
        category: 'Sport',
        rarityPercent: 3.5,
        date: DateTime.now().subtract(const Duration(days: 5)),
        likes: 42,
        comments: [
          Comment(
            id: 'c1',
            userId: 'user2',
            userName: 'Анна',
            text: 'Круто! Ты большой молодец! 🏃‍♂️',
            date: DateTime.now().subtract(const Duration(days: 4, hours: 2)),
          ),
          Comment(
            id: 'c2',
            userId: 'user3',
            userName: 'Сергей',
            text: 'Поздравляю! Следующий — ультрамарафон! 💪',
            date: DateTime.now().subtract(const Duration(days: 4)),
          ),
        ],
        imageUrl: 'https://images.unsplash.com/photo-1541614921711-e052efbdbb9e?w=400&q=80',
      ),
      Achievement(
        id: '2',
        userId: 'user2',
        userName: 'Анна',
        title: 'Первый прыжок с парашютом',
        description: 'Высота 4000 метров, свободное падение 60 секунд. Эмоции переполняют! Обязательно повторю 🪂',
        category: 'Extreme',
        rarityPercent: 1.2,
        date: DateTime.now().subtract(const Duration(days: 20)),
        likes: 120,
        comments: [
          Comment(
            id: 'c3',
            userId: 'user1',
            userName: 'Михаил',
            text: 'Ты безумная! Но я горжусь 😄',
            date: DateTime.now().subtract(const Duration(days: 19)),
          ),
        ],
        imageUrl: 'https://images.unsplash.com/photo-1535515191072-4a1b8ad43cf9?w=400&q=80',
      ),
      Achievement(
        id: '3',
        userId: 'user3',
        userName: 'Сергей',
        title: 'Месяц без фастфуда',
        description: 'Целый месяц здорового питания. Чувствую себя намного лучше, кожа очистилась, появилась энергия!',
        category: 'Life',
        rarityPercent: 15.0,
        date: DateTime.now(),
        likes: 8,
        comments: [
          Comment(
            id: 'c4',
            userId: 'user1',
            userName: 'Михаил',
            text: 'Я горжусь тобой! Давай теперь вместе 🥗',
            date: DateTime.now().subtract(const Duration(hours: 5)),
          ),
        ],
        imageUrl: 'https://images.unsplash.com/photo-1556910103-1c02745a30bf?w=400&q=80',
      ),
    ];
  }

  Future<List<Achievement>> getAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_key);
    
    if (data == null) {
      return getDemoData();
    } else {
      final List<dynamic> list = json.decode(data);
      return list.map((item) => Achievement.fromJson(item)).toList();
    }
  }

  Future<void> saveAchievements(List<Achievement> achievements) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(achievements.map((a) => a.toJson()).toList());
    await prefs.setString(_key, encoded);
  }

  Future<void> addAchievement(Achievement achievement) async {
    final current = await getAchievements();
    current.add(achievement);
    await saveAchievements(current);
  }
}