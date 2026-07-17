class Comment {
  final String id;
  final String userId;
  final String userName;
  final String avatarUrl;
  final String text;
  final DateTime date;

  Comment({
    required this.id,
    required this.userId,
    required this.userName,
    this.avatarUrl = '',
    required this.text,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'avatarUrl': avatarUrl,
        'text': text,
        'date': date.toIso8601String(),
      };

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
        id: json['id'],
        userId: json['userId'],
        userName: json['userName'],
        avatarUrl: json['avatarUrl'] ?? '',
        text: json['text'],
        date: DateTime.parse(json['date']),
      );
}

enum ChallengeStatus {
  none,
  pending,       // ожидает проверки администратором
  adminApproved, // одобрено админом, ожидает принятия
  accepted,      // принят
  rejected,      // отклонён
  completed,     // выполнен
}

class Challenge {
  final String id;
  final String fromUserId;
  final String fromUserName;
  final String toUserId;
  final String toUserName;
  final String description;
  ChallengeStatus status;
  final DateTime date;

  Challenge({
    required this.id,
    required this.fromUserId,
    required this.fromUserName,
    required this.toUserId,
    required this.toUserName,
    required this.description,
    this.status = ChallengeStatus.pending,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'fromUserId': fromUserId,
        'fromUserName': fromUserName,
        'toUserId': toUserId,
        'toUserName': toUserName,
        'description': description,
        'status': status.index,
        'date': date.toIso8601String(),
      };

  factory Challenge.fromJson(Map<String, dynamic> json) => Challenge(
        id: json['id'],
        fromUserId: json['fromUserId'],
        fromUserName: json['fromUserName'],
        toUserId: json['toUserId'],
        toUserName: json['toUserName'],
        description: json['description'],
        status: ChallengeStatus.values[json['status']],
        date: DateTime.parse(json['date']),
      );
}

class Achievement {
  final String id;
  final String userId;
  final String userName;
  final String avatarUrl;
  final String title;
  final String description;
  final String category; // Sport, Life, Extreme
  final double rarityPercent;
  final DateTime date;
  int likes;
  List<Comment> comments;
  String imageUrl;
  String? location; // Место проведения
  Challenge? challenge;

  Achievement({
    required this.id,
    this.userId = 'user1',
    this.userName = 'Михаил',
    this.avatarUrl = '',
    required this.title,
    this.description = '',
    required this.category,
    required this.rarityPercent,
    required this.date,
    this.likes = 0,
    this.comments = const [],
    required this.imageUrl,
    this.location,
    this.challenge,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'avatarUrl': avatarUrl,
        'title': title,
        'description': description,
        'category': category,
        'rarityPercent': rarityPercent,
        'date': date.toIso8601String(),
        'likes': likes,
        'comments': comments.map((c) => c.toJson()).toList(),
        'imageUrl': imageUrl,
        'challenge': challenge?.toJson(),
      };

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'],
      userId: json['userId'] ?? 'user1',
      userName: json['userName'] ?? 'Михаил',
      avatarUrl: json['avatarUrl'] ?? '',
      title: json['title'],
      description: json['description'] ?? '',
      category: json['category'],
      rarityPercent: (json['rarityPercent'] as num).toDouble(),
      date: DateTime.parse(json['date']),
      likes: json['likes'] ?? 0,
      comments: (json['comments'] as List<dynamic>?)
              ?.map((c) => Comment.fromJson(c))
              .toList() ??
          [],
      imageUrl: json['imageUrl'],
      challenge: json['challenge'] != null
          ? Challenge.fromJson(json['challenge'])
          : null,
    );
  }
}