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

    try {
      final LoginResponse response =
          await WebService.login(phoneNumber, context);
      _loginResponse = response;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }
}
