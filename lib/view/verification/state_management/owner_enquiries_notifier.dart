import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/view/verification/state_management/owner_enquiries_state.dart';

class OwnerEnquiriesNotifier extends StateNotifier<OwnerEnquiriesState> {
  OwnerEnquiriesNotifier() : super(const OwnerEnquiriesState());

  Future<void> fetchVerificationList() async {
    try {
      state = state.copyWith(isLoading: true);
      final result = await WebService.getVerificationListOwner();
      state = state.copyWith(
        isLoading: false,
        verificationList: result,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
      );
    }
  }


  Future<void> deleteVerification(
      int verificationId, BuildContext context) async {
    try {
      state = state.copyWith(isLoading: true);
      final result =
          await WebService.deleteVerification(verificationId, context);

      if (result == 200) {
        await fetchVerificationList();
      }

      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
      );
    }
  }
}
