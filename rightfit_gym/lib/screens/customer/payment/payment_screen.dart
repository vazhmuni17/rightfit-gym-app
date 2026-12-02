import 'package:flutter/material.dart';
import '../../../config/app_colors.dart';
import '../../../services/gym_service.dart';
import '../../../services/razorpay_service.dart';
import '../../../widgets/app_card.dart';

class PaymentScreen extends StatefulWidget {
  final Map<String, dynamic> plan;
  const PaymentScreen({super.key, required this.plan});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late RazorpayService _razorpayService;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _razorpayService = RazorpayService(
      onSuccess: _onPaymentSuccess,
      onFailure: _onPaymentFailure,
    );
    // Preload user profile for name/email/contact prefill
    GymService().profile().then((p) {
      _userEmail = p['email']?.toString() ?? '';
      _userContact = p['mobile']?.toString() ?? '';
      _userName = p['fullName']?.toString() ?? '';
    }).catchError((_) {});
  }

  String _userEmail = '';
  String _userContact = '';
  String _userName = '';

  @override
  void dispose() {
    _razorpayService.dispose();
    super.dispose();
  }

  // ─── Called by Razorpay SDK on successful payment ───────────────────────────
  Future<void> _onPaymentSuccess(String paymentId) async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final planId = widget.plan['id'] ?? 1;
      // 1. Record payment in our backend
      await GymService().makePayment(
        planId: planId,
        method: 'Razorpay',
        transactionId: paymentId,
      );
      // 2. Activate membership
      await GymService().buyPlan(planId);

      if (!mounted) return;
      setState(() => _loading = false);
      _showSuccessDialog(paymentId);
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // ─── Called by Razorpay SDK on failure / cancel ──────────────────────────────
  void _onPaymentFailure(String error) {
    if (!mounted) return;
    // If user just dismissed the sheet, don't show a scary error
    if (error.toLowerCase().contains('cancel') || error.toLowerCase().contains('dismiss')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment cancelled.'), duration: Duration(seconds: 2)),
      );
    } else {
      _showError(error);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.red),
    );
  }

  void _openRazorpay() {
    final amount = widget.plan['price'] ?? 0;
    final planName = widget.plan['name']?.toString() ?? 'Membership Plan';
    _razorpayService.open(
      amountInRupees: amount is num ? amount : num.tryParse(amount.toString()) ?? 0,
      planName: planName,
      userEmail: _userEmail,
      userContact: _userContact,
      userName: _userName,
    );
  }

  void _showSuccessDialog(String paymentId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFF1A3D1A),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: AppColors.green, size: 52),
              ),
              const SizedBox(height: 20),
              const Text('Payment Successful!',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
              const SizedBox(height: 8),
              Text('Your ${widget.plan['name'] ?? 'membership'} plan is now active.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted, fontSize: 14)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'TXN ID: $paymentId',
                  style: const TextStyle(color: AppColors.muted, fontSize: 11, fontFamily: 'monospace'),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.of(ctx).pop(); // close dialog
                    Navigator.of(context).pop(); // back to membership screen
                  },
                  child: const Text('Done', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final planName = plan['name']?.toString() ?? 'Membership Plan';
    final price = plan['price'] ?? 0;
    final duration = plan['duration']?.toString() ?? 'Monthly';
    final benefits = '${plan['benefits'] ?? 'Gym Access'}'.split(',');

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: _loading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  CircularProgressIndicator(color: AppColors.orange),
                  SizedBox(height: 16),
                  Text('Activating membership...', style: TextStyle(color: AppColors.muted)),
                ],
              ),
            )
          : ListView(padding: const EdgeInsets.all(20), children: [

              // ── Order Summary ──────────────────────────────────────────────
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Order Summary', style: TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.orange.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.workspace_premium, color: AppColors.orange, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(planName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                      Text(duration, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                    ])),
                    Text('₹$price', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.orange)),
                  ]),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.border, height: 1),
                  const SizedBox(height: 12),
                  // Benefits list
                  ...benefits.take(5).map((b) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(children: [
                      const Icon(Icons.check_circle, color: AppColors.green, size: 16),
                      const SizedBox(width: 8),
                      Expanded(child: Text(b.trim(), style: const TextStyle(fontSize: 13))),
                    ]),
                  )),
                ]),
              ),
              const SizedBox(height: 16),

              // ── Price Breakdown ────────────────────────────────────────────
              AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  _PriceRow(label: 'Plan Price', value: '₹$price'),
                  const _PriceRow(label: 'GST', value: 'Included'),
                  const Divider(color: AppColors.border, height: 20),
                  _PriceRow(label: 'Total', value: '₹$price', bold: true),
                ]),
              ),
              const SizedBox(height: 24),

              // ── Pay Button ────────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                    shadowColor: AppColors.orange.withValues(alpha: 0.4),
                  ),
                  onPressed: _openRazorpay,
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.lock, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text('Pay ₹$price with Razorpay',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ]),
                ),
              ),
              const SizedBox(height: 12),

              // ── Security note ──────────────────────────────────────────────
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.security, size: 14, color: AppColors.muted),
                const SizedBox(width: 6),
                Text('Secured by Razorpay  •  256-bit SSL', style: TextStyle(color: AppColors.muted.withValues(alpha: 0.7), fontSize: 12)),
              ]),
              const SizedBox(height: 8),

              // ── Accepted methods row ───────────────────────────────────────
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (final label in ['UPI', 'Cards', 'Net Banking', 'Wallets']) ...[
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 10, fontWeight: FontWeight.w500)),
                  ),
                ],
              ]),
              const SizedBox(height: 24),
            ]),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label, value;
  final bool bold;
  const _PriceRow({required this.label, required this.value, this.bold = false});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(
          color: bold ? Colors.white : AppColors.muted,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          fontSize: bold ? 15 : 13,
        )),
        Text(value, style: TextStyle(
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: bold ? AppColors.orange : Colors.white,
          fontSize: bold ? 16 : 13,
        )),
      ],
    ),
  );
}
