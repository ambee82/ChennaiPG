class TenantHome {
  final String status;
  final int statusCode;
  final String message;
  final Data data;

  TenantHome({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory TenantHome.fromJson(Map<String, dynamic> json) {
    return TenantHome(
      status: json['status'],
      statusCode: json['statuscode'],
      message: json['message'],
      data: Data.fromJson(json['data']),
    );
  }
}

class Data {
  final RoleDetails roleDetails;
  final List<Step> steps;
  // final List<dynamic> testimonial;
  // final UserDetails? userDetails;
  final List<Banners> banners;
  final HomepageImage homepageImage;
  final int notificationCount;
  final List<NearbyProperty> nearbyProperties;
  final int favouritescount;

  Data(
      {required this.roleDetails,
      required this.steps,
      // required this.testimonial,
      // required this.userDetails,
      required this.banners,
      required this.homepageImage,
      required this.nearbyProperties,
      required this.notificationCount,
      required this.favouritescount});

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      roleDetails: RoleDetails.fromJson(json['roledetails']),
      steps: List<Step>.from(json['steps'].map((x) => Step.fromJson(x))),
      // testimonial: List<dynamic>.from(json['testimonial'].map((x) => x)),
      // userDetails:UserDetails.fromJson(json["userDetails"])
      //  json["userDetails"] == null
      //     ? null
      //     : UserDetails.fromJson(json["userDetails"])
      // List<UserDetails>.from(
      //     json['userDetails'].map((x) => UserDetails.fromJson(x)))

      banners:
          List<Banners>.from(json['banners'].map((x) => Banners.fromJson(x))),
      homepageImage: HomepageImage.fromJson(json['homepageImage']),
      nearbyProperties: json["nearbyProperties"] == null
          ? []
          : List<NearbyProperty>.from(
              json["nearbyProperties"].map((x) => NearbyProperty.fromJson(x))),
      notificationCount: json["notification"] ?? 0,
      favouritescount: json["favouritescount"] ?? 0,
    );
  }
}

class RoleDetails {
  final int role;

  RoleDetails({required this.role});

  factory RoleDetails.fromJson(Map<String, dynamic> json) {
    return RoleDetails(
      role: json['role'],
    );
  }
}

class Step {
  final int id;
  final String title;
  final String color;
  final dynamic icon;
  final dynamic image;
  final String description;
  final int isActive;
  final dynamic createdAt;
  final dynamic updatedAt;

