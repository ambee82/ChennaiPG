class PropertyRateReview {
  PropertyRateReview({
    required this.status,
    required this.statuscode,
    required this.message,
    required this.data,
  });

  final String? status;
  final int? statuscode;
  final String? message;
  final Data? data;

  factory PropertyRateReview.fromJson(Map<String, dynamic> json) {
    return PropertyRateReview(
      status: json["status"],
      statuscode: json["statuscode"],
      message: json["message"],
      data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );
  }

  // Map<String, dynamic> toJson() => {
  //       "status": status,
  //       "statuscode": statuscode,
  //       "message": message,
  //       "data": data?.toJson(),
  //     };
}

class Data {
  Data({
    required this.propertyDetails,
    required this.overallRating,
    required this.tenantCount,
    required this.tenants,
  });

  final PropertyDetails? propertyDetails;
  final String? overallRating;
  final int? tenantCount;
  final Tenants? tenants;

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      propertyDetails: json["property_details"] == null
          ? null
          : PropertyDetails.fromJson(json["property_details"]),
      overallRating: json["overall_rating"] ?? '',
      tenantCount: json["user_count"] ?? 0,
      tenants: json["users"] == null ? null : Tenants.fromJson(json["users"]),
    );
  }

  // Map<String, dynamic> toJson() => {
  //       "property_details": propertyDetails?.toJson() ?? '',
  //       "overall_rating": overallRating ?? '',
  //       "tenant_count": tenantCount ?? '',
  //       "tenants": tenants?.toJson() ?? '',
  //     };
}

class PropertyDetails {
  PropertyDetails(
      {required this.id,
      required this.propertyName,
      required this.shortName,
      required this.category,
      required this.size,
      required this.expectedRent,
      required this.location,
      required this.media,
      this.preferredgender});

  final int? id;
  final String? propertyName;
  final String? shortName;
  final String? category;
  final String? size;
  final String? expectedRent;
  final Location? location;
  final List<Media> media;
  final String? preferredgender;

  factory PropertyDetails.fromJson(Map<String, dynamic> json) {
    return PropertyDetails(
        id: json["id"],
        propertyName: json["property_name"],
        shortName: json["short_name"],
        category: json["category"],
        size: json["size"],
        expectedRent: json["expected_rent"],
        location: json["location"] == null
            ? null
            : Location.fromJson(json["location"]),
        media: json["media"] == null
            ? []
            : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
        preferredgender: json["preferred_gender"] ?? "");
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "property_name": propertyName,
        "short_name": shortName,
        "category": category,
        "size": size,
        "expected_rent": expectedRent,
        "location": location?.toJson(),
        "media": media.map((x) => x.toJson()).toList(),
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

class Tenants {
  Tenants({
    required this.current,
    required this.history,
  });

  final Current? current;
  final List<Current> history;

  factory Tenants.fromJson(Map<String, dynamic> json) {
    return Tenants(
      current:
          json["current"] == null ? null : Current.fromJson(json["current"]),
      history: json["history"] == null
          ? []
          : List<Current>.from(
              json["history"]!.map((x) => Current.fromJson(x))),
    );
  }

  // Map<String, dynamic> toJson() => {
  //       "current": current?.toJson(),
  //       "history": history.map((x) => x).toList(),
  //     };
}

class Current {
  Current({
    this.tenantDetails,
    required this.reviews,
  });

  final TenantDetails? tenantDetails;
  final Reviews? reviews;

  factory Current.fromJson(Map<String, dynamic> json) {
    return Current(
      tenantDetails: json["user_details"] == null
          ? null
          : TenantDetails.fromJson(json["user_details"]),
      reviews:
          json["reviews"] == null ? null : Reviews.fromJson(json["reviews"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "tenant_details": tenantDetails?.toJson(),
        "reviews": reviews?.toJson(),
      };
}

class Reviews {
  Reviews({
    required this.quarter1,
    required this.quarter2,
    required this.quarter3,
    required this.quarter4,
  });

  final Quarter1? quarter1;
  final Quarter1? quarter2;
  final Quarter1? quarter3;
  final Quarter1? quarter4;

  factory Reviews.fromJson(Map<String, dynamic> json) {
    return Reviews(
      quarter1: json["quarter_1"] == null
          ? null
          : Quarter1.fromJson(json["quarter_1"]),
      quarter2: json["quarter_2"] == null
          ? null
          : Quarter1.fromJson(json["quarter_2"]),
      quarter3: json["quarter_3"] == null
          ? null
          : Quarter1.fromJson(json["quarter_3"]),
      quarter4: json["quarter_4"] == null
          ? null
          : Quarter1.fromJson(json["quarter_4"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "quarter_1": quarter1?.toJson(),
        "quarter_2": quarter2,
        "quarter_3": quarter3,
        "quarter_4": quarter4,
      };
}

class Quarter1 {
  Quarter1({
    required this.review,
    required this.rating,
    required this.status,
    required this.category,
    required this.subcategory,
    required this.createdAt,
  });

  final String? review;
  final String? rating;
  final int? status;
  final String? category;
  final List<String> subcategory;
  final DateTime? createdAt;

  factory Quarter1.fromJson(Map<String, dynamic> json) {
    return Quarter1(
      review: json["review"] ?? "",
      rating: json["rating"].toString(),
      status: json["status"],
      category: json["category"],
      subcategory: json["subcategory"] == null
          ? []
          : List<String>.from(json["subcategory"]!.map((x) => x)),
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
    );
  }

  Map<String, dynamic> toJson() => {
        "review": review,
        "rating": rating,
        "status": status,
        "category": category,
        "subcategory": subcategory.map((x) => x).toList(),
        "created_at": createdAt?.toIso8601String(),
      };
}

class TenantDetails {
  TenantDetails({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.profileImage,
    required this.updatedAt,
  });

  final int? id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final dynamic profileImage;
  final String? updatedAt;

  factory TenantDetails.fromJson(Map<String, dynamic> json) {
    return TenantDetails(
      id: json["id"],
      firstName: json["first_name"],
      lastName: json["last_name"],
      email: json["email"],
      profileImage: json["profile_image"],
      updatedAt: json["updated_at"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "email": email,
        "profile_image": profileImage,
        "updated_at": updatedAt,
      };
}
