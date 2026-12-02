import 'package:flutter/material.dart';
import '../../models/BadgeModel.dart';

class BadgeCard extends StatelessWidget {
  final BadgeModel badge;

  const BadgeCard({super.key, required this.badge});

  @override
  Widget build(BuildContext context) {
    final bool isEarned = badge.awardedAt != null;

    return Opacity(
      opacity: isEarned ? 1.0 : 0.5,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.military_tech, size: 50, color: isEarned ? Colors.amber : Colors.grey),
            const SizedBox(height: 8),
            Text(
              badge.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            if (!isEarned)
              Text(
                '${badge.pointsRequired} pts',
                style: const TextStyle(fontSize: 10, color: Colors.blue),
              ),
          ],
        ),
      ),
    );
  }
}
