import 'package:who_we/modal/propertyListModal.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';

class PropertyDetail {
  final int id;
  final int userId;
  PropertyType? propertyType;
  final String category;
  final String propertyName;
  final String? shortName;
  final int? bedrooms;
  final String? description;
  final int? bathrooms;
  final String? size;
  final String? facing;
  final int age;
  final String? expectedRent;
  final String? expectedDeposit;
  final String? maintenance;
  final String? community;
  final int? availability;
  final int? furnishing;
  final int? tenantsType;
  final int? isActive;
  final int? isFavorite;
  final String? createdAt;
  final String? updatedAt;
  final String overallRating;
  final int status;
  final List<OverviewItem> overview;
  final User? user;
  final Bedroom? bedroom;
  final PropertyAge propertyAge;
  final String? isProof;
  final TenantType? tenantType;
  final Availability? availabilities;
  final Location location;
  final String disabled_person;
  final List<Media> media;
  final List<Image360> image360;
  final List<PhysicallyChallengedImage> physically_challenged_images;
  final List<PropertyVerification> propertyVerifications;
  final List<Review> reviews;
  final List<Ratings> ratings;
  final List<QrImage> qrImageList;
  final List<Enrolling> enrollmentList;
  final List<Amenity>? selectedamenities;

  final String? preferredGender;
  final Limit? limit;
  final List<String>? roomCategory;
  final List<String>? pgRent;
  final List<String>? foodProvided;
  final List<String>? pgDeposit;
  final List<Amenity> amenities;
  final String? foodCategory;
  final String? pgbedrooms;
  final VerificationLimit? verificationLimit;
  final List<Availabilities> propertyInfo;
  final List<List<Availabilities>> propertyAmenity;
  final bool allowEnrollment;
  final String? allowEnrollmentReason;
  final String? shareLink;
  final List<String> bathroomTypes;
  final List<String> bills;
  final int? guestAllowed;

  PropertyDetail(
      {required this.id,
      required this.userId,
      // required this.tenantId,
      this.propertyType,
      required this.category,
      required this.propertyName,
      this.shortName,
      this.bedrooms,
      required this.description,
      this.bathrooms,
      this.size,
      this.facing,
      required this.age,
      // this.totalFloors,
      // this.floor,
      this.expectedRent,
      this.expectedDeposit,
      this.maintenance,
      this.community,
      this.availability,
      this.furnishing,
      this.tenantsType,
      this.isActive,
      required this.isFavorite,
      this.createdAt,
      this.updatedAt,
      required this.disabled_person,
      required this.overallRating,
      required this.overview,
      this.limit,
      required this.user,
      this.bedroom,
      required this.propertyAge,
      // required this.furnish,
      this.tenantType,
      this.availabilities,
      required this.location,
      // required this.amenities,
      required this.media,
      required this.image360,
      required this.physically_challenged_images,
      required this.propertyVerifications,
      required this.reviews,
      required this.qrImageList,
      required this.status,
      required this.enrollmentList,
      this.isProof,
      this.selectedamenities,
      this.preferredGender,
      this.roomCategory,
      this.pgRent,
      this.foodProvided,
      this.pgDeposit,
      required this.amenities,
      this.foodCategory,
      this.pgbedrooms,
      this.bathroomTypes = const [],
      this.bills = const [],
      this.ratings = const [],
      this.guestAllowed,
      required this.verificationLimit,
      required this.propertyInfo,
      required this.propertyAmenity,
      required this.allowEnrollment,
      required this.allowEnrollmentReason,
      required this.shareLink});

