import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../widgets/primary_button.dart';
import '../auth/login_screen.dart';
import '../../../services/gym_service.dart';
import '../../../services/api_config.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String? _logoUrl;

  @override
  void initState() {
    super.initState();
    _loadGymInfo();
  }

  Future<void> _loadGymInfo() async {
    try {
      final info = await GymService().getGymInfo();
      if (mounted) {
        setState(() {
          final onboard = info['onboarding']?.toString() ?? '';
          if (onboard.isNotEmpty) {
            _logoUrl = onboard.startsWith('/uploads') ? '${ApiConfig.baseUrl}$onboard' : onboard;
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading gym info: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            Align(alignment: Alignment.centerLeft, child: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back))),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.card, 
                  borderRadius: BorderRadius.circular(28), 
                  border: Border.all(color: AppColors.border)
                ), 
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: _logoUrl != null
                      ? Image.network(_logoUrl!, fit: BoxFit.cover)
                      : const Center(child: Icon(Icons.fitness_center, size: 120, color: AppColors.orange)),
                )
              )
            ),
            const SizedBox(height: 28),
            const Text('Welcome to\nRight Fit Gym', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            const Text('Track workouts, diet, attendance, payments and progress in one premium gym app.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, height: 1.5)),
            const SizedBox(height: 28),
            PrimaryButton(text: 'NEXT', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()))),
            TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())), child: const Text('Skip'))
          ]),
        ),
      ),
    );
  }
}
