import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';

class VerificationListModal {
  VerificationListModal({
    required this.status,
    required this.statuscode,
    required this.message,
    required this.verificationlist,
  });

  final String? status;
  final int? statuscode;
  final String? message;
  final Verificationlist? verificationlist;

  factory VerificationListModal.fromJson(Map<String, dynamic> json) {
    return VerificationListModal(
      status: json["status"],
      statuscode: json["statuscode"],
      message: json["message"],
      verificationlist: json["verificationlist"] == null
          ? null
          : Verificationlist.fromJson(json["verificationlist"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "status": status,
        "statuscode": statuscode,
        "message": message,
        "verificationlist": verificationlist?.toJson(),
      };
}

class Verificationlist {
  Verificationlist(
      {required this.home,
      required this.commercial,
      required this.pg,
      required this.view_limit,
      required this.viewed_count,
      required this.remaining_views,
      required this.ratingsPaymentStatus,
      required this.ratingsPaymentPrice});

  final Commercial? home;
  final Commercial? commercial;
  final Commercial? pg;
  final int? view_limit;
  final int? viewed_count;
  final int? remaining_views;
  final bool ratingsPaymentStatus;
  final int? ratingsPaymentPrice;

  factory Verificationlist.fromJson(Map<String, dynamic> json) {
    return Verificationlist(
      home: json["home"] == null ? null : Commercial.fromJson(json["home"]),
      commercial: json["commercial"] == null
          ? null
          : Commercial.fromJson(json["commercial"]),
      pg: json["pg"] == null ? null : Commercial.fromJson(json["pg"]),
      view_limit: json["view_limit"],
      viewed_count: json["viewed_count"],
      remaining_views: json["remaining_views"],
      ratingsPaymentStatus: json["rating_payment_status"] ?? false,
      ratingsPaymentPrice: json["rating_payment_price"] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        "home": home?.toJson(),
        "commercial": commercial?.toJson(),
        "pg": pg?.toJson(),
        "view_limit": view_limit,
        "viewed_count": viewed_count,
        "remaining_views": remaining_views,
        "ratingsPaymentStatus": ratingsPaymentStatus,
        "ratingsPaymentPrice": ratingsPaymentPrice
      };
}

class Commercial {
  Commercial({
    required this.all,
    required this.pending,
    required this.accepted,
    required this.rejected,
    required this.noaction,
  });

  final List<Pending> all;
  final List<Pending> pending;
  final List<Pending> accepted;
  final List<Pending> rejected;
  final List<Pending> noaction;

  factory Commercial.fromJson(Map<String, dynamic> json) {
    return Commercial(
      all: json["all"] == null
          ? []
          : List<Pending>.from(json["all"]!.map((x) => Pending.fromJson(x))),
      pending: json["pending"] == null
          ? []
          : List<Pending>.from(
              json["pending"]!.map((x) => Pending.fromJson(x))),
      accepted: json["accepted"] == null
          ? []
          : List<Pending>.from(
              json["accepted"]!.map((x) => Pending.fromJson(x))),
      rejected: json["rejected"] == null
          ? []
          : List<Pending>.from(
              json["rejected"]!.map((x) => Pending.fromJson(x))),
      noaction: json["blocked"] == null
          ? []
          : List<Pending>.from(
              json["blocked"]!.map((x) => Pending.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "pending": pending.map((x) => x.toJson()).toList(),
        "accepted": accepted.map((x) => x).toList(),
        "rejected": rejected.map((x) => x).toList(),
        "noaction": noaction.map((x) => x).toList(),
      };
}

class Pending {
  Pending({
    required this.verificationId,
    required this.verification,
  });

  final int? verificationId;
  final Verification? verification;

  factory Pending.fromJson(Map<String, dynamic> json) {
    return Pending(
      verificationId: json["verification_id"],
      verification: json["verification"] == null
          ? null
          : Verification.fromJson(json["verification"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "verification_id": verificationId,
        "verification": verification?.toJson(),
      };
}

class Verification {
  Verification(
      {required this.id,
      required this.userId,
      required this.propertyId,
      required this.jobStatus,
      required this.occupantType,
      required this.noOfOccupantsAdults,
      required this.noOfOccupantsKids,
      required this.hasDisabledPerson,
      required this.dietaryPreference,
      required this.typesOfVehicle,
      required this.companyName,
      required this.companyType,
      required this.officeRegistrationNumber,
      required this.additionalInformation,
      required this.createdAt,
      required this.updatedAt,
      required this.status,
      required this.rejectReason,
      this.roomcategory,
      this.gender,
      required this.userName,
      required this.email,
      required this.mobileNo,
      required this.property,
      required this.user,
      required this.enrollmentList,
      required this.resubmitInfoList,
      required this.resubmitcount,
      this.firstName,
      this.lastName,
      required this.allowEnrollment,
      this.allowEnrollmentReason,
      this.tenantRatingDetails});

  final int? id;
  final int? userId;
  final int? propertyId;
  final String? jobStatus;
  final String? occupantType;
  final int? noOfOccupantsAdults;
  final int? noOfOccupantsKids;
  final int? hasDisabledPerson;
  final String? dietaryPreference;
  final List<String> typesOfVehicle;
  final String companyName;
  final String companyType;
  final String officeRegistrationNumber;

  final String? additionalInformation;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? status;
  final String rejectReason;
  final List<String>? roomcategory;
  final String? gender;
  final int? resubmitcount;
  final String userName;
  final String email;
  final String mobileNo;

  final Property? property;
  final List<Enrolling> enrollmentList;
  final List<ResubmitInfo> resubmitInfoList;
  final User? user;
  final String? firstName, lastName;
  final bool allowEnrollment;
  final String? allowEnrollmentReason;
  List<TenantRatingDetails>? tenantRatingDetails;

  factory Verification.fromJson(Map<String, dynamic> json) {
    return Verification(
      id: json["id"],
      userId: json["user_id"],
      userName: json["user_name"] ?? "",
      email: json["mail"] ?? "",
      mobileNo: json["mobile_no"] ?? "",
      propertyId: json["property_id"],
      jobStatus: json["job_status"] ?? "",
      occupantType: json["occupant_type"] ?? "",
      noOfOccupantsAdults: json["no_of_occupants_adults"] ?? 0,
      noOfOccupantsKids: json["no_of_occupants_kids"] ?? 0,
      hasDisabledPerson: json["has_disabled_person"] ?? 0,
      dietaryPreference: json["dietary_preference"] ?? "",
      typesOfVehicle: json["types_of_vehicle"] == null
          ? []
          : List<String>.from(json["types_of_vehicle"]!.map((x) => x)),
      additionalInformation: json["additional_information"] ?? "",
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      status: json["status"],
      rejectReason: json["reject_reason"] ?? "",
      property:
          json["property"] == null ? null : Property.fromJson(json["property"]),
      user: json["user"] == null ? null : User.fromJson(json["user"]),
      companyName: json["companyName"] ?? "",
      companyType: json["companyType"] ?? "",
      officeRegistrationNumber: json["OfficeRegistrationNumber"] ?? "",
      enrollmentList: List<Enrolling>.from(
          json["enrollment"]!.map((x) => Enrolling.fromJson(x))),
      resubmitInfoList: json["resubmitinfo"] == null
          ? []
          : List<ResubmitInfo>.from(
              json["resubmitinfo"]!.map((x) => ResubmitInfo.fromJson(x))),
      roomcategory: () {
        final data = json["room_category"];
        if (data == null) {
          return <String>[];
        }
        if (data is String) {
          return data.split(',').map((e) => e.trim()).toList();
        }
        if (data is List) {
          return List<String>.from(data.map((e) => e.toString()));
        }
        return <String>[];
      }(),
      gender: json["gender"] ?? "",
      resubmitcount: json["resubmit_count"] ?? "",
      firstName: json["first_name"] ?? "",
      lastName: json["last_name"] ?? "",
      allowEnrollment: json["allow_enrollment"] ?? true,
      allowEnrollmentReason: json["allow_enrollment_message"] ?? "",
      tenantRatingDetails: json["tenant_rating_details"] == null
          ? []
          : List<TenantRatingDetails>.from(json["tenant_rating_details"]!
              .map((x) => TenantRatingDetails.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "user_name": userName,
        "mail": email,
        "mobile_no": mobileNo,
        "property_id": propertyId,
        "job_status": jobStatus,
        "occupant_type": occupantType,
        "no_of_occupants_adults": noOfOccupantsAdults,
        "no_of_occupants_kids": noOfOccupantsKids,
        "has_disabled_person": hasDisabledPerson,
        "dietary_preference": dietaryPreference,
        "types_of_vehicle": typesOfVehicle,
        "additional_information": additionalInformation,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "status": status,
        "reject_reason": rejectReason,
        "property": property?.toJson(),
        "first_name": firstName,
        "last_name": lastName,
        "allow_enrollment": allowEnrollment,
        "tenant_rating_details": tenantRatingDetails
      };
}

class VeryPreview {
  final String? jobStatus;
  final String? occupantType;
  final int? noOfOccupantsAdults;
  final int? noOfOccupantsKids;
  final int? hasDisabledPerson;
  final String? dietaryPreference;
  final List<String>? typesOfVehicle;
  final String? additionalInformation;
  final User? user;

  VeryPreview(
      {this.jobStatus,
      this.occupantType,
      this.noOfOccupantsAdults,
      this.noOfOccupantsKids,
      this.hasDisabledPerson,
      this.dietaryPreference,
      this.typesOfVehicle,
      this.user,
      this.additionalInformation});

  factory VeryPreview.fromJson(Map<String, dynamic> json) {
    return VeryPreview(
      jobStatus: json["job_status"] ?? "",
      occupantType: json["occupant_type"] ?? "",
      noOfOccupantsAdults: json["no_of_occupants_adults"] ?? 0,
      noOfOccupantsKids: json["no_of_occupants_kids"] ?? 0,
      hasDisabledPerson: json["has_disabled_person"] ?? 0,
      dietaryPreference: json["dietary_preference"],
      typesOfVehicle: json["types_of_vehicle"] == null
          ? []
          : List<String>.from(json["types_of_vehicle"]!.map((x) => x)),
      additionalInformation: json["additional_information"] ?? "",
      user: json["user"] == null ? null : User.fromJson(json["user"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "job_status": jobStatus,
        "occupant_type": occupantType,
        "no_of_occupants_adults": noOfOccupantsAdults,
        "no_of_occupants_kids": noOfOccupantsKids,
        "has_disabled_person": hasDisabledPerson,
        "dietary_preference": dietaryPreference,
        "types_of_vehicle": typesOfVehicle,
        "additional_information": additionalInformation,
      };

  List<Map<String, dynamic>> toListOfMaps() {
    List<Map<String, dynamic>> list = [];
    if (user != null) {
      if (user!.firstName!.isNotEmpty) {
        list.add({'Name': user!.firstName});
      }

      if (user!.email!.isNotEmpty) {
        list.add({'Email': user!.email});
      }
      if (user!.mobileNo!.isNotEmpty) {
        list.add({'Phone Number': user!.mobileNo});
      }
      if (jobStatus != null) {
        list.add({'Job Status': jobStatus});
      }
      if (occupantType != null) {
        list.add({'Occupant Type': occupantType});
      }
      if (noOfOccupantsAdults != null) {
        list.add({'Number of Adults': noOfOccupantsAdults});
      }
      if (noOfOccupantsKids != null) {
        list.add({'Number of Kids': noOfOccupantsKids});
      }
      if (hasDisabledPerson != null) {
        list.add({'Is any disabled person?': hasDisabledPerson});
      }
      if (dietaryPreference != null) {
        list.add({'Dietary preference': dietaryPreference});
      }
      if (typesOfVehicle!.isNotEmpty) {
        list.add({'Vehicle Type ': typesOfVehicle!.join(', ')});
      }
      if (user!.address1!.isNotEmpty && user!.address2!.isNotEmpty) {
        list.add({'Address': user!.address1});
      }
      if (additionalInformation != null) {
        list.add({'Additional Information': additionalInformation});
      }
    }

    return list;
  }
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
    required this.media,
    this.pgRent,
    this.roomCategory,
    this.foodprovided,
    this.pgdeposit,
    this.pgbedrooms,
    this.foodcategory,
    this.preferredgender,
    this.buttonHideStatus,
    this.message,
    this.view_status,
  });

  final int? id;
  final int? userId;
  final int? tenantId;
  final int? propertyType;
  final String? category;
  final String? propertyName;
  final String? shortName;
  final int? bedrooms;
  final int? bathrooms;
  final String? size;
  final String? facing;
  final int? age;
  final int? totalFloors;
  final int? floor;
  final String? expectedRent;
  final String? expectedDeposit;
  final String? maintenance;
  final dynamic community;
  final int? availability;
  final int? furnishing;
  final int? tenantsType;
  final int? isActive;
  final int? isFavorite;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Location? location;
  final List<Media> media;
  final String? pgRent;
  final String? roomCategory;
  final String? foodprovided;
  final String? pgdeposit;
  final String? pgbedrooms;
  final String? foodcategory;
  final String? preferredgender;
  final bool? buttonHideStatus;
  final String? message;
  final bool? view_status;

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json["id"],
      userId: json["user_id"],
      tenantId: json["tenant_id"],
      propertyType: json["property_type"] ?? 0,
      category: json["category"] ?? "",
      propertyName: json["property_name"] ?? "",
      shortName: json["short_name"] ?? "",
      bedrooms: json["bedrooms"] ?? 0,
      bathrooms: json["bathrooms"] ?? 0,
      size: json["size"] ?? "",
      facing: json["facing"] ?? "",
      age: json["age"] ?? 0,
      totalFloors: json["total_floors"],
      floor: json["floor"],
      expectedRent: json["expected_rent"] ?? "",
      expectedDeposit: json["expected_deposit"] ?? "",
      maintenance: json["maintenance"] ?? " ",
      community: json["community"],
      availability: json["availability"],
      furnishing: json["furnishing"],
      tenantsType: json["tenants_type"],
      isActive: json["is_active"],
      isFavorite: json["is_favorite"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      location:
          json["location"] == null ? null : Location.fromJson(json["location"]),
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
      pgRent: json["pg_rent"] ?? "",
      preferredgender: json["preferred_gender"] ?? "",
      roomCategory: json["room_category"] ?? "",
      foodprovided: json["food_provided"] ?? "",
      pgdeposit: json["pg_deposit"] ?? "",
      pgbedrooms: json["pg_bedrooms"] ?? "",
      foodcategory: json["food_category"] ?? "",
      buttonHideStatus: json["button_hide_status"],
      message: json["message"],
      view_status: json["view_status"] ?? false,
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
        "is_favorite": isFavorite,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "location": location?.toJson(),
        "media": media.map((x) => x.toJson()).toList(),
        "button_hide_status": buttonHideStatus,
        "message": message,
        "view_status": view_status
      };
}

class ResubmitInfo {
  // int verificationId;
  String senderName;
  String receiverName;
  String logMessage;
  String? rejectReason;
  String? answer;
  String? senderdate;
  String? receiverdate;

  ResubmitInfo(
      {
      // required this.verificationId,
      required this.senderName,
      required this.receiverName,
      required this.logMessage,
      required this.rejectReason,
      required this.answer,
      required this.receiverdate,
      required this.senderdate});

  factory ResubmitInfo.fromJson(Map<String, dynamic> json) {
    return ResubmitInfo(
      // verificationId: json['verfication_id'] ?? 0,
      senderName: json['sender_name'] ?? '',
      receiverName: json['receiver_name'] ?? '',
      logMessage: json['log_message'] ?? '',
      rejectReason: json['reject_reason'] ?? "",
      answer: json['answer'] ?? "",
      receiverdate: json['receiver_date'] ?? "",
      senderdate: json['sender_date'] ?? "",
    );
  }
}

class Location {
  Location({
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
    required this.landmark,
    // required this.icon,
    // required this.createdAt,
    // required this.updatedAt,
    required this.latitude,
    required this.longitude,
  });

  final int? id;
  final int? propertyId;

  // final dynamic buildingname;
  final String? address;

  // final dynamic buildingName;
  final String? street;
  final String? area;
  final String? pincode;
  final String? city;
  final String? state;
  final String? country;
  final String? landmark;

  // final dynamic icon;
  // final DateTime? createdAt;
  // final DateTime? updatedAt;
  final String? latitude;
  final String? longitude;

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json["id"],
      propertyId: json["property_id"],
      // buildingname: json["buildingname"],
      address: json["address1"] ?? "",
      // buildingName: json["building_name"],
      street: json["street"] ?? "",
      area: json["area"] ?? "",
      pincode: json["pincode"] ?? "",
      city: json["city"] ?? "",
      state: json["state"] ?? "",
      country: json["country"] ?? "",
      landmark: json["landmark"] ?? "",
      // icon: json["icon"],
      // createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      // updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      latitude: json["latitude"] ?? "",
      longitude: json["longitude"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "property_id": propertyId,
        // "buildingname": buildingname,
        "address": address,
        // "building_name": buildingName,
        "street": street,
        "area": area,
        "pincode": pincode,
        "city": city,
        "state": state,
        "country": country,
        "landmark": landmark,
        // "icon": icon,
        // "created_at": createdAt?.toIso8601String(),
        // "updated_at": updatedAt?.toIso8601String(),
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

class User {
  User({
    required this.id,
    required this.whoweId,
    required this.firstName,
    required this.lastName,
    required this.dob,
    required this.mobileNo,
    required this.email,
    required this.pincode,
    required this.profileImages,
    // required this.governmentProof,
    // required this.governmentProofImage,
    // required this.termsAccepted,
    // required this.service,
    // required this.role,
    // required this.subscriptionPlanId,
    // required this.emailVerifiedAt,
    // required this.otp,
    // required this.isVerified,
    // required this.isActive,
    // required this.gender,
    required this.address1,
    required this.address2,
    required this.city,
    required this.state,
    required this.country,
    required this.createdAt,
    required this.updatedAt,
    required this.latitude,
    required this.longitude,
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

  // final dynamic governmentProof;
  // final String? governmentProofImage;
  // final int? termsAccepted;
  // final dynamic service;
  // final int? role;
  // final int? subscriptionPlanId;
  // final dynamic emailVerifiedAt;
  // final dynamic otp;
  // final int? isVerified;
  // final int? isActive;
  // final dynamic gender;
  final String? address1;
  final String? address2;
  final String? city;
  final String? state;
  final String? country;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final dynamic latitude;
  final dynamic longitude;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json["id"],
      whoweId: json["whowe_id"],
      firstName: json["first_name"],
      lastName: json["last_name"],
      dob: json["dob"] ?? "",
      mobileNo: json["mobile_no"],
      email: json["email"],
      pincode: json["pincode"],
      profileImages: json["profile_images"],
      // governmentProof: json["government_proof"],
      // governmentProofImage: json["government_proof_image"],
      // termsAccepted: json["terms_accepted"],
      // service: json["service"],
      // role: json["role"],
      // subscriptionPlanId: json["subscription_plan_id"],
      // emailVerifiedAt: json["email_verified_at"],
      // otp: json["otp"],
      // isVerified: json["is_verified"],
      // isActive: json["is_active"],
      // gender: json["gender"],
      address1: json["address1"],
      address2: json["address2"],
      city: json["city"],
      state: json["state"],
      country: json["country"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      latitude: json["latitude"],
      longitude: json["longitude"],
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
        // "government_proof": governmentProof,
        // "government_proof_image": governmentProofImage,
        // "terms_accepted": termsAccepted,
        // "service": service,
        // "role": role,
        // "subscription_plan_id": subscriptionPlanId,
        // "email_verified_at": emailVerifiedAt,
        // "otp": otp,
        // "is_verified": isVerified,
        // "is_active": isActive,
        // "gender": gender,
        "address1": address1,
        "address2": address2,
        "city": city,
        "state": state,
        "country": country,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "latitude": latitude,
        "longitude": longitude,
      };
}

class TenantRatingDetails {
  num? rating;
  String? reviews;
  String? createdAt;
  List<Subcategories>? subcategories;
  String? heading;

  TenantRatingDetails(
      {this.rating,
      this.reviews,
      this.createdAt,
      this.subcategories,
      this.heading});

  TenantRatingDetails.fromJson(Map<String, dynamic> json) {
    rating = json['rating'] is num ? json['rating'] : null;
    reviews = json['reviews'];
    createdAt = json['created_at'];
    if (json['subcategories'] != null) {
      subcategories = <Subcategories>[];
      json['subcategories'].forEach((v) {
        subcategories!.add(new Subcategories.fromJson(v));
      });
    }
    heading = json['heading'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['rating'] = this.rating;
    data['reviews'] = this.reviews;
    data['created_at'] = this.createdAt;
    if (this.subcategories != null) {
      data['subcategories'] =
          this.subcategories!.map((v) => v.toJson()).toList();
    }
    data['heading'] = this.heading;
    return data;
  }
}

class Subcategories {
  int? id;
  int? categoryId;
  String? subcategory;
  int? points;
  String? type;

  Subcategories(
      {this.id, this.categoryId, this.subcategory, this.points, this.type});

  Subcategories.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryId = json['category_id'];
    subcategory = json['subcategory'];
    points = json['points'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['category_id'] = this.categoryId;
    data['subcategory'] = this.subcategory;
    data['points'] = this.points;
    data['type'] = this.type;
    return data;
  }
}
