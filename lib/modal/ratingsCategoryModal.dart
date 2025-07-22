// class RatingsCategory {
//     RatingsCategory({
//         required this.status,
//         required this.statuscode,
//         required this.message,
//         required this.data,
//     });

//     final String? status;
//     final int? statuscode;
//     final String? message;
//     final List<Datum> data;

//     factory RatingsCategory.fromJson(Map<String, dynamic> json){
//         return RatingsCategory(
//             status: json["status"],
//             statuscode: json["statuscode"],
//             message: json["message"],
//             data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
//         );
//     }

//     Map<String, dynamic> toJson() => {
//         "status": status,
//         "statuscode": statuscode,
//         "message": message,
//         "data": data.map((x) => x?.toJson()).toList(),
//     };

// }

// class Datum {
//     Datum({
//         required this.id,
//         required this.starRating,
//         required this.category,
//         required this.subcategories,
//     });

//     final int? id;
//     final int? starRating;
//     final String? category;
//     final List<Subcategory> subcategories;

//     factory Datum.fromJson(Map<String, dynamic> json){
//         return Datum(
//             id: json["id"],
//             starRating: json["star_rating"],
//             category: json["category"],
//             subcategories: json["subcategories"] == null ? [] : List<Subcategory>.from(json["subcategories"]!.map((x) => Subcategory.fromJson(x))),
//         );
//     }

//     Map<String, dynamic> toJson() => {
//         "id": id,
//         "star_rating": starRating,
//         "category": category,
//         "subcategories": subcategories.map((x) => x?.toJson()).toList(),
//     };

// }

// class Subcategory {
//     Subcategory({
//         required this.id,
//         required this.categoryId,
//         required this.subcategory,
//         required this.points,
//         required this.status,
//     });

//     final int? id;
//     final int? categoryId;
//     final String? subcategory;
//     final int? points;
//     final int? status;

//     factory Subcategory.fromJson(Map<String, dynamic> json){
//         return Subcategory(
//             id: json["id"],
//             categoryId: json["category_id"],
//             subcategory: json["subcategory"],
//             points: json["points"],
//             status: json["status"],
//         );
//     }

//     Map<String, dynamic> toJson() => {
//         "id": id,
//         "category_id": categoryId,
//         "subcategory": subcategory,
//         "points": points,
//         "status": status,
//     };

// }

class RatingsCategory {
  RatingsCategory({
    required this.status,
    required this.statuscode,
    required this.message,
    required this.data,
  });

  final String? status;
  final int? statuscode;
  final String? message;
  final Data? data;

  factory RatingsCategory.fromJson(Map<String, dynamic> json) {
    return RatingsCategory(
      status: json["status"],
      statuscode: json["statuscode"],
      message: json["message"],
      data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );
  }
}

class Data {
  Data({
    required this.category,
    required this.enrollment,
    required this.quater,
  });

  final List<Category> category;
  final List<Enrollment> enrollment;
  final List<Quater> quater;
  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      category: json["category"] == null
          ? []
          : List<Category>.from(
              json["category"]!.map((x) => Category.fromJson(x))),
      enrollment: json["enrollment"] == null
          ? []
          : List<Enrollment>.from(
              json["enrollment"]!.map((x) => Enrollment.fromJson(x))),
      quater: json["quater"] == null
          ? []
          : List<Quater>.from(json["quater"]!.map((x) => Quater.fromJson(x))),
    );
  }
}

class Category {
  Category({
    required this.id,
    required this.starRating,
    required this.category,
    required this.subcategories,
    required this.title
  });

  final int? id;
  final int? starRating;
  final String? category;
   final String? title;
  final List<Subcategory> subcategories;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json["id"],
      starRating: json["star_rating"],
      category: json["category"],
      title: json["title"],
      subcategories: json["subcategories"] == null
          ? []
          : List<Subcategory>.from(
              json["subcategories"]!.map((x) => Subcategory.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "star_rating": starRating,
        "category": category,
        "subcategories": subcategories.map((x) => x.toJson()).toList(),
        "title": title
      };
}

class Subcategory {
  Subcategory({
    required this.id,
    required this.categoryId,
    required this.subcategory,
    required this.points,
    required this.status,
  });

  final int? id;
  final int? categoryId;
  final String? subcategory;
  final int? points;
  final int? status;

  factory Subcategory.fromJson(Map<String, dynamic> json) {
    return Subcategory(
      id: json["id"],
      categoryId: json["category_id"],
      subcategory: json["subcategory"],
      points: json["points"],
      status: json["status"],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "category_id": categoryId,
        "subcategory": subcategory,
        "points": points,
        "status": status,
      };
}

class Enrollment {
  Enrollment({
    // required this.id,
    // required this.startDate,
    // required this.endDate,
    // required this.ownerId,
    // required this.tenantId,
    // required this.propertyId,
    // required this.verificationId,
    // required this.status,
    // required this.rejectReason,
    // required this.isCodeGenerated,
    // required this.initiateRole,
    // required this.createdAt,
    // required this.updatedAt,
    required this.owner,
    required this.property,
    // required this.verification,
  });

