class LeaderboardModel {
  final int userId;
  final String fullName;
  final String? profileImageUrl;
  final int totalPoints;
  final int rank;

  LeaderboardModel({
    required this.userId,
    required this.fullName,
    this.profileImageUrl,
    required this.totalPoints,
    required this.rank,
  });

  factory LeaderboardModel.fromJson(Map<String, dynamic> json) {
    return LeaderboardModel(
      userId: json['userId'] ?? 0,
      fullName: json['fullName'] ?? '',
      profileImageUrl: json['profileImageUrl'],
      totalPoints: json['totalPoints'] ?? 0,
      rank: json['rank'] ?? 0,
    );
  }
}
