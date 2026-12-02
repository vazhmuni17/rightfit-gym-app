class PersonalBestModel {
  final int id;
  final String activityName;
  final double value;
  final String unit;
  final DateTime achievedAt;

  PersonalBestModel({
    required this.id,
    required this.activityName,
    required this.value,
    required this.unit,
    required this.achievedAt,
  });

  factory PersonalBestModel.fromJson(Map<String, dynamic> json) {
    return PersonalBestModel(
      id: json['id'] ?? 0,
      activityName: json['activityName'] ?? '',
      value: (json['value'] ?? 0).toDouble(),
      unit: json['unit'] ?? '',
      achievedAt: DateTime.parse(json['achievedAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
