class GoogleUserModal {
    GoogleUserModal({
        required this.status,
        required this.statuscode,
        required this.message,
        required this.data,
    });

    final String status;
    final int statuscode;
    final String message;
    final Data? data;

    factory GoogleUserModal.fromJson(Map<String, dynamic> json){ 
        return GoogleUserModal(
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
    });

    final String token;
    final Userdetails? userdetails;

    factory Data.fromJson(Map<String, dynamic> json){ 
        return Data(
            token: json["token"] ?? "",
            userdetails: json["userdetails"] == null ? null : Userdetails.fromJson(json["userdetails"]),
        );
    }

    Map<String, dynamic> toJson() => {
        "token": token,
        "userdetails": userdetails?.toJson(),
    };

}

class Userdetails {
    Userdetails({
        required this.userId,
        required this.firstName,
        required this.lastName,
        required this.profileImages,
        required this.google,
    });

    final int userId;
    final String firstName;
    final String lastName;
    final String profileImages;
    final String google;

    factory Userdetails.fromJson(Map<String, dynamic> json){ 
        return Userdetails(
            userId: json["user_id"] ?? 0,
            firstName: json["first_name"] ?? "",
            lastName: json["last_name"] ?? "",
            profileImages: json["profile_images"] ?? "",
            google: json["google"] ?? "",
        );
    }

    Map<String, dynamic> toJson() => {
        "user_id": userId,
        "first_name": firstName,
        "last_name": lastName,
        "profile_images": profileImages,
        "google": google,
    };

}
