import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/primary_button.dart';
import '../../../services/api_config.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final mobileController = TextEditingController();
  final adminLabelController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  
  File? _logo;
  bool loading = false;
  bool fetching = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  String? _logoUrl;
  String? _splashUrl;
  String? _onboardingUrl;

  Future<void> _loadProfile() async {
    try {
      final data = await AdminService().profile();
      final config = await AdminService().getConfig();
      
      if (mounted) {
        setState(() {
          nameController.text = data['fullName'] ?? '';
          emailController.text = data['email'] ?? '';
          mobileController.text = data['mobile'] ?? '';
          adminLabelController.text = data['adminLabel'] ?? 'Super Admin';
          
          final logo = config['logoUrl']?.toString() ?? '';
          _logoUrl = logo.startsWith('/uploads') ? '${ApiConfig.baseUrl}$logo' : logo;
          
          final splash = config['splashImageUrl']?.toString() ?? '';
          _splashUrl = splash.startsWith('/uploads') ? '${ApiConfig.baseUrl}$splash' : splash;
          
          final onboard = config['onboardingImageUrl']?.toString() ?? '';
          _onboardingUrl = onboard.startsWith('/uploads') ? '${ApiConfig.baseUrl}$onboard' : onboard;
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load profile: $e')));
    } finally {
      if (mounted) setState(() => fetching = false);
    }
  }

  Future<void> _updateImage(String type) async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return;

    setState(() => loading = true);
    try {
      if (type == 'logo') {
        await AdminService().updateLogo(pickedFile.path);
      } else if (type == 'splash') {
        await AdminService().updateSplashImage(pickedFile.path);
      } else if (type == 'onboarding') {
        await AdminService().updateOnboardingImage(pickedFile.path);
      }
      
      await _loadProfile();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$type updated successfully!'), backgroundColor: AppColors.green));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _pickLogo() async => _updateImage('logo');

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    adminLabelController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (passwordController.text.isNotEmpty && passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }

    setState(() => loading = true);
    try {
      final data = {
        'fullName': nameController.text.trim(),
        'email': emailController.text.trim(),
        'mobile': mobileController.text.trim(),
        'adminLabel': adminLabelController.text.trim(),
        if (passwordController.text.isNotEmpty) 'password': passwordController.text.trim(),
      };

      await AdminService().updateProfile(data);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fullName', nameController.text.trim());
      await prefs.setString('mobile', mobileController.text.trim());
      await prefs.setString('adminLabel', adminLabelController.text.trim());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings updated successfully')));
      passwordController.clear();
      confirmPasswordController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (fetching) return const Scaffold(body: ApiLoading());

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Settings Management', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 28),
          
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('App Assets Management', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              
              // Logo
              _AssetSection(
                title: 'Gym Logo', 
                url: _logoUrl, 
                onTap: () => _updateImage('logo'), 
                icon: Icons.business
              ),
              const Divider(height: 32, color: AppColors.border),
              
              // Splash
              _AssetSection(
                title: 'Splash Screen Image', 
                url: _splashUrl, 
                onTap: () => _updateImage('splash'), 
                icon: Icons.auto_awesome
              ),
              const Divider(height: 32, color: AppColors.border),
              
              // Onboarding
              _AssetSection(
                title: 'Onboarding Screen Image', 
                url: _onboardingUrl, 
                onTap: () => _updateImage('onboarding'), 
                icon: Icons.front_hand
              ),
            ]),
          ),
          
          const SizedBox(height: 20),
          
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Admin Profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: mobileController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_android_outlined)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: adminLabelController,
                decoration: const InputDecoration(labelText: 'Admin Title (e.g. Super Admin)', prefixIcon: Icon(Icons.badge_outlined)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New Password', prefixIcon: Icon(Icons.lock_outline)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Confirm New Password', prefixIcon: Icon(Icons.lock_reset_outlined)),
              ),
            ]),
          ),
          
          const SizedBox(height: 32),
          loading 
            ? const Center(child: CircularProgressIndicator(color: AppColors.orange)) 
            : PrimaryButton(text: 'SAVE CHANGES', onPressed: _save),
        ]),
      ),
    );
  }
}

class _AssetSection extends StatelessWidget {
  final String title;
  final String? url;
  final VoidCallback onTap;
  final IconData icon;

  const _AssetSection({required this.title, this.url, required this.onTap, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
        const SizedBox(height: 12),
        Center(
          child: GestureDetector(
            onTap: onTap,
            child: Stack(
              children: [
                Container(
                  width: 140,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.bg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: url != null && url!.isNotEmpty
                        ? Image.network(url!, fit: BoxFit.cover, key: ValueKey(url))
                        : Icon(icon, size: 40, color: AppColors.muted),
                  ),
                ),
                Positioned(
                  bottom: -5,
                  right: -5,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle),
                    child: const Icon(Icons.edit, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
