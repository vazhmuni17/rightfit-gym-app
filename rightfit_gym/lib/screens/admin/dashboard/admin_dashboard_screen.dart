import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/api_state.dart';
import '../../../widgets/app_card.dart';
import '../attendance/attendance_screen.dart';
import '../members/members_screen.dart';
import '../memberships/memberships_screen.dart';
import '../payments/payments_screen.dart';
import '../workouts/workouts_screen.dart';
import '../diet/diet_plans_screen.dart';
import '../notifications/notifications_screen.dart';
import '../reports/reports_screen.dart';
import '../settings/settings_screen.dart';
import '../challenges/AdminChallengesScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/auth_service.dart';
import '../../customer/auth/login_screen.dart';
import '../../../services/api_config.dart';

int intValue(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value == null) return 0;
  return int.tryParse('$value') ?? 0;
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<Map<String, dynamic>> future;
  String adminName = 'Admin';
  String adminLabel = 'Super Admin';
  String? _gymLogoUrl;
  String _gymName = 'RIGHT FIT\nGYM';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    future = AdminService().dashboard();
    _loadProfile();
    _loadGymInfo();
  }

  Future<void> _loadGymInfo() async {
    try {
      final info = await GymService().getGymInfo();
      if (mounted) {
        setState(() {
          _gymName = info['name']?.toString().replaceAll(' ', '\n').toUpperCase() ?? 'RIGHT FIT\nGYM';
          final logo = info['logo']?.toString() ?? '';
          if (logo.isNotEmpty) {
            _gymLogoUrl = logo.startsWith('/uploads') ? '${ApiConfig.baseUrl}$logo' : logo;
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading gym info: $e');
    }
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      adminName = prefs.getString('fullName') ?? 'Admin';
      adminLabel = prefs.getString('adminLabel') ?? 'Super Admin';
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 1100;

    return Scaffold(
      backgroundColor: AppColors.bg,
      drawer: isMobile ? Drawer(child: _Sidebar(onRefresh: _loadProfile, logoUrl: _gymLogoUrl, gymName: _gymName)) : null,
      appBar: isMobile ? AppBar(
        title: const Text('Admin Dashboard', style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.card,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ) : null,
      body: Row(children: [
        if (!isMobile) _Sidebar(onRefresh: _loadProfile, logoUrl: _gymLogoUrl, gymName: _gymName),
        Expanded(child: SafeArea(child: FutureBuilder<Map<String, dynamic>>(
          future: future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const ApiLoading();
            if (snapshot.hasError) return ApiError(error: snapshot.error, onRetry: () => setState(() { _loadData(); }));
            
            final d = snapshot.data ?? {};
            
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // Header
                LayoutBuilder(builder: (context, hc) {
                  bool isHeaderStack = hc.maxWidth < 600;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text('Dashboard', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                          if (!isHeaderStack) _HeaderProfile(adminName: adminName, adminLabel: adminLabel),
                        ],
                      ),
                      if (isHeaderStack) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: _HeaderProfile(adminName: adminName, adminLabel: adminLabel),
                        ),
                      ],
                    ],
                  );
                }),
                const SizedBox(height: 24),

                // Top Stats Row
                LayoutBuilder(builder: (context, constraints) {
                  const double spacing = 16;
                  bool useTwoPerRow = constraints.maxWidth < 900;
                  
                  // Use floorToDouble and a small buffer to prevent sub-pixel overflows
                  double cardWidth = useTwoPerRow 
                      ? ((constraints.maxWidth - spacing) / 2).floorToDouble() - 0.5 
                      : ((constraints.maxWidth - (3 * spacing)) / 4).floorToDouble() - 0.5;

                  return Wrap(spacing: spacing, runSpacing: spacing, children: [
                    _StatCard('Total Members', '${d['totalMembers'] ?? 0}', '+12% this month', Icons.people, AppColors.green, cardWidth),
                    _StatCard('Active Memberships', '${d['activeMemberships'] ?? d['totalMembers'] ?? 0}', '+5% this month', Icons.workspace_premium, AppColors.orange, cardWidth),
                    _StatCard("Today's Attendance", '${d['attendanceRate'] ?? '0%'}', '${d['attendanceCount'] ?? 0} / ${d['totalMembers'] ?? 0}', Icons.calendar_month, AppColors.blue, cardWidth),
                    _StatCard('Monthly Revenue', '₹${d['monthlyRevenue'] ?? 0}', '+15% this month', Icons.currency_rupee, AppColors.green, cardWidth),
                  ]);
                }),
                const SizedBox(height: 24),

                // Main Content Grid
                if (width > 1200)
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 2, child: _MainDashboardContent(data: d)),
                    const SizedBox(width: 24),
                    Expanded(flex: 1, child: _SideDashboardContent(data: d)),
                  ])
                else
                  Column(children: [
                    _MainDashboardContent(data: d),
                    const SizedBox(height: 24),
                    _SideDashboardContent(data: d),
                  ]),
              ],
            );
          },
        ))),
      ]),
    );
  }
}

