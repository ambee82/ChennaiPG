class GoogleMobileVerifyModal {
    GoogleMobileVerifyModal({
        required this.status,
        required this.statuscode,
        required this.message,
        required this.data,
    });

    final String status;
    final int statuscode;
    final String message;
    final Data? data;

    factory GoogleMobileVerifyModal.fromJson(Map<String, dynamic> json){ 
        return GoogleMobileVerifyModal(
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
        required this.otp,
        required this.userId,
        required this.mobileno,
    });

    final Otp? otp;
    final int userId;
    final String mobileno;

    factory Data.fromJson(Map<String, dynamic> json){ 
        return Data(
            otp: json["otp"] == null ? null : Otp.fromJson(json["otp"]),
            userId: json["userId"] ?? 0,
            mobileno: json["mobileno"] ?? "",
        );
    }

    Map<String, dynamic> toJson() => {
        "otp": otp?.toJson(),
        "userId": userId,
        "mobileno": mobileno,
    };

}

class Otp {
    Otp({
        required this.userId,
        required this.otp,
        required this.expireAt,
        required this.updatedAt,
        required this.createdAt,
        required this.id,
    });

    final int userId;
    final String otp;
    final DateTime? expireAt;
    final DateTime? updatedAt;
    final DateTime? createdAt;
    final int id;

    factory Otp.fromJson(Map<String, dynamic> json){ 
        return Otp(
            userId: json["user_id"] ?? 0,
            otp: json["otp"] ?? "",
            expireAt: DateTime.tryParse(json["expire_at"] ?? ""),
            updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
            createdAt: DateTime.tryParse(json["created_at"] ?? ""),
            id: json["id"] ?? 0,
        );
    }

    Map<String, dynamic> toJson() => {
        "user_id": userId,
        "otp": otp,
        "expire_at": expireAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "created_at": createdAt?.toIso8601String(),
        "id": id,
    };

}
