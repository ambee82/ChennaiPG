class RememberPropertyResponse2 {
  final String status;
  final int statusCode;
  final String message;
  final RememberPropertyDetail2 details;

  RememberPropertyResponse2({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.details,
  });

  factory RememberPropertyResponse2.fromJson(Map<String, dynamic> json) {
    return RememberPropertyResponse2(
      status: json['status'] ?? "",
      statusCode: json['statuscode'] ?? -1,
      message: json['message'] ?? "",
      details: json['details'] != null
          ? RememberPropertyDetail2.fromJson(json['details'])
          : RememberPropertyDetail2.fromJson({}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'statuscode': statusCode,
      'message': message,
      'details': details.toJson(),
    };
  }
}

class RememberPropertyDetail2 {
  final int id;
  final String rememberProperty;
  final Location location;

  RememberPropertyDetail2({
    required this.id,
    required this.rememberProperty,
    required this.location,
  });

  factory RememberPropertyDetail2.fromJson(Map<String, dynamic> json) {
    return RememberPropertyDetail2(
      id: json['id'] ?? -1,
      rememberProperty: json['remember_property'] ?? "",
      location: json['location'] != null
          ? Location.fromJson(json['location'])
          : Location.fromJson({}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'remember_property': rememberProperty,
      'location': location.toJson(),
    };
  }
}

class Location {
  final int id;
  final int propertyId;
  final dynamic buildingName;
  final String address;
  final String street;
  final String area;
  final String pincode;
  final String city;
  final String state;
  final String country;
  final String landmark;
  final dynamic icon;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String latitude;
  final String longitude;

  Location({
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

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json['id'] ?? -1,
      propertyId: json['property_id'] ?? -1,
      buildingName: json['buildingname'] ?? json['building_name'],
      address: json['address'] ?? "",
      street: json['street'] ?? "",
      area: json['area'] ?? "",
      pincode: json['pincode'] ?? "",
      city: json['city'] ?? "",
      state: json['state'] ?? "",
      country: json['country'] ?? "",
      landmark: json['landmark'] ?? "",
      icon: json['icon'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
      latitude: json['latitude'] ?? "",
      longitude: json['longitude'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'buildingname': buildingName,
      'address': address,
      'street': street,
      'area': area,
      'pincode': pincode,
      'city': city,
      'state': state,
      'country': country,
      'landmark': landmark,
      'icon': icon,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
