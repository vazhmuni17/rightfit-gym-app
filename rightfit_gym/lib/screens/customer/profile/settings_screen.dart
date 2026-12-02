import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../config/app_colors.dart';
import '../../../providers/theme_provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/gym_service.dart';
import '../../../widgets/app_card.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  String _language = 'English';
  String _units = 'Metric (kg, cm)';
  bool _appLock = false;
  bool _notifications = true;
  bool _privacy = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _appLock = prefs.getBool('app_lock') ?? false;
      _notifications = prefs.getBool('notifications') ?? true;
    });
  }

  Future<void> _toggleAppLock(bool value) async {
    if (value) {
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await auth.isDeviceSupported();
      
      if (!canAuthenticate) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your device does not support biometric or PIN lock.')));
        return;
      }

      try {
        final bool didAuthenticate = await auth.authenticate(
          localizedReason: 'Please authenticate to enable App Lock',
          options: const AuthenticationOptions(stickyAuth: true, biometricOnly: false),
        );
        if (didAuthenticate) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('app_lock', true);
          setState(() => _appLock = true);
        }
      } catch (e) {
        debugPrint('Auth error: $e');
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('app_lock', false);
      setState(() => _appLock = false);
    }
  }

  Future<void> logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _goChangePassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
    );
  }

  void _showPicker(String title, List<String> options, String current, void Function(String) onSelect) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.card : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ...options.map((opt) => ListTile(
              title: Text(opt),
              trailing: opt == current ? const Icon(Icons.check, color: AppColors.orange) : null,
              onTap: () {
                onSelect(opt);
                Navigator.pop(ctx);
              },
            )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Preferences ──────────────────────────────────────────────────────
          const _SectionHeader(title: 'Preferences'),
          const SizedBox(height: 8),
          AppCard(
            padding: EdgeInsets.zero,
            color: isDark ? AppColors.card : Colors.white,
            child: Column(
              children: [
                // Notifications
                _SettingTile(
                  icon: Icons.notifications_outlined,
                  iconColor: AppColors.orange,
                  label: 'Notifications',
                  trailing: Switch(
                    value: _notifications,
                    activeColor: AppColors.orange,
                    onChanged: (v) => setState(() => _notifications = v),
                  ),
                ),
                Divider(height: 1, color: isDark ? AppColors.border : Colors.grey[200]),

                // Privacy
                _SettingTile(
                  icon: Icons.lock_outline,
                  iconColor: AppColors.blue,
                  label: 'Privacy Settings',
                  trailing: Switch(
                    value: _privacy,
                    activeColor: AppColors.orange,
                    onChanged: (v) => setState(() => _privacy = v),
                  ),
                ),
                Divider(height: 1, color: isDark ? AppColors.border : Colors.grey[200]),

                _SettingTile(
                  icon: Icons.phone_android_outlined,
                  iconColor: AppColors.red,
                  label: 'App Lock',
                  trailing: Switch(
                    value: _appLock,
                    activeColor: AppColors.orange,
                    onChanged: _toggleAppLock,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Account ───────────────────────────────────────────────────────────
          const _SectionHeader(title: 'Account'),
          const SizedBox(height: 8),
          AppCard(
            padding: EdgeInsets.zero,
            color: isDark ? AppColors.card : Colors.white,
            child: Column(
              children: [
                // Change Password
                _SettingTile(
                  icon: Icons.key_outlined,
                  iconColor: AppColors.green,
                  label: 'Change Password',
                  trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
                  onTap: _goChangePassword,
                ),
                Divider(height: 1, color: isDark ? AppColors.border : Colors.grey[200]),

                // Theme
                _SettingTile(
                  icon: Icons.palette_outlined,
                  iconColor: Colors.purple,
                  label: 'Theme',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(context.watch<ThemeProvider>().themeString, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, color: AppColors.muted),
                    ],
                  ),
                  onTap: () {
                    final themeProvider = context.read<ThemeProvider>();
                    _showPicker(
                      'Theme', ['Dark', 'Light', 'System'], themeProvider.themeString,
                      (v) => themeProvider.setTheme(v),
                    );
                  },
                ),
                Divider(height: 1, color: isDark ? AppColors.border : Colors.grey[200]),

                // Language
                _SettingTile(
                  icon: Icons.language_outlined,
                  iconColor: Colors.amber,
                  label: 'Language',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_language, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, color: AppColors.muted),
                    ],
                  ),
                  onTap: () => _showPicker(
                    'Language', ['English', 'Tamil', 'Hindi', 'Telugu'], _language,
                    (v) => setState(() => _language = v),
                  ),
                ),
                Divider(height: 1, color: isDark ? AppColors.border : Colors.grey[200]),

                // Units
                _SettingTile(
                  icon: Icons.straighten_outlined,
                  iconColor: AppColors.blue,
                  label: 'Units',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _units.length > 12 ? '${_units.substring(0, 12)}…' : _units,
                        style: const TextStyle(color: AppColors.muted, fontSize: 13),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, color: AppColors.muted),
                    ],
                  ),
                  onTap: () => _showPicker(
                    'Units', ['Metric (kg, cm)', 'Imperial (lb, in)'], _units,
                    (v) => setState(() => _units = v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // ── Logout ────────────────────────────────────────────────────────────
          GestureDetector(
            onTap: logout,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.red.withValues(alpha: 0.3)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout, color: AppColors.red),
                  SizedBox(width: 10),
                  Text('Logout', style: TextStyle(color: AppColors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── App version ───────────────────────────────────────────────────────
          const Center(
            child: Text(
              'RightFit Gym v1.0.0',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ── Section header ─────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 2),
    child: Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: AppColors.muted,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    ),
  );
}

// ── Setting tile ───────────────────────────────────────────────────────────────
class _SettingTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.orange.withValues(alpha: 0.08),
        highlightColor: AppColors.orange.withValues(alpha: 0.04),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 19),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(label, style: const TextStyle(fontSize: 15)),
              ),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Change Password Screen (public — navigated from SettingsScreen)
// ══════════════════════════════════════════════════════════════════════════════
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;
  bool _loading = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    final currentPw = _currentCtrl.text.trim();
    final newPw = _newCtrl.text;
    final confirmPw = _confirmCtrl.text;

    if (currentPw.isEmpty) { _snack('Enter your current password'); return; }
    if (newPw.length < 6) { _snack('New password must be at least 6 characters'); return; }
    if (newPw != confirmPw) { _snack('New passwords do not match'); return; }

    setState(() => _loading = true);
    try {
      // Get stored mobile to verify current password
      final prefs = await SharedPreferences.getInstance();
      final mobile = prefs.getString('mobile') ?? '';

      // Step 1: Verify current password by trying to login
      await AuthService().login(mobile, currentPw);

      // Step 2: Update password via profile update endpoint
      await GymService().updateCustomerProfile({'password': newPw});

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Password updated successfully!'),
          backgroundColor: AppColors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      // Give a friendly message if current password is wrong
      _snack(msg.contains('Invalid') ? 'Current password is incorrect' : msg);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.card),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Change Password', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Lock illustration
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lock_reset_rounded, size: 42, color: AppColors.green),
            ),
          ),
          const SizedBox(height: 24),

          _pwField(
            label: 'Current Password',
            ctrl: _currentCtrl,
            show: _showCurrent,
            toggle: () => setState(() => _showCurrent = !_showCurrent),
          ),
          _pwField(
            label: 'New Password',
            hint: 'At least 6 characters',
            ctrl: _newCtrl,
            show: _showNew,
            toggle: () => setState(() => _showNew = !_showNew),
          ),
          _pwField(
            label: 'Confirm New Password',
            hint: 'Re-enter new password',
            ctrl: _confirmCtrl,
            show: _showConfirm,
            toggle: () => setState(() => _showConfirm = !_showConfirm),
          ),
          const SizedBox(height: 8),

          _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.orange))
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  onPressed: _updatePassword,
                  child: const Text(
                    'Update Password',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _pwField({
    required String label,
    String? hint,
    required TextEditingController ctrl,
    required bool show,
    required VoidCallback toggle,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            TextField(
              controller: ctrl,
              obscureText: !show,
              decoration: InputDecoration(
                hintText: hint,
                prefixIcon: const Icon(Icons.lock_outline, size: 20),
                suffixIcon: IconButton(
                  icon: Icon(show ? Icons.visibility_off : Icons.visibility, color: AppColors.muted, size: 20),
                  onPressed: toggle,
                ),
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.orange, width: 1.5),
                ),
              ),
            ),
          ],
        ),
      );
}
