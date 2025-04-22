import 'package:flutter/material.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/service/webservice.dart';
// import 'package:who_we/utils/networUtils.dart';

class AddressViewModal extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  OtpResponse? _otpResponse;
  OtpResponse? get otpResponse => _otpResponse;

  Future<OtpResponse> addAddress(
      String address1,
      String address2,
      String city,
      String state,
      String country,
      int userId,
      String first_name,
      String last_name,
      String dob,
      String mobile_no,
      String email,
      String pincode,
      int governmentproof,
      BuildContext context,
      String pincodel) async {
    _otpResponse = null;
    _isLoading = true;
    notifyListeners();

    // bool isConnected = await NetworkUtil.checkNetworkConnectivity();
    // if (!isConnected) {
    //   _isLoading = false;
    //   notifyListeners();

    //   return _otpResponse!;
    // }

    try {
      final OtpResponse response = await WebService.addAddress(
          address1,
          address2,
          city,
          state,
          country,
          userId,
          first_name,
          last_name,
          dob,
          mobile_no,
          email,
          pincode,
          governmentproof,
          context,
          pincodel);
      _otpResponse = response;
      notifyListeners();
    } catch (e) {
      print('Error: $e');

      _otpResponse = null;
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    // Always return a Future<OtpResponse>
    return _otpResponse!; // Returning null might not be appropriate here, consider returning an appropriate default value or throwing an error
  }
}
