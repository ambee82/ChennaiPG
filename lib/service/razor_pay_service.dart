import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayService {
  late Razorpay _razorpay;
  final VoidCallback onPaymentSuccess;
  final VoidCallback onPaymentFailure;

  RazorpayService({required this.onPaymentSuccess, required this.onPaymentFailure}) {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void openPaymentPortal({required int amount, required String contact, required String email,required String plantype,required String userName}) {
    var options = {
      'key': 'rzp_test_ZkLOvWs7XmF5xN', // Replace with your Razorpay Key ID
      'amount': amount * 100, // Convert to paisa
      'currency': 'INR',
      'name': '$userName',
      'description': 'Subscription Payment for $plantype',
      'prefill': {'contact': contact, 'email': email},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      Logger().e('Error: $e');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    Logger().d('Payment Successful: ${response.paymentId}');
    onPaymentSuccess();
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    Logger().e('Payment Failed: ${response.message}');
    onPaymentFailure();
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    Logger().d('External Wallet Selected: ${response.walletName}');
  }

  void dispose() {
    _razorpay.clear();
  }
}