  PropertyDetail copyWith({
    int? id,
    int? userId,
    PropertyType? propertyType,
    String? category,
    String? propertyName,
    String? shortName,
    int? bedrooms,
    String? description,
    int? bathrooms,
    String? size,
    String? facing,
    int? age,
    String? expectedRent,
    String? expectedDeposit,
    String? maintenance,
    String? community,
    int? availability,
    int? furnishing,
    int? tenantsType,
    int? isActive,
    int? isFavorite,
    String? createdAt,
    String? updatedAt,
    String? overallRating,
    int? status,
    List<OverviewItem>? overview,
    User? user,
    Bedroom? bedroom,
    PropertyAge? propertyAge,
    String? isProof,
    TenantType? tenantType,
    Availability? availabilities,
    Location? location,
    String? disabled_person,
    List<Media>? media,
    List<Image360>? image360,
    List<PhysicallyChallengedImage>? physically_challenged_images,
    List<PropertyVerification>? propertyVerifications,
    List<Review>? reviews,
    List<QrImage>? qrImageList,
    List<Enrolling>? enrollmentList,
    List<Amenity>? selectedamenities,
    String? preferredGender,
    Limit? limit,
    List<String>? roomCategory,
    List<String>? pgRent,
    List<String>? foodProvided,
    List<String>? pgDeposit,
    List<Amenity>? amenities,
    String? foodCategory,
    String? pgbedrooms,
    VerificationLimit? verificationLimit,
    List<Availabilities>? propertyInfo,
    List<List<Availabilities>>? propertyAmenity,
    bool? allowEnrollment,
    String? allowEnrollmentReason,
    String? shareLink,
    List<String>? bathroomTypes,
    List<String>? bills,
    int? guestAllowed,
    List<Ratings>? ratings,
  }) {
    return PropertyDetail(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      propertyType: propertyType ?? this.propertyType,
      category: category ?? this.category,
      propertyName: propertyName ?? this.propertyName,
      shortName: shortName ?? this.shortName,
      bedrooms: bedrooms ?? this.bedrooms,
      description: description ?? this.description,
      bathrooms: bathrooms ?? this.bathrooms,
      size: size ?? this.size,
      facing: facing ?? this.facing,
      age: age ?? this.age,
      expectedRent: expectedRent ?? this.expectedRent,
      expectedDeposit: expectedDeposit ?? this.expectedDeposit,
      maintenance: maintenance ?? this.maintenance,
      community: community ?? this.community,
      availability: availability ?? this.availability,
      furnishing: furnishing ?? this.furnishing,
      tenantsType: tenantsType ?? this.tenantsType,
      isActive: isActive ?? this.isActive,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      overallRating: overallRating ?? this.overallRating,
      status: status ?? this.status,
      overview: overview ?? this.overview,
      user: user ?? this.user,
      bedroom: bedroom ?? this.bedroom,
      propertyAge: propertyAge ?? this.propertyAge,
      isProof: isProof ?? this.isProof,
      tenantType: tenantType ?? this.tenantType,
      availabilities: availabilities ?? this.availabilities,
      location: location ?? this.location,
      disabled_person: disabled_person ?? this.disabled_person,
      media: media ?? this.media,
      image360: image360 ?? this.image360,
      physically_challenged_images:
          physically_challenged_images ?? this.physically_challenged_images,
      propertyVerifications:
          propertyVerifications ?? this.propertyVerifications,
      reviews: reviews ?? this.reviews,
      qrImageList: qrImageList ?? this.qrImageList,
      enrollmentList: enrollmentList ?? this.enrollmentList,
      selectedamenities: selectedamenities ?? this.selectedamenities,
      preferredGender: preferredGender ?? this.preferredGender,
      limit: limit ?? this.limit,
      roomCategory: roomCategory ?? this.roomCategory,
      pgRent: pgRent ?? this.pgRent,
      foodProvided: foodProvided ?? this.foodProvided,
      pgDeposit: pgDeposit ?? this.pgDeposit,
      amenities: amenities ?? this.amenities,
      foodCategory: foodCategory ?? this.foodCategory,
      pgbedrooms: pgbedrooms ?? this.pgbedrooms,
      verificationLimit: verificationLimit ?? this.verificationLimit,
      propertyInfo: propertyInfo ?? this.propertyInfo,
      propertyAmenity: propertyAmenity ?? this.propertyAmenity,
      allowEnrollment: allowEnrollment ?? this.allowEnrollment,
      allowEnrollmentReason:
          allowEnrollmentReason ?? this.allowEnrollmentReason,
      shareLink: shareLink ?? this.shareLink,
      bathroomTypes: bathroomTypes ?? this.bathroomTypes,
      bills: bills ?? this.bills,
      guestAllowed: guestAllowed ?? this.guestAllowed,
      ratings: ratings ?? this.ratings,
    );
  }

