import 'package:flutter/material.dart';
import '../../models/LeaderboardModel.dart';

class LeaderboardTile extends StatelessWidget {
  final LeaderboardModel entry;
  final bool isCurrentUser;

  const LeaderboardTile({super.key, required this.entry, this.isCurrentUser = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isCurrentUser ? Colors.blue.withOpacity(0.1) : null,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getRankColor(entry.rank),
          child: Text(
            '${entry.rank}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(entry.fullName, style: TextStyle(fontWeight: isCurrentUser ? FontWeight.bold : FontWeight.normal)),
        trailing: Text(
          '${entry.totalPoints} pts',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
        ),
      ),
    );
  }

  Color _getRankColor(int rank) {
    if (rank == 1) return Colors.amber;
    if (rank == 2) return Colors.grey;
    if (rank == 3) return Colors.brown;
    return Colors.blueGrey;
  }
}
