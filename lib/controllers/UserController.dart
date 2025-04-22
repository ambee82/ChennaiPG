
import 'package:get/get.dart';

class UserController extends GetxController {
  var isLoggedIn = false.obs; // Reactive variable
  var otp = ''.obs;           // Reactive variable

  void setLoggedIn(bool value) {
    isLoggedIn.value = value;
  }

  void setUserOtp(String otpValue) {
    otp.value = otpValue;
  }
}