  factory PropertyDetail.fromJson(Map<String, dynamic> json) {
    print("Received JSON: $json");
    List<OverviewItem> overviewItems = [];
    if (json['overview'] != null) {
      json['overview'].forEach((item) {
        if (item is List) {
          overviewItems.addAll(
              item.map((subItem) => OverviewItem.fromJson(subItem)).toList());
        } else {
          overviewItems.add(OverviewItem.fromJson(item));
        }
      });
    }

    return PropertyDetail(
      propertyInfo: json["propertyInfo"] == null
          ? []
          : List<Availabilities>.from(
              json["propertyInfo"]!.map((x) => Availabilities.fromJson(x))),
      propertyAmenity: json["propertyAmenity"] == null
          ? []
          : (json["propertyAmenity"] as List)
              .map<List<Availabilities>>((inner) {
              if (inner is List) {
                return inner
                    .map<Availabilities>(
                        (item) => Availabilities.fromJson(item))
                    .toList();
              } else if (inner is Map<String, dynamic>) {
                // Fallback: treat as a single-level list
                return [Availabilities.fromJson(inner)];
              } else {
                return [];
              }
            }).toList(),

      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      propertyType: json['property_type'] != null
          ? PropertyType.fromJson(json['property_type'])
          : null,
      category: json['category'] ?? "",
      propertyName: json['property_name'] ?? "",
      shortName: json['short_name'] ?? "ShortName",
      bedrooms: json['bedrooms'] != null ? json['bedrooms'] : 0,
      bathrooms: json['bathrooms'] != null ? json['bathrooms'] : 0,
      size: json['size'] != null ? json['size'] : "",
      facing: json['facing'] != null ? json['facing'] : '',
      age: json['age'] ?? 0,
      status: json['status'] ?? -1,
      // totalFloors: json['total_floors'],
      // floor: json['floor'],
      expectedRent: json['expected_rent'] != null ? json['expected_rent'] : '',
      expectedDeposit:
          json['expected_deposit'] != null ? json['expected_deposit'] : '',
      maintenance: json['maintenance'] != null ? json['maintenance'] : '',
      community: json['community'] != null ? json['community'] : '',
      availability: json['availability'] != null ? json['availability'] : 0,
      disabled_person: json['disabled_person'] == "true" ? "true" : "false",
      furnishing: json['furnishing'] != null ? json['furnishing'] : 0,
      tenantsType: json['tenants_type'] != null ? json['tenants_type'] : 0,
      // isActive: json['is_active'] ?? 0,
      createdAt: json['created_at'] != null ? json['created_at'] : '',
      updatedAt: json['updated_at'] != null ? json['updated_at'] : '',
      isProof: json["id_proof"] ?? "",
      overview: overviewItems,
      limit: json["limit"] == null ? null : Limit.fromJson(json["limit"]),
      selectedamenities: json["selectedamenities"] == null
          ? []
          : List<Amenity>.from(
              json["selectedamenities"]!.map((x) => Amenity.fromJson(x))),
      user: json["user"] == null
          ? User(id: 0, mobileNo: "", email: '', name: '', profileimages: '')
          : User.fromJson(json["user"]),
      bedroom:
          json['bedroom'] != null ? Bedroom.fromJson(json['bedroom']) : null,
      propertyAge: json['property_age'] != null
          ? PropertyAge.fromJson(json['property_age'])
          : PropertyAge(
              id: 0, name: "", icon: "", createdAt: "", updatedAt: ""),
      // furnish: Furnish.fromJson(json['furnish']),
      tenantType: json['tenant_type'] != null
          ? TenantType.fromJson(json['tenant_type'])
          : null,
      availabilities: json['availabilities'] != null
          ? Availability.fromJson(json['availabilities'])
          : null,
      location: Location.fromJson(json['location']),
      // amenities: List<Amenity>.from(json['amenities'].map((x) => Amenity.fromJson(x))),
      media: List<Media>.from(json['media'].map((x) => Media.fromJson(x))),
      reviews:
          List<Review>.from(json['reviews'].map((x) => Review.fromJson(x))),
      ratings: json['ratings'] == null
          ? []
          : List<Ratings>.from(json['ratings'].map((x) => Ratings.fromJson(x))),
      image360: List<Image360>.from(
          json['image360'].map((x) => Image360.fromJson(x))),
      physically_challenged_images: List<PhysicallyChallengedImage>.from(
          json['addpropertyimage']
              .map((x) => PhysicallyChallengedImage.fromJson(x))),
      description: json['description'] ?? "",
      overallRating: json["overall_rating"].toString(),
      propertyVerifications: json["property_verifications"] == null
          ? []
          : List<PropertyVerification>.from(json["property_verifications"]!
              .map((x) => PropertyVerification.fromJson(x))),
      qrImageList: json["qrimage"] == null
          ? []
          : List<QrImage>.from(
              json["qrimage"]!.map((x) => QrImage.fromJson(x))),
      enrollmentList: List<Enrolling>.from(
          json["enrollment"]!.map((x) => Enrolling.fromJson(x))),
      isFavorite: json["is_favorite"] ?? 0,
      preferredGender: json["preferred_gender"] ?? "",
      roomCategory: json["room_category"] == null
          ? []
          : List<String>.from(json["room_category"]!.map((x) => x)),
      pgRent: json["pg_rent"] == null
          ? []
          : List<String>.from(json["pg_rent"]!.map((x) => x)),
      foodProvided: json["food_provided"] == null
          ? []
          : List<String>.from(json["food_provided"]!.map((x) => x)),
      pgDeposit: json["pg_deposit"] == null
          ? []
          : List<String>.from(json["pg_deposit"]!.map((x) => x)),
      amenities: json["amenities"] == null
          ? []
          : List<Amenity>.from(
              json["amenities"]!.map((x) => Amenity.fromJson(x))),
      foodCategory: json["food_category"] ?? "",
      pgbedrooms: json["pg_bedrooms"] ?? "",
      verificationLimit: json['verification_limit'] != null
          ? VerificationLimit.fromJson(json['verification_limit'])
          : null,
      allowEnrollment: json['allow_enrollment'] ?? true,
      allowEnrollmentReason: json['allow_enrollment_message'] ?? "",
      shareLink: json['share_link'] ?? "",
      bathroomTypes: json['bathroom'] == null
          ? []
          : json['bathroom'].toString().split(','),
      bills: json['bills'] == null ? [] : json['bills'].toString().split(','),
      guestAllowed: json['guestAllowed'],
    );
  }
}

