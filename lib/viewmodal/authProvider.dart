import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String _otp = "";

  bool get isLoggedIn => _isLoggedIn;
   String get otp => _otp;

  void setLoggedIn(bool value) {
    _isLoggedIn = value;
    notifyListeners();
  }

  void setUserOtp(String otp) {
    _otp = otp;
    notifyListeners();
  }
}