class _MainDashboardContent extends StatelessWidget {
  final Map<String, dynamic> data;
  const _MainDashboardContent({required this.data});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isStack = width < 700;

    return Column(children: [
      if (isStack) ...[
        _ChartCard(title: 'Members Overview', child: _MockLineChart()),
        const SizedBox(height: 16),
        _ChartCard(title: 'Membership Plan Distribution', child: _MockDonutChart(distribution: data['membershipDistribution'])),
      ] else
        Row(children: [
          Expanded(child: _ChartCard(title: 'Members Overview', child: _MockLineChart())),
          const SizedBox(width: 16),
          Expanded(child: _ChartCard(title: 'Membership Plan Distribution', child: _MockDonutChart(distribution: data['membershipDistribution']))),
        ]),
      const SizedBox(height: 24),
      if (isStack) ...[
        _ListCard(title: 'Recent Members', items: (data['recentMembers'] as List? ?? []).map((m) => 
          _ListTileMock(m['fullName'] ?? 'N/A', m['createdAt']?.toString().split('T')[0] ?? '', (m['fullName'] ?? 'U')[0])
        ).toList()),
        const SizedBox(height: 16),
        _ListCard(title: 'Recent Payments', items: (data['recentPayments'] as List? ?? []).map((p) => 
          _PaymentTileMock('#${p['id']}', p['planName'] ?? 'N/A', '₹${p['amount']}', p['status'] ?? 'Success')
        ).toList()),
      ] else
        Row(children: [
          Expanded(child: _ListCard(title: 'Recent Members', items: (data['recentMembers'] as List? ?? []).map((m) => 
            _ListTileMock(m['fullName'] ?? 'N/A', m['createdAt']?.toString().split('T')[0] ?? '', (m['fullName'] ?? 'U')[0])
          ).toList())),
          const SizedBox(width: 16),
          Expanded(child: _ListCard(title: 'Recent Payments', items: (data['recentPayments'] as List? ?? []).map((p) => 
            _PaymentTileMock('#${p['id']}', p['planName'] ?? 'N/A', '₹${p['amount']}', p['status'] ?? 'Success')
          ).toList())),
        ]),
    ]);
  }
}

class _SideDashboardContent extends StatelessWidget {
  final Map<String, dynamic> data;
  const _SideDashboardContent({required this.data});

  @override
  Widget build(BuildContext context) {
    final recent = (data['recentMembers'] as List? ?? []);
    
    return Column(children: [
      _SectionCard(title: 'Members', action: '+ Add Member', child: Column(children: [
        if (recent.isEmpty) const Text('No members found', style: TextStyle(color: AppColors.muted, fontSize: 12)),
        ...recent.map((m) => _MemberRowMock(m['id'].toString(), m['fullName'] ?? 'N/A', 'Basic', 'Active')),
      ])),
      const SizedBox(height: 24),
      _SectionCard(title: "Today's Attendance", child: Center(
        child: Column(children: [
          Stack(alignment: Alignment.center, children: [
            SizedBox(width: 120, height: 120, child: CircularProgressIndicator(value: data['attendanceProgress']?.toDouble() ?? 0.0, strokeWidth: 10, backgroundColor: AppColors.border, color: AppColors.green)),
            Text('${data['attendanceRate'] ?? '0%'}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          ]),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _AttendanceDot(AppColors.green, 'Present: ${data['attendanceCount'] ?? 0}'),
            const SizedBox(width: 16),
            _AttendanceDot(AppColors.red, 'Absent: ${(intValue(data['totalMembers'])) - (intValue(data['attendanceCount']))}'),
          ]),
        ]),
      )),
      const SizedBox(height: 24),
      _SectionCard(title: 'Send Notification', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DropdownButtonFormField<String>(
          dropdownColor: AppColors.card,
          decoration: const InputDecoration(labelText: 'Select Audience', labelStyle: TextStyle(color: AppColors.muted)),
          items: const [DropdownMenuItem(value: 'all', child: Text('All Members', style: TextStyle(color: Colors.white)))],
          onChanged: (v) {},
        ),
        const SizedBox(height: 12),
        const TextField(
          maxLines: 3,
          decoration: InputDecoration(hintText: 'Message', hintStyle: TextStyle(color: AppColors.muted)),
          style: TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange, foregroundColor: Colors.white),
          child: const Text('Send Notification'),
        ),
      ])),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final String title, value, trend;
  final IconData icon;
  final Color color;
  final double width;
  const _StatCard(this.title, this.value, this.trend, this.icon, this.color, this.width);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16), // Slightly reduced padding for better fit on small screens
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: color, size: 20)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              trend, 
              style: TextStyle(color: trend.contains('+') ? AppColors.green : AppColors.muted, fontSize: 11),
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ]),
        const SizedBox(height: 16),
        Text(
          title, 
          style: const TextStyle(color: AppColors.muted, fontSize: 13),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          value, 
          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ]),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _ChartCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 8),
        const Icon(Icons.more_horiz, color: AppColors.muted),
      ]),
      const SizedBox(height: 20),
      child,
    ]));
  }
}

