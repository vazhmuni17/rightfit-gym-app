import 'api_client.dart';

class ChatService {
  Future<String> sendMessage(String message) async {
    try {
      final response = await ApiClient.post('/api/chat', {'message': message});
      if (response is Map && response.containsKey('response')) {
        return response['response'].toString();
      }
      return 'No response from AI';
    } catch (e) {
      return 'Failed to connect to AI: ${e.toString().replaceFirst('Exception: ', '')}';
    }
  }
}
