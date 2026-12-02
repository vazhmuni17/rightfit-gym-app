import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';

class WhatsAppSupportScreen extends StatelessWidget {
  const WhatsAppSupportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(backgroundColor: AppColors.bg, title: const Text('WhatsApp Support')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.chat, size: 80, color: Color(0xFF25D366)),
            const SizedBox(height: 24),
            const Text('Connecting you to support...', style: TextStyle(fontSize: 18, color: Colors.white)),
            const SizedBox(height: 12),
            const Text('This would normally open WhatsApp', style: TextStyle(color: AppColors.muted)),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)),
              onPressed: () => Navigator.pop(context),
              child: const Text('Go Back'),
            )
          ],
        ),
      ),
    );
  }
}
