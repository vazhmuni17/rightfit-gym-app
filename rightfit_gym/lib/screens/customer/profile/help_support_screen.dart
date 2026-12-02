import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../widgets/app_card.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(backgroundColor: AppColors.bg, title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('How can we help you?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _SupportCard(icon: Icons.chat_outlined, title: 'Chat with Us', sub: 'Our team is available 24/7', color: AppColors.orange),
          _SupportCard(icon: Icons.email_outlined, title: 'Email Support', sub: 'support@rightfitgym.com', color: AppColors.blue),
          _SupportCard(icon: Icons.phone_outlined, title: 'Call Us', sub: '+91 99999 99999', color: AppColors.green),
          const SizedBox(height: 24),
          const Text('Frequently Asked Questions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _Faq(q: 'How do I renew my membership?', a: 'You can renew your membership from the "Plans" tab in the home screen.'),
          _Faq(q: 'Can I change my diet plan?', a: 'Yes, you can request a diet plan change from your trainer or via the support chat.'),
          _Faq(q: 'How do I log my attendance?', a: 'Tap the "Check-in" button on the Dashboard or use the Attendance tab.'),
        ],
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  final IconData icon;
  final String title, sub;
  final Color color;
  const _SupportCard({required this.icon, required this.title, required this.sub, required this.color});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: AppCard(child: ListTile(
      leading: CircleAvatar(backgroundColor: color.withValues(alpha: 0.1), child: Icon(icon, color: color)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(sub, style: const TextStyle(color: AppColors.muted)),
      trailing: const Icon(Icons.chevron_right, size: 18),
    )),
  );
}

class _Faq extends StatelessWidget {
  final String q, a;
  const _Faq({required this.q, required this.a});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(child: ExpansionTile(
      title: Text(q, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
      children: [Padding(padding: const EdgeInsets.all(12), child: Text(a, style: const TextStyle(color: AppColors.muted, fontSize: 13)))]
    )),
  );
}
