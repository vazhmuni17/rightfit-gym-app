import 'api_client.dart';
import '../models/ChallengeModel.dart';
import '../models/UserChallengeModel.dart';

class ChallengeService {
  static Future<List<ChallengeModel>> getAvailableChallenges(String period) async {
    try {
      final response = await ApiClient.get('/api/challenges/available?period=$period');
      if (response == null) return [];
      return (response as List).map((json) => ChallengeModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  static Future<List<ChallengeModel>> getAllChallenges() async {
    try {
      final response = await ApiClient.get('/api/challenges/all');
      if (response == null) return [];
      return (response as List).map((json) => ChallengeModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> createChallenge(Map<String, dynamic> data) async {
    await ApiClient.post('/api/challenges', data);
  }

  static Future<void> deleteChallenge(int id) async {
    await ApiClient.delete('/api/challenges/$id');
  }

  static Future<List<UserChallengeModel>> getMyChallenges() async {
    try {
      final response = await ApiClient.get('/api/challenges/my');
      if (response == null) return [];
      return (response as List).map((json) => UserChallengeModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  static Future<UserChallengeModel> joinChallenge(int challengeId) async {
    final response = await ApiClient.post('/api/challenges/$challengeId/join', {});
    return UserChallengeModel.fromJson(response);
  }

  static Future<UserChallengeModel> updateProgress(int userChallengeId, int increment) async {
    final response = await ApiClient.post('/api/challenges/$userChallengeId/progress?increment=$increment', {});
    return UserChallengeModel.fromJson(response);
  }

  static Future<List<ChallengeModel>> generateAiChallenges() async {
    final response = await ApiClient.post('/api/ai-challenges/generate', {});
    return (response as List).map((json) => ChallengeModel.fromJson(json)).toList();
  }
}
