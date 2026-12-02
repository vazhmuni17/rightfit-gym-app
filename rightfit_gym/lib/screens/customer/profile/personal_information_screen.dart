import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';
import '../../../services/api_config.dart';

class PersonalInformationScreen extends StatefulWidget {
  const PersonalInformationScreen({super.key});
  @override
  State<PersonalInformationScreen> createState() => _PersonalInformationScreenState();
}

class _PersonalInformationScreenState extends State<PersonalInformationScreen> {
  late Future<Map<String, dynamic>> future;
  bool _isEditing = false;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _goalCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    future = GymService().profile();
    future.then((p) {
      if (mounted) {
        setState(() {
          _nameCtrl.text = p['fullName'] ?? '';
          _emailCtrl.text = p['email'] ?? '';
          _mobileCtrl.text = p['mobile'] ?? '';
          _goalCtrl.text = p['fitnessGoal'] ?? '';
          _heightCtrl.text = p['height']?.toString() ?? '';
          _weightCtrl.text = p['weight']?.toString() ?? '';
        });
      }
    });
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _saving = true);
      try {
        await GymService().updateProfileImage(picked.path);
        _load();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile picture updated!'), backgroundColor: AppColors.green));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
      } finally {
        if (mounted) setState(() => _saving = false);
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _mobileCtrl.dispose();
    _goalCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await GymService().updateCustomerProfile({
        'fullName': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'mobile': _mobileCtrl.text.trim(),
        'fitnessGoal': _goalCtrl.text.trim(),
        'height': double.tryParse(_heightCtrl.text),
        'weight': double.tryParse(_weightCtrl.text),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: AppColors.green));
        setState(() {
          _isEditing = false;
          _load();
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: const Text('Personal Information', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit_outlined, color: AppColors.orange),
            onPressed: () => setState(() => _isEditing = !_isEditing),
          )
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
          if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: () => setState(_load));
          final p = snapshot.data ?? {};
          final rawImg = p['profileImageUrl']?.toString() ?? '';
          final imgUrl = rawImg.startsWith('/uploads') ? '${ApiConfig.baseUrl}$rawImg' : rawImg;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Profile Picture
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        GestureDetector(
                          onTap: _isEditing ? _pickImage : null,
                          child: Container(
                            width: 110,
                            height: 110,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.orange, width: 3),
                            ),
                            child: ClipOval(
                              child: _saving 
                                ? const Center(child: CircularProgressIndicator())
                                : imgUrl.isNotEmpty
                                  ? (imgUrl.startsWith('http')
                                      ? Image.network(imgUrl, fit: BoxFit.cover, key: ValueKey(imgUrl))
                                      : Image.file(File(imgUrl), fit: BoxFit.cover))
                                  : Container(color: AppColors.card, child: const Icon(Icons.person, size: 60, color: AppColors.muted)),
                            ),
                          ),
                        ),
                        if (_isEditing)
                          Positioned(
                            bottom: 4,
                            right: 4,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.orange),
                              child: const Icon(Icons.camera_alt, size: 14, color: Colors.white),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('${p['fullName'] ?? 'Member'}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text('JPG, PNG up to 2MB', style: TextStyle(color: AppColors.muted, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('Basic Information', style: TextStyle(color: AppColors.orange, fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 12),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _isEditing 
                      ? _EditRow(label: 'Full Name', controller: _nameCtrl)
                      : _InfoRow(label: 'Full Name', value: '${p['fullName'] ?? '-'}'),
                    _Divider(),
                    _InfoRow(label: 'Gender', value: '${p['gender'] ?? 'Male'}'),
                    _Divider(),
                    _InfoRow(label: 'Date of Birth', value: p['age'] != null ? '${p['age']} years old' : '-'),
                    _Divider(),
                    _isEditing
                      ? _EditRow(label: 'Email', controller: _emailCtrl, keyboardType: TextInputType.emailAddress)
                      : _InfoRow(label: 'Email', value: '${p['email'] ?? '-'}'),
                    _Divider(),
                    _isEditing
                      ? _EditRow(label: 'Phone Number', controller: _mobileCtrl, keyboardType: TextInputType.phone)
                      : _InfoRow(label: 'Phone Number', value: '+91 ${p['mobile'] ?? '-'}'),
                    _Divider(),
                    _isEditing
                      ? _EditRow(label: 'Height', controller: _heightCtrl, keyboardType: TextInputType.number)
                      : _InfoRow(label: 'Height', value: p['height'] != null ? '${p['height']} cm' : '-'),
                    _Divider(),
                    _isEditing
                      ? _EditRow(label: 'Weight', controller: _weightCtrl, keyboardType: TextInputType.number)
                      : _InfoRow(label: 'Weight', value: p['weight'] != null ? '${p['weight']} kg' : '-'),
                    _Divider(),
                    _isEditing
                      ? _EditRow(label: 'Fitness Goal', controller: _goalCtrl)
                      : _InfoRow(label: 'Fitness Goal', value: '${p['fitnessGoal'] ?? 'Build Muscle'}'),
                  ],
                ),
              ),
              if (_isEditing) ...[
                const SizedBox(height: 24),
                _saving
                  ? const Center(child: CircularProgressIndicator(color: AppColors.orange))
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: _save,
                      child: const Text('Save Changes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _EditRow extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  const _EditRow({required this.label, required this.controller, this.keyboardType = TextInputType.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(
      children: [
        SizedBox(width: 100, child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 14))),
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 14),
            decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
          ),
        ),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 14)),
            Flexible(
              child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
            ),
          ],
        ),
      );
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Divider(height: 1, color: AppColors.border, indent: 16, endIndent: 16);
}
