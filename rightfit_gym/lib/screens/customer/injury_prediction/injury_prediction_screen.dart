import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';

class InjuryPredictionScreen extends StatefulWidget {
  const InjuryPredictionScreen({super.key});

  @override
  State<InjuryPredictionScreen> createState() => _InjuryPredictionScreenState();
}

class _InjuryPredictionScreenState extends State<InjuryPredictionScreen> {
  late Future<Map<String, dynamic>> future;

  @override
  void initState() {
    super.initState();
    future = GymService().predictInjuryRisk();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('AI Injury Risk Prediction'),
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
          if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: () => setState(() { future = GymService().predictInjuryRisk(); }));
          
          final data = snapshot.data ?? {};
          if (data.containsKey('error')) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.red, size: 64),
                    const SizedBox(height: 16),
                    Text(
                      data['error'].toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Please ensure the Google Gemini API Key is correctly configured in the backend application.properties.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => setState(() { future = GymService().predictInjuryRisk(); }),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final riskLevel = data['riskLevel']?.toString().toUpperCase() ?? 'LOW';
          final riskScore = data['riskScore'] ?? 0;
          final recommendations = List<String>.from(data['recoveryRecommendations'] ?? []);
          final trainerSuggested = (data['trainerInterventionSuggested'] == true || data['trainerInterventionSuggested'].toString().toLowerCase() == 'true');
          final reasoning = data['reasoning'] ?? '';

          Color riskColor;
          if (riskLevel == 'HIGH') riskColor = AppColors.red;
          else if (riskLevel == 'MEDIUM') riskColor = Colors.amber;
          else riskColor = AppColors.green;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppCard(
                child: Column(
                  children: [
                    Icon(Icons.health_and_safety, size: 48, color: riskColor),
                    const SizedBox(height: 16),
                    const Text('Overall Injury Risk Level', style: TextStyle(color: AppColors.muted)),
                    Text(riskLevel, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: riskColor)),
                    const SizedBox(height: 16),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 100,
                          height: 100,
                          child: CircularProgressIndicator(
                            value: riskScore / 100,
                            strokeWidth: 10,
                            backgroundColor: riskColor.withValues(alpha: 0.1),
                            color: riskColor,
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        Text('$riskScore%', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Why this level?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(reasoning, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (trainerSuggested)
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.blue.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.person_pin, color: AppColors.blue),
                      const SizedBox(width: 12),
                      Expanded(child: Text('We recommend consulting a certified trainer to review your form.', style: TextStyle(color: AppColors.blue, fontWeight: FontWeight.w500))),
                    ],
                  ),
                ),

              const Text('Recovery Recommendations', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...recommendations.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.spa, color: AppColors.orange, size: 20),
                    const SizedBox(width: 12),
                    Expanded(child: Text(r, style: const TextStyle(fontSize: 15))),
                  ],
                ),
              )),
            ],
          );
        },
      ),
    );
  }
}
