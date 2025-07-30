class MyRatings {
  MyRatings({
    required this.status,
    required this.statuscode,
    required this.message,
    required this.data,
  });

  final String? status;
  final int? statuscode;
  final String? message;
  final Data1? data;

  factory MyRatings.fromJson(Map<String, dynamic> json) {
    return MyRatings(
      status: json["status"],
      statuscode: json["statuscode"],
      message: json["message"],
      data: json["data"] == null ? null : Data1.fromJson(json["data"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "status": status,
        "statuscode": statuscode,
        "message": message,
        "data": data?.toJson(),
      };
}

class Data1 {
  Data1({
    required this.propertyDetails,
    required this.userDetails,
    required this.ratingDetails,
  });

  final PropertyDetails? propertyDetails;
  final UserDetails? userDetails;
  final RatingDetails? ratingDetails;

  factory Data1.fromJson(Map<String, dynamic> json) {
    return Data1(
      propertyDetails: json["property_details"] == null
          ? null
          : PropertyDetails.fromJson(json["property_details"]),
      userDetails: json["user_details"] == null
          ? null
          : UserDetails.fromJson(json["user_details"]),
      ratingDetails: json["rating_details"] == null
          ? null
          : RatingDetails.fromJson(json["rating_details"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "property_details": propertyDetails?.toJson(),
        "user_details": userDetails?.toJson(),
        "rating_details": ratingDetails?.toJson(),
      };
}

class PropertyDetails {
  PropertyDetails({
    required this.id,
    required this.propertyName,
    required this.shortName,
    required this.size,
    required this.expectedRent,
    required this.category,
    required this.location,
    required this.media,
    required this.overallRating,
    required this.userCount,
  });

  final int? id;
  final String? propertyName;
  final String? shortName;
  final String? size;
  final String? expectedRent;
  final String? category;
  final Location? location;
  final List<Media> media;
  final String? overallRating;
  final int? userCount;

  factory PropertyDetails.fromJson(Map<String, dynamic> json) {
    return PropertyDetails(
      id: json["id"],
      propertyName: json["property_name"],
      shortName: json["short_name"],
      size: json["size"],
      expectedRent: json["expected_rent"], //overall_rating user_count
      category: json["category"],
      location:
          json["location"] == null ? null : Location.fromJson(json["location"]),
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
      overallRating: json["overall_rating"] ?? "",
      userCount: json["user_count"] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "property_name": propertyName,
        "short_name": shortName,
        "size": size,
        "expected_rent": expectedRent,
        "category": category,
        "location": location?.toJson(),
        "media": media.map((x) => x.toJson()).toList(),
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
  final dynamic landmark;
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

class RatingDetails {
  RatingDetails(
      {required this.rating,
      required this.userCount,
      required this.latestReviews,
      required this.bestReviews});

  final double? rating;
  final int? userCount;
  final List<LatestReview> latestReviews;
  final List<LatestReview> bestReviews;

  factory RatingDetails.fromJson(Map<String, dynamic> json) {
    return RatingDetails(
      rating: (json["rating"] is int)
          ? (json["rating"] as int).toDouble()
          : json["rating"] as double?,
      userCount: json["user_count"],
      latestReviews: json["latest_reviews"] == null
          ? []
          : List<LatestReview>.from(
              json["latest_reviews"]!.map((x) => LatestReview.fromJson(x))),
      bestReviews: json["latest_reviews"] == null
          ? []
          : List<LatestReview>.from(
              json["best_rating"]!.map((x) => LatestReview.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "rating": rating,
        "user_count": userCount,
        "latest_reviews": latestReviews.map((x) => x.toJson()).toList(),
      };
}

class LatestReview {
  LatestReview(
      {required this.review,
      required this.rating,
      required this.status,
      required this.categoryId,
      required this.subcategory,
      required this.quarter,
      required this.category,
      required this.title});

  final String? review;
  final double? rating;
  final int? status;
  final int? categoryId;
  final String? category;
  final List<String> subcategory;
  final int? quarter;
  final String? title;

  factory LatestReview.fromJson(Map<String, dynamic> json) {
    return LatestReview(
      review: json["review"],
      rating: (json["rating"] is int)
          ? (json["rating"] as int).toDouble()
          : json["rating"] as double?,
      status: json["status"],
      categoryId: json["category_id"],
      subcategory: json["subcategory"] == null
          ? []
          : List<String>.from(json["subcategory"]!.map((x) => x)),
      quarter: json["quarter"],
      category: json["category"] ?? "",
      title: json["title"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
        "review": review,
        "rating": rating,
        "status": status,
        "category_id": categoryId,
        "subcategory_id": subcategory.map((x) => x).toList(),
        "quarter": quarter,
        "category": category,
        "title": title
      };
}

class UserDetails {
  UserDetails({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.whoweId,
    required this.role,
    required this.profileImages,
  });

  final int? id;
  final String? firstName;
  final String? lastName;
  final String? whoweId;
  final int? role;
  final String? profileImages;

  factory UserDetails.fromJson(Map<String, dynamic> json) {
    return UserDetails(
      id: json["id"],
      firstName: json["first_name"],
      lastName: json["last_name"],
      whoweId: json["whowe_id"],
      role: json["role"],
      profileImages: json["profile_images"],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
        "whowe_id": whoweId,
        "role": role,
        "profile_images": profileImages,
      };
}
