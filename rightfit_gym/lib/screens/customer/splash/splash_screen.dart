import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../widgets/primary_button.dart';
import '../onboarding/onboarding_screen.dart';
import '../../../services/gym_service.dart';
import '../../../services/api_config.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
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
          final splash = info['splash']?.toString() ?? '';
          if (splash.isNotEmpty) {
            _logoUrl = splash.startsWith('/uploads') ? '${ApiConfig.baseUrl}$splash' : splash;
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
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF020304), Color(0xFF091018), Color(0xFF020304)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 18),
                const Icon(Icons.fitness_center, color: AppColors.orange, size: 64),
                const SizedBox(height: 12),
                const Text('RIGHT FIT', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: 2)),
                const Text('G Y M', style: TextStyle(color: AppColors.orange, fontSize: 18, letterSpacing: 6, fontWeight: FontWeight.bold)),
                const Spacer(),
                Container(
                  height: 260,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                    gradient: const RadialGradient(colors: [Color(0xFF1B2430), Color(0xFF05070A)]),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: _logoUrl != null 
                        ? Image.network(_logoUrl!, fit: BoxFit.cover)
                        : const Icon(Icons.sports_gymnastics, color: Colors.white24, size: 120),
                  ),
                ),
                const Spacer(),
                const Text.rich(
                  TextSpan(children: [
                    TextSpan(text: 'TRAIN ', style: TextStyle(color: Colors.white)),
                    TextSpan(text: 'RIGHT\n', style: TextStyle(color: AppColors.orange)),
                    TextSpan(text: 'EAT ', style: TextStyle(color: Colors.white)),
                    TextSpan(text: 'RIGHT\n', style: TextStyle(color: AppColors.orange)),
                    TextSpan(text: 'LIVE ', style: TextStyle(color: Colors.white)),
                    TextSpan(text: 'RIGHT', style: TextStyle(color: AppColors.orange)),
                  ]),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.45),
                ),
                const SizedBox(height: 18),
                const Text('Your Journey to a\nStronger You Starts Here!', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, height: 1.4)),
                const SizedBox(height: 28),
                PrimaryButton(text: 'GET STARTED', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OnboardingScreen()))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
