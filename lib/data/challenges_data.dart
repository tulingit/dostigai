import 'package:dostigai_flutter/models/challenge.dart';

/// Репозиторий челленджей. Пока на мок-данных.
class ChallengesRepository {
  static final List<Challenge> _mockChallenges = [
    // Отправленные
    Challenge(
      id: 's1',
      title: 'Пробежать 10 км без остановки',
      description: 'Предлагаю пробежать 10 км за 60 минут. Приложи скриншот трекера.',
      creatorName: 'Анна',
      targetUserId: 'user2',
      senderUserId: 'current_user',
      status: ChallengeStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Challenge(
      id: 's2',
      title: '100 отжиманий за подход',
      description: 'Сделай 100 отжиманий без остановки, запиши на видео.',
      creatorName: 'Анна',
      targetUserId: 'user3',
      senderUserId: 'current_user',
      status: ChallengeStatus.approvedByAdmin,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      updatedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Challenge(
      id: 's3',
      title: 'Переплыть бассейн 50м',
      description: 'Проплыть 50 метров кролем за 40 секунд.',
      creatorName: 'Анна',
      targetUserId: 'user4',
      senderUserId: 'current_user',
      status: ChallengeStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
      updatedAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Challenge(
      id: 's4',
      title: 'Прочитать книгу за неделю',
      description: 'Прочитать книгу объёмом от 300 страниц за 7 дней.',
      creatorName: 'Анна',
      targetUserId: 'user5',
      senderUserId: 'current_user',
      status: ChallengeStatus.rejectedByAdmin,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      updatedAt: DateTime.now().subtract(const Duration(days: 9)),
    ),
    Challenge(
      id: 's5',
      title: 'Йога-марафон 7 дней',
      description: 'Заниматься йогой каждый день по 20 минут в течение недели.',
      creatorName: 'Анна',
      targetUserId: 'user6',
      senderUserId: 'current_user',
      status: ChallengeStatus.rejectedByUser,
      createdAt: DateTime.now().subtract(const Duration(days: 14)),
      updatedAt: DateTime.now().subtract(const Duration(days: 13)),
    ),

    // Полученные
    Challenge(
      id: 'r1',
      title: 'Медитация 30 дней',
      description: 'Медитируй каждый день по 10 минут в течение месяца. Отмечай в приложении.',
      creatorName: 'Максим',
      targetUserId: 'current_user',
      senderUserId: 'user7',
      status: ChallengeStatus.pending,
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
    ),
    Challenge(
      id: 'r2',
      title: 'Кубик Рубика за минуту',
      description: 'Собрать кубик Рубика 3x3 меньше чем за 60 секунд.',
      creatorName: 'Максим',
      targetUserId: 'current_user',
      senderUserId: 'user7',
      status: ChallengeStatus.approvedByAdmin,
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
      updatedAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Challenge(
      id: 'r3',
      title: 'Отжимания хлопком',
      description: 'Сделать 20 отжиманий с хлопком. Видео-подтверждение обязательно.',
      creatorName: 'Елена',
      targetUserId: 'current_user',
      senderUserId: 'user8',
      status: ChallengeStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
      updatedAt: DateTime.now().subtract(const Duration(days: 18)),
    ),
    Challenge(
      id: 'r4',
      title: 'Планка 5 минут',
      description: 'Простоять в планке 5 минут без перерыва.',
      creatorName: 'Елена',
      targetUserId: 'current_user',
      senderUserId: 'user8',
      status: ChallengeStatus.rejectedByAdmin,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      updatedAt: DateTime.now().subtract(const Duration(days: 28)),
    ),
    Challenge(
      id: 'r5',
      title: 'Выучить 50 английских слов',
      description: 'Выучить 50 новых слов на английском за неделю. Сделать тест.',
      creatorName: 'Сергей',
      targetUserId: 'current_user',
      senderUserId: 'user9',
      status: ChallengeStatus.rejectedByUser,
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
      updatedAt: DateTime.now().subtract(const Duration(days: 58)),
    ),
  ];

  /// Полученные челленджи (цель — current_user)
  Future<List<Challenge>> getReceivedChallenges() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockChallenges
        .where((c) => c.targetUserId == 'current_user')
        .toList();
  }

  /// Отправленные челленджи (отправитель — current_user)
  Future<List<Challenge>> getSentChallenges() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockChallenges
        .where((c) => c.senderUserId == 'current_user')
        .toList();
  }

  /// Получить все челленджи
  Future<List<Challenge>> getAllChallenges() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockChallenges;
  }
}