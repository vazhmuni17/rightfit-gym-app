class BadgeModel {
  final int id;
  final String name;
  final String description;
  final String imageUrl;
  final String category;
  final int pointsRequired;
  final DateTime? awardedAt;

  BadgeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.pointsRequired,
    this.awardedAt,
  });

  factory BadgeModel.fromJson(Map<String, dynamic> json) {
    return BadgeModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      category: json['category'] ?? '',
      pointsRequired: json['pointsRequired'] ?? 0,
      awardedAt: json['awardedAt'] != null ? DateTime.parse(json['awardedAt']) : null,
    );
  }
}
