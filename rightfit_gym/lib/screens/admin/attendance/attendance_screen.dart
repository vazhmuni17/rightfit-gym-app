
import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late Future<List<dynamic>> future;
  late Future<List<dynamic>> membersFuture;
  bool showTodayOnly = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    future = AdminService().attendance();
    membersFuture = AdminService().members();
  }

  void _refresh() {
    setState(() {
      _load();
    });
  }

  Future<void> _showHistory(Map<String, dynamic> member, List<dynamic> allAttendance) async {
    final userId = member['id'];
    final history = allAttendance.where((a) {
      final aUserId = a['user']?['id'] ?? a['userId'];
      return aUserId == userId;
    }).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[600], borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Attendance History: ${member['fullName']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: history.isEmpty 
                ? const Center(child: Text('No records found'))
                : ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final h = Map<String, dynamic>.from(history[index]);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppCard(
                          child: ListTile(
                            leading: const Icon(Icons.check_circle, color: AppColors.green),
                            title: Text('${h['attendanceDate'] ?? ''}'),
                            subtitle: Text('Time: ${h['checkInTime'] ?? ''}'),
                            trailing: Text('${h['status'] ?? 'PRESENT'}', style: const TextStyle(color: AppColors.green)),
                          ),
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Attendance'),
          actions: [
            IconButton(
              icon: Icon(showTodayOnly ? Icons.calendar_today : Icons.history),
              onPressed: () => setState(() => showTodayOnly = !showTodayOnly),
              tooltip: showTodayOnly ? 'Show All History' : 'Show Today Status',
            ),
          ],
        ),
        body: FutureBuilder<List<dynamic>>(
          future: Future.wait([future, membersFuture]),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
            if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: _refresh);
            
            final allAttendance = snapshot.data![0] as List<dynamic>;
            final allMembers = (snapshot.data![1] as List<dynamic>)
                .where((m) => m['role'] == 'CUSTOMER')
                .toList();

            if (!showTodayOnly) {
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Text('Full Attendance Log', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ...allAttendance.reversed.map((a) {
                    final item = Map<String, dynamic>.from(a);
                    final user = item['user'] is Map ? Map<String, dynamic>.from(item['user']) : {};
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppCard(
                        child: ListTile(
                          leading: const Icon(Icons.person, color: AppColors.orange),
                          title: Text('${user['fullName'] ?? 'User ${user['id'] ?? item['userId'] ?? ''}'}'),
                          subtitle: Text('${item['attendanceDate'] ?? ''} • ${item['checkInTime'] ?? ''}'),
                          trailing: Text('${item['status'] ?? 'PRESENT'}', style: const TextStyle(color: AppColors.green)),
                        ),
                      ),
                    );
                  }),
                ],
              );
            }

            final todayStr = DateTime.now().toIso8601String().substring(0, 10);
            final memberStatus = <int, Map<String, dynamic>>{};
            for (var m in allMembers) {
              memberStatus[m['id']] = {'member': m, 'attendance': null};
            }

            for (var a in allAttendance) {
              final item = Map<String, dynamic>.from(a);
              final date = item['attendanceDate'];
              final userId = item['user']?['id'] ?? item['userId'];
              if (date == todayStr && userId != null && memberStatus.containsKey(userId)) {
                memberStatus[userId]!['attendance'] = item;
              }
            }

            return ListView(padding: const EdgeInsets.all(24), children: [
              AppCard(
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Today\'s Presence', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('Date: $todayStr', style: const TextStyle(color: AppColors.muted)),
                  ]),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange),
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              ...memberStatus.values.map((data) {
                final member = data['member'];
                final attendance = data['attendance'];
                final isPresent = attendance != null;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: ListTile(
                      onTap: () => _showHistory(member, allAttendance),
                      leading: CircleAvatar(
                        backgroundColor: isPresent ? AppColors.green.withValues(alpha: 0.2) : AppColors.red.withValues(alpha: 0.2),
                        child: Icon(isPresent ? Icons.check_circle : Icons.cancel, color: isPresent ? AppColors.green : AppColors.red),
                      ),
                      title: Text('${member['fullName'] ?? 'User ${member['id']}'}'),
                      subtitle: Text(isPresent ? 'Checked in at: ${attendance['checkInTime'] ?? ''}' : 'Not checked in today'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isPresent ? AppColors.green.withValues(alpha: 0.1) : AppColors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: isPresent ? AppColors.green : AppColors.red),
                        ),
                        child: Text(isPresent ? 'PRESENT' : 'ABSENT', style: TextStyle(color: isPresent ? AppColors.green : AppColors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ),
                  ),
                );
              }),
            ]);
          },
        ),
      );
}