  Step({
    required this.id,
    required this.title,
    required this.color,
    required this.icon,
    required this.image,
    required this.description,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Step.fromJson(Map<String, dynamic> json) {
    return Step(
      id: json['id'],
      title: json['title'],
      color: json['color'],
      icon: json['icon'],
      image: json['image'],
      description: json['description'],
      isActive: json['is_active'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

class UserDetails {
  UserDetails({
    required this.id,
    required this.whoweId,
    required this.firstName,
    required this.lastName,
    required this.dob,
    required this.mobileNo,
    required this.email,
    required this.pincode,
    required this.profileImages,
    required this.governmentProof,
    required this.governmentProofImage,
    required this.termsAccepted,
    required this.service,
    required this.role,
    required this.subscriptionPlanId,
    required this.emailVerifiedAt,
    required this.otp,
    required this.isVerified,
    required this.isActive,
    required this.gender,
    required this.address1,
    required this.address2,
    required this.city,
    required this.state,
    required this.country,
    required this.createdAt,
    required this.updatedAt,
    required this.latitude,
    required this.longitude,
    required this.overallRating,
    required this.userCount,
  });

  final int? id;
  final String? whoweId;
  final String? firstName;
  final String? lastName;
  final String? dob;
  final String? mobileNo;
  final String? email;
  final String? pincode;
  final String? profileImages;
  final int? governmentProof;
  final String? governmentProofImage;
  final int? termsAccepted;
  final dynamic service;
  final int? role;
  final int? subscriptionPlanId;
  final dynamic emailVerifiedAt;
  final dynamic otp;
  final int? isVerified;
  final int? isActive;
  final dynamic gender;
  final String? address1;
  final String? address2;
  final String? city;
  final String? state;
  final String? country;
  final String? createdAt;
  final String? updatedAt;
  final dynamic latitude;
  final dynamic longitude;
  final int? overallRating;
  final int? userCount;

  factory UserDetails.fromJson(Map<String, dynamic> json) {
    return UserDetails(
      id: json["id"],
      whoweId: json["whowe_id"],
      firstName: json["first_name"],
      lastName: json["last_name"],
      dob: json["dob"] ?? "",
      mobileNo: json["mobile_no"],
      email: json["email"],
      pincode: json["pincode"],
      profileImages: json["profile_images"],
      governmentProof: json["government_proof"],
      governmentProofImage: json["government_proof_image"],
      termsAccepted: json["terms_accepted"],
      service: json["service"],
      role: json["role"],
      subscriptionPlanId: json["subscription_plan_id"],
      emailVerifiedAt: json["email_verified_at"],
      otp: json["otp"],
      isVerified: json["is_verified"],
      isActive: json["is_active"],
      gender: json["gender"],
      address1: json["address1"],
      address2: json["address2"],
      city: json["city"],
      state: json["state"],
      country: json["country"],
      createdAt: json["created_at"] ?? "",
      updatedAt: json["updated_at"] ?? "",
      latitude: json["latitude"],
      longitude: json["longitude"],
      overallRating: json["overall_rating"],
      userCount: json["user_count"],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "whowe_id": whoweId,
        "first_name": firstName,
        "last_name": lastName,
        "dob": dob,
        "mobile_no": mobileNo,
        "email": email,
        "pincode": pincode,
        "profile_images": profileImages,
        "government_proof": governmentProof,
        "government_proof_image": governmentProofImage,
        "terms_accepted": termsAccepted,
        "service": service,
        "role": role,
        "subscription_plan_id": subscriptionPlanId,
        "email_verified_at": emailVerifiedAt,
        "otp": otp,
        "is_verified": isVerified,
        "is_active": isActive,
        "gender": gender,
        "address1": address1,
        "address2": address2,
        "city": city,
        "state": state,
        "country": country,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "latitude": latitude,
        "longitude": longitude,
        "overall_rating": overallRating,
        "user_count": userCount,
      };
}

class Banners {
  final int id;
  final String image;
  final String text;
  final dynamic subtext;
  final dynamic video;
  final String createdAt;
  final String updatedAt;
  final int isActive;
  final String category;

  Banners({
    required this.id,
    required this.image,
    required this.text,
    required this.subtext,
    required this.video,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
    required this.category,
  });

  factory Banners.fromJson(Map<String, dynamic> json) {
    return Banners(
      id: json['id'],
      image: json['image'],
      text: json['text'],
      subtext: json['subtext'],
      video: json['video'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      isActive: json['is_active'],
      category: json['category'] ?? "",
    );
  }
}

class HomepageImage {
  final int id;
  final String image;
  final dynamic text;
  final dynamic subtext;
  final dynamic video;
  final dynamic createdAt;
  final dynamic updatedAt;

  HomepageImage({
    required this.id,
    required this.image,
    required this.text,
    required this.subtext,
    required this.video,
    required this.createdAt,
    required this.updatedAt,
  });

  factory HomepageImage.fromJson(Map<String, dynamic> json) {
    return HomepageImage(
      id: json['id'],
      image: json['image'],
      text: json['text'],
      subtext: json['subtext'],
      video: json['video'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

class NearbyProperty {
  NearbyProperty({
    required this.id,
    required this.propertyId,
    // required this.buildingname,
    required this.address,
    // required this.buildingName,
    required this.street,
    required this.area,
    required this.pincode,
    required this.city,
    required this.state,
    required this.country,
    // required this.landmark,
    // required this.icon,
    // required this.createdAt,
    // required this.updatedAt,
    // required this.latitude,
    // required this.longitude,
    // required this.distance,
    required this.property,
  });

  final int? id;
  final int? propertyId;
  // final String? buildingname;
  final String? address;
  // final String? buildingName;
  final String? street;
  final String? area;
  final String? pincode;
  final String? city;
  final String? state;
  final String? country;
  // final String? landmark;
  // final dynamic icon;
  // final DateTime? createdAt;
  // final DateTime? updatedAt;
  // final String? latitude;
  // final String? longitude;
  // final double? distance;
  final Property? property;

  factory NearbyProperty.fromJson(Map<String, dynamic> json) {
    return NearbyProperty(
      id: json["id"],
      propertyId: json["property_id"],
      // buildingname: json["buildingname"],
      address: json["address"] ?? "",
      // buildingName: json["building_name"],
      street: json["street"] ?? "",
      area: json["area"] ?? "",
      pincode: json["pincode"],
      city: json["city"] ?? "",
      state: json["state"] ?? "",
      country: json["country"] ?? "",
      // landmark: json["landmark"],
      // icon: json["icon"],
      // createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      // updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      // latitude: json["latitude"],
      // longitude: json["longitude"],
      // distance: json["distance"],
      property:
          json["property"] == null ? null : Property.fromJson(json["property"]),
    );
  }
}

class Property {
  Property({
    required this.id,
    required this.userId,
    required this.propertyType,
    required this.category,
    required this.propertyName,
    required this.shortName,
    required this.bedrooms,
    // required this.bathrooms,
    required this.size,
    // required this.facing,
    // required this.age,
    // required this.totalFloors,
    // required this.floor,
    required this.expectedRent,
    // required this.expectedDeposit,
    // required this.maintenance,
    // required this.community,
    // required this.availability,
    // required this.furnishing,
    // required this.tenantsType,
    required this.isActive,
    required this.isFavorite,
    // required this.createdAt,
    // required this.updatedAt,
    required this.media,
    this.preferredgender,
    required this.verificationStatus,
    required this.propertyVerifications,
    this.pgrent,
    this.roomcategory,
    this.foodprovided,
    this.pgdeposit,
    this.pgbedrooms,
    this.foodcategory,
    required this.overallRating,
  });

  final int? id;
  final int? userId;
  final int? propertyType;
  final String? category;
  final String? propertyName;
  final String? shortName;
  final int? bedrooms;
  // final int? bathrooms;
  final String? size;
  // final String? facing;
  // final int? age;
  // final int? totalFloors;
  // final int? floor;
  final String? expectedRent;
  // final String? expectedDeposit;
  // final String? maintenance;
  // final String? community;
  // final int? availability;
  // final int? furnishing;
  // final int? tenantsType;
  final int? isActive;
  final int? verificationStatus;
  final String? preferredgender;
  final String? pgrent;
  final String? roomcategory;
  final String? foodprovided;
  final String? pgdeposit;
  final String? pgbedrooms;
  final String? foodcategory;

  int isFavorite;
  // final DateTime? createdAt;
  // final DateTime? updatedAt;
  final List<Media> media;
  final List<PropertyVerification> propertyVerifications;
  final double  overallRating;


  factory Property.fromJson(Map<String, dynamic> json) {
     final rating = json["rating"];
    return Property(
      overallRating: rating is int
        ? json["rating"].toDouble()
        : (rating is double ? rating : 0.0),
      id: json["id"],
      userId: json["user_id"],
      propertyType: json["property_type"],
      category: json["category"],
      propertyName: json["property_name"],
      shortName: json["short_name"] ?? "",
      bedrooms: json["bedrooms"] ?? 0,
      // bathrooms: json["bathrooms"],
      size: json["size"] ?? "",
      // facing: json["facing"],
      // age: json["age"],
      // totalFloors: json["total_floors"],
      // floor: json["floor"],
      expectedRent: json["expected_rent"] ?? "",
      // expectedDeposit: json["expected_deposit"],
      // maintenance: json["maintenance"],
      // community: json["community"],
      // availability: json["availability"],
      // furnishing: json["furnishing"],
      // tenantsType: json["tenants_type"],
      isActive: json["is_active"],
      isFavorite: json["is_favorite"],
      // createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      // updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
      verificationStatus: json["verificationStatus"] ?? 0,
      propertyVerifications: json["property_verifications"] == null
          ? []
          : List<PropertyVerification>.from(json["property_verifications"]!
              .map((x) => PropertyVerification.fromJson(x))),
      preferredgender: json["preferred_gender"] ?? "",
      pgrent: json["pg_rent"] ?? "",
      roomcategory: json["room_category"] ?? "",
      foodprovided: json["food_provided"] ?? "",
      pgdeposit: json["pg_deposit"] ?? "",
      pgbedrooms: json["pg_bedrooms"] ?? "",
      foodcategory: json["food_category"] ?? "",
    );
  }
}

class PropertyVerification {
  PropertyVerification({
    required this.status,
    required this.propertyId,
    required this.id,
  });

  final int? status;
  final int? propertyId;
  final int? id;

  factory PropertyVerification.fromJson(Map<String, dynamic> json) {
    return PropertyVerification(
      status: json["status"],
      propertyId: json["property_id"],
      id: json["id"],
    );
  }

  Map<String, dynamic> toJson() => {
        "status": status,
        "property_id": propertyId,
      };
}

class Media {
  Media({
    required this.id,
    required this.propertyId,
    // required this.fileName,
    required this.filePath,
    // required this.createdAt,
    // required this.updatedAt,
  });

  final int? id;
  final int? propertyId;
  // final dynamic fileName;
  final String? filePath;
  // final DateTime? createdAt;
  // final DateTime? updatedAt;

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(
      id: json["id"],
      propertyId: json["property_id"],
      // fileName: json["file_name"],
      filePath: json["file_path"],
      // createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      // updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
    );
  }
}