class _MockLineChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      child: CustomPaint(
        painter: _LineChartPainter(),
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.blue..strokeWidth = 3..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final path = Path();
    path.moveTo(0, size.height * 0.7);
    path.quadraticBezierTo(size.width * 0.2, size.height * 0.8, size.width * 0.4, size.height * 0.4);
    path.quadraticBezierTo(size.width * 0.6, size.height * 0.2, size.width * 0.8, size.height * 0.5);
    path.lineTo(size.width, size.height * 0.3);
    canvas.drawPath(path, paint);

    final fillPaint = Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.blue.withValues(alpha: 0.3), Colors.transparent]).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    final fillPath = Path.from(path)..lineTo(size.width, size.height)..lineTo(0, size.height)..close();
    canvas.drawPath(fillPath, fillPaint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MockDonutChart extends StatelessWidget {
  final Map<String, dynamic>? distribution;
  const _MockDonutChart({this.distribution});

  @override
  Widget build(BuildContext context) {
    int total = 0;
    if (distribution != null) {
      distribution!.values.forEach((v) => total += intValue(v));
    }

    return SizedBox(
      height: 200,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(width: 140, height: 140, child: CircularProgressIndicator(value: 1.0, strokeWidth: 20, color: AppColors.card, backgroundColor: Colors.transparent)),
            if (total > 0)
               SizedBox(width: 140, height: 140, child: CircularProgressIndicator(value: 0.7, strokeWidth: 20, color: AppColors.orange, backgroundColor: Colors.transparent)),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text('$total', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              const Text('Total', style: TextStyle(color: AppColors.muted, fontSize: 12)),
            ]),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String? action;
  final Widget child;
  const _SectionCard({required this.title, this.action, required this.child});

  @override
  Widget build(BuildContext context) {
    return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        if (action != null) Text(action!, style: const TextStyle(color: AppColors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
      ]),
      const SizedBox(height: 20),
      child,
    ]));
  }
}

class _ListCard extends StatelessWidget {
  final String title;
  final List<Widget> items;
  const _ListCard({required this.title, required this.items});
  @override
  Widget build(BuildContext context) => AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    const SizedBox(height: 16),
    ...items,
    const SizedBox(height: 12),
    const Center(child: Text('View All', style: TextStyle(color: AppColors.muted, fontSize: 12))),
  ]));
}

class _ListTileMock extends StatelessWidget {
  final String name, date, initial;
  const _ListTileMock(this.name, this.date, this.initial);
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(backgroundColor: AppColors.border, child: Text(initial, style: const TextStyle(color: Colors.white, fontSize: 12))),
    title: Text(name, style: const TextStyle(color: Colors.white, fontSize: 14)),
    subtitle: Text(date, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
    trailing: const Icon(Icons.chevron_right, color: AppColors.muted, size: 16),
  );
}

