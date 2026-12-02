class ChallengeModel {
  final int id;
  final String title;
  final String description;
  final String type;
  final String period;
  final int targetValue;
  final int rewardPoints;
  final String? iconUrl;
  final DateTime startDate;
  final DateTime endDate;
  final bool isAiGenerated;

  ChallengeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.period,
    required this.targetValue,
    required this.rewardPoints,
    this.iconUrl,
    required this.startDate,
    required this.endDate,
    required this.isAiGenerated,
  });

  factory ChallengeModel.fromJson(Map<String, dynamic> json) {
    return ChallengeModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? '',
      period: json['period'] ?? '',
      targetValue: json['targetValue'] ?? 0,
      rewardPoints: json['rewardPoints'] ?? 0,
      iconUrl: json['iconUrl'],
      startDate: DateTime.parse(json['startDate'] ?? DateTime.now().toIso8601String()),
      endDate: DateTime.parse(json['endDate'] ?? DateTime.now().toIso8601String()),
      isAiGenerated: json['isAiGenerated'] ?? json['aiGenerated'] ?? false,
    );
  }
}