  // final int? id;
  // final DateTime? startDate;
  // final DateTime? endDate;
  // final int? ownerId;
  // final int? tenantId;
  // final int? propertyId;
  // final int? verificationId;
  // final int? status;
  // final String? rejectReason;
  // final int? isCodeGenerated;
  // final int? initiateRole;
  // final DateTime? createdAt;
  // final DateTime? updatedAt;
  final Owner? owner;
  final Property? property;
  // final Verification? verification;

  factory Enrollment.fromJson(Map<String, dynamic> json) {
    return Enrollment(
      // id: json["id"],
      // startDate: DateTime.tryParse(json["start_date"] ?? ""),
      // endDate: DateTime.tryParse(json["end_date"] ?? ""),
      // ownerId: json["owner_id"],
      // tenantId: json["tenant_id"],
      // propertyId: json["property_id"],
      // verificationId: json["verification_id"],
      // status: json["status"],
      // rejectReason: json["reject_reason"],
      // isCodeGenerated: json["isCodeGenerated"],
      // initiateRole: json["initiate_role"],
      // createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      // updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      owner: json["owner"] == null ? null : Owner.fromJson(json["owner"]),
      property:
          json["property"] == null ? null : Property.fromJson(json["property"]),
      // verification: json["verification"] == null ? null : Verification.fromJson(json["verification"]),
    );
  }
}

class Owner {
  Owner({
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
    required this.profileImages,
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
  final String profileImages;

  factory Owner.fromJson(Map<String, dynamic> json) {
    return Owner(
      id: json["id"],
      firstName: json["first_name"] ?? "",
      lastName: json["last_name"] ?? "",
      email: json["email"] ?? "",
      mobileNo: json["mobile_no"] ?? "",
      address1: json["address1"] ?? "",
      address2: json["address2"],
      city: json["city"] ?? "",
      state: json["state"] ?? "",
      country: json["country"] ?? "",
      pincode: json["pincode"] ?? "",
      profileImages: json["profile_images"] ?? "",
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
        "profile_images": profileImages,
      };
}

class Property {
  Property({
    required this.id,
    required this.propertyName,
    // required this.shortName,
    // required this.category,
    // required this.size,
    // required this.propertyType,
    required this.location,
    required this.media,
  });

  final int? id;
  final String? propertyName;
  // final String? shortName;
  // final String? category;
  // final String? size;
  // final PropertyType? propertyType;
  final Location? location;
  final List<Media> media;

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json["id"],
      propertyName: json["property_name"],
      // shortName: json["short_name"],
      // category: json["category"],
      // size: json["size"],
      // propertyType: json["property_type"] == null ? null : PropertyType.fromJson(json["property_type"]),
      location:
          json["location"] == null ? null : Location.fromJson(json["location"]),
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
    );
  }

  // Map<String, dynamic> toJson() => {
  //     "id": id,
  //     "property_name": propertyName,
  //     "short_name": shortName,
  //     "category": category,
  //     "size": size,
  //     "property_type": propertyType?.toJson(),
  //     "location": location?.toJson(),
  //     "media": media.map((x) => x?.toJson()).toList(),
  // };
}

class Location {
  Location({
    required this.propertyId,
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.pincode,
  });

  final int? propertyId;
  final String? street;
  final String? city;
  final String? state;
  final String? country;
  final String? pincode;

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      propertyId: json["property_id"],
      street: json["street"],
      city: json["city"],
      state: json["state"],
      country: json["country"],
      pincode: json["pincode"],
    );
  }

  Map<String, dynamic> toJson() => {
        "property_id": propertyId,
        "street": street,
        "city": city,
        "state": state,
        "country": country,
        "pincode": pincode,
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
    required this.additionalInformation,
  });

  final int? id;
  final String? jobStatus;
  final String? occupantType;
  final int? noOfOccupantsAdults;
  final int? noOfOccupantsKids;
  final int? hasDisabledPerson;
  final String? dietaryPreference;
  final List<String> typesOfVehicle;
  final dynamic companyName;
  final dynamic companyType;
  final dynamic officeRegistrationNumber;
  final String? additionalInformation;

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
      additionalInformation: json["additional_information"],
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
        "companyName": companyName,
        "companyType": companyType,
        "OfficeRegistrationNumber": officeRegistrationNumber,
        "additional_information": additionalInformation,
      };
}

class Quater {
    Quater({
        required this.quarter,
      //  required this.rating,
        required this.allowForRating,
        required this.date
    });

    final int? quarter;
    //final int? rating;
    final bool? allowForRating;
    final String date;

    factory Quater.fromJson(Map<String, dynamic> json){ 
        return Quater(
            quarter: json["quarter"],
          //  rating: json["rating"],
            allowForRating: json["allow_for_rating"],
            date: json["date"] ?? "",
        );
    }

}
