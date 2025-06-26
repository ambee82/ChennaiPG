//OtpResponse

class OtpResponse {
  final String status;
  final int statusCode;
  final String message;
  final UserData data;

  OtpResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory OtpResponse.fromJson(Map<String, dynamic> json) {
    return OtpResponse(
      status: json['status'],
      statusCode: json['statuscode'],
      message: json['message'],
      data: UserData.fromJson(json['data']),
    );
  }
}

class UserData {
  final String token;
  final UserDetails userDetails;
  final RoleDetails roleDetails;
  final Address address;

  UserData({
    required this.token,
    required this.userDetails,
    required this.roleDetails,
    required this.address,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      token: json['token'] ?? "",
      userDetails: UserDetails.fromJson(json['userdetails'] ?? {}),
      roleDetails: RoleDetails.fromJson(json['roledetails'] ?? {}),
      address: Address.fromJson(json['address'] ?? {}),
    );
  }
}

class UserDetails {
  final int? id;
  final String whoweId;
  final String firstName;
  final String lastName;
  final String dob;
  final String mobileNo;
  final String email;
  final String pincode;
  final int termsAccepted;
  final int? subscriptionPlanId; // Change type accordingly
  final int isVerified;
  final int isActive;
  final int governmentProof;
  final String createdAt;
  final String updatedAt;

  UserDetails({
    required this.id,
    required this.whoweId,
    required this.firstName,
    required this.lastName,
    required this.dob,
    required this.mobileNo,
    required this.email,
    required this.pincode,
    required this.termsAccepted,
    required this.subscriptionPlanId,
    required this.isVerified,
    required this.isActive,
    required this.governmentProof,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserDetails.fromJson(Map<String, dynamic> json) {
    return UserDetails(
      id: json['id'] ?? 0,
      whoweId: json['whowe_id'] ?? "",
      firstName: json['first_name'] ?? "",
      lastName: json['last_name'] ?? "",
      dob: json['dob'] ?? "",
      mobileNo: json['mobile_no'] ?? "",
      email: json['email'] ?? "",
      pincode: json['pincode'] ?? "",
      termsAccepted: json['terms_accepted'] ?? 0,
      subscriptionPlanId: json['subscription_plan_id'] ?? 0,
      isVerified: json['is_verified'] ?? 0,
      isActive: json['is_active'] ?? 0,
      createdAt: json['created_at'] ?? "",
      updatedAt: json['updated_at'] ?? "",
      governmentProof: json['government_proof'] ?? 1,
    );
  }
}

class RoleDetails {
  final int role; // Change type accordingly

  RoleDetails({required this.role});

  factory RoleDetails.fromJson(Map<String, dynamic> json) {
    return RoleDetails(role: json['role'] ?? 0);
  }
}

class Address {
  final String? address1;
  final String? address2;
  final String? city;
  final String? state;
  final String? country;

  Address({
    this.address1,
    this.address2,
    this.city,
    this.state,
    this.country,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      address1: json['address1'] ?? "",
      address2: json['address2'] ?? "",
      city: json['city'] ?? "",
      state: json['state'] ?? "",
      country: json['country'] ?? "",
    );
  }
}
