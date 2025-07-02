import 'package:who_we/modal/verificationModal.dart';

class TenantMyEnrollments {
  TenantMyEnrollments({
    required this.status,
    required this.statuscode,
    required this.message,
    required this.data,
  });

  final String? status;
  final int? statuscode;
  final String? message;
  final Data? data;

  factory TenantMyEnrollments.fromJson(Map<String, dynamic> json) {
    return TenantMyEnrollments(
      status: json["status"],
      statuscode: json["statuscode"],
      message: json["message"],
      data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "status": status,
        "statuscode": statuscode,
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  Data({required this.home, required this.commercial, required this.pg});

  final Commercial? home;
  final Commercial? commercial;
  final Commercial? pg;

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      home: json["Home"] == null ? null : Commercial.fromJson(json["Home"]),
      commercial: json["Commercial"] == null
          ? null
          : Commercial.fromJson(json["Commercial"]),
      pg: json["Pg"] == null ? null : Commercial.fromJson(json["Pg"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "Home": home?.toJson(),
        "Commercial": commercial?.toJson(),
      };
}

class Commercial {
  Commercial(
      {required this.all,
      required this.enrolling,
      required this.enrolled,
      required this.rejected,
      required this.rejectedPermanently,
      required this.cancel});

  final List<Enrolling> all;
  final List<Enrolling> enrolling;
  final List<Enrolling> enrolled;
  final List<Enrolling> rejected;
  final List<Enrolling> rejectedPermanently;
  final List<Enrolling> cancel;

  factory Commercial.fromJson(Map<String, dynamic> json) {
    return Commercial(
      all: json["all"] == null
          ? []
          : List<Enrolling>.from(
              json["all"]!.map((x) => Enrolling.fromJson(x))),
      enrolling: json["enrolling"] == null
          ? []
          : List<Enrolling>.from(
              json["enrolling"]!.map((x) => Enrolling.fromJson(x))),
      enrolled: json["enrolled"] == null
          ? []
          : List<Enrolling>.from(
              json["enrolled"]!.map((x) => Enrolling.fromJson(x))),
      rejected: json["rejected"] == null
          ? []
          : List<Enrolling>.from(
              json["rejected"]!.map((x) => Enrolling.fromJson(x))),
      rejectedPermanently: json["rejected_permanently"] == null
          ? []
          : List<Enrolling>.from(
              json["rejected_permanently"]!.map((x) => Enrolling.fromJson(x))),
      cancel: json["cancel"] == null
          ? []
          : List<Enrolling>.from(
              json["cancel"]!.map((x) => Enrolling.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "enrolling": enrolling.map((x) => x.toJson()).toList(),
        "enrolled": enrolled.map((x) => x).toList(),
        "rejected": rejected.map((x) => x).toList(),
        "reject": rejectedPermanently.map((x) => x).toList(),
      };
}

class Enrolling {
  Enrolling(
      {required this.id,
      required this.startDate,
      required this.endDate,
      required this.ownerId,
      required this.tenantId,
      required this.propertyId,
      required this.verificationId,
      required this.status,
      required this.rejectReason,
       required this.cancelReason,
      // required this.updatedAt,

      required this.property,
      this.isCodeGenerated,
      required this.verification,
      required this.tenant,
      required this.initiate_role,
      required this.resubmitInfoList,
      this.room_category,
      required this.resubmitcount,
      this.OwnerFirstName, this.OwnerLastrName, 
      this.mobileNumber,
      this.allowEnrollment,
      this.allowEnrollmentReason});

  final int? id;
  final String? startDate;
  final String? endDate;
  final int? ownerId;
  final int? tenantId;
  final int? propertyId;
  final int? verificationId;
  final int? status;
  final String? rejectReason;
  final int? initiate_role;
  final int? isCodeGenerated;
  // final DateTime? createdAt;
  // final DateTime? updatedAt;
  final Property? property;
  final String? room_category;
  final Verification? verification;
  final Tenant? tenant;
  final List<ResubmitInfo> resubmitInfoList;
  final int? resubmitcount;
   final String? cancelReason;
  final String? OwnerFirstName;
    final String? OwnerLastrName;
     final String? mobileNumber;
      bool? allowEnrollment;
  final String? allowEnrollmentReason;
  factory Enrolling.fromJson(Map<String, dynamic> json) {
    return Enrolling(
        OwnerFirstName: json["first_name"],
        OwnerLastrName: json["last_name"],
        id: json["id"],
        startDate: json["start_date"],
        endDate: json["end_date"],
        ownerId: json["owner_id"],
        tenantId: json["tenant_id"],
        propertyId: json["property_id"],
        verificationId: json["verification_id"],
        status: json["status"],
        rejectReason: json["reject_reason"] ?? "",
        // createdAt: DateTime.tryParse(json["created_at"] ?? ""),
        // updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
        property: json["property"] == null
            ? null
            : Property.fromJson(json["property"]),
        verification: json["verification"] == null
            ? null
            : Verification.fromJson(json["verification"]),
        tenant: json["tenant"] == null ? null : Tenant.fromJson(json["tenant"]),
        initiate_role: json["initiate_role"],
        isCodeGenerated: json["isCodeGenerated"],
        resubmitInfoList: json["resubmitinfo"] == null
            ? []
            : List<ResubmitInfo>.from(
                json["resubmitinfo"]!.map((x) => ResubmitInfo.fromJson(x))),
        room_category: json["room_category"] ?? "",
        resubmitcount: json["resubmit_count"],
        cancelReason: json["cancel_reason"],
        mobileNumber: json["mobile_no"],
        allowEnrollment: json["allow_enrollment"] ?? true,
        allowEnrollmentReason: json["allow_enrollment_message"] ?? "",
        );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "start_date": startDate,
        "end_date": endDate,
        "owner_id": ownerId,
        "tenant_id": tenantId,
        "property_id": propertyId,
        "verification_id": verificationId,
        "status": status,
        "reject_reason": rejectReason,
        // "created_at": createdAt?.toIso8601String(),
        // "updated_at": updatedAt?.toIso8601String(),
        "property": property?.toJson(),
        "cancel_reason":cancelReason,
        "mobile_no" : mobileNumber,
        "allow_enrollment": allowEnrollment,
        "allow_enrollment_message": allowEnrollmentReason
      };
}

class Property {
  Property({
    required this.id,
    required this.propertyName,
    required this.shortName,
    required this.category,
    required this.size,
    required this.propertyType,
    required this.media,
    required this.location,
  });

  final int? id;
  final String? propertyName;
  final String? shortName;
  final String? category;
  final String? size;
  final PropertyType? propertyType;
  final List<Media> media;
  final Location? location;

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json["id"],
      propertyName: json["property_name"],
      shortName: json["short_name"],
      category: json["category"],
      size: json["size"],
      propertyType: json["property_type"] == null
          ? null
          : PropertyType.fromJson(json["property_type"]),
      location:
          json["location"] == null ? null : Location.fromJson(json["location"]),
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "property_name": propertyName,
        "short_name": shortName,
        "category": category,
        "location": location?.toJson(),
        "media": media.map((x) => x.toJson()).toList(),
      };
}

class PropertyType {
  PropertyType({
    required this.id,
    required this.type,
  });

  final int? id;
  final String? type;

  factory PropertyType.fromJson(Map<String, dynamic> json) {
    return PropertyType(
      id: json["id"],
      type: json["type"],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "type": type,
      };
}

class Media {
  Media({
    required this.propertyId,
    required this.filePath,
  });

  final int? propertyId;
  final String? filePath;

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(
      propertyId: json["property_id"],
      filePath: json["file_path"],
    );
  }

  Map<String, dynamic> toJson() => {
        "property_id": propertyId,
        "file_path": filePath,
      };
}

class Location {
  Location({
    required this.propertyId,
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.pincode,
    required this.area,
  });

  final int? propertyId;
  final String? street;
  final String? city;
  final String? state;
  final String? country;
  final String? pincode;
  final String? area;

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      propertyId: json["property_id"],
      street: json["street"],
      city: json["city"],
      state: json["state"],
      country: json["country"],
      pincode: json["pincode"],
      area: json["area"]
    );
  }

  Map<String, dynamic> toJson() => {
        "property_id": propertyId,
        "street": street,
        "city": city,
        "state": state,
        "country": country,
        "pincode": pincode,
        "area": area
      };
}

class Tenant {
  Tenant({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.mobileNo,
    required this.address1,
    required this.address2,
    required this.city,
    required this.state,
    required this.country,
    required this.pincode,
    required this.profile_images,
  });

  final int? id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? mobileNo;
  final String? address1;
  final String? address2;
  final String? city;
  final String? state;
  final String? country;
  final String? pincode;
  final String? profile_images;

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
        id: json["id"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        email: json["email"],
        mobileNo: json["mobile_no"],
        address1: json["address1"],
        address2: json["address2"],
        city: json["city"],
        state: json["state"],
        country: json["country"],
        pincode: json["pincode"],
        profile_images: json["profile_images"]);
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "mobile_no": mobileNo,
        "address1": address1,
        "address2": address2,
        "city": city,
        "state": state,
        "country": country,
        "pincode": pincode,
      };
}

class Verification {
  Verification({
    required this.id,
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
    required this.roomcategory,
    required this.gender,
  });

  final int? id;
  final String? jobStatus;
  final String? occupantType;
  final int? noOfOccupantsAdults;
  final int? noOfOccupantsKids;
  final int? hasDisabledPerson;
  final String? dietaryPreference;
  final List<String> typesOfVehicle;
  final String? companyName;
  final String? companyType;
  final String? officeRegistrationNumber;
  final List<String>? roomcategory;
  final String? gender;

  factory Verification.fromJson(Map<String, dynamic> json) {
    return Verification(
      id: json["id"],
      jobStatus: json["job_status"],
      occupantType: json["occupant_type"],
      noOfOccupantsAdults: json["no_of_occupants_adults"],
      noOfOccupantsKids: json["no_of_occupants_kids"],
      hasDisabledPerson: json["has_disabled_person"],
      dietaryPreference: json["dietary_preference"],
      typesOfVehicle: json["types_of_vehicle"] == null
          ? []
          : List<String>.from(json["types_of_vehicle"]!.map((x) => x)),
      companyName: json["companyName"],
      companyType: json["companyType"],
      officeRegistrationNumber: json["OfficeRegistrationNumber"],
      roomcategory: json["room_category"]?.cast<String>() ?? [] ?? [],
      gender: json["gender"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "job_status": jobStatus,
        "occupant_type": occupantType,
        "no_of_occupants_adults": noOfOccupantsAdults,
        "no_of_occupants_kids": noOfOccupantsKids,
        "has_disabled_person": hasDisabledPerson,
        "dietary_preference": dietaryPreference,
        "types_of_vehicle": typesOfVehicle.map((x) => x).toList(),
      };
}
