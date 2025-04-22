import 'package:flutter/material.dart';
import 'package:who_we/modal/registerModal.dart';
import 'package:who_we/service/webservice.dart';
// import 'package:who_we/utils/networUtils.dart';

class RegisterViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  RegisterModal? _registerResponse;
  RegisterModal? get registerResponse => _registerResponse;

  Future<void> register(
      String first_name,
      String last_name,
      String dob,
      String mobile_no,
      String email,
      String pincode,
      int governmentproof,
      bool whatsVerify,
      BuildContext context) async {
    _registerResponse = null;
    _isLoading = true;
    notifyListeners();

    // bool isConnected = await NetworkUtil.checkNetworkConnectivity();
    // if (!isConnected) {
    //   _isLoading = false;
    //   notifyListeners();

    //   return;
    // }

    try {
      final RegisterModal response = await WebService.register(
          first_name,
          last_name,
          dob,
          mobile_no,
          email,
          pincode,
          governmentproof,
          context,
          whatsVerify);
      _registerResponse = response;

      // Handle the response according to your application logic
      _isLoading = false;
      notifyListeners();

      // Display success message or navigate to the next screen
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      // Handle error
    }
  }
}
