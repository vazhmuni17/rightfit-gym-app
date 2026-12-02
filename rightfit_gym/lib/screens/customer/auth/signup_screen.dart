import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../config/app_colors.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/primary_button.dart';
import '../home/customer_shell.dart';
import '../../admin/dashboard/admin_dashboard_screen.dart';
import 'login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  final ageController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();
  
  String? gender;
  String? fitnessGoal;
  File? _image;
  bool loading = false;

  final List<String> genders = ['Male', 'Female', 'Other'];
  final List<String> goals = ['Weight Loss', 'Muscle Gain', 'Fitness', 'Strength', 'Endurance'];

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _image = File(pickedFile.path));
    }
  }

  Future<void> register() async {
    if (passwordController.text != confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }
    setState(() => loading = true);
    try {
      final data = await AuthService().register(
        fullName: nameController.text.trim(),
        mobile: mobileController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        gender: gender,
        age: int.tryParse(ageController.text),
        height: double.tryParse(heightController.text),
        weight: double.tryParse(weightController.text),
        fitnessGoal: fitnessGoal,
        profileImageUrl: _image?.path, // In a real app, you'd upload this first
      );
      final role = (data['role'] ?? '').toString().toUpperCase();

      if (!mounted) return;
      if (role == 'ADMIN') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CustomerShell()));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          GestureDetector(
            onTap: _pickImage,
            child: Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.card,
                    backgroundImage: _image != null ? FileImage(_image!) : null,
                    child: _image == null ? const Icon(Icons.camera_alt, size: 40, color: Colors.grey) : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle),
                      child: const Icon(Icons.add, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          TextField(controller: nameController, decoration: const InputDecoration(hintText: 'Full Name', prefixIcon: Icon(Icons.person_outline))),
          const SizedBox(height: 14),
          TextField(controller: mobileController, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: 'Mobile Number', prefixIcon: Icon(Icons.phone_android))),
          const SizedBox(height: 14),
          TextField(controller: emailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'Email Address', prefixIcon: Icon(Icons.email_outlined))),
          const SizedBox(height: 14),
          
          Row(children: [
            Expanded(child: TextField(controller: ageController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Age', prefixIcon: Icon(Icons.calendar_today)))),
            const SizedBox(width: 14),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: gender,
                decoration: const InputDecoration(hintText: 'Gender', prefixIcon: Icon(Icons.people_outline)),
                items: genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (v) => setState(() => gender = v),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: fitnessGoal,
            decoration: const InputDecoration(hintText: 'Fitness Goal', prefixIcon: Icon(Icons.track_changes)),
            items: goals.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
            onChanged: (v) => setState(() => fitnessGoal = v),
          ),
          const SizedBox(height: 14),
          
          Row(children: [
            Expanded(child: TextField(controller: heightController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Height (cm)', prefixIcon: Icon(Icons.height)))),
            const SizedBox(width: 14),
            Expanded(child: TextField(controller: weightController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Weight (kg)', prefixIcon: Icon(Icons.monitor_weight_outlined)))),
          ]),
          const SizedBox(height: 14),
          
          TextField(controller: passwordController, obscureText: true, decoration: const InputDecoration(hintText: 'Password', prefixIcon: Icon(Icons.lock_outline))),
          const SizedBox(height: 14),
          TextField(controller: confirmController, obscureText: true, decoration: const InputDecoration(hintText: 'Confirm Password', prefixIcon: Icon(Icons.lock_outline))),
          const SizedBox(height: 24),
          
          loading ? const Center(child: CircularProgressIndicator(color: AppColors.orange)) : PrimaryButton(text: 'SIGN UP', onPressed: register),
          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('Already have an account? '),
            GestureDetector(
              onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
              child: const Text('Login', style: TextStyle(color: AppColors.orange, fontWeight: FontWeight.bold)),
            ),
          ]),
        ]),
      ),
    );
  }
}
