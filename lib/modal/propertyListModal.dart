// class PropertyListModal {
//     PropertyListModal({
//         required this.status,
//         required this.statuscode,
//         required this.message,
//         required this.data,
//     });

//     final String? status;
//     final int? statuscode;
//     final String? message;
//     final List<PropertyListView> data;

//     factory PropertyListModal.fromJson(Map<String, dynamic> json){
//         return PropertyListModal(
//             status: json["status"],
//             statuscode: json["statuscode"],
//             message: json["message"],
//             data: json["data"] == null ? [] : List<PropertyListView>.from(json["data"]!.map((x) => PropertyListView.fromJson(x))),
//         );
//     }

// }

// class PropertyListView {
//     PropertyListView({
//         required this.id,
//         required this.userId,
//         required this.propertyType,
//         required this.category,
//         required this.propertyName,
//         required this.shortName,
//         required this.bedrooms,
//         // required this.bathrooms,
//         required this.size,
//         // required this.facing,
//         // required this.age,
//         // required this.totalFloors,
//         // required this.floor,
//         required this.expectedRent,
//         // required this.expectedDeposit,
//         // required this.maintenance,
//         // required this.community,
//         // required this.availability,
//         // required this.furnishing,
//         // required this.tenantsType,
//         // required this.isActive,
//         required this.isFavorite,
//         // required this.createdAt,
//         // required this.updatedAt,
//         required this.location,
//         required this.media,
//         // required this.amenities,
//     });

//     final int? id;
//     final int? userId;
//     final int? propertyType;
//     final String? category;
//     final String? propertyName;
//     final String? shortName;
//     final int? bedrooms;
//     // final int? bathrooms;
//     final String? size;
//     // final String? facing;
//     // final int? age;
//     // final int? totalFloors;
//     // final int? floor;
//     final String? expectedRent;
//     // final String? expectedDeposit;
//     // final String? maintenance;
//     // final String? community;
//     // final int? availability;
//     // final int? furnishing;
//     // final int? tenantsType;
//     // final int? isActive;
//     final int? isFavorite;
//     // final DateTime? createdAt;
//     // final DateTime? updatedAt;
//     final Location location;
//     final List<Media> media;
//     // final List<Amenity> amenities;

//     factory PropertyListView.fromJson(Map<String, dynamic> json){
//         return PropertyListView(
//             id: json["id"],
//             userId: json["user_id"],
//             propertyType: json["property_type"] ,
//             category: json["category"],
//             propertyName: json["property_name"],
//             shortName: json["short_name"] ?? "",
//             bedrooms: json["bedrooms"],
//             // bathrooms: json["bathrooms"],
//             size: json["size"]??"",
//             // facing: json["facing"],
//             // age: json["age"],
//             // totalFloors: json["total_floors"],
//             // floor: json["floor"],
//             expectedRent: json["expected_rent"] ?? "",
//             // expectedDeposit: json["expected_deposit"],
//             // maintenance: json["maintenance"],
//             // community: json["community"],
//             // availability: json["availability"],
//             // furnishing: json["furnishing"],
//             // tenantsType: json["tenants_type"],
//             // isActive: json["is_active"],
//             isFavorite: json["is_favorite"],
//             // createdAt: DateTime.tryParse(json["created_at"] ?? ""),
//             // updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
//             location:  Location.fromJson(json["location"]),
//             media: json["media"] == null ? [] : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
//             // amenities: json["amenities"] == null ? [] : List<Amenity>.from(json["amenities"]!.map((x) => Amenity.fromJson(x))),
//         );
//     }

// }

// class Amenity {
//     Amenity({
//         required this.id,
//         required this.propertyId,
//         required this.amenityId,
//         required this.isSelected,
//         required this.quantity,
//         required this.description,
//         required this.isActive,
//         required this.createdAt,
//         required this.updatedAt,
//     });

//     final int? id;
//     final int? propertyId;
//     final int? amenityId;
//     final int? isSelected;
//     final dynamic quantity;
//     final dynamic description;
//     final int? isActive;
//     final DateTime? createdAt;
//     final DateTime? updatedAt;

