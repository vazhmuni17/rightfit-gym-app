import 'dart:io';

import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/primary_button.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});
  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  late Future<List<dynamic>> future;
  int? selectedPlanId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    future = GymService().workouts();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bg,
    appBar: AppBar(
      title: const Text('Workout Plan'),
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.of(context).pop(),
      ),
    ),
    body: FutureBuilder<List<dynamic>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
        if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: () => setState(() { _load(); }));
        
        final plans = snapshot.data ?? [];
        if (plans.isEmpty) return const Center(child: Text('No workout plans found', style: TextStyle(color: Colors.white)));

        // Initialize selectedPlanId with the first plan's ID if not already set
        selectedPlanId ??= Map<String, dynamic>.from(plans.first)['id'];

        final selectedPlan = plans.firstWhere(
          (p) => Map<String, dynamic>.from(p)['id'] == selectedPlanId,
          orElse: () => plans.first,
        );
        final plan = Map<String, dynamic>.from(selectedPlan);

        return Column(
          children: [
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                key: ValueKey(selectedPlanId),
                future: GymService().workoutDetails(selectedPlanId!),
                builder: (context, details) {
                  final exercises = details.data?['exercises'] is List 
                      ? List<dynamic>.from(details.data!['exercises']) 
                      : [];

                  return ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: plans.map((p) {
                            final item = Map<String, dynamic>.from(p);
                            final id = item['id'];
                            final label = item['dayLabel'] ?? 'Day';
                            final isActive = id == selectedPlanId;

                            return _Chip(
                              label, 
                              isActive, 
                              onTap: () => setState(() => selectedPlanId = id),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '${plan['dayLabel'] ?? 'Day'} - ${plan['title'] ?? 'Workout'}', 
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)
                      ),
                      const SizedBox(height: 16),
                      if (details.connectionState == ConnectionState.waiting) 
                        const Padding(
                          padding: EdgeInsets.only(top: 50),
                          child: ApiLoading(),
                        )
                      else if (exercises.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: Text('No exercises found for this day', style: TextStyle(color: AppColors.muted))),
                        )
                      else
                        ...exercises.map((e) => _Exercise(Map<String, dynamic>.from(e))),
                      const SizedBox(height: 20),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: PrimaryButton(
                text: 'Start Workout', 
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Workout started'))
                )
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _Exercise extends StatelessWidget {
  final Map<String, dynamic> exercise;
  const _Exercise(this.exercise);
  @override
  Widget build(BuildContext context) {
    final img = exercise['imageUrl']?.toString() ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 50, height: 50,
              decoration: BoxDecoration(
                color: AppColors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                image: img.isNotEmpty 
                  ? (img.startsWith('http') 
                      ? DecorationImage(image: NetworkImage(img), fit: BoxFit.cover)
                      : DecorationImage(image: FileImage(File(img)), fit: BoxFit.cover))
                  : null,
              ),
              child: img.isEmpty ? const Icon(Icons.fitness_center, color: AppColors.orange, size: 24) : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${exercise['name'] ?? 'Exercise'}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${exercise['sets'] ?? '-'} x ${exercise['reps'] ?? '-'}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final bool active;
  final VoidCallback onTap;
  const _Chip(this.text, this.active, {required this.onTap});

  @override
  Widget build(BuildContext c) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: active ? AppColors.orange : AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active ? AppColors.orange : AppColors.border,
          width: 1.5,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: active ? Colors.white : AppColors.muted,
          fontWeight: active ? FontWeight.bold : FontWeight.w500,
        ),
      ),
    ),
  );
}
