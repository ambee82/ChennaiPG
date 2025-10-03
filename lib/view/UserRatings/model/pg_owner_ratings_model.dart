class PgOwnerRatingsModel {
  final String propertyName;
  final int propertyId;
  final String city;
  final String area;
  final String? filePath;
  final double overallRating;
  final int reviewCount;
  final List<RatingModel> ratings;

  PgOwnerRatingsModel({
    required this.propertyName,
    required this.propertyId,
    required this.city,
    required this.area,
    this.filePath,
    required this.overallRating,
    required this.reviewCount,
    required this.ratings,
  });

  factory PgOwnerRatingsModel.fromJson(Map<String, dynamic> json) {
    final property = json['property_details'];
    final ratingDetails = json['rating_details'] as List<dynamic>?;

    final details = (ratingDetails != null && ratingDetails.isNotEmpty)
        ? ratingDetails.first
        : null;

    return PgOwnerRatingsModel(
      propertyName: property['property_name'] ?? '',
      propertyId: property['id'] ?? 0,
      city: property['location']?['city'] ?? '',
      area: property['location']?['area'] ?? '',
      filePath: (property['media'] != null && property['media'].isNotEmpty)
          ? property['media'][0]['file_path']
          : null,
      overallRating:
          double.tryParse(property['overall_rating'] ?? '0.0') ?? 0.0,
      reviewCount: property['user_count'] ?? 0,
      ratings: details?['latest_reviews'] != null
          ? (details['latest_reviews'] as List<dynamic>)
              .map((r) => RatingModel.fromJson(r))
              .toList()
          : [],
    );
  }
}

class RatingModel {
  final int id;
  final String? review;
  final double rating;
  final int cleanliness;
  final int food;
  final int safety;
  final int amenities;
  final int ownersBehaviour;
  final int verificationId;
  final String username;
  final String? profileImage;
  final DateTime? createdAt;

  RatingModel({
    required this.id,
    this.review,
    required this.rating,
    required this.cleanliness,
    required this.food,
    required this.safety,
    required this.amenities,
    required this.ownersBehaviour,
    required this.verificationId,
    required this.username,
    this.profileImage,
    this.createdAt,
  });

  factory RatingModel.fromJson(Map<String, dynamic> json) {
    return RatingModel(
      id: json['id'] ?? 0,
      review: json['review'],
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      cleanliness: json['cleanliness'] ?? 0,
      food: json['food'] ?? 0,
      safety: json['safety'] ?? 0,
      amenities: json['amenities'] ?? 0,
      ownersBehaviour: json['owners_behaviour'] ?? 0,
      verificationId: json['enrollment_id'] ?? 0,
      username: "${json['first_name'] ?? ''} ${json['last_name'] ?? ''}".trim(),
      profileImage: json['profile_images'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }
}
