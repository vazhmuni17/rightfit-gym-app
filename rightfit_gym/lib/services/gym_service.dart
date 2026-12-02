import 'api_client.dart';

class GymService {
  Future<Map<String, dynamic>> getGymInfo() async =>
      Map<String, dynamic>.from(await ApiClient.get('/api/public/gym-info', auth: false));

  Future<Map<String, dynamic>> dashboard() async =>
      Map<String, dynamic>.from(await ApiClient.get('/api/customer/dashboard'));

  Future<Map<String, dynamic>> profile() async =>
      Map<String, dynamic>.from(await ApiClient.get('/api/customer/profile'));

  Future<dynamic> updateCustomerProfile(Map<String, dynamic> data) async =>
      ApiClient.put('/api/customer/profile', data);

  Future<List<dynamic>> membershipPlans() async => List<dynamic>.from(
    await ApiClient.get('/api/membership/plans', auth: false),
  );

  Future<dynamic> buyPlan(int planId) async =>
      ApiClient.post('/api/membership/buy/$planId', {});

  Future<List<dynamic>> workouts() async =>
      List<dynamic>.from(await ApiClient.get('/api/workouts', auth: false));

  Future<Map<String, dynamic>> workoutDetails(int planId) async =>
      Map<String, dynamic>.from(
        await ApiClient.get('/api/workouts/$planId', auth: false),
      );

  Future<List<dynamic>> dietPlans() async =>
      List<dynamic>.from(await ApiClient.get('/api/diet', auth: false));

  Future<Map<String, dynamic>> dietDetails(int planId) async =>
      Map<String, dynamic>.from(
        await ApiClient.get('/api/diet/$planId', auth: false),
      );

  Future<List<dynamic>> myAttendance() async =>
      List<dynamic>.from(await ApiClient.get('/api/attendance/my'));

  Future<dynamic> checkIn() async =>
      ApiClient.post('/api/attendance/check-in', {});

  Future<List<dynamic>> myProgress() async =>
      List<dynamic>.from(await ApiClient.get('/api/progress/my'));

  Future<dynamic> addProgress({
    required double weight,
    double? bmi,
    double? chest,
    double? waist,
    double? arms,
    String? imageUrl,
    String? notes,
  }) async => ApiClient.post('/api/progress', {
    'weight': weight,
    'bmi': bmi,
    'chest': chest,
    'waist': waist,
    'arms': arms,
    'imageUrl': imageUrl,
    'notes': notes,
  });

  Future<List<dynamic>> myNotifications() async =>
      List<dynamic>.from(await ApiClient.get('/api/notifications/my'));

  Future<dynamic> markNotificationRead(int id) async {
    return ApiClient.put('/api/notifications/read/$id', {});
  }

  Future<dynamic> makePayment({
    required int planId,
    required String method,
    required String transactionId,
  }) async => ApiClient.post('/api/payments/pay', {
    'planId': planId,
    'method': method,
    'transactionId': transactionId,
  });

  Future<List<dynamic>> myPayments() async =>
      List<dynamic>.from(await ApiClient.get('/api/payments/my'));

  Future<List<dynamic>> myPhotos() async =>
      List<dynamic>.from(await ApiClient.get('/api/progress/photos'));

  Future<dynamic> addProgressPhoto({required String imageUrl, String? notes}) async =>
      ApiClient.post('/api/progress/photos', {
        'imageUrl': imageUrl,
        'notes': notes ?? 'Progress Photo',
      });

  Future<dynamic> updateProfileImage(String filePath) async {
    return ApiClient.upload('/api/customer/profile/image', filePath);
  }

  Future<Map<String, dynamic>> predictProgress() async =>
      Map<String, dynamic>.from(await ApiClient.post('/api/ai/progress/predict', {}));

  Future<Map<String, dynamic>> predictInjuryRisk() async =>
      Map<String, dynamic>.from(await ApiClient.post('/api/ai/injury-risk', {}));

  Future<Map<String, dynamic>> analyseFood(String filePath) async {
    return Map<String, dynamic>.from(await ApiClient.upload('/api/ai/food/analyse', filePath));
  }

  Future<String> registerFace(String filePath) async {
    final response = await ApiClient.upload('/api/ai/face/register', filePath);
    return response.toString();
  }

  Future<Map<String, dynamic>> faceCheckIn(String filePath) async {
    return Map<String, dynamic>.from(await ApiClient.upload('/api/ai/face/check-in', filePath));
  }
}

class AdminService {
  Future<Map<String, dynamic>> dashboard() async =>
      Map<String, dynamic>.from(await ApiClient.get('/api/admin/dashboard'));

  Future<Map<String, dynamic>> profile() async =>
      Map<String, dynamic>.from(await ApiClient.get('/api/customer/profile'));

