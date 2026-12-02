import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';
import '../notifications/notification_screen.dart';
import '../chat/chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Map<String, dynamic>> future;

  @override
  void initState() {
    super.initState();
    _load();
    _autoCheckIn();
  }

  void _load() {
    future = GymService().dashboard();
  }

  Future<void> _autoCheckIn() async {
    try {
      await GymService().checkIn();
      _load(); // Refresh dashboard data after check-in
    } catch (e) {
      debugPrint('Auto check-in skipped: $e');
    }
  }

  void _refresh() {
    setState(() {
      _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen())),
        backgroundColor: AppColors.orange,
        child: const Icon(Icons.smart_toy_outlined, color: Colors.white),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _refresh(),
          child: FutureBuilder<Map<String, dynamic>>(
            future: future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
              if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: _refresh);
              final data = snapshot.data ?? {};
              final name = (data['fullName'] ?? 'Member').toString();
              final reminders = List<String>.from(data['reminders'] ?? []);
              final unreadCount = int.tryParse('${data['unreadCount']}') ?? 0;

              final now = DateTime.now();
              final hour = now.hour;
              String greeting = 'Good Morning';
              if (hour >= 12 && hour < 17) greeting = 'Good Afternoon';
              else if (hour >= 17) greeting = 'Good Evening';

              final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
              final dateStr = '${now.day} ${months[now.month - 1]} ${now.year}';

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(18), 
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, 
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$greeting,', style: const TextStyle(fontSize: 16, color: AppColors.muted)),
                          Text('$name 👋', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(dateStr, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                        ],
                      ),
                      Stack(children: [
                        IconButton(
                          onPressed: () async {
                            await Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationScreen()));
                            _refresh();
                          },
                          icon: const Icon(Icons.notifications_none),
                        ),
                        if (unreadCount > 0)
                          const Positioned(right: 10, top: 10, child: CircleAvatar(radius: 5, backgroundColor: AppColors.red))
                      ])
                    ]),
                    const SizedBox(height: 16),
                    _MembershipCard(
                      planName: data['membership']?.toString() ?? 'No Plan',
                      expiry: data['expiryDate']?.toString() ?? 'N/A',
                      onChoose: () {
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text("Today's Overview", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      childAspectRatio: 1.75,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      children: [
                        _Overview(icon: Icons.event_available, title: 'Check-in', value: '${data['checkIn'] ?? '-'}'),
                        _Overview(icon: Icons.fitness_center, title: 'Workout', value: '${data['workout'] ?? '-'}'),
                        _Overview(icon: Icons.local_fire_department, title: 'Calories', value: '${data['calories'] ?? '-'}'),
                        _Overview(icon: Icons.water_drop, title: 'Water', value: '${data['water'] ?? '-'}'),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text("Today's Reminders", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...reminders.map((r) => _Reminder('🔔', r, 'Stay consistent with your fitness journey')),
                  ]
                )
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MembershipCard extends StatelessWidget {
  final String planName;
  final String expiry;
  final VoidCallback onChoose;
  const _MembershipCard({required this.planName, required this.expiry, required this.onChoose});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasPlan = planName != 'No Plan';
    
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18), 
        gradient: LinearGradient(
          colors: hasPlan 
              ? [const Color(0xFF8B1A1A), AppColors.orange] 
              : [isDark ? AppColors.card : Colors.grey[100]!, isDark ? AppColors.border : Colors.grey[200]!]
        ),
        border: hasPlan ? null : Border.all(color: isDark ? AppColors.border : Colors.grey[200]!),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(hasPlan ? 'Active Membership' : 'Membership Status', style: TextStyle(color: hasPlan ? Colors.white70 : AppColors.muted)),
            Text(planName, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: hasPlan ? Colors.white : theme.textTheme.bodyLarge?.color)),
            Text(hasPlan ? 'Valid till $expiry' : 'You don\'t have an active plan', style: TextStyle(color: hasPlan ? Colors.white70 : AppColors.muted)),
            if (!hasPlan) ...[
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select the "Plans" tab below to choose a membership.')));
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange, foregroundColor: Colors.white),
                child: const Text('CHOOSE PLAN'),
              ),
            ]
          ]),
        ),
        Icon(hasPlan ? Icons.workspace_premium : Icons.lock_outline, size: 48, color: hasPlan ? Colors.white30 : AppColors.muted.withValues(alpha: 0.3))
      ]),
    );
  }
}

class _Overview extends StatelessWidget {
  final IconData icon;
  final String title, value;
  const _Overview({required this.icon, required this.title, required this.value});
  @override
  Widget build(BuildContext c) => AppCard(child: Row(children: [
    Icon(icon, color: AppColors.orange),
    const SizedBox(width: 10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(title, style: const TextStyle(color: AppColors.muted)),
      Text(value, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold))
    ]))
  ]));
}

class _Reminder extends StatelessWidget {
  final String icon, title, sub;
  const _Reminder(this.icon, this.title, this.sub);
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(child: Row(children: [
      Text(icon, style: const TextStyle(fontSize: 24)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(sub, style: const TextStyle(color: AppColors.muted, fontSize: 12))
      ])),
      const Icon(Icons.check_circle, color: AppColors.green)
    ])),
  );
}
