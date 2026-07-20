import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/goal.dart';

class GoalsRepository {
  static const String _key = 'goals_list';
  static const String _selectedKey = 'selected_goal_id';

  /// Статичный список предустановленных целей
  static List<Goal> getDefaultGoals() {
    return [
      const Goal(
        id: 'g1',
        title: 'Жим лёжа 100 кг',
        description: 'Пожать штангу 100 кг в жиме лёжа',
        category: 'Sport',
        unit: 'кг',
        targetValue: 100,
        iconType: IconType.fitness,
      ),
      const Goal(
        id: 'g2',
        title: 'Марафон 42 км',
        description: 'Пробежать полный марафон 42.2 км',
        category: 'Sport',
        unit: 'км',
        targetValue: 42,
        iconType: IconType.run,
      ),
      const Goal(
        id: 'g3',
        title: 'Отпуск на Бали',
        description: 'Съездить в отпуск на остров Бали',
        category: 'Life',
        unit: 'раз',
        targetValue: 1,
        iconType: IconType.travel,
      ),
      const Goal(
        id: 'g4',
        title: '30 дней медитации',
        description: 'Медитировать 30 дней подряд',
        category: 'Life',
        unit: 'дней',
        targetValue: 30,
        iconType: IconType.meditate,
      ),
      const Goal(
        id: 'g5',
        title: 'Соло-восхождение',
        description: 'Взойти на вершину Эльбруса',
        category: 'Extreme',
        unit: 'раз',
        targetValue: 1,
        iconType: IconType.mountain,
      ),
      const Goal(
        id: 'g6',
        title: '100 проектов на GitHub',
        description: 'Опубликовать 100 открытых проектов',
        category: 'Life',
        unit: 'шт',
        targetValue: 100,
        iconType: IconType.code,
      ),
      const Goal(
        id: 'g7',
        title: 'Заплыв на 5 км',
        description: 'Проплыть 5 км в открытой воде',
        category: 'Sport',
        unit: 'км',
        targetValue: 5,
        iconType: IconType.swim,
      ),
      const Goal(
        id: 'g8',
        title: 'Вело-тур 500 км',
        description: 'Проехать 500 км за один вело-тур',
        category: 'Sport',
        unit: 'км',
        targetValue: 500,
        iconType: IconType.bike,
      ),
      const Goal(
        id: 'g9',
        title: 'Скай-дайвинг',
        description: 'Совершить прыжок с парашютом с 4000 м',
        category: 'Extreme',
        unit: 'раз',
        targetValue: 1,
        iconType: IconType.mountain,
      ),
      const Goal(
        id: 'g10',
        title: '100 книг за год',
        description: 'Прочитать 100 книг за один год',
        category: 'Life',
        unit: 'книг',
        targetValue: 100,
        iconType: IconType.book,
      ),
    ];
  }

  /// Получить все цели
  Future<List<Goal>> getGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_key);
    if (data == null) {
      return getDefaultGoals();
    }
    final List<dynamic> list = json.decode(data);
    return list.map((item) => Goal.fromJson(item)).toList();
  }

  /// Сохранить все цели
  Future<void> saveGoals(List<Goal> goals) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded =
        json.encode(goals.map((g) => g.toJson()).toList());
    await prefs.setString(_key, encoded);
  }

  /// Получить ID выбранной цели
  Future<String?> getSelectedGoalId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedKey);
  }

  /// Установить выбранную цель
  Future<void> setSelectedGoalId(String goalId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedKey, goalId);
  }

  /// Получить выбранную цель (объект)
  Future<Goal?> getSelectedGoal() async {
    final id = await getSelectedGoalId();
    if (id == null) return null;
    final goals = await getGoals();
    try {
      return goals.firstWhere((g) => g.id == id);
    } catch (_) {
      return null;
    }
  }
}