//     factory Amenity.fromJson(Map<String, dynamic> json){
//         return Amenity(
//             id: json["id"],
//             propertyId: json["property_id"],
//             amenityId: json["amenity_id"],
//             isSelected: json["is_selected"],
//             quantity: json["quantity"],
//             description: json["description"],
//             isActive: json["is_active"],
//             createdAt: DateTime.tryParse(json["created_at"] ?? ""),
//             updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
//         );
//     }

// }

// class Location {
//     Location({
//         required this.id,
//         required this.propertyId,
//         // required this.buildingname,
//         required this.address,
//         // required this.buildingName,
//         required this.street,
//         required this.area,
//         required this.pincode,
//         required this.city,
//         required this.state,
//         required this.country,
//         required this.landmark,
//         // required this.icon,
//         // required this.createdAt,
//         // required this.updatedAt,
//         required this.latitude,
//         required this.longitude,
//     });

//     final int? id;
//     final int? propertyId;
//     // final String? buildingname;
//     final String address;
//     // final String? buildingName;
//     final String? street;
//     final String? area;
//     final String? pincode;
//     final String? city;
//     final String? state;
//     final String? country;
//     final String? landmark;
//     // final dynamic icon;
//     // final DateTime? createdAt;
//     // final DateTime? updatedAt;
//     final String? latitude;
//     final String? longitude;

//     factory Location.fromJson(Map<String, dynamic> json){
//         return Location(
//             id: json["id"],
//             propertyId: json["property_id"],
//             // buildingname: json["buildingname"],
//             address: json["address"] ?? "",
//             // buildingName: json["building_name"],
//             street: json["street"] ?? "",
//             area: json["area"] ?? "",
//             pincode: json["pincode"] ?? "",
//             city: json["city"] ?? "",
//             state: json["state"] ?? "",
//             country: json["country"] ?? "",
//             landmark: json["landmark"] ?? "",
//             // icon: json["icon"],
//             // createdAt: DateTime.tryParse(json["created_at"] ?? ""),
//             // updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
//             latitude: json["latitude"],
//             longitude: json["longitude"],
//         );
//     }

// }

// class Media {
//     Media({
//         required this.id,
//         required this.propertyId,
//         required this.fileName,
//         required this.filePath,
//         required this.createdAt,
//         required this.updatedAt,
//     });

//     final int? id;
//     final int? propertyId;
//     final dynamic fileName;
//     final String? filePath;
//     final DateTime? createdAt;
//     final DateTime? updatedAt;

//     factory Media.fromJson(Map<String, dynamic> json){
//         return Media(
//             id: json["id"],
//             propertyId: json["property_id"],
//             fileName: json["file_name"],
//             filePath: json["file_path"],
//             createdAt: DateTime.tryParse(json["created_at"] ?? ""),
//             updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
//         );
//     }

// }
class PropertyListModal {
  PropertyListModal({
    required this.status,
    required this.statuscode,
    required this.message,
    required this.data,
    required this.homesuggestion,
    required this.commercialsuggestion,
    required this.pgsuggestion,
  });

  final String? status;
  final int? statuscode;
  final String? message;
  final List<PropertyListView> data;
  final bool? homesuggestion;
  final bool? commercialsuggestion;
  final bool? pgsuggestion;

  factory PropertyListModal.fromJson(Map<String, dynamic> json) {
    return PropertyListModal(
      status: json["status"],
      statuscode: json["statuscode"],
      message: json["message"],
      data: json["data"] == null
          ? []
          : List<PropertyListView>.from(
              json["data"]!.map((x) => PropertyListView.fromJson(x))),
      homesuggestion: json["homesuggestion"] ?? false,
      commercialsuggestion: json["commercialsuggestion"] ?? false,
      pgsuggestion: json["pgsuggestion"] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        "status": status,
        "statuscode": statuscode,
        "message": message,
        "data": data.map((x) => x.toJson()).toList(),
      };
}

class PropertyListView {
  PropertyListView({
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
    required this.isActive,
    required this.verificationStatus,
    required this.isFavorite,
    required this.createdAt,
    required this.updatedAt,
    required this.location,
    required this.media,
    required this.amenities,
    required this.propertyVerifications,
    required this.overallrating,
    required this.userCount,
    this.preferredGender,
    this.pgRent,
    this.roomCategory,
    this.foodProvided,
    this.pgDeposit,
    this.pgBedrooms,
    this.shareLink,
    this.bathroom,
    this.bills,
    this.guestAllowed,
  });

