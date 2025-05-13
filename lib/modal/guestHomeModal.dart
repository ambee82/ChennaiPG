class GuestHomeMOdal {
  final String status;
  final int statusCode;
  final String message;
  final Data data;

  GuestHomeMOdal({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory GuestHomeMOdal.fromJson(Map<String, dynamic> json) {
    return GuestHomeMOdal(
      status: json['status'],
      statusCode: json['statuscode'],
      message: json['message'],
      data: Data.fromJson(json['data']),
    );
  }
}

class Data {
  final List<Step> steps;
  // final UserDetails? userDetails;
  final List<GuestBanners> banners;
  final HomepageImage homepageImage;
  final List<dynamic> testimonial;
  final List<GNearbyProperty> nearbyProperties;

  Data({
    required this.steps,
    // required this.userDetails,
    required this.banners,
    required this.homepageImage,
    required this.testimonial,
    required this.nearbyProperties,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      steps: List<Step>.from(json['steps'].map((x) => Step.fromJson(x))),
      // userDetails: json['userDetails'] != null ? UserDetails.fromJson(json['userDetails']) : null,
      banners: List<GuestBanners>.from(
          json['banners'].map((x) => GuestBanners.fromJson(x))),
      homepageImage: HomepageImage.fromJson(json['homepageImage']),
      testimonial: List<dynamic>.from(json['testimonial'].map((x) => x)),
      nearbyProperties: json["nearbyProperties"] == null
          ? []
          : List<GNearbyProperty>.from(
              json["nearbyProperties"].map((x) => GNearbyProperty.fromJson(x))),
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

class GuestBanners {
  final int id;
  final String image;
  final String text;
  final dynamic subtext;
  final dynamic video;
  final String createdAt;
  final String updatedAt;
  final int isActive;
  final String category;

  GuestBanners({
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

  factory GuestBanners.fromJson(Map<String, dynamic> json) {
    return GuestBanners(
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

class GNearbyProperty {
  GNearbyProperty({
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

  factory GNearbyProperty.fromJson(Map<String, dynamic> json) {
    return GNearbyProperty(
      id: json["id"],
      propertyId: json["property_id"],
      // buildingname: json["buildingname"],
      address: json["address"],
      // buildingName: json["building_name"],
      street: json["street"],
      area: json["area"],
      pincode: json["pincode"],
      city: json["city"],
      state: json["state"],
      country: json["country"],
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
  Property( {
    required this.id,
    required this.userId,
    required this.propertyType,
    this.category,
    // required this.category,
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
    // required this.isFavorite,
    // required this.createdAt,
    // required this.updatedAt,
    required this.media,
    this.preferredgender,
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
  // final String? category;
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
  // final dynamic isFavorite;
  // final DateTime? createdAt;
  // final DateTime? updatedAt;
  final List<Media> media;
  final String? preferredgender;
  final String? pgrent;
  final String? roomcategory;
  final String? foodprovided;
  final String? pgdeposit;
  final String? pgbedrooms;
  final String? foodcategory;
  final double overallRating;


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
      // isFavorite: json["is_favorite"],
      // createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      // updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      media: json["media"] == null
          ? []
          : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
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
