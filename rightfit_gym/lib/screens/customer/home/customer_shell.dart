import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../attendance/attendance_screen.dart';
import '../home/home_screen.dart';
import '../membership/membership_screen.dart';
import '../profile/profile_screen.dart';
import '../workout/workout_screen.dart';
import '../challenges/ChallengeHomeScreen.dart';


class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});
  @override State<CustomerShell> createState() => _CustomerShellState();
}
class _CustomerShellState extends State<CustomerShell> {
  int index = 0;
  final pages = const [
    HomeScreen(), 
    MembershipScreen(), 
    WorkoutScreen(), 
    ChallengeHomeScreen(),
    AttendanceScreen(), 
    ProfileScreen()
  ];
  @override Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            return const TextStyle(fontSize: 10, fontWeight: FontWeight.w500);
          }),
        ),
        child: NavigationBar(
          backgroundColor: isDark ? const Color(0xFF070A0D) : Colors.white,
          indicatorColor: AppColors.orange.withValues(alpha: .18),
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() => index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: AppColors.orange), label: 'Dashboard'),
            NavigationDestination(icon: Icon(Icons.workspace_premium_outlined), label: 'Plans'),
            NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Workouts'),
            NavigationDestination(icon: Icon(Icons.emoji_events_outlined), label: 'Challenges'),
            NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'Attendance'),
            NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
