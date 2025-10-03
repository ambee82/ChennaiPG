import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:who_we/view/UserRatings/model/pg_owner_ratings_model.dart';
import 'package:who_we/view/UserRatings/model/pg_ratings_model.dart';
import 'package:who_we/view/UserRatings/state_management/pg_rating_notifier.dart';

class PgRatingState {
  final double cleanliness;
  final double food;
  final double safety;
  final double amenities;
  final double ownersBehaviour;
  final String review;
  final bool isSubmitLoading;
  final bool isLoading;
  final List<PGRatingModel> tenantRatings;
  final List<PgOwnerRatingsModel> ownerRatings;

  const PgRatingState({
    this.cleanliness = 0,
    this.food = 0,
    this.safety = 0,
    this.amenities = 0,
    this.ownersBehaviour = 0,
    this.review = '',
    this.isSubmitLoading = false,
    this.isLoading = false,
    this.tenantRatings = const [],
    this.ownerRatings = const [],
  });

  PgRatingState copyWith({
    double? cleanliness,
    double? food,
    double? safety,
    double? amenities,
    double? ownersBehaviour,
    String? review,
    bool? isSubmitLoading,
    bool? isLoading,
    List<PGRatingModel>? tenantRatings,
    List<PgOwnerRatingsModel>? ownerRatings,
  }) {
    return PgRatingState(
      cleanliness: cleanliness ?? this.cleanliness,
      food: food ?? this.food,
      safety: safety ?? this.safety,
      amenities: amenities ?? this.amenities,
      ownersBehaviour: ownersBehaviour ?? this.ownersBehaviour,
      review: review ?? this.review,
      isSubmitLoading: isSubmitLoading ?? this.isSubmitLoading,
      isLoading: isLoading ?? this.isLoading,
      tenantRatings: tenantRatings ?? this.tenantRatings,
      ownerRatings: ownerRatings ?? this.ownerRatings,
    );
  }

  double getRating(String category) {
    switch (category) {
      case 'cleanliness':
        return cleanliness;
      case 'food':
        return food;
      case 'safety':
        return safety;
      case 'amenities':
        return amenities;
      case 'ownersBehaviour':
        return ownersBehaviour;
      default:
        return 0.0;
    }
  }

  bool get hasAnyRating =>
      cleanliness > 0 ||
      food > 0 ||
      safety > 0 ||
      amenities > 0 ||
      ownersBehaviour > 0;
}

final pgRatingProvider = StateNotifierProvider<PgRatingNotifier, PgRatingState>(
    (ref) => PgRatingNotifier());