class Limit {
  Limit({
    required this.limitReached,
    required this.reason,
    // required this.totalAllowed,
    // required this.currentUsed,
    // required this.isFreePlan,
    // required this.remaining,
  });

  final bool? limitReached;
  final String reason;

  // final int? totalAllowed;
  // final int? currentUsed;
  // final bool? isFreePlan;
  // final int? remaining;

  factory Limit.fromJson(Map<String, dynamic> json) {
    return Limit(
      limitReached: json["limit_reached"] ?? false,
      reason: json["reason"].toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
        "limit_reached": limitReached,
        "reason": reason,
        // "total_allowed": totalAllowed,
        // "current_used": currentUsed,
        // "is_free_plan": isFreePlan,
        // "remaining": remaining,
      };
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
    required this.amenity,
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
  final AmenityDetails? amenity;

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
      amenity: json["amenity"] == null
          ? null
          : AmenityDetails.fromJson(json["amenity"]),
    );
  }
}

class User {
  User(
      {required this.id,
      required this.mobileNo,
      required this.email,
      required this.name,
      required this.profileimages});

  final int? id;
  final String? mobileNo;
  final String? email;
  final String? name;
  final String? profileimages;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json["id"] ?? 0,
      mobileNo: json["mobile_no"] ?? "",
      email: json["email"] ?? "",
      name: '${json["first_name"] ?? ""} ${json["last_name"] ?? ""}',
      profileimages: json["profile_images"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "mobile_no": mobileNo,
      };
}

