import 'package:flutter/material.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/service/webservice.dart';
// import 'package:who_we/utils/networUtils.dart';

class OtpViewModal extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  OtpResponse? _otpResponse;
  OtpResponse? get otpResponse => _otpResponse;

  Future<void> otp(String otp, int user_id, BuildContext context) async {
    _otpResponse = null;
    _isLoading = true;
    notifyListeners();

    // bool isConnected = await NetworkUtil.checkNetworkConnectivity();
    // if (!isConnected) {
    //   _isLoading = false;
    //   notifyListeners();

    //   return;
    // }

    try {
      final OtpResponse response = await WebService.otp(otp, user_id, context);
      _otpResponse = response;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('=======>$e');
      _isLoading = false;
      notifyListeners();
    }
  }
}
