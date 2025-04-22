import 'package:flutter/material.dart';
import 'package:who_we/modal/loginModal.dart';
import 'package:who_we/service/webservice.dart';
// import 'package:who_we/utils/networUtils.dart';

class LoginViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  LoginResponse? _loginResponse;
  LoginResponse? get loginResponse => _loginResponse;

  Future<void> login(String phoneNumber, BuildContext context) async {
    _loginResponse = null;
    _isLoading = true;
    notifyListeners();

    // bool isConnected = await NetworkUtil.checkNetworkConnectivity();
    // if (!isConnected) {
    //   _isLoading = false;
    //   notifyListeners();

    //   return;
    // }

    try {
      // Call the login API
      final LoginResponse response =
          await WebService.login(phoneNumber, context);
      _loginResponse = response;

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
