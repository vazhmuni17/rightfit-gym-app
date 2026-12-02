import 'api_client.dart';
import '../models/LeaderboardModel.dart';

class LeaderboardService {
  static Future<List<LeaderboardModel>> getLeaderboard() async {
    final response = await ApiClient.get('/api/leaderboard');
    return (response as List).map((json) => LeaderboardModel.fromJson(json)).toList();
  }
}
