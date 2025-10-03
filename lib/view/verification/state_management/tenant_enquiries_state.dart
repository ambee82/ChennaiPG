import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/modal/savedVerificationDetailsModal.dart';
import 'package:who_we/modal/verification_autoFillList_model.dart';
import 'package:who_we/view/verification/state_management/tenant_enquiries_notifier.dart';

class TenantEnquiriesState {
  final bool isLoading;
  final bool isSecondaryLoading;
  final Verificationlist? verificationList;
  final ViewProfileResponse? viewProfile;
  final VerificationlistS? savedVerification;
  final SavedVerificationData? savedVerificationData;
  final Map<String, dynamic> verificationCount;
  final String? error;
  final int tabIndex;
  final int homeFilterIndex;
  final int commercialFilterIndex;
  final int pgFilterIndex;

  const TenantEnquiriesState({
    this.isLoading = false,
    this.isSecondaryLoading = false,
    this.verificationList,
    this.viewProfile,
    this.savedVerification,
    this.savedVerificationData,
    this.verificationCount = const {},
    this.error,
    this.tabIndex = 3,
    this.homeFilterIndex = 0,
    this.commercialFilterIndex = 0,
    this.pgFilterIndex = 0,
  });

  TenantEnquiriesState copyWith({
    bool? isLoading,
    bool? isSecondaryLoading,
    Verificationlist? verificationList,
    ViewProfileResponse? viewProfile,
    VerificationlistS? savedVerification,
    SavedVerificationData? savedVerificationData,
    Map<String, dynamic>? verificationCount,
    String? error,
    int? tabIndex,
    int? homeFilterIndex,
    int? commercialFilterIndex,
    int? pgFilterIndex,
  }) {
    return TenantEnquiriesState(
      isLoading: isLoading ?? this.isLoading,
      isSecondaryLoading: isSecondaryLoading ?? this.isSecondaryLoading,
      verificationList: verificationList ?? this.verificationList,
      viewProfile: viewProfile ?? this.viewProfile,
      savedVerification: savedVerification ?? this.savedVerification,
      savedVerificationData:
          savedVerificationData ?? this.savedVerificationData,
      verificationCount: verificationCount ?? this.verificationCount,
      error: error ?? this.error,
      tabIndex: tabIndex ?? this.tabIndex,
      homeFilterIndex: homeFilterIndex ?? this.homeFilterIndex,
      commercialFilterIndex:
          commercialFilterIndex ?? this.commercialFilterIndex,
      pgFilterIndex: pgFilterIndex ?? this.pgFilterIndex,
    );
  }
}

final tenantEnquiriesProvider =
    StateNotifierProvider<TenantEnquiriesNotifier, TenantEnquiriesState>(
  (ref) => TenantEnquiriesNotifier(),
);

final filteredVerificationListProvider =
    Provider.family<List<Pending>, int>((ref, tabIndex) {
  final state = ref.watch(tenantEnquiriesProvider);
  final verificationList = state.verificationList;

  if (verificationList == null) return [];

  Commercial? currentList;

  switch (tabIndex) {
    case 3:
      currentList = verificationList.pg;
      break;
    default:
      return [];
  }

  if (currentList == null) return [];

  return currentList.all;
});
