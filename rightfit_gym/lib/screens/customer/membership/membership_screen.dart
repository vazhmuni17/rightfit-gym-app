import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/primary_button.dart';
import '../payment/payment_screen.dart';

class MembershipScreen extends StatefulWidget {
  const MembershipScreen({super.key});
  @override
  State<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
  late Future<List<dynamic>> future;
  String selectedTab = 'Monthly';

  @override
  void initState() {
    super.initState();
    future = GymService().membershipPlans();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Membership Plans')),
    body: FutureBuilder<List<dynamic>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
        if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: () => setState(() { future = GymService().membershipPlans(); }));
        
        final allPlans = snapshot.data ?? [];
        final filteredPlans = allPlans.where((plan) {
          final duration = (plan['duration'] ?? '').toString().toLowerCase();
          final tab = selectedTab.toLowerCase();
          
          if (tab == 'monthly') return duration.contains('month');
          if (tab == 'quarterly') return duration.contains('quarter');
          if (tab == 'half yearly') return duration.contains('half') || duration.contains('6');
          if (tab == 'yearly') return duration.contains('year') || duration.contains('12');
          return true;
        }).toList();

        return ListView(padding: const EdgeInsets.all(18), children: [
          _Tabs(
            selected: selectedTab,
            onChanged: (v) => setState(() => selectedTab = v),
          ),
          const SizedBox(height: 16),
          if (filteredPlans.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(child: Text('No $selectedTab plans available', style: const TextStyle(color: AppColors.muted))),
            )
          else
            ...filteredPlans.map((plan) => _PlanCard(plan: Map<String, dynamic>.from(plan))),
        ]);
      },
    ),
  );
}

class _Tabs extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  const _Tabs({required this.selected, required this.onChanged});
  
  @override
  Widget build(BuildContext c) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(children: [
      _Chip('Monthly', selected == 'Monthly', () => onChanged('Monthly')),
      _Chip('Quarterly', selected == 'Quarterly', () => onChanged('Quarterly')),
      _Chip('Half Yearly', selected == 'Half Yearly', () => onChanged('Half Yearly')),
      _Chip('Yearly', selected == 'Yearly', () => onChanged('Yearly')),
    ]),
  );
}

class _Chip extends StatelessWidget {
  final String text;
  final bool active;
  final VoidCallback onTap;
  const _Chip(this.text, this.active, this.onTap);
  
  @override
  Widget build(BuildContext c) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: active ? AppColors.orange : AppColors.card, 
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: active ? AppColors.orange : AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Text(text, style: TextStyle(fontSize: 13, fontWeight: active ? FontWeight.bold : FontWeight.normal, color: active ? Colors.white : Colors.white70)),
    ),
  );
}

class _PlanCard extends StatelessWidget {
  final Map<String, dynamic> plan;
  const _PlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    final name = '${plan['name'] ?? 'Plan'}';
    final price = plan['price'] ?? 0;
    final benefits = '${plan['benefits'] ?? 'Gym Access'}'.split(',');

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.orange)),
          if (name.toLowerCase().contains('gold'))
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(8)), child: const Text('POPULAR', style: TextStyle(fontSize: 10))),
        ]),
        const SizedBox(height: 6),
        Text('₹$price / ${plan['duration'] ?? 'Month'}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ...benefits.map((b) => Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(children: [const Icon(Icons.check, color: AppColors.orange, size: 16), const SizedBox(width: 6), Expanded(child: Text(b.trim()))]),
        )),
        const SizedBox(height: 12),
        PrimaryButton(
          text: 'Choose Plan',
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentScreen(plan: plan))),
        ),
      ])),
    );
  }
}
