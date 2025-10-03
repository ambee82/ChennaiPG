class ViewProfileResponse {
  String? status;
  int? statuscode;
  String? message;
  Data? data;

  ViewProfileResponse({this.status, this.statuscode, this.message, this.data});

  ViewProfileResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statuscode = json['statuscode'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['statuscode'] = this.statuscode;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  Userdetails? userdetails;
  Roledetails? roledetails;
  Locationdetails? locationdetails;
  SubscribedPlans? subscribedPlans;
  Limits? limits; // Added limits field

  Data(
      {this.userdetails,
      this.roledetails,
      this.locationdetails,
      this.subscribedPlans,
      this.limits});

  Data.fromJson(Map<String, dynamic> json) {
    userdetails = json['userdetails'] != null
        ? new Userdetails.fromJson(json['userdetails'])
        : null;
    roledetails = json['roledetails'] != null
        ? new Roledetails.fromJson(json['roledetails'])
        : null;
    locationdetails = json['locationdetails'] != null
        ? new Locationdetails.fromJson(json['locationdetails'])
        : null;
    limits =
        json['Limits'] != null ? new Limits.fromJson(json['Limits']) : null;
    if (json['subscribed_plans'] != null) {
      subscribedPlans = SubscribedPlans.fromJson(
          json['subscribed_plans']); // No list conversion needed
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.userdetails != null) {
      data['userdetails'] = this.userdetails!.toJson();
    }
    if (this.roledetails != null) {
      data['roledetails'] = this.roledetails!.toJson();
    }
    if (this.locationdetails != null) {
      data['locationdetails'] = this.locationdetails!.toJson();
    }
    if (this.subscribedPlans != null) {
      data['subscribed_plans'] = this.subscribedPlans!.toJson();
    }
    return data;
  }
}

class Limits {
  Limits({
    required this.post,
    required this.verification,
    required this.roomCount,
  });

  final Post? post;
  final Post? verification;
  final Post? roomCount;

  factory Limits.fromJson(Map<String, dynamic> json) {
    return Limits(
      post: json["post"] == null ? null : Post.fromJson(json["post"]),
      verification: json["verification"] == null
          ? null
          : Post.fromJson(json["verification"]),
      roomCount:
          json["room_count"] == null ? null : Post.fromJson(json["room_count"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "post": post?.toJson(),
        "verification": verification?.toJson(),
      };
}

class Post {
  Post({
    required this.used,
    required this.totalAllowed,
    required this.remaining,
  });

  final int? used;
  final int? totalAllowed;
  final int? remaining;

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      used: json["used"] ?? 0,
      totalAllowed: json["total_allowed"] ?? 0,
      remaining: json["remaining"] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        "used": used,
        "total_allowed": totalAllowed,
        "remaining": remaining,
      };
}

class Userdetails {
  int? id;
  String? whoweId;
  String? firstName;
  String? lastName;
  String? dob;
  String? mobileNo;
  String? email;
  String? pincode;
  String? profileImages;
  String? governmentProofImage;
  int? termsAccepted;
  int? subscriptionPlanId;
  int? isVerified;
  int? isActive;
  String? createdAt;
  String? updatedAt;
  String? overallRating;
  int? userCount;
  GovernmentProof? governmentProof;

  Userdetails(
      {this.id,
      this.whoweId,
      this.firstName,
      this.lastName,
      this.dob,
      this.mobileNo,
      this.email,
      this.pincode,
      this.profileImages,
      this.governmentProofImage,
      this.termsAccepted,
      this.subscriptionPlanId,
      this.isVerified,
      this.isActive,
      this.createdAt,
      this.updatedAt,
      this.overallRating,
      this.userCount,
      this.governmentProof});

  Userdetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    whoweId = json['whowe_id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    dob = json['dob'];
    mobileNo = json['mobile_no'];
    email = json['email'];
    pincode = json['pincode'];
    profileImages = json['profile_images'];
    governmentProofImage = json['government_proof_image'];
    termsAccepted = json['terms_accepted'];
    subscriptionPlanId = json['subscription_plan_id'];
    isVerified = json['is_verified'];
    isActive = json['is_active'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    overallRating = json['overall_rating'];
    userCount = json['user_count'];
    governmentProof = json['government_proof'] != null
        ? new GovernmentProof.fromJson(json['government_proof'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['whowe_id'] = this.whoweId;
    data['first_name'] = this.firstName;
    data['last_name'] = this.lastName;
    data['dob'] = this.dob;
    data['mobile_no'] = this.mobileNo;
    data['email'] = this.email;
    data['pincode'] = this.pincode;
    data['profile_images'] = this.profileImages;
    data['government_proof_image'] = this.governmentProofImage;
    data['terms_accepted'] = this.termsAccepted;
    data['subscription_plan_id'] = this.subscriptionPlanId;
    data['is_verified'] = this.isVerified;
    data['is_active'] = this.isActive;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['overall_rating'] = this.overallRating;
    data['user_count'] = this.userCount;
    if (this.governmentProof != null) {
      data['government_proof'] = this.governmentProof!.toJson();
    }
    return data;
  }
}

class GovernmentProof {
  int? id;
  String? name;
  Null createdAt;
  Null updatedAt;

  GovernmentProof({this.id, this.name, this.createdAt, this.updatedAt});

  GovernmentProof.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}

class Roledetails {
  int? role;

  Roledetails({this.role});

  Roledetails.fromJson(Map<String, dynamic> json) {
    role = json['role'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['role'] = this.role;
    return data;
  }
}

class Locationdetails {
  String? address1;
  String? address2;
  String? city;
  String? state;
  String? country;
  String? pincode;
  String? pincodeL;
  String? latitude;
  String? longitude;

  Locationdetails(
      {this.address1,
      this.address2,
      this.city,
      this.state,
      this.country,
      this.pincode,
      this.pincodeL,
      this.latitude,
      this.longitude});

  Locationdetails.fromJson(Map<String, dynamic> json) {
    address1 = json['address1'];
    address2 = json['address2'];
    city = json['city'];
    state = json['state'];
    country = json['country'];
    pincode = json['pincode'];
    pincodeL = json['pincode_l'];
    latitude = _toString(json['latitude']);
    longitude = _toString(json['longitude']);
  }

  String _toString(dynamic value) {
    if (value == null) return "";
    if (value is String) return value;
    if (value is double || value is int) return value.toString();
    return value.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['address1'] = this.address1;
    data['address2'] = this.address2;
    data['city'] = this.city;
    data['state'] = this.state;
    data['country'] = this.country;
    data['pincode'] = this.pincode;
    data['pincode_l'] = this.pincodeL;
    data['latitude'] = this.latitude;
    data['longitude'] = this.longitude;
    return data;
  }
}

class SubscribedPlans {
  int? id;
  String? name;
  String? image;
  String? colorCode;
  int? duration;
  String? durationType;
  String? price;
  String? purchaseDate;
  String? expiryDate;

  SubscribedPlans(
      {this.id,
      this.name,
      this.image,
      this.colorCode,
      this.duration,
      this.durationType,
      this.price,
      this.purchaseDate,
      this.expiryDate});

  SubscribedPlans.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
    colorCode = json['color_code'];
    duration = json['duration'];
    durationType = json['duration_type'];
    price = json['price'];
    purchaseDate = json['purchase_date'];
    expiryDate = json['expiry_date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['image'] = this.image;
    data['color_code'] = this.colorCode;
    data['duration'] = this.duration;
    data['duration_type'] = this.durationType;
    data['price'] = this.price;
    data['purchase_date'] = this.purchaseDate;
    data['expiry_date'] = this.expiryDate;
    return data;
  }
}
