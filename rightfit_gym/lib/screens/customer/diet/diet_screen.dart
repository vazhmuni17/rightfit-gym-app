import 'dart:io';

import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';

class DietScreen extends StatefulWidget {
  const DietScreen({super.key});
  @override
  State<DietScreen> createState() => _DietScreenState();
}

class _DietScreenState extends State<DietScreen> {
  late Future<List<dynamic>> future;
  int? selectedPlanId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    future = GymService().dietPlans();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bg,
    appBar: AppBar(
      title: const Text('Diet Plan'),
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
        if (plans.isEmpty) return const Center(child: Text('No diet plans found', style: TextStyle(color: Colors.white)));

        // Initialize selectedPlanId with the first plan's ID if not already set
        selectedPlanId ??= Map<String, dynamic>.from(plans.first)['id'];

        final selectedPlan = plans.firstWhere(
          (p) => Map<String, dynamic>.from(p)['id'] == selectedPlanId,
          orElse: () => plans.first,
        );
        final plan = Map<String, dynamic>.from(selectedPlan);

        return FutureBuilder<Map<String, dynamic>>(
          key: ValueKey(selectedPlanId),
          future: GymService().dietDetails(selectedPlanId!),
          builder: (context, details) {
            final meals = details.data?['meals'] is List ? List<dynamic>.from(details.data!['meals']) : [];
            
            return ListView(padding: const EdgeInsets.all(18), children: [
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
              Text('${plan['title'] ?? 'Diet Plan'}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 16),
              if (details.connectionState == ConnectionState.waiting) 
                const Padding(
                  padding: EdgeInsets.only(top: 50),
                  child: ApiLoading(),
                )
              else if (meals.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: Text('No meals found for this day', style: TextStyle(color: AppColors.muted))),
                )
              else
                ...meals.map((m) => _Meal(Map<String, dynamic>.from(m))),
              const SizedBox(height: 12),
              AppCard(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _Macro('🔥', '${plan['targetCalories'] ?? 1800}', 'Kcal'),
                _Macro('', '${plan['protein'] ?? 120}g', 'Protein'),
                _Macro('', '${plan['carbs'] ?? 200}g', 'Carbs'),
                _Macro('', '${plan['fats'] ?? 60}g', 'Fats'),
              ])),
            ]);
          },
        );
      },
    ),
  );
}

class _Meal extends StatelessWidget {
  final Map<String, dynamic> meal;
  const _Meal(this.meal);
  @override
  Widget build(BuildContext c) {
    final img = meal['imageUrl']?.toString() ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(child: ListTile(
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppColors.orange.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            image: img.isNotEmpty 
              ? (img.startsWith('http') 
                  ? DecorationImage(image: NetworkImage(img), fit: BoxFit.cover)
                  : DecorationImage(image: FileImage(  File(img)), fit: BoxFit.cover))
              : null,
          ),
          child: img.isEmpty ? const Icon(Icons.restaurant, color: AppColors.orange) : null,
        ),
        title: Text('${meal['mealType'] ?? 'Meal'}'),
        subtitle: Text('${meal['foodName'] ?? 'Food'}'),
        trailing: Text('${meal['calories'] ?? 0} kcal'),
      )),
    );
  }
}

class _Macro extends StatelessWidget {
  final String icon, value, label;
  const _Macro(this.icon, this.value, this.label);
  @override
  Widget build(BuildContext c) => Column(children: [Text(icon), Text(value, style: const TextStyle(fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12))]);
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
