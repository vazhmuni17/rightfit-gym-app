import 'package:flutter/material.dart';
import '../config/app_colors.dart';

class ApiLoading extends StatelessWidget {
  const ApiLoading({super.key});
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: CircularProgressIndicator(color: AppColors.orange),
    ),
  );
}

class ApiError extends StatelessWidget {
  final Object? error;
  final VoidCallback? onRetry;
  const ApiError({super.key, required this.error, this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.cloud_off, size: 48, color: AppColors.red),
        const SizedBox(height: 12),
        const Text('Backend connection failed', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('$error', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 16),
        if (onRetry != null) ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
      ]),
    ),
  );
}
