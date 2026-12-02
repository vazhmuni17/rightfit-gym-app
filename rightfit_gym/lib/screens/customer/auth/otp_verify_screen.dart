import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../config/app_colors.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/primary_button.dart';

/// Step 2: User enters the 6-digit OTP received in email
/// and sets a new password.
class OtpVerifyScreen extends StatefulWidget {
  final String email;
  const OtpVerifyScreen({super.key, required this.email});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  // 6 individual OTP digit controllers
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _loading = false;
  bool _hidePassword = true;
  bool _hideConfirm = true;
  bool _success = false;

  @override
  void dispose() {
    for (final c in _otpControllers) { c.dispose(); }
    for (final f in _focusNodes) { f.dispose(); }

    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String get _otp => _otpControllers.map((c) => c.text).join();

  void _onOtpDigitChanged(int index, String value) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  Future<void> _resetPassword() async {
    final otp = _otp;
    if (otp.length < 6) {
      _snack('Please enter the complete 6-digit OTP');
      return;
    }
    final newPass = _newPasswordController.text;
    final confirmPass = _confirmPasswordController.text;
    if (newPass.isEmpty) {
      _snack('Please enter a new password');
      return;
    }
    if (newPass.length < 6) {
      _snack('Password must be at least 6 characters');
      return;
    }
    if (newPass != confirmPass) {
      _snack('Passwords do not match');
      return;
    }

    setState(() => _loading = true);
    try {
      await AuthService().resetPassword(widget.email, otp, newPass);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _success = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _snack(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.card),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_success) return _buildSuccessPage();
    return _buildFormPage();
  }

  // ─── Success Page ────────────────────────────────────────────────────────────
  Widget _buildSuccessPage() {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A3D1A),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_rounded, color: AppColors.green, size: 56),
                ),
                const SizedBox(height: 28),
                const Text('Password Reset!',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text(
                  'Your password has been successfully reset.\nPlease login with your new password.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, height: 1.5),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      // Pop back to login screen (pop until first route that isn't auth)
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    child: const Text('Go to Login',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── OTP + New Password Form ─────────────────────────────────────────────────
  Widget _buildFormPage() {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.orange.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.mark_email_read_outlined, size: 40, color: AppColors.orange),
                ),
              ),
              const SizedBox(height: 24),
              const Text('Enter OTP',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              RichText(
                text: TextSpan(
                  style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5),
                  children: [
                    const TextSpan(text: 'OTP sent to '),
                    TextSpan(
                      text: widget.email,
                      style: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── 6-box OTP input ──────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (i) => _buildOtpBox(i)),
              ),
              const SizedBox(height: 28),

              // ── New Password ─────────────────────────────────────────────────
              const Text('New Password',
                  style: TextStyle(fontSize: 13, color: AppColors.muted, fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),
              TextField(
                controller: _newPasswordController,
                obscureText: _hidePassword,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline),
                  hintText: 'At least 6 characters',
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _hidePassword = !_hidePassword),
                    icon: Icon(_hidePassword ? Icons.visibility : Icons.visibility_off),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Confirm Password ─────────────────────────────────────────────
              const Text('Confirm Password',
                  style: TextStyle(fontSize: 13, color: AppColors.muted, fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),
              TextField(
                controller: _confirmPasswordController,
                obscureText: _hideConfirm,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline),
                  hintText: 'Re-enter new password',
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _hideConfirm = !_hideConfirm),
                    icon: Icon(_hideConfirm ? Icons.visibility : Icons.visibility_off),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // ── Submit ───────────────────────────────────────────────────────
              _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.orange))
                  : PrimaryButton(text: 'RESET PASSWORD', onPressed: _resetPassword),

              const SizedBox(height: 16),

              // ── Resend ───────────────────────────────────────────────────────
              Center(
                child: TextButton(
                  onPressed: () async {
                    try {
                      await AuthService().sendOtp(widget.email);
                      if (!mounted) return;
                      _snack('OTP resent to ${widget.email}');
                    } catch (e) {
                      if (!mounted) return;
                      _snack('Failed to resend OTP');
                    }
                  },
                  child: const Text(
                    "Didn't receive OTP? Resend",
                    style: TextStyle(color: AppColors.orange, fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOtpBox(int index) {
    return SizedBox(
      width: 46,
      child: TextField(
        controller: _otpControllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: _otpControllers[index].text.isNotEmpty
                  ? AppColors.orange
                  : AppColors.border,
              width: 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.orange, width: 2),
          ),
          filled: true,
          fillColor: AppColors.card,
        ),
        onChanged: (v) => _onOtpDigitChanged(index, v),
      ),
    );
  }
}
