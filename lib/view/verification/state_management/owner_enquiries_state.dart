import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/view/verification/state_management/owner_enquiries_notifier.dart';

class OwnerEnquiriesState {
  final bool isLoading;
  final Verificationlist? verificationList;

  const OwnerEnquiriesState({
    this.isLoading = false,
    this.verificationList,
  });

  OwnerEnquiriesState copyWith({
    bool? isLoading,
    Verificationlist? verificationList,
  }) {
    return OwnerEnquiriesState(
      isLoading: isLoading ?? this.isLoading,
      verificationList: verificationList ?? this.verificationList,
    );
  }
}

final ownerEnquiriesProvider =
    StateNotifierProvider<OwnerEnquiriesNotifier, OwnerEnquiriesState>(
  (ref) => OwnerEnquiriesNotifier(),
);
