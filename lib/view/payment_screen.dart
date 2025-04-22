import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:who_we/constants/colorconstants.dart';

class Payment_screen extends StatefulWidget {
  const Payment_screen({super.key});

  @override
  State<Payment_screen> createState() => _Payment_screenState();
}

class _Payment_screenState extends State<Payment_screen> {
  late Razorpay _razorpay;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: InkWell(
          onTap: () {
            var options = {
              'key': "rzp_test_ZkLOvWs7XmF5xN",
              'send_sms_hash': true,
              'prefill': {
                'contact': "6379152741",
                'email': "chandrumurugan1517@gmail.com"
              },
              'amount': 100,
            };
            _razorpay.open(options);
          },
          child: Container(
            height: 50,
            // width: 100,
            padding: const EdgeInsets.all(8.0),
            margin: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
                color: AppColors.primary_color,
                borderRadius: BorderRadius.circular(8)),

            child: Center(child: Text("Payment Screen")),
          ),
        ),
      ),
    );
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    // Do something when payment succeeds
    Logger().d(response.data);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    // Do something when payment fails
     Logger().d(response.error);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // Do something when an external wallet was selected
      Logger().d(response.walletName);
  }
}
