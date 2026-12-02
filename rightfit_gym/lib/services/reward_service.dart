import 'api_client.dart';
import '../models/BadgeModel.dart';
import '../models/PersonalBestModel.dart';

class RewardService {
  static Future<Map<String, dynamic>> getRewardSummary() async {
    return await ApiClient.get('/api/rewards/summary');
  }

  static Future<List<PersonalBestModel>> getPersonalBests() async {
    final response = await ApiClient.get('/api/personal-bests');
    return (response as List).map((json) => PersonalBestModel.fromJson(json)).toList();
  }

  static Future<PersonalBestModel> updatePersonalBest(String activity, double value, String unit) async {
    final response = await ApiClient.post('/api/personal-bests?activity=$activity&value=$value&unit=$unit', {});
    return PersonalBestModel.fromJson(response);
  }
}
