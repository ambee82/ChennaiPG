import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/verification/state_management/tenant_enquiries_state.dart';

class TenantEnquiriesNotifier extends StateNotifier<TenantEnquiriesState> {
  TenantEnquiriesNotifier() : super(const TenantEnquiriesState());

  Future<void> initializeData({required BuildContext context}) async {
    state = state.copyWith(
      isLoading: true,
    );

    try {
      await _fetchProfileData(context);
      await fetchVerificationList();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> fetchVerificationList() async {
    try {
      state = state.copyWith(isLoading: true, error: '');
      final result = await _getVerificationListWithRetry();
      state = state.copyWith(
        isLoading: false,
        verificationList: result,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> fetchViewProfileData(
      int verificationId, BuildContext context) async {
    state = state.copyWith(isSecondaryLoading: true);

    try {
      final viewProfile = await WebService.viewProfile(context);
      await _fetchSavedVerificationList(context);

      if (verificationId != 0) {
        await _fetchTenantVerificationList(verificationId, context);
      }

      state = state.copyWith(
        isSecondaryLoading: false,
        viewProfile: viewProfile,
      );
    } catch (e) {
      state = state.copyWith(
        isSecondaryLoading: false,
        error: e.toString(),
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
        error: e.toString(),
      );
    }
  }

  Future<void> resendVerification(
      int verificationId, BuildContext context) async {
    try {
      state = state.copyWith(isLoading: true);
      final result =
          await WebService.resendVerification(verificationId, context);

      if (result == 200) {
        SnackBarUtils.showSuccessSnackBar(
            context, 'Enquiry re-requested successfully');
        await fetchVerificationList();
      }

      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void updateFilterIndex({
    int? tabIndex,
    int? homeFilterIndex,
    int? commercialFilterIndex,
    int? pgFilterIndex,
  }) {
    state = state.copyWith(
      tabIndex: tabIndex,
      homeFilterIndex: homeFilterIndex,
      commercialFilterIndex: commercialFilterIndex,
      pgFilterIndex: pgFilterIndex,
    );
  }

  // Private methods
  Future<void> _fetchProfileData(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final viewProfile = await WebService.viewProfile(context);

    final verificationCount = {
      "verificationTotalCount":
          viewProfile.data!.limits!.verification!.totalAllowed,
      "verificationUsedCount": viewProfile.data!.limits!.verification!.used,
      "verificationRemainingCount":
          viewProfile.data!.limits!.verification!.remaining,
    };

    await prefs.setInt("subcription_id",
        viewProfile.data!.userdetails!.subscriptionPlanId ?? 0);
    await prefs.setString(
        "userId", viewProfile.data!.userdetails!.id.toString());
    await prefs.setString("verificationCount", jsonEncode(verificationCount));

    final jsonData = jsonEncode(viewProfile.data!.toJson());
    await prefs.setString('userdetails', jsonData);

    state = state.copyWith(
      viewProfile: viewProfile,
      verificationCount: verificationCount,
    );
  }

  Future<void> _fetchTenantVerificationList(
      int verificationId, BuildContext context) async {
    try {
      final result =
          await WebService.getSavedVerificationDetail(context, verificationId);
      state = state.copyWith(savedVerification: result);
    } catch (e) {
      print('Error fetching tenant verification: $e');
    }
  }

  Future<void> _fetchSavedVerificationList(BuildContext context) async {
    try {
      final result = await WebService.getSavedVerificationDetails(context);
      state = state.copyWith(savedVerificationData: result.data);
    } catch (e) {
      print('Error fetching saved verification: $e');
    }
  }

  Future<Verificationlist> _getVerificationListWithRetry({
    int retryCount = 3,
    Duration retryDelay = const Duration(seconds: 2),
  }) async {
    for (int attempt = 0; attempt < retryCount; attempt++) {
      try {
        return await WebService.getVerificationList();
      } catch (e) {
        if (attempt == retryCount - 1) {
          throw Exception("Max retry attempts reached: $e");
        }
        await Future.delayed(retryDelay);
      }
    }
    throw Exception("Failed after retrying");
  }
}
