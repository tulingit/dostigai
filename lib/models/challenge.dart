import 'package:flutter/material.dart';

/// Статус челленджа
enum ChallengeStatus {
  pending,          // Ожидает подтверждения
  approvedByAdmin,  // Подтверждён администратором
  completed,        // Выполнен
  rejectedByAdmin,  // Отклонён администратором
  rejectedByUser,   // Отклонён пользователем
}

/// Расширение для получения иконки по статусу
extension ChallengeStatusExt on ChallengeStatus {
  IconData get icon {
    switch (this) {
      case ChallengeStatus.pending:
        return Icons.hourglass_empty;
      case ChallengeStatus.approvedByAdmin:
        return Icons.verified;
      case ChallengeStatus.completed:
        return Icons.check_circle;
      case ChallengeStatus.rejectedByAdmin:
        return Icons.cancel;
      case ChallengeStatus.rejectedByUser:
        return Icons.block;
    }
  }

  Color get color {
    switch (this) {
      case ChallengeStatus.pending:
        return const Color(0xFFFFAB00);
      case ChallengeStatus.approvedByAdmin:
        return const Color(0xFF00C853);
      case ChallengeStatus.completed:
        return const Color(0xFF00C853);
      case ChallengeStatus.rejectedByAdmin:
        return const Color(0xFFFF1744);
      case ChallengeStatus.rejectedByUser:
        return const Color(0xFF9E9E9E);
    }
  }

  String get label {
    switch (this) {
      case ChallengeStatus.pending:
        return 'Ожидает подтверждения';
      case ChallengeStatus.approvedByAdmin:
        return 'Подтверждён';
      case ChallengeStatus.completed:
        return 'Выполнен';
      case ChallengeStatus.rejectedByAdmin:
        return 'Отклонён администратором';
      case ChallengeStatus.rejectedByUser:
        return 'Отклонён вами';
    }
  }
}

class Challenge {
  final String id;
  final String title;
  final String description;
  final String creatorName;    // Кто создал
  final String targetUserId;   // Кому адресован (если полученный)
  final String senderUserId;   // От кого
  final ChallengeStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.creatorName,
    required this.targetUserId,
    required this.senderUserId,
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'creatorName': creatorName,
        'targetUserId': targetUserId,
        'senderUserId': senderUserId,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory Challenge.fromJson(Map<String, dynamic> json) => Challenge(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        creatorName: json['creatorName'],
        targetUserId: json['targetUserId'],
        senderUserId: json['senderUserId'],
        status: ChallengeStatus.values.firstWhere(
            (e) => e.name == json['status'],
            orElse: () => ChallengeStatus.pending),
        createdAt: DateTime.parse(json['createdAt']),
        updatedAt: json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'])
            : null,
      );
}