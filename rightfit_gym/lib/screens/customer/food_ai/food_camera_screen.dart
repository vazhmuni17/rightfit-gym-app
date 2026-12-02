import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/primary_button.dart';

class FoodCameraScreen extends StatefulWidget {
  const FoodCameraScreen({super.key});

  @override
  State<FoodCameraScreen> createState() => _FoodCameraScreenState();
}

class _FoodCameraScreenState extends State<FoodCameraScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _image;
  bool _isLoading = false;

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() => _image = pickedFile);
    }
  }

  void _analyse() async {
    if (_image == null) return;
    setState(() => _isLoading = true);

    try {
      final result = await GymService().analyseFood(_image!.path);
      if (!mounted) return;
      
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _FoodResultSheet(data: result),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('AI Food Analysis')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Expanded(
              child: AppCard(
                padding: EdgeInsets.zero,
                child: _image == null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.restaurant, size: 64, color: AppColors.muted),
                            const SizedBox(height: 16),
                            const Text('Capture your meal', style: TextStyle(color: AppColors.muted)),
                          ],
                        ),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(File(_image!.path), fit: BoxFit.cover, width: double.infinity),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _isLoading
                ? const CircularProgressIndicator(color: AppColors.orange)
                : PrimaryButton(
                    text: 'ANALYSE MEAL',
                    onPressed: _image == null ? null : _analyse,
                  ),
            const SizedBox(height: 12),
            const Text(
              'AI estimates may vary. Always check official nutritional labels.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _FoodResultSheet extends StatelessWidget {
  final Map<String, dynamic> data;
  const _FoodResultSheet({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.card : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(data['foodName'] ?? 'Detected Food', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${data['confidence'] ?? 'High'} Confidence',
                  style: const TextStyle(color: AppColors.green, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MacroWidget(label: 'Calories', value: '${data['calories']} kcal', icon: Icons.bolt, color: Colors.orange),
              _MacroWidget(label: 'Protein', value: '${data['protein']}g', icon: Icons.fitness_center, color: Colors.blue),
              _MacroWidget(label: 'Carbs', value: '${data['carbs']}g', icon: Icons.grain, color: Colors.green),
              _MacroWidget(label: 'Fats', value: '${data['fats']}g', icon: Icons.water_drop, color: Colors.red),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Health Tips', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          ...((data['healthTips'] as List?) ?? []).map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const Icon(Icons.star, color: AppColors.orange, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(tip.toString(), style: const TextStyle(fontSize: 14))),
              ],
            ),
          )),
          const SizedBox(height: 32),
          PrimaryButton(text: 'LOG THIS MEAL', onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}

class _MacroWidget extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _MacroWidget({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
      ],
    );
  }
}
