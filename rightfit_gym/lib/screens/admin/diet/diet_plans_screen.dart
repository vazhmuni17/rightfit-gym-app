
import 'package:flutter/material.dart';
import 'dart:io';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/admin_crud_helpers.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';

class DietPlansScreen extends StatefulWidget {
  const DietPlansScreen({super.key});
  @override
  State<DietPlansScreen> createState() => _DietPlansScreenState();
}

class _DietPlansScreenState extends State<DietPlansScreen> {
  late Future<List<dynamic>> future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => future = AdminService().dietPlans();
  void _refresh() {
    setState(() {
      _load();
    });
  }

  Future<void> _save({Map<String, dynamic>? item}) async {
    final isEdit = item != null;
    final String initialDay = (item?['dayLabel'] ?? item?['day_label'] ?? 'Day 1').toString();

    final data = await showCrudForm(
      context,
      title: isEdit ? 'Edit Diet Plan' : 'Add Diet Plan',
      fields: [
        CrudField(key: 'title', label: 'Diet Name', initial: '${item?['title'] ?? ''}'),
        CrudField(
          key: 'dayLabel',
          label: 'Day Label',
          initial: initialDay,
          options: const ['Day 1', 'Day 2', 'Day 3', 'Day 4'],
        ),
        CrudField(key: 'targetCalories', label: 'Target Calories', initial: '${item?['targetCalories'] ?? ''}', keyboardType: TextInputType.number),
        CrudField(key: 'protein', label: 'Protein (g)', initial: '${item?['protein'] ?? ''}', keyboardType: TextInputType.number),
        CrudField(key: 'carbs', label: 'Carbs (g)', initial: '${item?['carbs'] ?? ''}', keyboardType: TextInputType.number),
        CrudField(key: 'fats', label: 'Fats (g)', initial: '${item?['fats'] ?? ''}', keyboardType: TextInputType.number),
        CrudField(key: 'imageUrl', label: 'Diet Image', initial: '${item?['imageUrl'] ?? ''}', type: CrudFieldType.image, requiredField: false),
      ],
      extra: {'active': true},
    );
    if (data == null) return;
    data['targetCalories'] = int.tryParse('${data['targetCalories']}') ?? 0;
    data['protein'] = int.tryParse('${data['protein']}') ?? 0;
    data['carbs'] = int.tryParse('${data['carbs']}') ?? 0;
    data['fats'] = int.tryParse('${data['fats']}') ?? 0;

    try {
      if (isEdit) {
        await AdminService().updateDiet(intValue(item['id']), data);
        if (!mounted) return;
        showAppMessage(context, 'Diet plan updated');
      } else {
        await AdminService().createDiet(data);
        if (!mounted) return;
        showAppMessage(context, 'Diet plan added');
      }
      _refresh();
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    if (!await confirmDelete(context, '${item['title'] ?? 'diet plan'}')) return;
    try {
      await AdminService().deleteDiet(intValue(item['id']));
      if (!mounted) return;
      showAppMessage(context, 'Diet plan deleted');
      _refresh();
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Diet Plans')),
        body: FutureBuilder<List<dynamic>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
            if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: _refresh);
            final rows = snapshot.data ?? [];
            return ListView(padding: const EdgeInsets.all(24), children: [
              AppCard(
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Diet Plans (${rows.length})', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange),
                    onPressed: () => _save(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Diet'),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              ...rows.map((r) {
                final item = Map<String, dynamic>.from(r);
                final img = item['imageUrl']?.toString() ?? '';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: ListTile(
                      leading: Container(
                        width: 50, height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          image: img.isNotEmpty 
                            ? (img.startsWith('http') 
                                ? DecorationImage(image: NetworkImage(img), fit: BoxFit.cover)
                                : DecorationImage(image: FileImage(File(img)), fit: BoxFit.cover))
                            : null,
                        ),
                        child: img.isEmpty ? const Icon(Icons.restaurant, color: AppColors.orange) : null,
                      ),
                      title: Text('${item['title'] ?? 'Diet'}'),
                      subtitle: Text('${item['targetCalories'] ?? 0} kcal • Protein ${item['protein'] ?? 0}g • ${item['dayLabel'] ?? ''}'),
                      trailing: Wrap(spacing: 4, children: [
                        Text(item['active'] == true ? 'Active' : 'Inactive', style: const TextStyle(color: AppColors.green)),
                        IconButton(onPressed: () => _save(item: item), icon: const Icon(Icons.edit, color: AppColors.blue)),
                        IconButton(onPressed: () => _delete(item), icon: const Icon(Icons.delete, color: AppColors.red)),
                      ]),
                    ),
                  ),
                );
              }),
            ]);
          },
        ),
      );
}
