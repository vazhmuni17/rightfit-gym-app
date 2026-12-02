import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';

class AuthService {
  Future<Map<String, dynamic>> register({
    required String fullName,
    required String mobile,
    required String email,
    required String password,
    String role = 'CUSTOMER',
    String? gender,
    int? age,
    double? height,
    double? weight,
    String? fitnessGoal,
    String? profileImageUrl,
  }) async {
    final data = await ApiClient.post('/api/auth/register', {
      'fullName': fullName,
      'mobile': mobile,
      'email': email,
      'password': password,
      'role': role,
      'gender': gender,
      'age': age,
      'height': height,
      'weight': weight,
      'fitnessGoal': fitnessGoal,
      'profileImageUrl': profileImageUrl,
    }, auth: false);
    await _saveAuth(data);
    return Map<String, dynamic>.from(data);
  }

  Future<Map<String, dynamic>> login(String mobile, String password) async {
    final data = await ApiClient.post('/api/auth/login', {
      'mobile': mobile,
      'password': password,
    }, auth: false);
    await _saveAuth(data);
    return Map<String, dynamic>.from(data);
  }

  Future<void> _saveAuth(dynamic data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', data['token'] ?? '');
    await prefs.setString('fullName', data['fullName'] ?? '');
    await prefs.setString('mobile', data['mobile'] ?? '');
    await prefs.setString('role', data['role'] ?? '');
    await prefs.setInt('userId', data['userId'] ?? 0);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString('token') ?? '').isNotEmpty;
  }

  /// Step 1: Send OTP to email
  Future<void> sendOtp(String email) async {
    await ApiClient.post('/api/auth/forgot-password', {'email': email}, auth: false);
  }

  /// Step 2: Verify OTP and set new password
  Future<void> resetPassword(String email, String otp, String newPassword) async {
    await ApiClient.post('/api/auth/reset-password', {
      'email': email,
      'otp': otp,
      'newPassword': newPassword,
    }, auth: false);
  }
}