  final int? id;
  final int? userId;
  final dynamic tenantId;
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
  final dynamic community;
  final int? availability;
  final int? furnishing;
  final int? tenantsType;
  final int? isActive;
  final int? verificationStatus;
  int? isFavorite;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? overallrating;
  final int? userCount;
  final Location? location;
  final List<Media> media;
  final List<Amenity> amenities;
  final List<PropertyVerification> propertyVerifications;
  final String? preferredGender;
  final List<String>? pgRent;
  final List<String>? roomCategory;
  final List<String>? foodProvided;
  final List<String>? pgDeposit;
  final String? pgBedrooms;
  final String? shareLink;
  final String? bathroom;
  final String? bills;
  final int? guestAllowed;

  PropertyListView copyWith({
    int? id,
    int? userId,
    dynamic tenantId,
    int? propertyType,
    String? category,
    String? propertyName,
    String? shortName,
    dynamic description,
    int? bedrooms,
    dynamic bathrooms,
    String? size,
    String? facing,
    int? age,
    dynamic totalFloors,
    dynamic floor,
    String? expectedRent,
    String? expectedDeposit,
    String? maintenance,
    dynamic community,
    int? availability,
    int? furnishing,
    int? tenantsType,
    int? isActive,
    int? verificationStatus,
    int? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? overallrating,
    int? userCount,
    Location? location,
    List<Media>? media,
    List<Amenity>? amenities,
    List<PropertyVerification>? propertyVerifications,
    String? preferredGender,
    List<String>? pgRent,
    List<String>? roomCategory,
    List<String>? foodProvided,
    List<String>? pgDeposit,
    String? pgBedrooms,
    String? shareLink,
    String? bathroom,
    String? bills,
    int? guestAllowed,
  }) {
    return PropertyListView(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      tenantId: tenantId ?? this.tenantId,
      propertyType: propertyType ?? this.propertyType,
      category: category ?? this.category,
      propertyName: propertyName ?? this.propertyName,
      shortName: shortName ?? this.shortName,
      description: description ?? this.description,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      size: size ?? this.size,
      facing: facing ?? this.facing,
      age: age ?? this.age,
      totalFloors: totalFloors ?? this.totalFloors,
      floor: floor ?? this.floor,
      expectedRent: expectedRent ?? this.expectedRent,
      expectedDeposit: expectedDeposit ?? this.expectedDeposit,
      maintenance: maintenance ?? this.maintenance,
      community: community ?? this.community,
      availability: availability ?? this.availability,
      furnishing: furnishing ?? this.furnishing,
      tenantsType: tenantsType ?? this.tenantsType,
      isActive: isActive ?? this.isActive,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      overallrating: overallrating ?? this.overallrating,
      userCount: userCount ?? this.userCount,
      location: location ?? this.location,
      media: media ?? this.media,
      amenities: amenities ?? this.amenities,
      propertyVerifications:
          propertyVerifications ?? this.propertyVerifications,
      preferredGender: preferredGender ?? this.preferredGender,
      pgRent: pgRent ?? this.pgRent,
      roomCategory: roomCategory ?? this.roomCategory,
      foodProvided: foodProvided ?? this.foodProvided,
      pgDeposit: pgDeposit ?? this.pgDeposit,
      pgBedrooms: pgBedrooms ?? this.pgBedrooms,
      shareLink: shareLink ?? this.shareLink,
      bathroom: bathroom ?? this.bathroom,
      bills: bills ?? this.bills,
      guestAllowed: guestAllowed ?? this.guestAllowed,
    );
  }

