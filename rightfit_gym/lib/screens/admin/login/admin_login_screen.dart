import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/primary_button.dart';
import '../dashboard/admin_dashboard_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final mobileController = TextEditingController(text: '9999999999');
  final passwordController = TextEditingController(text: 'admin123');
  bool loading = false;

  Future<void> login() async {
    setState(() => loading = true);
    try {
      final data = await AuthService().login(mobileController.text.trim(), passwordController.text.trim());
      if ((data['role'] ?? '') != 'ADMIN') {
        throw Exception('This login is not an admin account');
      }
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen()));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Container(
        width: 420,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Admin Login', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 22),
          TextField(controller: mobileController, decoration: const InputDecoration(hintText: 'Admin Mobile', prefixIcon: Icon(Icons.phone))),
          const SizedBox(height: 14),
          TextField(controller: passwordController, obscureText: true, decoration: const InputDecoration(hintText: 'Password', prefixIcon: Icon(Icons.lock))),
          const SizedBox(height: 22),
          loading ? const Center(child: CircularProgressIndicator(color: AppColors.orange)) : PrimaryButton(text: 'LOGIN', onPressed: login),
        ]),
      ),
    ),
  );
}