  Future<dynamic> updateCustomerProfile(Map<String, dynamic> data) async =>
      ApiClient.put('/api/customer/profile', data);

  Future<List<dynamic>> members() async =>
      List<dynamic>.from(await ApiClient.get('/api/admin/members'));

  Future<List<dynamic>> reports() async =>
      List<dynamic>.from(await ApiClient.get('/api/admin/reports'));

  Future<dynamic> createReport(Map<String, dynamic> data) async =>
      ApiClient.post('/api/admin/reports', data);

  Future<dynamic> deleteReport(int id) async =>
      ApiClient.delete('/api/admin/reports/$id');

  Future<List<dynamic>> supportChats() async =>
      List<dynamic>.from(await ApiClient.get('/api/admin/support-chats'));

  Future<dynamic> updateProfile(Map<String, dynamic> data) async =>
      ApiClient.put('/api/admin/profile', data);

  Future<dynamic> updateLogo(String filePath) async {
    return ApiClient.upload('/api/admin/profile/image', filePath);
  }

  Future<dynamic> updateSplashImage(String filePath) async {
    return ApiClient.upload('/api/admin/config/splash', filePath);
  }

  Future<dynamic> updateOnboardingImage(String filePath) async {
    return ApiClient.upload('/api/admin/config/onboarding', filePath);
  }

  Future<Map<String, dynamic>> getConfig() async {
    return Map<String, dynamic>.from(await ApiClient.get('/api/admin/config'));
  }

  Future<dynamic> createMember(Map<String, dynamic> data) async =>
      ApiClient.post('/api/admin/members', data);

  Future<dynamic> updateMember(int id, Map<String, dynamic> data) async =>
      ApiClient.put('/api/admin/members/$id', data);

  Future<dynamic> deleteMember(int id) async =>
      ApiClient.delete('/api/admin/members/$id');

  Future<List<dynamic>> membershipPlans() async =>
      List<dynamic>.from(await ApiClient.get('/api/membership/plans'));

  Future<dynamic> createMembership(Map<String, dynamic> data) async =>
      ApiClient.post('/api/membership/plans', data);

  Future<dynamic> updateMembership(int id, Map<String, dynamic> data) async =>
      ApiClient.put('/api/membership/plans/$id', data);

  Future<dynamic> deleteMembership(int id) async =>
      ApiClient.delete('/api/membership/plans/$id');

  Future<List<dynamic>> workouts() async =>
      List<dynamic>.from(await ApiClient.get('/api/workouts'));

  Future<dynamic> createWorkout(Map<String, dynamic> data) async =>
      ApiClient.post('/api/workouts', data);

  Future<dynamic> updateWorkout(int id, Map<String, dynamic> data) async =>
      ApiClient.put('/api/workouts/$id', data);

  Future<dynamic> deleteWorkout(int id) async =>
      ApiClient.delete('/api/workouts/$id');

  Future<List<dynamic>> dietPlans() async =>
      List<dynamic>.from(await ApiClient.get('/api/diet'));

  Future<dynamic> createDiet(Map<String, dynamic> data) async =>
      ApiClient.post('/api/diet', data);

  Future<dynamic> updateDiet(int id, Map<String, dynamic> data) async =>
      ApiClient.put('/api/diet/$id', data);

  Future<dynamic> deleteDiet(int id) async => ApiClient.delete('/api/diet/$id');

  Future<List<dynamic>> payments() async =>
      List<dynamic>.from(await ApiClient.get('/api/payments/all'));

  Future<dynamic> createPayment(Map<String, dynamic> data) async =>
      ApiClient.post('/api/payments/admin', data);

  Future<dynamic> updatePayment(int id, Map<String, dynamic> data) async =>
      ApiClient.put('/api/payments/$id', data);

  Future<dynamic> deletePayment(int id) async =>
      ApiClient.delete('/api/payments/$id');

  Future<List<dynamic>> attendance() async =>
      List<dynamic>.from(await ApiClient.get('/api/attendance/all'));

  Future<dynamic> createAttendance(Map<String, dynamic> data) async =>
      ApiClient.post('/api/attendance/admin', data);

  Future<dynamic> updateAttendance(int id, Map<String, dynamic> data) async =>
      ApiClient.put('/api/attendance/$id', data);

  Future<dynamic> deleteAttendance(int id) async =>
      ApiClient.delete('/api/attendance/$id');

  Future<List<dynamic>> notifications() async =>
      List<dynamic>.from(await ApiClient.get('/api/notifications/all'));

  Future<dynamic> createNotification(
    int userId,
    Map<String, dynamic> data,
  ) async => ApiClient.post('/api/notifications/send/$userId', data);

  Future<dynamic> deleteNotification(int id) async {
    return ApiClient.delete('/api/notifications/$id');
  }
}
