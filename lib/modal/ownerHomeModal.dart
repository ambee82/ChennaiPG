import 'package:who_we/modal/myPropertyModal.dart';

class HomeData {
  final String status;
  final int statusCode;
  final String message;
  final HomeDataDetails data;

  HomeData({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory HomeData.fromJson(Map<String, dynamic> json) {
    return HomeData(
      status: json['status'],
      statusCode: json['statuscode'],
      message: json['message'],
      data: HomeDataDetails.fromJson(json['data']),
    );
  }
}

class HomeDataDetails {
  final Map<String, dynamic> roleDetails;
  final List<Step> steps;
  final List<dynamic> testimonial;
  // final UserDetails? userDetails;
  final List<OwnerBanner> banners;
  final HomepageImage homepageImage;
  final Myproperty properties;
  final int notificationCount;
  final Livecount? livecount;
  //final Properties? properties;

  HomeDataDetails({
    required this.roleDetails,
    required this.steps,
    required this.testimonial,
    // required this.userDetails,
    // required this.userDetails,
    required this.banners,
    required this.homepageImage,
    required this.properties,
    required this.notificationCount,
    required this.livecount,
  });

  factory HomeDataDetails.fromJson(Map<String, dynamic> json) {
    return HomeDataDetails(
      roleDetails: json['roledetails'],
      steps: List<Step>.from(json['steps'].map((x) => Step.fromJson(x))),
      testimonial: json['testimonial'],
      // userDetails: UserDetails.fromJson(json['userDetails']),
      // userDetails: json["userDetails"] == null
      //     ? null
      //     : UserDetails.fromJson(json["userDetails"]),
      banners: List<OwnerBanner>.from(
          json['banners'].map((x) => OwnerBanner.fromJson(x))),
      homepageImage: HomepageImage.fromJson(json['homepageImage']),
      properties: Myproperty.fromJson(json["properties"]),
      notificationCount: json["notification"] ?? 0,
      livecount: json["livecount"] == null
          ? null
          : Livecount.fromJson(json["livecount"]),
    );
  }
}

class Livecount {
  Livecount({
    required this.home,
    required this.commercial,
    required this.pg,
  });

  final Pg? home;
  final Pg? commercial;
  final Pg? pg;

  factory Livecount.fromJson(Map<String, dynamic> json) {
    return Livecount(
      home: json["home"] == null ? null : Pg.fromJson(json["home"]),
      commercial:
          json["commercial"] == null ? null : Pg.fromJson(json["commercial"]),
      pg: json["PG"] == null ? null : Pg.fromJson(json["PG"]),
    );
  }
}

class Pg {
  Pg({
    required this.live,
    required this.enrolled,
    required this.accepted,
  });

  final int live;
  final int enrolled;
  final int accepted;

  factory Pg.fromJson(Map<String, dynamic> json) {
    return Pg(
      live: json["live"] ?? 0,
      enrolled: json["enrolled"] ?? 0,
      accepted: json["accepted"] ?? 0,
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

class OwnerBanner {
  final int id;
  final String image;
  final String text;
  final dynamic subtext;
  final dynamic video;
  final String createdAt;
  final String updatedAt;
  final int isActive;
  final String category;

  OwnerBanner({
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

  factory OwnerBanner.fromJson(Map<String, dynamic> json) {
    return OwnerBanner(
      id: json['id'],
      image: json['image'],
      text: json['text'],
      subtext: json['subtext'],
      video: json['video'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      isActive: json['is_active'],
      category: json['category'],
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

class OwnerProperty {
  final int id;
  final int userId;
  final int propertyType;
  final String category;
  final String propertyName;
  final String shortName;
  final int bedrooms;
  final int? bathrooms;
  final String size;
  final String facing;
  final int age;
  final int? totalFloors;
  final int? floor;
  final String expectedRent;
  final String expectedDeposit;
  final String maintenance;
  final dynamic community;
  final int availability;
  final int furnishing;
  final int tenantsType;
  final int isActive;
  final dynamic isFavorite;
  final String createdAt;
  final String updatedAt;
  final Location location;
  final List<Amenity> amenities;
  final List<dynamic> media;

  OwnerProperty({
    required this.id,
    required this.userId,
    required this.propertyType,
    required this.category,
    required this.propertyName,
    required this.shortName,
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
    required this.isFavorite,
    required this.createdAt,
    required this.updatedAt,
    required this.location,
    required this.amenities,
    required this.media,
  });

  factory OwnerProperty.fromJson(Map<String, dynamic> json) {
    return OwnerProperty(
      id: json['id'],
      userId: json['user_id'],
      propertyType: json['property_type'],
      category: json['category'],
      propertyName: json['property_name'],
      shortName: json['short_name'],
      bedrooms: json['bedrooms'],
      bathrooms: json['bathrooms'],
      size: json['size'],
      facing: json['facing'],
      age: json['age'],
      totalFloors: json['total_floors'],
      floor: json['floor'],
      expectedRent: json['expected_rent'],
      expectedDeposit: json['expected_deposit'],
      maintenance: json['maintenance'],
      community: json['community'],
      availability: json['availability'],
      furnishing: json['furnishing'],
      tenantsType: json['tenants_type'],
      isActive: json['is_active'],
      isFavorite: json['is_favorite'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      location: Location.fromJson(json['location']),
      amenities:
          List<Amenity>.from(json['amenities'].map((x) => Amenity.fromJson(x))),
      media: json['media'],
    );
  }
}

class Location {
  final int id;
  final int propertyId;
  final dynamic buildingname;
  final String address;
  final dynamic buildingName;
  final String street;
  final String area;
  final String pincode;
  final String city;
  final String state;
  final String country;
  final String landmark;
  final dynamic icon;
  final String createdAt;
  final String updatedAt;
  final String latitude;
  final String longitude;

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

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json['id'],
      propertyId: json['property_id'],
      buildingname: json['buildingname'],
      address: json['address'],
      buildingName: json['building_name'],
      street: json['street'],
      area: json['area'],
      pincode: json['pincode'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      landmark: json['landmark'],
      icon: json['icon'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }
}

class Amenity {
  final int id;
  final int propertyId;
  final int amenityId;
  final int isSelected;
  final dynamic quantity;
  final dynamic description;
  final int isActive;
  final String createdAt;
  final String updatedAt;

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

  factory Amenity.fromJson(Map<String, dynamic> json) {
    return Amenity(
      id: json['id'],
      propertyId: json['property_id'],
      amenityId: json['amenity_id'],
      isSelected: json['is_selected'],
      quantity: json['quantity'],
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
  final dynamic overallRating;
  final String? userCount;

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
      userCount: json["user_count"].toString(),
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
        // "overall_rating": overallRating,
        // "user_count": userCount,
      };
}