  factory PropertyListView.fromJson(Map<String, dynamic> json) {
    return PropertyListView(
      id: json["id"],
      userId: json["user_id"],
      tenantId: json["tenant_id"],
      propertyType: json["property_type"],
      category: json["category"],
      propertyName: json["property_name"],
      shortName: json["short_name"],
      description: json["description"],
      bedrooms: json["bedrooms"] ?? 0,
      bathrooms: json["bathrooms"],
      size: json["size"],
      facing: json["facing"],
      age: json["age"],
      totalFloors: json["total_floors"],
      floor: json["floor"],
      expectedRent: json["expected_rent"] ?? "",
      expectedDeposit: json["expected_deposit"],
      maintenance: json["maintenance"],
      community: json["community"],
      availability: json["availability"],
      furnishing: json["furnishing"],
      tenantsType: json["tenants_type"],
      isActive: json["is_active"],
      verificationStatus: json["verificationStatus"] ?? 0,
      isFavorite: json["is_favorite"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      location:
          json["location"] == null ? null : Location.fromJson(json["location"]),

      media: json["media"] == null || json["media"] is! List
          ? <Media>[]
          : (json["media"] as List)
              .map((x) => Media.fromJson(x as Map<String, dynamic>))
              .toList(),

      amenities: json["amenities"] == null || json["amenities"] is! List
          ? <Amenity>[]
          : (json["amenities"] as List)
              .map((x) => Amenity.fromJson(x as Map<String, dynamic>))
              .toList(),

      propertyVerifications: json["property_verifications"] == null ||
              json["property_verifications"] is! List
          ? <PropertyVerification>[]
          : (json["property_verifications"] as List)
              .map((x) =>
                  PropertyVerification.fromJson(x as Map<String, dynamic>))
              .toList(),

      overallrating: json["overall_rating"] ?? "",
      userCount: json["user_count"] ?? 0,
      preferredGender: json["preferred_gender"],

      pgRent: parseStringOrList(json["pg_rent"]),
      roomCategory: parseStringOrList(json["room_category"]),
      foodProvided: parseStringOrList(json["food_provided"]),
      pgDeposit: parseStringOrList(json["pg_deposit"]),

      pgBedrooms: json["pg_bedrooms"] ?? "",
      shareLink: json["share_link"],
      bathroom: json["bathroom"],
      bills: json["bills"],
      guestAllowed: json["guestAllowed"],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "tenant_id": tenantId,
        "property_type": propertyType,
        "category": category,
        "property_name": propertyName,
        "short_name": shortName,
        "description": description,
        "bedrooms": bedrooms,
        "bathrooms": bathrooms,
        "size": size,
        "facing": facing,
        "age": age,
        "total_floors": totalFloors,
        "floor": floor,
        "expected_rent": expectedRent,
        "expected_deposit": expectedDeposit,
        "maintenance": maintenance,
        "community": community,
        "availability": availability,
        "furnishing": furnishing,
        "tenants_type": tenantsType,
        "is_active": isActive,
        "verificationStatus": verificationStatus,
        "is_favorite": isFavorite,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "location": location?.toJson(),
        "media": media.map((x) => x.toJson()).toList(),
        "amenities": amenities.map((x) => x.toJson()).toList(),
        "property_verifications":
            propertyVerifications.map((x) => x.toJson()).toList(),
        "share_link": shareLink ?? '',
      };
}

List<String> parseStringOrList(dynamic value) {
  if (value == null) return <String>[];

  if (value is String) {
    if (value.trim().isEmpty) return <String>[];
    return value
        .split(",")
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  if (value is List) {
    return value
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  return [value.toString().trim()].where((e) => e.isNotEmpty).toList();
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
  final String? landmark;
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

class PropertyVerification {
  PropertyVerification(
      {required this.status,
      required this.propertyId,
      required this.id,
      required this.roomcategory});

  final int? status;
  final int? propertyId;
  final int? id;
  final List<String>? roomcategory;

  factory PropertyVerification.fromJson(Map<String, dynamic> json) {
    return PropertyVerification(
      status: json["status"],
      propertyId: json["property_id"],
      id: json["id"],
      roomcategory: parseStringOrList(json["room_category"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "status": status,
        "property_id": propertyId,
        "id": id,
        "room_category": roomcategory
      };
}
