import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/primary_button.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late Future<List<dynamic>> future;
  bool checkingIn = false;

  @override
  void initState() {
    super.initState();
    future = GymService().myAttendance();
  }

  Future<void> checkIn() async {
    setState(() => checkingIn = true);
    try {
      await GymService().checkIn();
      setState(() { future = GymService().myAttendance(); });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Checked in successfully')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => checkingIn = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Attendance')),
    body: FutureBuilder<List<dynamic>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
        if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: () => setState(() { future = GymService().myAttendance(); }));
        final records = snapshot.data ?? [];
        final present = records.length;
        final todayStr = DateTime.now().toString().split(' ').first;
        final alreadyCheckedInToday = records.any((r) => Map<String, dynamic>.from(r)['attendanceDate'] == todayStr);

        return ListView(padding: const EdgeInsets.all(18), children: [
          const Center(child: Text('Attendance', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
          const SizedBox(height: 16),
          AppCard(child: Column(children: [
            const Icon(Icons.calendar_month, size: 48, color: AppColors.orange),
            const SizedBox(height: 10),
            Text('Total Check-ins: $present', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Your attendance data is loaded from backend', style: TextStyle(color: AppColors.muted)),
          ])),
          const SizedBox(height: 16),
          checkingIn 
              ? const Center(child: CircularProgressIndicator(color: AppColors.orange)) 
              : PrimaryButton(
                  text: alreadyCheckedInToday ? 'Checked-In for Today' : 'Check-in Now', 
                  onPressed: alreadyCheckedInToday ? null : checkIn,
                ),
          const SizedBox(height: 16),
          const Text('Attendance History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...records.map((r) {
            final item = Map<String, dynamic>.from(r);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(child: ListTile(
                leading: const Icon(Icons.check_circle, color: AppColors.green),
                title: Text('${item['attendanceDate'] ?? '-'}'),
                subtitle: Text('Status: ${item['status'] ?? 'PRESENT'}'),
                trailing: Text('${item['checkInTime'] ?? ''}'),
              )),
            );
          }),
        ]);
      },
    ),
  );
}
