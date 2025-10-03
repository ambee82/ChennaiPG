import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:who_we/view/pg/state_management/pg_request_notifier.dart';

class PgRequestState {
  final List<LocationSelected> selectedLocations;
  final int minPrice;
  final int maxPrice;
  final int depositMinPrice;
  final int depositMaxPrice;
  final String pgFor;
  final String foodCategory;
  final List<String> amenities;
  final String selectedRating;
  final List<String> selectedRoomType;
  final List<String> bills;
  final List<String> meals;
  final String guestAllowed;
  final String bathroom;

  PgRequestState({
    this.selectedLocations = const [],
    this.minPrice = 0,
    this.maxPrice = 0,
    this.depositMinPrice = 0,
    this.depositMaxPrice = 0,
    this.pgFor = "",
    this.foodCategory = "",
    this.amenities = const [],
    this.selectedRating = "",
    this.selectedRoomType = const [],
    this.bills = const [],
    this.meals = const [],
    this.guestAllowed = "",
    this.bathroom = "",
  });

  PgRequestState copyWith({
    List<LocationSelected>? selectedLocations,
    int? minPrice,
    int? maxPrice,
    int? depositMinPrice,
    int? depositMaxPrice,
    String? pgFor,
    String? foodCategory,
    List<String>? amenities,
    String? selectedRating,
    List<String>? selectedRoomType,
    List<String>? bills,
    List<String>? meals,
    String? guestAllowed,
    String? bathroom,
  }) {
    return PgRequestState(
      selectedLocations: selectedLocations ?? this.selectedLocations,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      depositMinPrice: depositMinPrice ?? this.depositMinPrice,
      depositMaxPrice: depositMaxPrice ?? this.depositMaxPrice,
      pgFor: pgFor ?? this.pgFor,
      foodCategory: foodCategory ?? this.foodCategory,
      amenities: amenities ?? this.amenities,
      selectedRating: selectedRating ?? this.selectedRating,
      selectedRoomType: selectedRoomType ?? this.selectedRoomType,
      bills: bills ?? this.bills,
      meals: meals ?? this.meals,
      guestAllowed: guestAllowed ?? this.guestAllowed,
      bathroom: bathroom ?? this.bathroom,
    );
  }
}

class LocationSelected {
  final String area;
  final String city;
  final double lat;
  final double long;

  LocationSelected({required this.area,required this.city, required this.lat, required this.long});

  LocationSelected copyWith({
    String? area,
    String? city,
    double? lat,
    double? long,
  }) {
    return LocationSelected(
      area: area ?? this.area,
      city: city ?? this.city,
      lat: lat ?? this.lat,
      long: long ?? this.long,
    );
  }
}

final pgRequestProvider =
    StateNotifierProvider<PgRequestNotifier, PgRequestState>((ref) {
  return PgRequestNotifier();
});
