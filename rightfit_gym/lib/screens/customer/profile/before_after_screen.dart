import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';

class BeforeAfterScreen extends StatefulWidget {
  const BeforeAfterScreen({super.key});
  @override
  State<BeforeAfterScreen> createState() => _BeforeAfterScreenState();
}

class _BeforeAfterScreenState extends State<BeforeAfterScreen> {
  late Future<List<dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = GymService().myPhotos();
  }

  Future<void> _addPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          const Text('Choose Photo Source', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.camera_alt, color: AppColors.orange),
            title: const Text('Camera'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library, color: AppColors.orange),
            title: const Text('Gallery'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );

    if (source == null) return;
    final pickedFile = await ImagePicker().pickImage(source: source, imageQuality: 80);
    if (pickedFile == null) return;
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: AppColors.orange)),
    );

    try {
      // In a production app you'd upload to cloud storage (Firebase/S3) and save the URL.
      // For demo: save the local file path as the imageUrl.
      await GymService().addProgressPhoto(
        imageUrl: pickedFile.path,
        notes: 'Progress Photo',
      );
      if (mounted) {
        Navigator.pop(context); // dismiss loading
        setState(() {
          _load();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo saved!'), backgroundColor: AppColors.green),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: const Text('Before & After Photos', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_a_photo, color: AppColors.orange),
            onPressed: _addPhoto,
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
          if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: () => setState(_load));

          final photos = snapshot.data ?? [];

          if (photos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(Icons.add_a_photo_outlined, size: 56, color: AppColors.orange),
                  ),
                  const SizedBox(height: 24),
                  const Text('No photos yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Tap the camera icon to add your\nfirst progress photo', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 28),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _addPhoto,
                    icon: const Icon(Icons.add_a_photo, color: Colors.white),
                    label: const Text('Add Photo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: photos.length + 1, // +1 for the add button
            itemBuilder: (context, index) {
              if (index == photos.length) {
                return GestureDetector(
                  onTap: _addPhoto,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.orange.withValues(alpha: 0.5), width: 1.5),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo_outlined, color: AppColors.orange, size: 36),
                        SizedBox(height: 8),
                        Text('Add Photo', style: TextStyle(color: AppColors.orange, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                );
              }

              final item = Map<String, dynamic>.from(photos[index]);
              final photoUrl = item['imageUrl']?.toString() ?? '';
              final date = item['progressDate']?.toString() ?? '';
              final label = index == 0 ? 'BEFORE' : (index == photos.length - 1 ? 'AFTER' : '#${index + 1}');
              final labelColor = index == 0 ? AppColors.blue : (index == photos.length - 1 ? AppColors.green : AppColors.orange);

              return ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(fit: StackFit.expand, children: [
                  photoUrl.startsWith('http')
                      ? Image.network(photoUrl, fit: BoxFit.cover, errorBuilder: (ctx, err, stack) => _placeholder())
                      : photoUrl.isNotEmpty
                          ? Image.file(File(photoUrl), fit: BoxFit.cover, errorBuilder: (ctx, err, stack) => _placeholder())
                          : _placeholder(),
                  // Gradient overlay
                  Positioned(
                    bottom: 0, left: 0, right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Colors.black87, Colors.transparent],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: labelColor, borderRadius: BorderRadius.circular(4)),
                            child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 2),
                          Text(date, style: const TextStyle(color: Colors.white70, fontSize: 11)),
                        ],
                      ),
                    ),
                  ),
                ]),
              );
            },
          );
        },
      ),
    );
  }

  Widget _placeholder() => Container(
    color: AppColors.card2,
    child: const Center(child: Icon(Icons.image_not_supported, color: AppColors.muted, size: 36)),
  );
}