class _PaymentTileMock extends StatelessWidget {
  final String id, plan, amount, status;
  const _PaymentTileMock(this.id, this.plan, this.amount, this.status);
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Row(children: [
      Text(id, style: const TextStyle(color: Colors.white, fontSize: 14)),
      const Spacer(),
      Text(amount, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ]),
    subtitle: Row(children: [
      Text(plan, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      const Spacer(),
      Text(status, style: const TextStyle(color: AppColors.green, fontSize: 12)),
    ]),
  );
}

class _MemberRowMock extends StatelessWidget {
  final String id, name, plan, status;
  const _MemberRowMock(this.id, this.name, this.plan, this.status);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      Text(id, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      const SizedBox(width: 12),
      Expanded(child: Text(name, style: const TextStyle(color: Colors.white, fontSize: 14))),
      Text(plan, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      const SizedBox(width: 12),
      Text(status, style: TextStyle(color: status == 'Active' ? AppColors.green : AppColors.red, fontSize: 12)),
    ]),
  );
}

class _AttendanceDot extends StatelessWidget {
  final Color color;
  final String text;
  const _AttendanceDot(this.color, this.text);
  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
    const SizedBox(width: 8),
    Text(text, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
  ]);
}

class _Sidebar extends StatelessWidget {
  final VoidCallback onRefresh;
  final String? logoUrl;
  final String gymName;
  const _Sidebar({required this.onRefresh, this.logoUrl, required this.gymName});
  
  @override
  Widget build(BuildContext context) {
    void go(Widget page) async {
      if (Scaffold.of(context).isDrawerOpen) Navigator.pop(context);
      await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      onRefresh();
    }
    return Container(
      width: 230,
      color: AppColors.card,
      child: SafeArea(bottom: false, child: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          Container(
            width: 42,
            height: 42,
            padding: const EdgeInsets.all(6), 
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: 0.1), 
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.orange.withValues(alpha: 0.3))
            ), 
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: logoUrl != null 
                  ? Image.network(logoUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.fitness_center, color: AppColors.orange, size: 24))
                  : const Icon(Icons.fitness_center, color: AppColors.orange, size: 24),
            ),
          ),
          const SizedBox(width: 12),
          Text(gymName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, height: 1.1)),
        ]),
        const SizedBox(height: 32),
        _Nav('Dashboard', Icons.dashboard, () {}, isActive: true),
        _Nav('Members', Icons.people, () => go(const MembersScreen())),
        _Nav('Memberships', Icons.workspace_premium, () => go(const MembershipsScreen())),
        _Nav('Workouts', Icons.fitness_center, () => go(const WorkoutsScreen())),
        _Nav('Challenges', Icons.emoji_events, () => go(const AdminChallengesScreen())),
        _Nav('Diet Plans', Icons.restaurant, () => go(const DietPlansScreen())),
        _Nav('Attendance', Icons.calendar_month, () => go(const AttendanceScreen())),
        _Nav('Payments', Icons.payment, () => go(const PaymentsScreen())),
        _Nav('Notifications', Icons.notifications, () => go(const NotificationsScreen())),
        _Nav('Reports', Icons.analytics, () => go(const ReportsScreen())),
        _Nav('Settings', Icons.settings, () => go(const SettingsScreen())),
        const SizedBox(height: 20),
        const Divider(color: AppColors.border),
        _Nav('Logout', Icons.logout, () async {
          await AuthService().logout();
          if (context.mounted) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          }
        }),
      ])),
    );
  }
}

class _Nav extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;
  const _Nav(this.title, this.icon, this.onTap, {this.isActive = false});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 4),
    decoration: BoxDecoration(
      color: isActive ? AppColors.orange.withValues(alpha: 0.1) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
    ),
    child: ListTile(
      onTap: onTap,
      dense: true,
      leading: Icon(icon, color: isActive ? AppColors.orange : AppColors.muted, size: 20),
      title: Text(title, style: TextStyle(color: isActive ? Colors.white : AppColors.muted, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

class _HeaderProfile extends StatelessWidget {
  final String adminName;
  final String adminLabel;
  const _HeaderProfile({required this.adminName, required this.adminLabel});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final dateStr = '${now.day} ${months[now.month - 1]} ${now.year}';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(dateStr, style: TextStyle(color: AppColors.muted, fontSize: 13)),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(adminName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
            Text(adminLabel, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          ],
        ),
        const SizedBox(width: 12),
        const CircleAvatar(radius: 18, backgroundColor: AppColors.orange, child: Icon(Icons.person, color: Colors.white, size: 20)),
      ],
    );
  }
}
