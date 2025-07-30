class TenantEnrollResponse {
  TenantEnrollResponse({
    required this.status,
    required this.statuscode,
    required this.message,
    required this.data,
  });

  final String? status;
  final int? statuscode;
  final String? message;
  final Data? data;

  factory TenantEnrollResponse.fromJson(Map<String, dynamic> json) {
    return TenantEnrollResponse(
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
  Data({
    required this.enrollmentdetails,
    required this.propertydetails,
    required this.verificationdetails,
    required this.tenantdetails,
  });

  final Enrollmentdetails? enrollmentdetails;
  final Propertydetails? propertydetails;
  final Verificationdetails? verificationdetails;
  final Tenantdetails? tenantdetails;

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      enrollmentdetails: json["enrollmentdetails"] == null
          ? null
          : Enrollmentdetails.fromJson(json["enrollmentdetails"]),
      propertydetails: json["propertydetails"] == null
          ? null
          : Propertydetails.fromJson(json["propertydetails"]),
      verificationdetails: json["verificationdetails"] == null
          ? null
          : Verificationdetails.fromJson(json["verificationdetails"]),
      tenantdetails: json["tenantdetails"] == null
          ? null
          : Tenantdetails.fromJson(json["tenantdetails"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "enrollmentdetails": enrollmentdetails?.toJson(),
        "propertydetails": propertydetails?.toJson(),
        "verificationdetails": verificationdetails?.toJson(),
        "tenantdetails": tenantdetails?.toJson(),
      };
}

class Enrollmentdetails {
  Enrollmentdetails({
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  final int? id;
  final String? startDate;
  final String? endDate;
  final int? status;

  factory Enrollmentdetails.fromJson(Map<String, dynamic> json) {
    return Enrollmentdetails(
      id: json["id"],
      startDate: json["start_date"],
      endDate: json["end_date"],
      status: json["status"],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "start_date": startDate,
        "end_date": endDate,
        "status": status,
      };
}

class Propertydetails {
  Propertydetails({
    required this.id,
    required this.propertyName,
    required this.shortName,
    required this.media,
  });

  final int? id;
  final String? propertyName;
  final String? shortName;
  final List<Media> media;

  factory Propertydetails.fromJson(Map<String, dynamic> json) {
    return Propertydetails(
      id: json["id"],
      propertyName: json["property_name"],
      shortName: json["short_name"],
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "property_name": propertyName,
        "short_name": shortName,
        "media": media.map((x) => x.toJson()).toList(),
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

class Tenantdetails {
  Tenantdetails({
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
    required this.profileImage,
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
  final String? profileImage;

  factory Tenantdetails.fromJson(Map<String, dynamic> json) {
    return Tenantdetails(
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
      profileImage: json["profile_images"] ?? "",
    );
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
        "profile_image": profileImage,
      };
}

class Verificationdetails {
  Verificationdetails({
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
    required this.additionalInformation,
    this.roomcategory,
    this.gender,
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
  final String? additionalInformation;
  final List<dynamic>? roomcategory;
  final String? gender;
  // "companyName": "kannan apartments",
  //         "companyType": "kannan",
  //         "OfficeRegistrationNumber": "nskjdjs",
  //         "additional_information": "test"

  factory Verificationdetails.fromJson(Map<String, dynamic> json) {
    return Verificationdetails(
      id: json["id"],
      jobStatus: json["job_status"],
      occupantType: json["occupant_type"],
      noOfOccupantsAdults: json["no_of_occupants_adults"],
      noOfOccupantsKids: json["no_of_occupants_kids"] ?? 0,
      hasDisabledPerson: json["has_disabled_person"],
      dietaryPreference: json["dietary_preference"],
      typesOfVehicle: json["types_of_vehicle"] == null
          ? []
          : List<String>.from(json["types_of_vehicle"]!.map((x) => x)),
      companyName: json["companyName"] ?? "",
      companyType: json["companyType"] ?? "",
      officeRegistrationNumber: json["OfficeRegistrationNumber"] ?? "",
      additionalInformation: json["additional_information"] ?? "",
      roomcategory: json["room_category"] ?? [],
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
