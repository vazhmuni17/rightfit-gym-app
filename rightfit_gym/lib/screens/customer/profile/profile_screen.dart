import 'dart:io';
import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/auth_service.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';
import '../auth/login_screen.dart';
import 'personal_information_screen.dart';
import 'payment_history_screen.dart';
import 'measurements_screen.dart';
import 'before_after_screen.dart';
import 'settings_screen.dart';
import 'help_support_screen.dart';
import 'whatsapp_support_screen.dart';
import '../ai_progress/progress_prediction_screen.dart';
import '../injury_prediction/injury_prediction_screen.dart';
import '../camera/pose_camera_screen.dart';
import '../food_ai/food_camera_screen.dart';
import '../voice_coach/voice_coach_screen.dart';
import '../face_attendance/face_registration_screen.dart';
import '../face_attendance/face_checkin_screen.dart';
import '../../../services/api_config.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<Map<String, dynamic>> future;

  @override
  void initState() {
    super.initState();
    future = GymService().profile();
  }

  Future<void> logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  void _navigate(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen)).then((_) {
      setState(() { future = GymService().profile(); });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        automaticallyImplyLeading: false,
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        actions: [
          IconButton(icon: const Icon(Icons.settings_outlined, color: AppColors.muted), onPressed: () => _navigate(const SettingsScreen())),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
          if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: () => setState(() { future = GymService().profile(); }));
          final p = snapshot.data ?? {};
          final rawImg = p['profileImageUrl']?.toString() ?? '';
          final img = rawImg.startsWith('/uploads') ? '${ApiConfig.baseUrl}$rawImg' : rawImg;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: [
              // Membership card (orange gradient)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.orange, Color(0xFFFF7A18)]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Membership', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          const SizedBox(height: 2),
                          Text(p['membership'] ?? 'No Plan', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                          const SizedBox(height: 4),
                          Text('Valid till ${p['expiryDate'] ?? 'N/A'}', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.workspace_premium, color: Colors.white, size: 36),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Profile info
              Row(
                children: [
                  // Avatar
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.orange, width: 2),
                    ),
                    child: ClipOval(
                      child: img.isNotEmpty
                          ? (img.startsWith('http')
                              ? Image.network(img, fit: BoxFit.cover, key: ValueKey(img))
                              : Image.file(File(img), fit: BoxFit.cover))
                          : Container(color: AppColors.card2, child: const Icon(Icons.person, size: 36, color: AppColors.muted)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${p['fullName'] ?? 'Member'}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 2),
                        Text('+91 ${p['mobile'] ?? ''}', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                        Text('${p['email'] ?? ''}', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Menu items
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _MenuItem(icon: Icons.person_outline, label: 'Personal Information', onTap: () => _navigate(const PersonalInformationScreen())),
                    const Divider(height: 1, color: AppColors.border),
                    _MenuItem(icon: Icons.receipt_long_outlined, label: 'Payment History', onTap: () => _navigate(const PaymentHistoryScreen())),
                    const Divider(height: 1, color: AppColors.border),
                    _MenuItem(icon: Icons.monitor_weight_outlined, label: 'My Measurements', onTap: () => _navigate(const MeasurementsScreen())),
                    const Divider(height: 1, color: AppColors.border),
                    _MenuItem(icon: Icons.photo_library_outlined, label: 'Before & After Photos', onTap: () => _navigate(const BeforeAfterScreen())),
                    const Divider(height: 1, color: AppColors.border),
                    _MenuItem(icon: Icons.auto_graph_outlined, label: 'AI Progress Prediction', onTap: () => _navigate(const ProgressPredictionScreen())),
                    const Divider(height: 1, color: AppColors.border),
                    _MenuItem(icon: Icons.health_and_safety_outlined, label: 'AI Injury Risk Prediction', onTap: () => _navigate(const InjuryPredictionScreen())),
                    const Divider(height: 1, color: AppColors.border),
                    _MenuItem(icon: Icons.accessibility_new_outlined, label: 'AI Pose Correction', onTap: () => _navigate(const PoseCameraScreen())),
                    const Divider(height: 1, color: AppColors.border),
                    _MenuItem(icon: Icons.fastfood_outlined, label: 'AI Food Analysis', onTap: () => _navigate(const FoodCameraScreen())),
                    const Divider(height: 1, color: AppColors.border),
                    _MenuItem(icon: Icons.record_voice_over_outlined, label: 'AI Voice Coach', onTap: () => _navigate(const VoiceCoachScreen())),
                    const Divider(height: 1, color: AppColors.border),
                    _MenuItem(icon: Icons.face_outlined, label: 'Facial Attendance', onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (ctx) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              leading: const Icon(Icons.person_add_alt_1),
                              title: const Text("Register Face"),
                              onTap: () { Navigator.pop(ctx); _navigate(const FaceRegistrationScreen()); },
                            ),
                            ListTile(
                              leading: const Icon(Icons.how_to_reg),
                              title: const Text("Face Check-In"),
                              onTap: () { Navigator.pop(ctx); _navigate(const FaceCheckInScreen()); },
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      );
                    }),
                    const Divider(height: 1, color: AppColors.border),
                    _MenuItem(icon: Icons.settings_outlined, label: 'Settings', onTap: () => _navigate(const SettingsScreen())),
                    const Divider(height: 1, color: AppColors.border),
                    _MenuItem(icon: Icons.support_agent_outlined, label: 'Help & Support', onTap: () => _navigate(const HelpSupportScreen())),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // WhatsApp support
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => _navigate(const WhatsAppSupportScreen()),
                  icon: const Icon(Icons.chat, color: Colors.white),
                  label: const Text('WhatsApp Support', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: AppColors.orange, size: 22),
              const SizedBox(width: 14),
              Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      );
}
