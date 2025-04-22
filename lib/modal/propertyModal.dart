class PropertyResponse {
  final String status;
  final int statuscode;
  final String message;
  final PropertyDetails? data;

  PropertyResponse({
    required this.status,
    required this.statuscode,
    required this.message,
    this.data,
  });

  factory PropertyResponse.fromJson(Map<String, dynamic> json) {
    return PropertyResponse(
      status: json['status'],
      statuscode: json['statuscode'],
      message: json['message'],
      data:
          json['data'] != null ? PropertyDetails.fromJson(json['data']) : null,
    );
  }
}

class PropertyDetails {
  final Property? property;
  final LocationDetails? locationdetails;
  final List<AmenityDetails>? amenitydetails;
  final List<MediaDetails>? mediadetails;

  PropertyDetails({
    this.property,
    this.locationdetails,
    this.amenitydetails,
    this.mediadetails,
  });

  factory PropertyDetails.fromJson(Map<String, dynamic> json) {
    return PropertyDetails(
      property:
          json['property'] != null ? Property.fromJson(json['property']) : null,
      locationdetails: json['locationdetails'] != null
          ? LocationDetails.fromJson(json['locationdetails'])
          : null,
      amenitydetails: json['amenitydetails'] != null
          ? (json['amenitydetails'] as List)
              .map((e) => AmenityDetails.fromJson(e))
              .toList()
          : null,
      mediadetails: json['mediadetails'] != null
          ? (json['mediadetails'] as List)
              .map((e) => MediaDetails.fromJson(e))
              .toList()
          : null,
    );
  }
}

class Property {
  final int id;
  final int user_id;
  final int property_type;
  final String property_name;
  final String? short_name;
  final int bedrooms;
  final int? bathrooms;
  final String size;
  final String facing;
  final int age;
  final int? total_floors;
  final int? floor;
  final String? expected_rent;
  final String? expected_deposit;
  final String? maintenance;
  final String? community;
  final int? availability;
  final int furnishing;
  final int tenants_type;
  final int is_active;
  final String created_at;
  final String updated_at;

  Property({
    required this.id,
    required this.user_id,
    required this.property_type,
    required this.property_name,
    this.short_name,
    required this.bedrooms,
    this.bathrooms,
    required this.size,
    required this.facing,
    required this.age,
    this.total_floors,
    this.floor,
    this.expected_rent,
    this.expected_deposit,
    this.maintenance,
    this.community,
    this.availability,
    required this.furnishing,
    required this.tenants_type,
    required this.is_active,
    required this.created_at,
    required this.updated_at,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id'],
      user_id: json['user_id'],
      property_type: json['property_type'],
      property_name: json['property_name'],
      short_name: json['short_name'],
      bedrooms: json['bedrooms'],
      bathrooms: json['bathrooms'],
      size: json['size'],
      facing: json['facing'],
      age: json['age'],
      total_floors: json['total_floors'],
      floor: json['floor'],
      expected_rent: json['expected_rent'],
      expected_deposit: json['expected_deposit'],
      maintenance: json['maintenance'],
      community: json['community'],
      availability: json['availability'],
      furnishing: json['furnishing'],
      tenants_type: json['tenants_type'],
      is_active: json['is_active'],
      created_at: json['created_at'],
      updated_at: json['updated_at'],
    );
  }
}

class LocationDetails {
  final int id;
  final int property_id;
  final String? buildingname;
  final String address;
  final String? building_name;
  final String street;
  final String area;
  final String pincode;
  final String city;
  final String state;
  final String country;
  final String landmark;
  final String? icon;
  final String created_at;
  final String updated_at;
  final String latitude;
  final String longitude;

  LocationDetails({
    required this.id,
    required this.property_id,
    this.buildingname,
    required this.address,
    this.building_name,
    required this.street,
    required this.area,
    required this.pincode,
    required this.city,
    required this.state,
    required this.country,
    required this.landmark,
    this.icon,
    required this.created_at,
    required this.updated_at,
    required this.latitude,
    required this.longitude,
  });

  factory LocationDetails.fromJson(Map<String, dynamic> json) {
    return LocationDetails(
      id: json['id'],
      property_id: json['property_id'],
      buildingname: json['buildingname'],
      address: json['address'],
      building_name: json['building_name'],
      street: json['street'],
      area: json['area'],
      pincode: json['pincode'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      landmark: json['landmark'],
      icon: json['icon'],
      created_at: json['created_at'],
      updated_at: json['updated_at'],
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }
}

class AmenityDetails {
  final int id;
  final int property_id;
  final int amenity_id;
  final int is_selected;
  final dynamic quantity;
  final dynamic description;
  final int is_active;
  final String created_at;
  final String updated_at;

  AmenityDetails({
    required this.id,
    required this.property_id,
    required this.amenity_id,
    required this.is_selected,
    required this.quantity,
    required this.description,
    required this.is_active,
    required this.created_at,
    required this.updated_at,
  });

  factory AmenityDetails.fromJson(Map<String, dynamic> json) {
    return AmenityDetails(
      id: json['id'],
      property_id: json['property_id'],
      amenity_id: json['amenity_id'],
      is_selected: json['is_selected'],
      quantity: json['quantity'],
      description: json['description'],
      is_active: json['is_active'],
      created_at: json['created_at'],
      updated_at: json['updated_at'],
    );
  }
}

class MediaDetails {
  final int id;
  final int property_id;
  final String? file_name;
  final String file_path;
  final String created_at;
  final String updated_at;

  MediaDetails({
    required this.id,
    required this.property_id,
    this.file_name,
    required this.file_path,
    required this.created_at,
    required this.updated_at,
  });

  factory MediaDetails.fromJson(Map<String, dynamic> json) {
    return MediaDetails(
      id: json['id'],
      property_id: json['property_id'],
      file_name: json['file_name'],
      file_path: json['file_path'],
      created_at: json['created_at'],
      updated_at: json['updated_at'],
    );
  }
}
