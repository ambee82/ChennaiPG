class PropertyFavouriteModal {
  PropertyFavouriteModal({
    // required this.status,
    // required this.statuscode,
    required this.home,
    required this.commercial,
    required this.pg,
    // required this.myFavouriteProperties,
  });

  // final String? status;
  // final int? statuscode;
  final List<MyFavouriteProperty> home;
  final List<MyFavouriteProperty> commercial;
  final List<MyFavouriteProperty> pg;

  // final List<MyFavouriteProperty> myFavouriteProperties;

  factory PropertyFavouriteModal.fromJson(Map<String, dynamic> json) {
    return PropertyFavouriteModal(
      // status: json["status"],
      // statuscode: json["statuscode"],
      home: json["home"] == null
          ? []
          : List<MyFavouriteProperty>.from(
              json["home"]!.map((x) => MyFavouriteProperty.fromJson(x))),
      commercial: json["commercial"] == null
          ? []
          : List<MyFavouriteProperty>.from(
              json["commercial"]!.map((x) => MyFavouriteProperty.fromJson(x))),
      pg: json["PG"] == null
          ? []
          : List<MyFavouriteProperty>.from(
              json["PG"]!.map((x) => MyFavouriteProperty.fromJson(x))),
      // myFavouriteProperties: json["myFavouriteProperties"] == null ? [] : List<MyFavouriteProperty>.from(json["myFavouriteProperties"]!.map((x) => MyFavouriteProperty.fromJson(x))),
    );
  }
}

class MyFavouriteProperty {
  MyFavouriteProperty({
    required this.id,
    required this.userId,
    required this.propertyId,
    required this.createdAt,
    required this.updatedAt,
    required this.isFavorite,
    required this.property,
    required this.location,
    required this.amenities,
    required this.media,
    required this.propertyVerifications,
    required this.shareLink,
  });

  final int? id;
  final int? userId;
  final int? propertyId;
  final DateTime? createdAt;
  final dynamic updatedAt;
  final int? isFavorite;
  final Property? property;
  final Location? location;
  final List<Amenity> amenities;
  final List<Media> media;
  final List<PropertyVerification> propertyVerifications;
  final String? shareLink;

