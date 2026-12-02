import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

/// Wrapper around the Razorpay Flutter SDK.
///
/// Usage:
///   final svc = RazorpayService(
///     onSuccess: (paymentId) { ... },
///     onFailure: (error) { ... },
///   );
///   svc.open(amountInRupees: 1999, planName: 'Gold Plan', userEmail: 'a@b.com');
///   // In your widget's dispose():
///   svc.dispose();
class RazorpayService {
  // ─── ⚠️  Replace with your actual Razorpay Key ID ──────────────────────────
  // Get it from: https://dashboard.razorpay.com → Settings → API Keys
  // Use rzp_test_... for testing, rzp_live_... for production.
  static const String _keyId = 'rzp_test_TA91C6T3FxH3fZ';
  // ────────────────────────────────────────────────────────────────────────────

  late Razorpay _razorpay;
  final void Function(String paymentId) onSuccess;
  final void Function(String error) onFailure;

  RazorpayService({required this.onSuccess, required this.onFailure}) {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  /// Opens the Razorpay checkout sheet.
  ///
  /// [amountInRupees] is converted to paise internally (multiply ×100).
  void open({
    required num amountInRupees,
    required String planName,
    String? userEmail,
    String? userContact,
    String? userName,
  }) {
    final options = <String, dynamic>{
      'key': _keyId,
      'amount': (amountInRupees * 100).toInt(), // Razorpay expects paise
      'name': 'RightFit Gym',
      'description': planName,
      'prefill': {
        'email': userEmail ?? '',
        'contact': userContact ?? '',
        'name': userName ?? '',
      },
      'theme': {'color': '#FF6B35'}, // orange brand color
      'send_sms_hash': true,
      'retry': {'enabled': true, 'max_count': 3},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      onFailure('Failed to open payment: ${e.toString()}');
    }
  }

  void _handleSuccess(PaymentSuccessResponse response) {
    final paymentId = response.paymentId ?? 'RZP_${DateTime.now().millisecondsSinceEpoch}';
    debugPrint('Razorpay Success: $paymentId');
    onSuccess(paymentId);
  }

  void _handleError(PaymentFailureResponse response) {
    final msg = response.message ?? 'Payment was cancelled or failed.';
    debugPrint('Razorpay Error [${response.code}]: $msg');
    onFailure(msg);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // External wallets (Paytm, Mobikwik, etc.) redirect here.
    // Treat as pending — backend will confirm via webhook in production.
    debugPrint('External wallet: ${response.walletName}');
    onSuccess('WALLET_${response.walletName}_${DateTime.now().millisecondsSinceEpoch}');
  }

  void dispose() {
    _razorpay.clear();
  }
}
