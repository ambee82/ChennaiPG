// Main Response Class
class RememberListModel {
  final String status;
  final int statusCode;
  final String message;
  final List<RememberListDetail> details;

  RememberListModel({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.details,
  });

  factory RememberListModel.fromJson(Map<String, dynamic> json) {
    return RememberListModel(
      status: json['status'] ?? '',
      statusCode: json['statuscode'] ?? -1,
      message: json['message'] ?? '',
      details: (json['details'] as List<dynamic>?)
              ?.map(
                  (e) => RememberListDetail.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

// Details Class
class RememberListDetail {
  final int id;
  final int userId;
  final String propertyName;
  final String createdAt;
  final RememberLocation location;

  RememberListDetail({
    required this.id,
    required this.userId,
    required this.propertyName,
    required this.createdAt,
    required this.location,
  });

  factory RememberListDetail.fromJson(Map<String, dynamic> json) {
    return RememberListDetail(
      id: json['id'] ?? -1,
      userId: json['user_id'] ?? -1,
      propertyName: json['property_name'] ?? '',
      createdAt: json['created_at'] ?? '',
      location: RememberLocation.fromJson(
          json['location'] as Map<String, dynamic>? ?? {}),
    );
  }
}

// Location Class
class RememberLocation {
  final int id;
  final int propertyId;
  final String? buildingName;
  final String address;
  final String street;
  final String area;
  final String pincode;
  final String city;
  final String state;
  final String country;
  final String landmark;
  final String? icon;
  final String createdAt;
  final String updatedAt;
  final String latitude;
  final String longitude;

  RememberLocation({
    required this.id,
    required this.propertyId,
    this.buildingName,
    required this.address,
    required this.street,
    required this.area,
    required this.pincode,
    required this.city,
    required this.state,
    required this.country,
    required this.landmark,
    this.icon,
    required this.createdAt,
    required this.updatedAt,
    required this.latitude,
    required this.longitude,
  });

  factory RememberLocation.fromJson(Map<String, dynamic> json) {
    return RememberLocation(
      id: json['id'] ?? -1,
      propertyId: json['property_id'] ?? -1,
      address: json['address'] ?? '',
      street: json['street'] ?? '',
      area: json['area'] ?? '',
      pincode: json['pincode'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      country: json['country'] ?? '',
      landmark: json['landmark'] ?? '',
      icon: json['icon'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
    );
  }
}
