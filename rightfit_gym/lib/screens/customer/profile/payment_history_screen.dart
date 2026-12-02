import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});
  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  late Future<List<dynamic>> future;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    future = GymService().myPayments();
  }

  Color _statusColor(String? status) {
    switch ((status ?? '').toUpperCase()) {
      case 'SUCCESS': return AppColors.green;
      case 'PENDING': return Colors.amber;
      case 'FAILED': return AppColors.red;
      default: return AppColors.green;
    }
  }

  IconData _methodIcon(String? method) {
    final m = (method ?? '').toUpperCase();
    if (m.contains('UPI') || m.contains('PHONE') || m.contains('GOOGLE')) return Icons.phone_android;
    if (m.contains('CARD')) return Icons.credit_card;
    if (m.contains('NET')) return Icons.account_balance;
    return Icons.payment;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: const Text('Payment History', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: ['All', 'Success', 'Pending', 'Failed'].map((f) {
                final active = _selectedFilter == f;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = f),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: active ? AppColors.orange : AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: active ? AppColors.orange : AppColors.border),
                    ),
                    child: Text(f, style: TextStyle(color: active ? Colors.white : AppColors.muted, fontWeight: active ? FontWeight.bold : FontWeight.normal, fontSize: 13)),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
                if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: () => setState(() { future = GymService().myPayments(); }));
                final all = snapshot.data ?? [];
                final filtered = _selectedFilter == 'All'
                    ? all
                    : all.where((p) => (p['status'] ?? '').toString().toUpperCase() == _selectedFilter.toUpperCase()).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No payment records found', style: TextStyle(color: AppColors.muted)));
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: filtered.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final item = Map<String, dynamic>.from(filtered[i]);
                    final status = item['status']?.toString() ?? 'SUCCESS';
                    final planName = item['plan']?['name']?.toString() ?? 'Membership Plan';
                    final amount = item['amount']?.toString() ?? '0';
                    final method = item['method']?.toString() ?? 'UPI';
                    final txnId = item['transactionId']?.toString() ?? '-';
                    final paidAt = item['paidAt']?.toString() ?? item['createdAt']?.toString() ?? '-';

                    return AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: _statusColor(status).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(_methodIcon(method), color: _statusColor(status), size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(planName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                const SizedBox(height: 4),
                                Text('₹$amount', style: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.w700, fontSize: 16)),
                                const SizedBox(height: 2),
                                Text('TXN ID: $txnId', style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                                Text(paidAt.length > 10 ? paidAt.substring(0, 10) : paidAt, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _statusColor(status).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: _statusColor(status).withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              status[0].toUpperCase() + status.substring(1).toLowerCase(),
                              style: TextStyle(color: _statusColor(status), fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
