import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:who_we/service/authService.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  String? verificationId;

  Future<void> verifyPhoneNumber(String phoneNumber) async {
    await _authService.verifyPhone(phoneNumber, (id) {
      verificationId = id;
      notifyListeners();
    }, (credential) async {
      await _authService.signInWithOTP(
          credential.verificationId!, credential.smsCode!);
      notifyListeners();
    });
  }

  Future<void> signInWithOTP(String otp) async {
    if (verificationId != null) {
      await _authService.signInWithOTP(verificationId!, otp);
      notifyListeners();
    }
  }

  User? get currentUser => _authService.currentUser;
}
