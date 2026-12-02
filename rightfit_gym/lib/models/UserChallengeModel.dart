import 'ChallengeModel.dart';

class UserChallengeModel {
  final int id;
  final ChallengeModel challenge;
  final int currentValue;
  final String status;
  final DateTime joinedAt;
  final DateTime? completedAt;
  final double progress;

  UserChallengeModel({
    required this.id,
    required this.challenge,
    required this.currentValue,
    required this.status,
    required this.joinedAt,
    this.completedAt,
    required this.progress,
  });

  factory UserChallengeModel.fromJson(Map<String, dynamic> json) {
    return UserChallengeModel(
      id: json['id'] ?? 0,
      challenge: ChallengeModel.fromJson(json['challenge'] ?? {}),
      currentValue: json['currentValue'] ?? 0,
      status: json['status'] ?? '',
      joinedAt: DateTime.parse(json['joinedAt'] ?? DateTime.now().toIso8601String()),
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
      progress: (json['progress'] ?? 0).toDouble(),
    );
  }
}
