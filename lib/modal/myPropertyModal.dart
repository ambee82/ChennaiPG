class Myproperty {
  List<Home>? home;
  List<Commercial>? commercial;
  List<PayingGest>? payingGest;

  Myproperty({this.home, this.commercial, this.payingGest});

  Myproperty.fromJson(Map<String, dynamic> json) {
    if (json['home'] != null) {
      home = <Home>[];
      json['home'].forEach((v) {
        home!.add(new Home.fromJson(v));
      });
    }
    if (json['commercial'] != null) {
      commercial = <Commercial>[];
      json['commercial'].forEach((v) {
        commercial!.add(new Commercial.fromJson(v));
      });
    }
    if (json['PG'] != null) {
      payingGest = <PayingGest>[];
      json['PG'].forEach((v) {
        payingGest!.add(new PayingGest.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.home != null) {
      data['home'] = this.home!.map((v) => v.toJson()).toList();
    }
    if (this.commercial != null) {
      data['commercial'] = this.commercial!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Home {
  int? id;
  int? userId;
  // int? propertyType;
  String? category;
  String? propertyName;
  String? shortName;
  int? bedrooms;
  // Null? bathrooms;
  String? size;
  // String? facing;
  // int? age;
  // Null? totalFloors;
  // Null? floor;
  String? expectedRent;
  // String? expectedDeposit;
  // String? maintenance;
  // Null? community;
  int? availability;
  // int? furnishing;
  // int? tenantsType;
  int? isActive;
  int? status;
  int? isFavorite;
  String? rejectReason;
  String? createdAt;
  String? updatedAt;
  String? overallRating;
  int? userCount;
  int? draftstep;
  bool? isEnrolled;
  Location? location;
  List<Media>? media;
  List<Amenities>? amenities;
  PropertyType? propertyTypes;
  List<ResubmitInfo>? resubmitInfoList;
  String? reason;
  Home(
      {this.id,
      this.userId,
      // this.propertyType,
      this.category,
      this.propertyName,
      this.shortName,
      this.bedrooms,
      // this.bathrooms,
      this.size,
      this.status,
      // this.facing,
      // this.age,
      // this.totalFloors,
      // this.floor,
      this.expectedRent,
      // this.expectedDeposit,
      // this.maintenance,
      // this.community,
      this.availability,
      // this.furnishing,
      // this.tenantsType,
      this.isActive,
      this.isFavorite,
      this.draftstep,
      this.createdAt,
      this.updatedAt,
      this.overallRating,
      this.userCount,
      this.isEnrolled,
      this.location,
      this.media,
      this.rejectReason,
      this.amenities,
      this.propertyTypes,
      this.resubmitInfoList,
      this.reason});

  Home.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    // propertyType = json['property_type'] ?? 0;
    category = json['category'] ?? "";
    propertyName = json['property_name'] ?? "";
    shortName = json['short_name'] ?? "shortName";
    bedrooms = json['bedrooms'] ?? 0;
    // bathrooms = json['bathrooms'];
    size = json['size'] ?? "";
    // facing = json['facing'];
    // age = json['age'];
    // totalFloors = json['total_floors'];
    // floor = json['floor'];
    expectedRent = json['expected_rent'] ?? "";
    status = json['status'] ?? 0;
    // expectedDeposit = json['expected_deposit'];
    // maintenance = json['maintenance'];
    // community = json['community'];
    availability = json['availability'] ?? 0;
    // furnishing = json['furnishing'];
    // tenantsType = json['tenants_type'];
    isActive = json['is_active'];
    isFavorite = json['is_favorite'] ?? 0;
    draftstep = json['draftstep'] ?? 0;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    overallRating = json['overall_rating'].toString() ?? "";
    userCount = json['user_count'] ?? 0;
    isEnrolled = json["isEnrolled"] ?? false;
    rejectReason = json["reason"] ?? "";
    reason = json["reason"] ?? "";
    propertyTypes = json["property_types"] == null
        ? null
        : PropertyType.fromJson(json["property_types"]);
    resubmitInfoList = json["adminquery"] == null
        ? []
        : List<ResubmitInfo>.from(
            json["adminquery"]!.map((x) => ResubmitInfo.fromJson(x)));
    location = json['location'] != null
        ? new Location.fromJson(json['location'])
        : Location();
    if (json['media'] != null && json['media'] != []) {
      media = <Media>[];
      json['media'].forEach((v) {
        media!.add(new Media.fromJson(v));
      });
    } else {
      media = <Media>[];
    }
    if (json['amenities'] != null) {
      amenities = <Amenities>[];
      json['amenities'].forEach((v) {
        amenities!.add(new Amenities.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    // data['property_type'] = this.propertyType;
    data['category'] = this.category;
    data['property_name'] = this.propertyName;
    data['short_name'] = this.shortName;
    data['bedrooms'] = this.bedrooms;
    // data['bathrooms'] = this.bathrooms;
    data['size'] = this.size;
    // data['facing'] = this.facing;
    // data['age'] = this.age;
    // data['total_floors'] = this.totalFloors;
    // data['floor'] = this.floor;
    data['expected_rent'] = this.expectedRent;
    // data['expected_deposit'] = this.expectedDeposit;
    // data['maintenance'] = this.maintenance;
    // data['community'] = this.community;
    data['availability'] = this.availability;
    // data['furnishing'] = this.furnishing;
    // data['tenants_type'] = this.tenantsType;
    data['is_active'] = this.isActive;
    data['is_favorite'] = this.isFavorite;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.location != null) {
      data['location'] = this.location!.toJson();
    }
    if (this.media != null) {
      data['media'] = this.media!.map((v) => v.toJson()).toList();
    }
    if (this.amenities != null) {
      data['amenities'] = this.amenities!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Location {
  int? id;
  int? propertyId;
  String? buildingname;
  String? address;
  String? buildingName;
  String? street;
  String? area;
  String? pincode;
  String? city;
  String? state;
  String? country;
  String? landmark;
  String? icon;
  String? createdAt;
  String? updatedAt;
  String? latitude;
  String? longitude;

  Location(
      {this.id,
      this.propertyId,
      this.buildingname,
      this.address,
      this.buildingName,
      this.street,
      this.area,
      this.pincode,
      this.city,
      this.state,
      this.country,
      this.landmark,
      this.icon,
      this.createdAt,
      this.updatedAt,
      this.latitude,
      this.longitude});

  Location.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    propertyId = json['property_id'];
    buildingname = json['buildingname'] ?? "";
    address = json['address'] ?? "";
    buildingName = json['building_name'] ?? "";
    street = json['street'] ?? "";
    area = json['area'] ?? "";
    pincode = json['pincode'] ?? "";
    city = json['city'] ?? "";
    state = json['state'] ?? "";
    country = json['country'] ?? "";
    landmark = json['landmark'] ?? "";
    icon = json['icon'] ?? "";
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    latitude = json['latitude'] ?? "";
    longitude = json['longitude'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['property_id'] = this.propertyId;
    data['buildingname'] = this.buildingname;
    data['address'] = this.address;
    data['building_name'] = this.buildingName;
    data['street'] = this.street;
    data['area'] = this.area;
    data['pincode'] = this.pincode;
    data['city'] = this.city;
    data['state'] = this.state;
    data['country'] = this.country;
    data['landmark'] = this.landmark;
    data['icon'] = this.icon;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['latitude'] = this.latitude;
    data['longitude'] = this.longitude;
    return data;
  }
}

class Media {
  int? id;
  int? propertyId;
  String? fileName;
  String? filePath;
  String? createdAt;
  String? updatedAt;

  Media(
      {this.id,
      this.propertyId,
      this.fileName,
      this.filePath,
      this.createdAt,
      this.updatedAt});

  Media.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    propertyId = json['property_id'];
    fileName = json['file_name'];
    filePath = json['file_path'] ?? "";
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['property_id'] = this.propertyId;
    data['file_name'] = this.fileName;
    data['file_path'] = this.filePath;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}

class Amenities {
  int? id;
  int? propertyId;
  int? amenityId;
  int? isSelected;
  // Null? quantity;
  // Null? description;
  int? isActive;
  String? createdAt;
  String? updatedAt;

  Amenities(
      {this.id,
      this.propertyId,
      this.amenityId,
      this.isSelected,
      // this.quantity,
      // this.description,
      this.isActive,
      this.createdAt,
      this.updatedAt});

  Amenities.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    propertyId = json['property_id'];
    amenityId = json['amenity_id'];
    isSelected = json['is_selected'];
    // quantity = json['quantity'];
    // description = json['description'];
    isActive = json['is_active'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['property_id'] = this.propertyId;
    data['amenity_id'] = this.amenityId;
    data['is_selected'] = this.isSelected;
    // data['quantity'] = this.quantity;
    // data['description'] = this.description;
    data['is_active'] = this.isActive;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}

class Commercial {
  int? id;
  int? userId;
  // int? propertyType;
  String? category;
  String? propertyName;
  String? shortName;
  // int? bedrooms;
  // Null? bathrooms;
  String? size;
  // String? facing;
  int? age;
  int? status;
  // Null? totalFloors;
  // Null? floor;
  String? expectedRent;
  int? draftstep;
  // String? expectedDeposit;
  // String? maintenance;
  // Null? community;
  // int? availability;
  // int? furnishing;
  int? tenantsType;
  int? isActive;
  int? isFavorite;
  String? createdAt;
  String? updatedAt;
  String? overallRating;
  String? rejectReason;
  int? userCount;
  bool? isEnrolled;
  Location? location;
  List<Media>? media;
  List<Amenities>? amenities;
  List<ResubmitInfo>? resubmitInfoList;
  PropertyType? propertyTypes;
  String? reason;
  Commercial(
      {this.id,
      this.userId,
      // this.propertyType,
      this.category,
      this.propertyName,
      this.shortName,
      // this.bedrooms,
      // this.bathrooms,
      this.size,
      // this.facing,
      this.age,
      this.status,
      // this.totalFloors,
      // this.floor,
      this.expectedRent,
      this.rejectReason,
      // this.expectedDeposit,
      // this.maintenance,
      // this.community,
      // this.availability,
      // this.furnishing,
      this.draftstep,
      this.tenantsType,
      this.isActive,
      this.isFavorite,
      this.createdAt,
      this.updatedAt,
      this.overallRating,
      this.isEnrolled,
      this.userCount,
      this.location,
      this.media,
      this.amenities,
      this.propertyTypes,
      this.resubmitInfoList,
      this.reason});

  Commercial.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    // propertyType = json['property_type'];
    category = json['category'] ?? "";
    propertyName = json['property_name'] ?? "";
    shortName = json['short_name'] ?? "ShortName";
    // bedrooms = json['bedrooms'];
    // bathrooms = json['bathrooms'];
    size = json['size'] ?? "";
    // facing = json['facing'];
    age = json['age'] ?? 0;
    age = json['age'] ?? 0;
    status = json['status'] ?? 0;
    // totalFloors = json['total_floors'];
    // floor = json['floor'];
    expectedRent = json['expected_rent'] ?? "";
    // expectedDeposit = json['expected_deposit'];
    // maintenance = json['maintenance'];
    // community = json['community'];
    // availability = json['availability'];
    // furnishing = json['furnishing'];
    tenantsType = json['tenants_type'] ?? 0;
    isActive = json['is_active'];
    isFavorite = json['is_favorite'] ?? 0;
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    overallRating = json['overall_rating'].toString();
    userCount = json['user_count'] ?? 0;
    isEnrolled = json["isEnrolled"];
    draftstep = json['draftstep'] ?? 0;
    rejectReason = json["reason"] ?? "";
    reason = json["reason"] ?? "";
    propertyTypes = json["property_types"] == null
        ? null
        : PropertyType.fromJson(json["property_types"]);
    resubmitInfoList = json["adminquery"] == null
        ? []
        : List<ResubmitInfo>.from(
            json["adminquery"]!.map((x) => ResubmitInfo.fromJson(x)));
    location = json['location'] != null
        ? new Location.fromJson(json['location'])
        : Location();
    if (json['media'] != null) {
      media = <Media>[];
      json['media'].forEach((v) {
        media!.add(new Media.fromJson(v));
      });
    }
    if (json['amenities'] != null) {
      amenities = <Amenities>[];
      json['amenities'].forEach((v) {
        amenities!.add(new Amenities.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    // data['property_type'] = this.propertyType;
    data['category'] = this.category;
    data['property_name'] = this.propertyName;
    data['short_name'] = this.shortName;
    // data['bedrooms'] = this.bedrooms;
    // data['bathrooms'] = this.bathrooms;
    data['size'] = this.size;
    // data['facing'] = this.facing;
    data['age'] = this.age;
    // data['total_floors'] = this.totalFloors;
    // data['floor'] = this.floor;
    data['expected_rent'] = this.expectedRent;
    // data['expected_deposit'] = this.expectedDeposit;
    // data['maintenance'] = this.maintenance;
    // data['community'] = this.community;
    // data['availability'] = this.availability;
    // data['furnishing'] = this.furnishing;
    data['tenants_type'] = this.tenantsType;
    data['is_active'] = this.isActive;
    data['is_favorite'] = this.isFavorite;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.location != null) {
      data['location'] = this.location!.toJson();
    }
    if (this.media != null) {
      data['media'] = this.media!.map((v) => v.toJson()).toList();
    }
    if (this.amenities != null) {
      data['amenities'] = this.amenities!.map((v) => v.toJson()).toList();
    }
    return data;
  }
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
      answer: json['answer'] ?? "", receiverdate: json['updated_at'] ?? "",
      senderdate: json['created_at'] ?? "",
    );
  }
}

class PayingGest {
  PayingGest(
      {required this.id,
      required this.category,
      required this.propertyName,
      required this.shortName,
      // required this.description,
      // required this.age,
      required this.community,
      required this.status,
      required this.draftstep,
      // required this.idProof,
      // required this.disabledPerson,
      required this.preferredGender,
      required this.roomCategory,
      required this.pgRent,
      required this.foodProvided,
      required this.pgDeposit,
      required this.foodCategory,
      required this.overallRating,
      required this.userCount,
      required this.isEnrolled,
      required this.location,
      required this.media,
      // required this.addpropertyimage,
      required this.resubmitInfoList,
      this.reason,
      required this.pgCount,
      required this.pgTotalCount,
      required this.isPGPaymentCheck});

  final int? id;
  final String? category;
  final String? propertyName;
  final String? shortName;
  // final String? description;
  // final int? age;
  final String? community;
  final int? status;
  final int? draftstep;
  // final String? idProof;
  // final String? disabledPerson;
  final String? preferredGender;
  final List<String> roomCategory;
  final List<String> pgRent;
  final List<String> foodProvided;
  final List<String> pgDeposit;
  final dynamic foodCategory;
  final String? overallRating;
  final int? userCount;
  final bool? isEnrolled;
  final Location? location;
  final List<Media> media;
  // final List<Addpropertyimage> addpropertyimage;
  List<ResubmitInfo>? resubmitInfoList;
  String? reason;
  final int pgCount, pgTotalCount;
  final bool isPGPaymentCheck;
  factory PayingGest.fromJson(Map<String, dynamic> json) {
    return PayingGest(
        id: json["id"],
        category: json["category"],
        propertyName: json["property_name"],
        shortName: json["short_name"],
        // description: json["description"],
        // age: json["age"],
        community: json["community"],
        status: json["status"],
        draftstep: json["draftstep"],
        // idProof: json["id_proof"],
        // disabledPerson: json["disabled_person"],
        preferredGender: json["preferred_gender"],
        roomCategory: json["room_category"] == null
            ? []
            : List<String>.from(json["room_category"]!.map((x) => x)),
        pgRent: json["pg_rent"] == null
            ? []
            : List<String>.from(json["pg_rent"]!.map((x) => x)),
        foodProvided: json["food_provided"] == null
            ? []
            : List<String>.from(json["food_provided"]!.map((x) => x)),
        pgDeposit: json["pg_deposit"] == null
            ? []
            : List<String>.from(json["pg_deposit"]!.map((x) => x)),
        foodCategory: json["food_category"],
        overallRating: json["overall_rating"],
        userCount: json["user_count"],
        isEnrolled: json["isEnrolled"],
        reason: json["reason"],
        location: json["location"] == null
            ? Location()
            : Location.fromJson(json["location"]),
        media: json["media"] == null
            ? []
            : List<Media>.from(json["media"]!.map((x) => Media.fromJson(x))),
        // addpropertyimage: json["addpropertyimage"] == null ? [] : List<Addpropertyimage>.from(json["addpropertyimage"]!.map((x) => Addpropertyimage.fromJson(x))),
        resubmitInfoList: json["adminquery"] == null
            ? []
            : List<ResubmitInfo>.from(
                json["adminquery"]!.map((x) => ResubmitInfo.fromJson(x)),
              ),
        pgCount: json["pg_bed_count"] ?? 0,
        pgTotalCount: json["pg_bed_rooms"] ?? 0,
        isPGPaymentCheck: json["pg_payment_check"] ?? true);
  }
}

class PropertyType {
  PropertyType({
    required this.id,
    required this.category,
    required this.type,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String category;
  final String type;
  final int isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory PropertyType.fromJson(Map<String, dynamic> json) {
    return PropertyType(
      id: json["id"] ?? 0,
      category: json["category"] ?? "",
      type: json["type"] ?? "",
      isActive: json["is_active"] ?? 0,
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
    );
  }
}
