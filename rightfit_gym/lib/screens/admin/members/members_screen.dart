
import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/admin_crud_helpers.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});
  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  late Future<List<dynamic>> future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => future = AdminService().members();
  void _refresh() {
    setState(() {
      _load();
    });
  }

  Future<void> _save({Map<String, dynamic>? item}) async {
    final isEdit = item != null;
    final data = await showCrudForm(
      context,
      title: isEdit ? 'Edit Member' : 'Add Member',
      fields: [
        CrudField(key: 'fullName', label: 'Full Name', initial: '${item?['fullName'] ?? ''}'),
        CrudField(key: 'mobile', label: 'Mobile', initial: '${item?['mobile'] ?? ''}', keyboardType: TextInputType.phone),
        CrudField(key: 'email', label: 'Email', initial: '${item?['email'] ?? ''}', keyboardType: TextInputType.emailAddress, requiredField: false),
        CrudField(key: 'password', label: isEdit ? 'New Password (optional)' : 'Password', initial: '', requiredField: !isEdit),
        CrudField(key: 'role', label: 'Role', initial: '${item?['role'] ?? 'CUSTOMER'}'),
        CrudField(key: 'gender', label: 'Gender', initial: '${item?['gender'] ?? ''}', requiredField: false),
        CrudField(key: 'age', label: 'Age', initial: '${item?['age'] ?? ''}', keyboardType: TextInputType.number, requiredField: false),
        CrudField(key: 'height', label: 'Height', initial: '${item?['height'] ?? ''}', keyboardType: TextInputType.number, requiredField: false),
        CrudField(key: 'weight', label: 'Weight', initial: '${item?['weight'] ?? ''}', keyboardType: TextInputType.number, requiredField: false),
        CrudField(key: 'fitnessGoal', label: 'Fitness Goal', initial: '${item?['fitnessGoal'] ?? ''}', requiredField: false),
      ],
    );
    if (data == null) return;

    data['role'] = '${data['role']}'.toUpperCase();
    if ('${data['password']}'.isEmpty) data.remove('password');
    data['age'] = int.tryParse('${data['age']}');
    data['height'] = double.tryParse('${data['height']}');
    data['weight'] = double.tryParse('${data['weight']}');

    try {
      if (isEdit) {
        await AdminService().updateMember(intValue(item['id']), data);
        if (!mounted) return;
        showAppMessage(context, 'Member updated');
      } else {
        await AdminService().createMember(data);
        if (!mounted) return;
        showAppMessage(context, 'Member added');
      }
      _refresh();
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    if (!await confirmDelete(context, '${item['fullName'] ?? 'member'}')) return;
    try {
      await AdminService().deleteMember(intValue(item['id']));
      if (!mounted) return;
      showAppMessage(context, 'Member deleted');
      _refresh();
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Members')),
        body: FutureBuilder<List<dynamic>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
            if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: _refresh);
            final members = snapshot.data ?? [];
            return ListView(padding: const EdgeInsets.all(24), children: [
              AppCard(
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Members (${members.length})', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange),
                    onPressed: () => _save(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Member'),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              ...members.map((m) {
                final item = Map<String, dynamic>.from(m);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: ListTile(
                      leading: const CircleAvatar(backgroundColor: AppColors.orange, child: Icon(Icons.person)),
                      title: Text('${item['fullName'] ?? 'Member'}'),
                      subtitle: Text('${item['mobile'] ?? ''} • ${item['email'] ?? ''}'),
                      trailing: Wrap(spacing: 4, children: [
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
