

class GoogleUserLoggedModal {
    GoogleUserLoggedModal({
        required this.status,
        required this.statuscode,
        required this.message,
        required this.data,
    });

    final String status;
    final int statuscode;
    final String message;
    final Data? data;

    factory GoogleUserLoggedModal.fromJson(Map<String, dynamic> json){ 
        return GoogleUserLoggedModal(
            status: json["status"] ?? "",
            statuscode: json["statuscode"] ?? 0,
            message: json["message"] ?? "",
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
        required this.token,
        required this.userdetails,
        required this.roledetails,
        required this.address,
    });

    final String token;
    final Userdetails? userdetails;
    final Roledetails? roledetails;
    final Address? address;

    factory Data.fromJson(Map<String, dynamic> json){ 
        return Data(
            token: json["token"] ?? "",
            userdetails: json["userdetails"] == null ? null : Userdetails.fromJson(json["userdetails"]),
            roledetails: json["roledetails"] == null ? null : Roledetails.fromJson(json["roledetails"]),
            address: json["address"] == null ? null : Address.fromJson(json["address"]),
        );
    }

    Map<String, dynamic> toJson() => {
        "token": token,
        "userdetails": userdetails?.toJson(),
        "roledetails": roledetails?.toJson(),
        "address": address?.toJson(),
    };

}

class Address {
    Address({
        required this.address1,
        required this.address2,
        required this.city,
        required this.state,
        required this.country,
    });

    final String address1;
    final String address2;
    final String city;
    final String state;
    final String country;

    factory Address.fromJson(Map<String, dynamic> json){ 
        return Address(
            address1: json["address1"] ?? "",
            address2: json["address2"] ?? "",
            city: json["city"] ?? "",
            state: json["state"] ?? "",
            country: json["country"] ?? "",
        );
    }

    Map<String, dynamic> toJson() => {
        "address1": address1,
        "address2": address2,
        "city": city,
        "state": state,
        "country": country,
    };

}

class Roledetails {
    Roledetails({
        required this.role,
    });

    final int role;

    factory Roledetails.fromJson(Map<String, dynamic> json){ 
        return Roledetails(
            role: json["role"] ?? 0,
        );
    }

    Map<String, dynamic> toJson() => {
        "role": role,
    };

}

class Userdetails {
    Userdetails({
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
        required this.userVerified,
        required this.createdAt,
        required this.updatedAt,
    });

    final int id;
    final String whoweId;
    final String firstName;
    final String lastName;
    final String? dob;
    final String mobileNo;
    final String email;
    final String pincode;
    final int termsAccepted;
    final int subscriptionPlanId;
    final int isVerified;
    final int isActive;
    final int governmentProof;
    final int userVerified;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    factory Userdetails.fromJson(Map<String, dynamic> json){ 
        return Userdetails(
            id: json["id"] ?? 0,
            whoweId: json["whowe_id"] ?? "",
            firstName: json["first_name"] ?? "",
            lastName: json["last_name"] ?? "",
            dob:json["dob"] ?? "",
            mobileNo: json["mobile_no"] ?? "",
            email: json["email"] ?? "",
            pincode: json["pincode"] ?? "",
            termsAccepted: json["terms_accepted"] ?? 0,
            subscriptionPlanId: json["subscription_plan_id"] ?? 0,
            isVerified: json["is_verified"] ?? 0,
            isActive: json["is_active"] ?? 0,
            governmentProof: json["government_proof"] ?? 0,
            userVerified: json["user_verified"] ?? 0,
            createdAt: DateTime.tryParse(json["created_at"] ?? ""),
            updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "whowe_id": whoweId,
        "first_name": firstName,
        "last_name": lastName,
        // "dob": "${dob.year.toString().padLeft(4'0')}-${dob.month.toString().padLeft(2'0')}-${dob.day.toString().padLeft(2'0')}",
        "mobile_no": mobileNo,
        "email": email,
        "pincode": pincode,
        "terms_accepted": termsAccepted,
        "subscription_plan_id": subscriptionPlanId,
        "is_verified": isVerified,
        "is_active": isActive,
        "government_proof": governmentProof,
        "user_verified": userVerified,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
    };

}