  factory MyFavouriteProperty.fromJson(Map<String, dynamic> json) {
    return MyFavouriteProperty(
      id: json["id"],
      userId: json["user_id"],
      propertyId: json["property_id"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: json["updated_at"],
      isFavorite: json["is_favorite"],
      property:
          json["property"] == null ? null : Property.fromJson(json["property"]),
      location:
          json["location"] == null ? null : Location.fromJson(json["location"]),
      amenities: json["amenities"] == null
          ? []
          : List<Amenity>.from(
              json["amenities"]!.map((x) => Amenity.fromJson(x))),
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
      propertyVerifications: json["property_verifications"] == null
          ? []
          : List<PropertyVerification>.from(json["property_verifications"]!
              .map((x) => PropertyVerification.fromJson(x))),
      shareLink: json["share_link"],
    );
  }
}

class Amenity {
  Amenity({
    required this.id,
    required this.propertyId,
    required this.amenityId,
    required this.isSelected,
    required this.quantity,
    required this.description,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final int? propertyId;
  final int? amenityId;
  final int? isSelected;
  final dynamic quantity;
  final dynamic description;
  final int? isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Amenity.fromJson(Map<String, dynamic> json) {
    return Amenity(
      id: json["id"],
      propertyId: json["property_id"],
      amenityId: json["amenity_id"],
      isSelected: json["is_selected"],
      quantity: json["quantity"],
      description: json["description"],
      isActive: json["is_active"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "property_id": propertyId,
        "amenity_id": amenityId,
        "is_selected": isSelected,
        "quantity": quantity,
        "description": description,
        "is_active": isActive,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}

class Location {
  Location({
    required this.id,
    required this.propertyId,
    required this.buildingname,
    required this.address,
    required this.buildingName,
    required this.street,
    required this.area,
    required this.pincode,
    required this.city,
    required this.state,
    required this.country,
    required this.landmark,
    required this.icon,
    required this.createdAt,
    required this.updatedAt,
    required this.latitude,
    required this.longitude,
  });

  final int? id;
  final int? propertyId;
  final dynamic buildingname;
  final String? address;
  final dynamic buildingName;
  final String? street;
  final String? area;
  final String? pincode;
  final String? city;
  final String? state;
  final String? country;
  final dynamic landmark;
  final dynamic icon;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? latitude;
  final String? longitude;

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json["id"],
      propertyId: json["property_id"],
      buildingname: json["buildingname"],
      address: json["address"],
      buildingName: json["building_name"],
      street: json["street"],
      area: json["area"],
      pincode: json["pincode"],
      city: json["city"],
      state: json["state"],
      country: json["country"],
      landmark: json["landmark"],
      icon: json["icon"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      latitude: json["latitude"],
      longitude: json["longitude"],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "property_id": propertyId,
        "buildingname": buildingname,
        "address": address,
        "building_name": buildingName,
        "street": street,
        "area": area,
        "pincode": pincode,
        "city": city,
        "state": state,
        "country": country,
        "landmark": landmark,
        "icon": icon,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "latitude": latitude,
        "longitude": longitude,
      };
}

class Media {
  Media({
    required this.id,
    required this.propertyId,
    required this.fileName,
    required this.filePath,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final int? propertyId;
  final dynamic fileName;
  final String? filePath;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(
      id: json["id"],
      propertyId: json["property_id"],
      fileName: json["file_name"],
      filePath: json["file_path"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "property_id": propertyId,
        "file_name": fileName,
        "file_path": filePath,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}

class Property {
  Property({
    required this.id,
    required this.userId,
    required this.tenantId,
    required this.propertyType,
    required this.category,
    required this.propertyName,
    required this.shortName,
    required this.description,
    required this.bedrooms,
    required this.bathrooms,
    required this.size,
    required this.facing,
    required this.age,
    required this.totalFloors,
    required this.floor,
    required this.expectedRent,
    required this.expectedDeposit,
    required this.maintenance,
    required this.community,
    required this.availability,
    required this.furnishing,
    required this.tenantsType,
    required this.status,
    required this.isActive,
    required this.isFavorite,
    required this.draftstep,
    required this.reason,
    required this.query,
    required this.createdAt,
    required this.updatedAt,
    required this.idProof,
    required this.disabledPerson,
    required this.subscriptionPlanId,
    required this.rememberProperty,
    required this.bedroom,
    this.preferredgender,
    this.pgrent,
    this.roomcategory,
    this.foodprovided,
    this.pgdeposit,
    this.pgbedrooms,
    this.foodcategory,
    required this.averageRating,
    required this.userCount,
  });

  final int? id;
  final int? userId;
  final int? tenantId;
  final int? propertyType;
  final String? category;
  final String? propertyName;
  final String? shortName;
  final dynamic description;
  final int? bedrooms;
  final dynamic bathrooms;
  final String? size;
  final String? facing;
  final int? age;
  final dynamic totalFloors;
  final dynamic floor;
  final String? expectedRent;
  final String? expectedDeposit;
  final String? maintenance;
  final String? community;
  final int? availability;
  final int? furnishing;
  final int? tenantsType;
  final int? status;
  final int? isActive;
  final int? isFavorite;
  final int? draftstep;
  final dynamic reason;
  final dynamic query;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? idProof;
  final String? disabledPerson;
  final dynamic subscriptionPlanId;
  final String? rememberProperty;
  final Bedroom? bedroom;
  final String? preferredgender;
  final String? pgrent;
  final String? roomcategory;
  final String? foodprovided;
  final String? pgdeposit;
  final String? pgbedrooms;
  final String? foodcategory;
  final String averageRating;
  final int userCount;

  factory Property.fromJson(Map<String, dynamic> json) {
    //final averageRating = json["average_rating"];
    return Property(
      id: json["id"],
      userId: json["user_id"],
      tenantId: json["tenant_id"],
      propertyType: json["property_type"],
      category: json["category"] ?? "",
      propertyName: json["property_name"],
      shortName: json["short_name"],
      description: json["description"],
      bedrooms: json["bedrooms"],
      bathrooms: json["bathrooms"],
      size: json["size"],
      facing: json["facing"],
      age: json["age"],
      totalFloors: json["total_floors"],
      floor: json["floor"],
      expectedRent: json["expected_rent"],
      expectedDeposit: json["expected_deposit"],
      maintenance: json["maintenance"],
      community: json["community"],
      availability: json["availability"],
      furnishing: json["furnishing"],
      tenantsType: json["tenants_type"],
      status: json["status"],
      isActive: json["is_active"],
      isFavorite: json["is_favorite"],
      draftstep: json["draftstep"],
      reason: json["reason"],
      query: json["query"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      idProof: json["id_proof"],
      disabledPerson: json["disabled_person"],
      subscriptionPlanId: json["subscription_plan_id"],
      rememberProperty: json["remember_property"],
      bedroom:
          json["bedroom"] == null ? null : Bedroom.fromJson(json["bedroom"]),
      preferredgender: json["preferred_gender"] ?? "",
      pgrent: json["pg_rent"] ?? "",
      roomcategory: json["room_category"] ?? "",
      foodprovided: json["food_provided"] ?? "",
      pgdeposit: json["pg_deposit"] ?? "",
      pgbedrooms: json["pg_bedrooms"] ?? "",
      foodcategory: json["food_category"] ?? "",
      averageRating: json["overall_rating"]?.toString() ?? "",
      userCount: json["user_count"] ?? 0,
      //averageRating: (averageRating is num) ? averageRating.toDouble() : 0.0,
    );
  }
}

class Bedroom {
  Bedroom({
    required this.id,
    required this.name,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final String? name;
  final int? isActive;
  final dynamic createdAt;
  final dynamic updatedAt;

  factory Bedroom.fromJson(Map<String, dynamic> json) {
    return Bedroom(
      id: json["id"],
      name: json["name"],
      isActive: json["is_active"],
      createdAt: json["created_at"],
      updatedAt: json["updated_at"],
    );
  }
}

class PropertyVerification {
  PropertyVerification({
    required this.status,
    required this.propertyId,
    required this.userId,
    required this.id,
  });

  final int? status;
  final int? propertyId;
  final int? userId;
  final int? id;

  factory PropertyVerification.fromJson(Map<String, dynamic> json) {
    return PropertyVerification(
      status: json["status"] ?? '',
      propertyId: json["property_id"] ?? '',
      userId: json["user_id"] ?? '',
      id: json["id"] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        "status": status,
        "property_id": propertyId,
        "id": id,
        "user_id": userId,
      };
}
