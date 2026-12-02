import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/primary_button.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});
  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late Future<List<dynamic>> _progressFuture;
  late Future<Map<String, dynamic>> _profileFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _progressFuture = GymService().myProgress();
    _profileFuture = GymService().profile();
  }

  Future<void> addWeight() async {
    final controller = TextEditingController();
    final value = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Log Weight'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Weight in kg',
            filled: true,
            fillColor: AppColors.bg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange),
            onPressed: () => Navigator.pop(context, double.tryParse(controller.text)),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (value != null) {
      await GymService().addProgress(weight: value, notes: 'Logged from app');
      setState(_load);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bg,
    appBar: AppBar(
      backgroundColor: AppColors.bg,
      automaticallyImplyLeading: false,
      title: const Text('My Progress', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
    ),
    body: FutureBuilder<List<dynamic>>(
      future: _progressFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
        if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: () => setState(_load));
        final records = snapshot.data ?? [];
        final latest = records.isNotEmpty ? Map<String, dynamic>.from(records.last) : <String, dynamic>{};

        return FutureBuilder<Map<String, dynamic>>(
          future: _profileFuture,
          builder: (context, profileSnap) {
            final profile = profileSnap.data ?? {};
            final fitnessGoal = profile['fitnessGoal']?.toString() ?? '—';

            return ListView(padding: const EdgeInsets.all(18), children: [
              const Row(children: [_Chip('Weight', true), _Chip('BMI', false), _Chip('Measurements', false)]),
              const SizedBox(height: 16),
              AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Weight (kg)', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                SizedBox(
                  height: 120,
                  child: Center(
                    child: Text(
                      records.isEmpty ? 'No progress yet' : 'Latest: ${latest['weight'] ?? '-'} kg',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.orange),
                    ),
                  ),
                ),
              ])),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: AppCard(child: Column(children: [
                  const Text('Current Weight', style: TextStyle(color: AppColors.muted, fontSize: 12)),
                  const SizedBox(height: 6),
                  Text('${latest['weight'] ?? '--'} kg', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ]))),
                const SizedBox(width: 12),
                Expanded(child: AppCard(child: Column(children: [
                  const Text('Fitness Goal', style: TextStyle(color: AppColors.muted, fontSize: 12)),
                  const SizedBox(height: 6),
                  Text(fitnessGoal, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                ]))),
              ]),
              const SizedBox(height: 16),
              PrimaryButton(text: 'Log Weight', onPressed: addWeight),
              const SizedBox(height: 16),
              if (records.isNotEmpty) ...[
                const Text('History', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),
                ...records.reversed.map((r) {
                  final item = Map<String, dynamic>.from(r);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(child: ListTile(
                      leading: const Icon(Icons.monitor_weight, color: AppColors.orange),
                      title: Text('${item['weight'] ?? '-'} kg'),
                      subtitle: Text('${item['progressDate'] ?? '-'}  •  ${item['notes'] ?? ''}'),
                    )),
                  );
                }),
              ],
            ]);
          },
        );
      },
    ),
  );
}

class _Chip extends StatelessWidget {
  final String text;
  final bool active;
  const _Chip(this.text, this.active);
  @override
  Widget build(BuildContext c) => Container(
    margin: const EdgeInsets.only(right: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: active ? AppColors.orange : AppColors.card,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(text, style: TextStyle(color: active ? Colors.white : AppColors.muted, fontWeight: active ? FontWeight.bold : FontWeight.normal)),
  );
}

