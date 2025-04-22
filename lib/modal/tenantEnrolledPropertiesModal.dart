class TenantEnrolledProperties {
  TenantEnrolledProperties({
    required this.status,
    required this.statuscode,
    required this.message,
    required this.data,
  });

  final String? status;
  final int? statuscode;
  final String? message;
  final Data? data;

  factory TenantEnrolledProperties.fromJson(Map<String, dynamic> json) {
    return TenantEnrolledProperties(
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
    required this.current,
    required this.history,
  });

  final List<Current> current;
  final List<Current> history;

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      current: json["current"] == null
          ? []
          : List<Current>.from(
              json["current"]!.map((x) => Current.fromJson(x))),
      history: json["history"] == null
          ? []
          : List<Current>.from(
              json["history"]!.map((x) => Current.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "current": current.map((x) => x.toJson()).toList(),
        "history": history.map((x) => x.toJson()).toList(),
      };
}

class Current {
  Current({
    required this.id,
    required this.propertyName,
    required this.shortName,
    required this.category,
    required this.size,
    required this.expectedRent,
    required this.location,
    required this.media,
    required this.overallRating,
    required this.userCount,
  });

  final int? id;
  final String? propertyName;
  final String? shortName;
  final String? category;
  final String? size;
  final String? expectedRent;
  final Location? location;
  final List<Media> media;
  final String? overallRating;
  final int? userCount;

  factory Current.fromJson(Map<String, dynamic> json) {
    return Current(
      id: json["id"],
      propertyName: json["property_name"],
      shortName: json["short_name"],
      category: json["category"],
      size: json["size"],
      expectedRent: json["expected_rent"],
      location:
          json["location"] == null ? null : Location.fromJson(json["location"]),
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
      overallRating: json["overall_rating"].toString() ?? "0",
      userCount: json["user_count"] ?? 0,
    );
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
        "overall_rating": overallRating,
        "user_count": userCount,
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
