import 'package:flutter/material.dart';
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';

class ViewProfileViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  ViewProfileResponse? _viewProfileResponse;
  ViewProfileResponse? get viewProfileResponse => _viewProfileResponse;

  Future<ViewProfileResponse?> viewProfile(BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Call the login API
      final ViewProfileResponse response =
          await WebService.viewProfile(context);
      _viewProfileResponse = response;
      // Handle the response according to your application logic

      _isLoading = false;
      notifyListeners();

      // Display success message or navigate to the next screen
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      // Handle error
    }
    return _viewProfileResponse;
  }
}
