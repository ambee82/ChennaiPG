class AddressModal {
  String? status;
  int? statuscode;
  String? message;
  Data? data;

  AddressModal({this.status, this.statuscode, this.message, this.data});

  AddressModal.fromJson(Map<String, dynamic> json) {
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

  Data({this.userdetails, this.roledetails, this.locationdetails});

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
    return data;
  }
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
  int? termsAccepted;
  int? subscriptionPlanId;
  int? isVerified;
  int? isActive;
  String? createdAt;
  String? updatedAt;

  Userdetails(
      {this.id,
      this.whoweId,
      this.firstName,
      this.lastName,
      this.dob,
      this.mobileNo,
      this.email,
      this.pincode,
      this.termsAccepted,
      this.subscriptionPlanId,
      this.isVerified,
      this.isActive,
      this.createdAt,
      this.updatedAt});

  Userdetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    whoweId = json['whowe_id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    dob = json['dob'];
    mobileNo = json['mobile_no'];
    email = json['email'];
    pincode = json['pincode'];
    termsAccepted = json['terms_accepted'];
    subscriptionPlanId = json['subscription_plan_id'];
    isVerified = json['is_verified'];
    isActive = json['is_active'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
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
    data['terms_accepted'] = this.termsAccepted;
    data['subscription_plan_id'] = this.subscriptionPlanId;
    data['is_verified'] = this.isVerified;
    data['is_active'] = this.isActive;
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

  Locationdetails(
      {this.address1, this.address2, this.city, this.state, this.country});

  Locationdetails.fromJson(Map<String, dynamic> json) {
    address1 = json['address1'];
    address2 = json['address2'];
    city = json['city'];
    state = json['state'];
    country = json['country'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['address1'] = this.address1;
    data['address2'] = this.address2;
    data['city'] = this.city;
    data['state'] = this.state;
    data['country'] = this.country;
    return data;
  }
}
