
import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/admin_crud_helpers.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});
  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  late Future<List<dynamic>> future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    future = AdminService().payments();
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
      title: isEdit ? 'Edit Payment' : 'Add Payment',
      fields: [
        CrudField(key: 'userId', label: 'User ID', initial: '${item?['user']?['id'] ?? item?['userId'] ?? ''}', keyboardType: TextInputType.number),
        CrudField(key: 'planId', label: 'Plan ID', initial: '${item?['plan']?['id'] ?? item?['planId'] ?? ''}', keyboardType: TextInputType.number),
        CrudField(key: 'amount', label: 'Amount', initial: '${item?['amount'] ?? ''}', keyboardType: TextInputType.number),
        CrudField(key: 'method', label: 'Payment Method', initial: '${item?['method'] ?? 'Cash'}'),
        CrudField(key: 'transactionId', label: 'Transaction ID', initial: '${item?['transactionId'] ?? ''}', requiredField: false),
        CrudField(key: 'status', label: 'Status', initial: '${item?['status'] ?? 'SUCCESS'}'),
      ],
    );
    if (data == null) return;
    data['userId'] = int.tryParse('${data['userId']}') ?? 0;
    data['planId'] = int.tryParse('${data['planId']}') ?? 0;
    data['amount'] = double.tryParse('${data['amount']}') ?? 0;

    try {
      if (isEdit) {
        await AdminService().updatePayment(intValue(item['id']), data);
        if (!mounted) return;
        showAppMessage(context, 'Payment updated');
      } else {
        await AdminService().createPayment(data);
        if (!mounted) return;
        showAppMessage(context, 'Payment added');
      }
      _refresh();
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> item) async {
    if (!await confirmDelete(context, 'payment ₹${item['amount'] ?? ''}')) return;
    try {
      await AdminService().deletePayment(intValue(item['id']));
      if (!mounted) return;
      showAppMessage(context, 'Payment deleted');
      _refresh();
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Payments')),
        body: FutureBuilder<List<dynamic>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
            if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: _refresh);
            final payments = snapshot.data ?? [];
            return ListView(padding: const EdgeInsets.all(24), children: [
              AppCard(
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Payments (${payments.length})', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange),
                    onPressed: () => _save(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Payment'),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              ...payments.map((p) {
                final item = Map<String, dynamic>.from(p);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: ListTile(
                      leading: const Icon(Icons.payment, color: AppColors.orange),
                      title: Text('₹${item['amount'] ?? 0}'),
                      subtitle: Text('${item['method'] ?? ''} • ${item['transactionId'] ?? ''}'),
                      trailing: Wrap(spacing: 4, children: [
                        Text('${item['status'] ?? 'SUCCESS'}', style: const TextStyle(color: AppColors.green)),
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
