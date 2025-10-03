import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:who_we/modal/nearByfacilityModal.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/modal/propertyDetailModal.dart';
import 'package:who_we/modal/savedVerificationDetailsModal.dart';
import 'package:who_we/modal/verification_autoFillList_model.dart';
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/view/pg/model/selected_place.dart';
import 'package:who_we/view/pg/state_management/pg_detail_notifier.dart';

import '../model/nearby_place.dart';
import '../model/profile_model.dart';

class PgDetailState {
  final PropertyDetail? propertyDetail;
  final List<PlaceInfo>? nearbyPlaces;
  final CameraPosition? initialPosition;
  final bool isLoading;
  final Marker? marker;
  final UserData? userDetails;
  final ViewProfileResponse? viewProfile;
  final VerificationlistS? savedVerification;
  final SavedVerificationData? savedVerificationData;
  final Map<String, List<PlaceInfo>> placesCache;
  final ProfileModel? profile;
  final bool isValid;
  final Set<Marker> markers;
  final Set<Polyline> polylines;
  final SelectedPlace? selectedPlace;
  final bool routeActive;
  final List<NearByPlace> nearByPlace;
  final int selectedCategoryIndex;
  final bool isLoadingMaps;
  final bool loadingMapPlaces;

  const PgDetailState({
    this.propertyDetail,
    this.nearbyPlaces,
    this.initialPosition,
    this.isLoading = false,
    this.marker,
    this.userDetails,
    this.viewProfile,
    this.savedVerification,
    this.savedVerificationData,
    this.profile,
    this.placesCache = const {},
    this.markers = const {},
    this.polylines = const {},
    this.isValid = false,
    this.selectedPlace,
    this.routeActive = false,
    this.nearByPlace = const [],
    this.selectedCategoryIndex = 0,
    this.isLoadingMaps = false,
    this.loadingMapPlaces = false,
  });

  PgDetailState copyWith({
    PropertyDetail? propertyDetail,
    List<PlaceInfo>? nearbyPlaces,
    CameraPosition? initialPosition,
    bool? isLoading,
    Marker? marker,
    UserData? userDetails,
    ViewProfileResponse? viewProfile,
    VerificationlistS? savedVerification,
    SavedVerificationData? savedVerificationData,
    Map<String, List<PlaceInfo>>? placesCache,
    ProfileModel? profile,
    bool? isValid,
    Set<Marker>? markers,
    Set<Polyline>? polylines,
    SelectedPlace? selectedPlace,
    bool? routeActive,
    bool? isSelectedPlace,
    List<NearByPlace>? nearByPlace,
    int? selectedCategoryIndex,
    bool? isLoadingMaps,
    bool? loadingMapPlaces,
  }) {
    return PgDetailState(
      propertyDetail: propertyDetail ?? this.propertyDetail,
      nearbyPlaces: nearbyPlaces ?? this.nearbyPlaces,
      initialPosition: initialPosition ?? this.initialPosition,
      isLoading: isLoading ?? this.isLoading,
      marker: marker ?? this.marker,
      userDetails: userDetails ?? this.userDetails,
      viewProfile: viewProfile ?? this.viewProfile,
      savedVerification: savedVerification ?? this.savedVerification,
      savedVerificationData:
          savedVerificationData ?? this.savedVerificationData,
      placesCache: placesCache ?? this.placesCache,
      profile: profile ?? this.profile,
      isValid: isValid ?? this.isValid,
      markers: markers ?? this.markers,
      polylines: polylines ?? this.polylines,
      selectedPlace: isSelectedPlace != null ? null : selectedPlace ?? this.selectedPlace,
      routeActive: routeActive ?? this.routeActive,
      nearByPlace: nearByPlace ?? this.nearByPlace,
      selectedCategoryIndex: selectedCategoryIndex ?? this.selectedCategoryIndex,
      isLoadingMaps: isLoadingMaps ?? this.isLoadingMaps,
      loadingMapPlaces: loadingMapPlaces ?? this.loadingMapPlaces,
    );
  }
}

final pgDetailProvider =
    StateNotifierProvider<PgDetailNotifier, PgDetailState>(
  (ref) => PgDetailNotifier(ref: ref),
);
