class PGRatingModel {
  final int id;
  final String propertyName;
  final int propertyId;
  final String city;
  final String area;
  final int verificationId;
  final String? filePath;
  final double? rating;
  final String? review;
  final double? cleanliness;
  final double? food;
  final double? safety;
  final double? amenities;
  final double? ownersBehaviour;
  final String userName;
  final int userId;
  final String? userImage;
  final DateTime? createdAt;

  PGRatingModel({
    required this.id,
    required this.propertyName,
    required this.propertyId,
    required this.city,
    required this.area,
    required this.verificationId,
    this.filePath,
    this.rating,
    this.review,
    this.cleanliness,
    this.food,
    this.safety,
    this.amenities,
    this.ownersBehaviour,
    required this.userName,
    required this.userId,
    this.userImage,
    this.createdAt,
  });

  factory PGRatingModel.fromJson(Map<String, dynamic> json) {
    final property = json['property'] ?? {};
    final location = property['location'] ?? {};
    final mediaList = property['media'] as List<dynamic>? ?? [];
    final mediaFilePath = mediaList.isNotEmpty
        ? mediaList.firstWhere(
            (m) => m['file_path'] != null,
            orElse: () => {'file_path': null},
          )['file_path']
        : null;

    final tenant = json['tenant'] ?? {};

    return PGRatingModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      propertyName: property['property_name']?.toString() ?? '',
      propertyId: property['id'] is int
          ? property['id']
          : int.tryParse(property['id']?.toString() ?? '0') ?? 0,
      city: location['city']?.toString() ?? '',
      area: location['area']?.toString() ?? location['street']?.toString() ?? '',
      verificationId: json['enrollment_id'] is int
          ? json['enrollment_id']
          : int.tryParse(json['enrollment_id']?.toString() ?? '0') ?? 0,
      filePath: mediaFilePath,
      rating: json['rating'] is double
          ? json['rating']
          : double.tryParse(json['rating']?.toString() ?? ''),
      review: json['review']?.toString(),
      cleanliness: json['cleanliness'] is double
          ? json['cleanliness']
          : double.tryParse(json['cleanliness']?.toString() ?? ''),
      food: json['food'] is double
          ? json['food']
          : double.tryParse(json['food']?.toString() ?? ''),
      safety: json['safety'] is double
          ? json['safety']
          : double.tryParse(json['safety']?.toString() ?? ''),
      amenities: json['amenities'] is double
          ? json['amenities']
          : double.tryParse(json['amenities']?.toString() ?? ''),
      ownersBehaviour: json['owners_behaviour'] is double
          ? json['owners_behaviour']
          : double.tryParse(json['owners_behaviour']?.toString() ?? ''),
      userName:
          "${tenant['first_name'] ?? ''} ${tenant['last_name'] ?? ''}".trim(),
      userId: tenant['id'] is int
          ? tenant['id']
          : int.tryParse(tenant['id']?.toString() ?? '0') ?? 0,
      userImage: tenant['profile_images']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'propertyName': propertyName,
      'propertyId': propertyId,
      'city': city,
      'area': area,
      'verificationId': verificationId,
      'filePath': filePath,
      'rating': rating,
      'review': review,
      'cleanliness': cleanliness,
      'food': food,
      'safety': safety,
      'amenities': amenities,
      'ownersBehaviour': ownersBehaviour,
      'userName': userName,
      'userId': userId,
      'userImage': userImage,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