class Review {
  final int id;
  final double rating;
  final String reviews;
  final String createdAt;
  final String updatedAt;
  final Tenant tenant;

  Review({
    required this.id,
    required this.rating,
    required this.reviews,
    required this.createdAt,
    required this.updatedAt,
    required this.tenant,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviews: json['review'] ?? "",
      createdAt: json['created_at'] ?? "",
      updatedAt: json['updated_at'] ?? "",
      tenant: Tenant.fromJson(json['tenant']),
    );
  }
}

class Ratings {
  final int id;
  final double rating;
  final double cleanliness;
  final double food;
  final double safety;
  final double amenities;
  final double owners_behaviour;
  final String reviews;
  final String createdAt;
  final String updatedAt;
  final Tenant tenant;

  Ratings({
    required this.id,
    required this.rating,
    required this.cleanliness,
    required this.food,
    required this.safety,
    required this.amenities,
    required this.owners_behaviour,
    required this.reviews,
    required this.createdAt,
    required this.updatedAt,
    required this.tenant,
  });

  factory Ratings.fromJson(Map<String, dynamic> json) {
    return Ratings(
      id: json['id'] ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      cleanliness: (json['cleanliness'] as num?)?.toDouble() ?? 0.0,
      food: (json['food'] as num?)?.toDouble() ?? 0.0,
      safety: (json['safety'] as num?)?.toDouble() ?? 0.0,
      amenities: (json['amenities'] as num?)?.toDouble() ?? 0.0,
      owners_behaviour: (json['owners_behaviour'] as num?)?.toDouble() ?? 0.0,
      reviews: json['reviews'] ?? "",
      createdAt: json['created_at'] ?? "",
      updatedAt: json['updated_at'] ?? "",
      tenant: Tenant.fromJson(json['tenant']),
    );
  }
}

class Tenant {
  Tenant({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.profile_images,
  });

  final int? id;
  final String? firstName;
  final String? lastName;

  final String? profile_images;

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        profile_images: json["profile_images"]);
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
      };
}

class PropertyType {
  final int id;
  final String type;
  final int isActive;
  final String createdAt;
  final String updatedAt;

