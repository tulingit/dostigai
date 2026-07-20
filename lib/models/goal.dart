import 'package:flutter/material.dart';

class Goal {
  final String id;
  final String title;
  final String description;
  final String category; // Sport, Life, Extreme
  final String unit;     // кг, км, дней, и т.д.
  final double targetValue;
  final IconType iconType;

  const Goal({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.unit,
    required this.targetValue,
    required this.iconType,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'unit': unit,
        'targetValue': targetValue,
        'iconType': iconType.name,
      };

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        category: json['category'],
        unit: json['unit'],
        targetValue: (json['targetValue'] as num).toDouble(),
        iconType: IconType.values.firstWhere(
            (e) => e.name == json['iconType'],
            orElse: () => IconType.fitness),
      );
}

enum IconType {
  fitness,
  run,
  travel,
  meditate,
  code,
  book,
  mountain,
  swim,
  bike,
  yoga,
}

/// Расширение для получения иконки по типу
extension IconTypeExt on IconType {
  IconData get iconData {
    switch (this) {
      case IconType.fitness:
        return Icons.fitness_center;
      case IconType.run:
        return Icons.directions_run;
      case IconType.travel:
        return Icons.flight_takeoff;
      case IconType.meditate:
        return Icons.self_improvement;
      case IconType.code:
        return Icons.code;
      case IconType.book:
        return Icons.menu_book;
      case IconType.mountain:
        return Icons.terrain;
      case IconType.swim:
        return Icons.pool;
      case IconType.bike:
        return Icons.directions_bike;
      case IconType.yoga:
        return Icons.accessibility_new;
    }
  }
}