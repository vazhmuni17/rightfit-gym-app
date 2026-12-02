import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';

class ProgressPredictionScreen extends StatefulWidget {
  const ProgressPredictionScreen({super.key});

  @override
  State<ProgressPredictionScreen> createState() => _ProgressPredictionScreenState();
}

class _ProgressPredictionScreenState extends State<ProgressPredictionScreen> {
  late Future<Map<String, dynamic>> future;

  @override
  void initState() {
    super.initState();
    future = GymService().predictProgress();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('AI Progress Prediction'),
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
          if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: () => setState(() { future = GymService().predictProgress(); }));
          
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
                      onPressed: () => setState(() { future = GymService().predictProgress(); }),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final expectedWeight = data['expectedWeightAfter30Days'] ?? 0.0;
          final progressPercent = data['expectedProgressPercentage'] ?? 0;
          final weeklyAttendance = data['recommendedWeeklyAttendance'] ?? 3;
          final suggestions = List<String>.from(data['improvementSuggestions'] ?? []);
          final isUnrealistic = (data['isTargetUnrealistic'] == true || data['isTargetUnrealistic'].toString().toLowerCase() == 'true');
          final warning = data['warningMessage'] ?? '';

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppCard(
                child: Column(
                  children: [
                    const Icon(Icons.auto_graph, size: 48, color: AppColors.orange),
                    const SizedBox(height: 16),
                    const Text('Expected Weight in 30 Days', style: TextStyle(color: AppColors.muted)),
                    Text('$expectedWeight kg', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.orange)),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: progressPercent / 100,
                      backgroundColor: AppColors.orange.withValues(alpha: 0.1),
                      color: AppColors.orange,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 8),
                    Text('Goal Completion: $progressPercent%', style: const TextStyle(fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
              if (isUnrealistic)
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.red.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: AppColors.red),
                      const SizedBox(width: 12),
                      Expanded(child: Text(warning, style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w500))),
                    ],
                  ),
                ),

              const Text('Recommended Weekly Attendance', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              AppCard(
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, color: AppColors.blue),
                    const SizedBox(width: 16),
                    Text('$weeklyAttendance sessions per week', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text('AI Suggestions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...suggestions.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline, color: AppColors.green, size: 20),
                    const SizedBox(width: 12),
                    Expanded(child: Text(s, style: const TextStyle(fontSize: 15))),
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
