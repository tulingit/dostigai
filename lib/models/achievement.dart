class Achievement {
  final String id;
  final String title;
  final String category; // Sport, Life, Extreme
  final double rarityPercent;
  final DateTime date;
  int likes;
  List<String> comments;
  String imageUrl; // Для MVP можно использовать ссылки на Unsplash source или локальные ассеты

  Achievement({
    required this.id,
    required this.title,
    required this.category,
    required this.rarityPercent,
    required this.date,
    this.likes = 0,
    this.comments = const [],
    required this.imageUrl,
  });

  // Для сохранения в JSON (shared_preferences)
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'rarityPercent': rarityPercent,
        'date': date.toIso8601String(),
        'likes': likes,
        'comments': comments,
        'imageUrl': imageUrl,
      };

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
        id: json['id'],
        title: json['title'],
        category: json['category'],
        rarityPercent: (json['rarityPercent'] as num).toDouble(),
        date: DateTime.parse(json['date']),
        likes: json['likes'] ?? 0,
        comments: List<String>.from(json['comments'] ?? []),
        imageUrl: json['imageUrl'],
      );
}
