
import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/admin_crud_helpers.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';

class MembershipsScreen extends StatefulWidget {
  const MembershipsScreen({super.key});
  @override
  State<MembershipsScreen> createState() => _MembershipsScreenState();
}

class _MembershipsScreenState extends State<MembershipsScreen> {
  late Future<List<dynamic>> future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    future = AdminService().membershipPlans();
  }
  void _refresh() {
    setState(() {
      _load();
    });
  }

  Future<void> _save({Map<String, dynamic>? item}) async {
    final isEdit = item != null;
    final data = await showCrudForm(
      context,
      title: isEdit ? 'Edit Membership Plan' : 'Add Membership Plan',
      fields: [
        CrudField(key: 'name', label: 'Plan Name (e.g. Gold Plan)', initial: '${item?['name'] ?? ''}'),
        CrudField(key: 'duration', label: 'Duration (Monthly, Yearly, etc.)', initial: '${item?['duration'] ?? 'Monthly'}'),
        CrudField(key: 'price', label: 'Price (₹)', initial: '${item?['price'] ?? ''}', keyboardType: TextInputType.number),
        CrudField(key: 'benefits', label: 'Benefits (Comma separated)', initial: '${item?['benefits'] ?? ''}'),
      ],
      extra: {'active': true},
    );
    if (data == null) return;
    data['price'] = double.tryParse('${data['price']}') ?? 0.0;
    data['active'] = true;

    try {
      if (isEdit) {
        await AdminService().updateMembership(intValue(item['id']), data);
        if (!mounted) return;
        showAppMessage(context, 'Membership plan updated');
      } else {
        await AdminService().createMembership(data);
        if (!mounted) return;
        showAppMessage(context, 'Membership plan added');
      }
      _refresh();
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    if (!await confirmDelete(context, '${item['name'] ?? 'plan'}')) return;
    try {
      await AdminService().deleteMembership(intValue(item['id']));
      if (!mounted) return;
      showAppMessage(context, 'Membership plan deleted');
      _refresh();
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Memberships')),
        body: FutureBuilder<List<dynamic>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
            if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: _refresh);
            final plans = snapshot.data ?? [];
            return ListView(padding: const EdgeInsets.all(24), children: [
              AppCard(
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Membership Plans (${plans.length})', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange),
                    onPressed: () => _save(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Plan'),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              ...plans.map((p) {
                final item = Map<String, dynamic>.from(p);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: ListTile(
                      leading: const Icon(Icons.workspace_premium, color: AppColors.orange),
                      title: Text('${item['name'] ?? 'Plan'}'),
                      subtitle: Text('${item['duration'] ?? ''} • ${item['benefits'] ?? ''}'),
                      trailing: Wrap(spacing: 4, children: [
                        Text('₹${item['price'] ?? 0}', style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.bold)),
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
