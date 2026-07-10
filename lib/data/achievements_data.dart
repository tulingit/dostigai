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
        title: 'Финиш марафона "Белые ночи"',
        category: 'Sport',
        rarityPercent: 3.5,
        date: DateTime.now().subtract(const Duration(days: 5)),
        likes: 42,
        comments: ['Круто!', 'Поздравляю!'],
        imageUrl: 'https://images.unsplash.com/photo-1541614921711-e052efbdbb9e?w=400&q=80',
      ),
      Achievement(
        id: '2',
        title: 'Первый прыжок с парашютом',
        category: 'Extreme',
        rarityPercent: 1.2,
        date: DateTime.now().subtract(const Duration(days: 20)),
        likes: 120,
        comments: [],
        imageUrl: 'https://images.unsplash.com/photo-1535515191072-4a1b8ad43cf9?w=400&q=80',
      ),
      Achievement(
        id: '3',
        title: 'Месяц без фастфуда',
        category: 'Life',
        rarityPercent: 15.0,
        date: DateTime.now(),
        likes: 8,
        comments: ['Я горжусь тобой'],
        imageUrl: 'https://images.unsplash.com/photo-1556910103-1c02745a30bf?w=400&q=80',
      ),
    ];
  }

  Future<List<Achievement>> getAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_key);
    
    if (data == null) {
      // Если данных нет, возвращаем демо-данные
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

  // Метод для добавления нового достижения (для экрана создания)
  Future<void> addAchievement(Achievement achievement) async {
    final current = await getAchievements();
    current.add(achievement);
    await saveAchievements(current);
  }
  
  // Методы для лайков/комментариев можно добавить аналогично
}