  PropertyType({
    required this.id,
    required this.type,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PropertyType.fromJson(Map<String, dynamic>? json) {
    return PropertyType(
      id: json!['id'] ?? 0,
      type: json['type'] ?? "",
      isActive: json['is_active'] ?? 0,
      createdAt: json['created_at'] ?? "",
      updatedAt: json['updated_at'] ?? "",
    );
  }
}

class OverviewItem {
  final int id;
  final String name;
  final String? description;
  final String? icon;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;

  OverviewItem({
    required this.id,
    required this.name,
    this.description,
    required this.icon,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory OverviewItem.fromJson(Map<String, dynamic> json) {
    return OverviewItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? "",
      description: json['description'] ?? "",
      icon: json['icon'] ?? "",
      isActive: json['is_active'] == 1,
      createdAt: json['created_at'] ?? "",
      updatedAt: json['updated_at'] ?? "",
    );
  }
}

class Bedroom {
  final int id;
  final String name;
  final int isActive;
  final String? createdAt;
  final String? updatedAt;

  Bedroom({
    required this.id,
    required this.name,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory Bedroom.fromJson(Map<String, dynamic> json) {
    return Bedroom(
      id: json['id'],
      name: json['name'] ?? "",
      isActive: json['is_active'] ?? 0,
      createdAt: json['created_at'] ?? " ",
      updatedAt: json['updated_at'] ?? "",
    );
  }
}

class PropertyAge {
  final int id;
  final String name;
  final String icon;
  final String createdAt;
  final String updatedAt;

  PropertyAge({
    required this.id,
    required this.name,
    required this.icon,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PropertyAge.fromJson(Map<String, dynamic> json) {
    return PropertyAge(
      id: json['id'] ?? 0,
      name: json['name'] ?? "",
      icon: json['icon'] ?? "",
      createdAt: json['created_at'] ?? "",
      updatedAt: json['updated_at'] ?? "",
    );
  }
}

class Furnish {
  final int id;
  final String name;
  final String icon;
  final int isActive;
  final String? createdAt;
  final String? updatedAt;

  Furnish({
    required this.id,
    required this.name,
    required this.icon,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory Furnish.fromJson(Map<String, dynamic> json) {
    return Furnish(
      id: json['id'] ?? 0,
      name: json['name'] ?? "",
      icon: json['icon'] ?? "",
      isActive: json['is_active'] ?? 0,
      createdAt: json['created_at'] ?? "",
      updatedAt: json['updated_at'] ?? "",
    );
  }
}

class TenantType {
  final int id;
  final String name;
  final String createdAt;
  final String updatedAt;

  TenantType({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TenantType.fromJson(Map<String, dynamic> json) {
    return TenantType(
      id: json['id'] ?? 0,
      name: json['name'] ?? "",
      createdAt: json['created_at'] ?? "",
      updatedAt: json['updated_at'] ?? "",
    );
  }
}

class Availability {
  final int id;
  final String name;
  final String icon;
  final String createdAt;
  final String updatedAt;

  Availability({
    required this.id,
    required this.name,
    required this.icon,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Availability.fromJson(Map<String, dynamic> json) {
    return Availability(
      id: json['id'] ?? 0,
      name: json['name'] ?? "",
      icon: json['icon'] ?? "",
      createdAt: json['created_at'] ?? "",
      updatedAt: json['updated_at'] ?? "",
    );
  }
}

class Location {
  final int id;
  final int propertyId;
  final String? buildingName;
  final String address;
  final String? street;
  final String? area;
  final String? pincode;
  final String? city;
  final String? state;
  final String? country;
  final String? landmark;
  final String? icon;
  final String createdAt;
  final String updatedAt;
  final String latitude;
  final String longitude;

  Location({
    required this.id,
    required this.propertyId,
    this.buildingName,
    required this.address,
    this.street,
    this.area,
    this.pincode,
    this.city,
    this.state,
    this.country,
    this.landmark,
    this.icon,
    required this.createdAt,
    required this.updatedAt,
    required this.latitude,
    required this.longitude,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json['id'] ?? 0,
      propertyId: json['property_id'] ?? 0,
      buildingName: json['buildingname'] ?? "",
      address: json['address'] ?? "",
      street: json['street'] ?? "",
      area: json['area'] ?? "",
      pincode: json['pincode'] ?? "",
      city: json['city'] ?? "",
      state: json['state'] ?? "",
      country: json['country'] ?? "",
      landmark: json['landmark'] ?? "",
      icon: json['icon'] ?? "",
      createdAt: json['created_at'] ?? "",
      updatedAt: json['updated_at'] ?? "",
      latitude: json['latitude'] ?? "",
      longitude: json['longitude'] ?? "",
    );
  }
}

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

class AmenityDetails {
  final int id;
  final String name;
  final String description;
  final String icon;
  final int isActive;
  final String createdAt;
  final String updatedAt;

  AmenityDetails({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AmenityDetails.fromJson(Map<String, dynamic> json) {
    return AmenityDetails(
      id: json['id'] ?? 0,
      name: json['name'] ?? "",
      description: json['description'] ?? "",
      icon: json['icon'] ?? "",
      isActive: json['is_active'] ?? 0,
      createdAt: json['created_at'] ?? "",
      updatedAt: json['updated_at'] ?? "",
    );
  }
}

class Media {
  final int id;
  final int propertyId;
  final String? fileName;
  final String filePath;
  final String createdAt;
  final String updatedAt;

  Media({
    required this.id,
    required this.propertyId,
    this.fileName,
    required this.filePath,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(
      id: json['id'],
      propertyId: json['property_id'] ?? 0,
      fileName: json['file_name'] ?? "",
      filePath: json['file_path'] ?? "",
      createdAt: json['created_at'] ?? "",
      updatedAt: json['updated_at'] ?? "",
    );
  }

  @override
  String toString() {
    return 'Media{id: $id, propertyId: $propertyId, fileName: $fileName, filePath: $filePath, createdAt: $createdAt, updatedAt: $updatedAt}';
  }
}

class Image360 {
  final int id;
  final int propertyId;
  final String filePath360;

  Image360({
    required this.id,
    required this.propertyId,
    required this.filePath360,
  });

  factory Image360.fromJson(Map<String, dynamic> json) {
    return Image360(
      id: json['id'],
      propertyId: json['property_id'] ?? 0,
      filePath360: json['360_filepath'] ?? "",
    );
  }

  @override
  String toString() {
    return 'Image360{id: $id, propertyId: $propertyId, filePath360: $filePath360}';
  }
}

class QrImage {
  final int id;
  final int propertyId;
  final int verificationId;
  final int tenantId;
  final String qrImage;

  QrImage(
      {required this.id,
      required this.propertyId,
      required this.verificationId,
      required this.tenantId,
      required this.qrImage});

  factory QrImage.fromJson(Map<String, dynamic> json) {
    return QrImage(
        id: json['id'],
        propertyId: json['property_id'] ?? 0,
        verificationId: json["this.verificationId,"] ?? 0,
        tenantId: json["owner_id"] ?? 0,
        qrImage: json["qr_image"] ?? "");
  }

  @override
  String toString() {
    return 'Image360{id: $id, propertyId: $propertyId, }';
  }
}

class PhysicallyChallengedImage {
  final int id;
  final int propertyId;
  final String image;
  final String createdAt;
  final String updatedAt;

  PhysicallyChallengedImage({
    required this.id,
    required this.propertyId,
    required this.image,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PhysicallyChallengedImage.fromJson(Map<String, dynamic> json) {
    return PhysicallyChallengedImage(
      id: json['id'],
      propertyId: json['property_id'] ?? 0,
      image: json['image'] ?? "",
      createdAt: json['created_at'] ?? "",
      updatedAt: json['updated_at'] ?? "",
    );
  }

  @override
  String toString() {
    return 'PhysicallyChallengedImage {id: $id, propertyId: $propertyId, image: $image, createdAt: $createdAt, updatedAt: $updatedAt}';
  }
}

class VerificationLimit {
  bool? limitReached;
  String? reason;

  // String? totalAllowed;
  // int? currentUsed;
  // bool? isFreePlan;
  // int? remaining;

  VerificationLimit({
    this.limitReached,
    this.reason,
    // this.totalAllowed,
    // this.currentUsed,
    // this.isFreePlan,
    // this.remaining
  });

  VerificationLimit.fromJson(Map<String, dynamic> json) {
    limitReached = json['limit_reached'];
    reason = json['reason'];
    // totalAllowed = json['total_allowed'];
    // currentUsed = json['current_used'];
    // isFreePlan = json['is_free_plan'];
    // remaining = json['remaining'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['limit_reached'] = this.limitReached;
    data['reason'] = this.reason;
    // data['total_allowed'] = this.totalAllowed;
    // data['current_used'] = this.currentUsed;
    // data['is_free_plan'] = this.isFreePlan;
    // data['remaining'] = this.remaining;
    return data;
  }
}

class Availabilities {
  Availabilities({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.icon,
    required this.isActive,
    // required this.createdAt,
    // required this.updatedAt,
  });

  final int? id;
  final String? name;
  final String? category;
  final String? description;
  final String? icon;
  final int? isActive;

  // final DateTime? createdAt;
  // final DateTime? updatedAt;

  factory Availabilities.fromJson(Map<String, dynamic> json) {
    return Availabilities(
      id: json["id"],
      name: json["name"],
      category: json["category"],
      description: json["description"],
      icon: json["icon"],
      isActive: json["is_active"],
      //  createdAt: json['created_at'] ?? "",
      //   updatedAt: json['updated_at'] ?? "",
    );
  }
}
