class Addons {
    Addons({
        required this.success,
        required this.user,
        required this.userCurrentActivePlan,
        required this.addOnBox,
        required this.addOnHistory,
    });

    final bool? success;
    final User? user;
    final UserCurrentActivePlan? userCurrentActivePlan;
    final AddOnBox? addOnBox;
    final List<AddOnHistory> addOnHistory;

    factory Addons.fromJson(Map<String, dynamic> json){ 
        return Addons(
            success: json["success"],
            user: json["user"] == null ? null : User.fromJson(json["user"]),
            userCurrentActivePlan: json["userCurrentActivePlan"] == null ? null : UserCurrentActivePlan.fromJson(json["userCurrentActivePlan"]),
            addOnBox: json["addOnBox"] == null ? null : AddOnBox.fromJson(json["addOnBox"]),
            addOnHistory: json["addOnHistory"] == null ? [] : List<AddOnHistory>.from(json["addOnHistory"]!.map((x) => AddOnHistory.fromJson(x))),
        );
    }

    Map<String, dynamic> toJson() => {
        "success": success,
        "user": user?.toJson(),
        "userCurrentActivePlan": userCurrentActivePlan?.toJson(),
        "addOnBox": addOnBox?.toJson(),
        "addOnHistory": addOnHistory.map((x) => x.toJson()).toList(),
    };

}

class AddOnBox {
    AddOnBox({
        required this.planName,
        required this.addOnVerificationLimitPrice,
        this.add_on_post_price,
        this.add_on_owner_verification_limit_price,
        this.add_on_owner_roomPrice
    });

    final String? planName;
    final int? addOnVerificationLimitPrice;
    final int? add_on_post_price;
     final int? add_on_owner_verification_limit_price;
     final int? add_on_owner_roomPrice;

    factory AddOnBox.fromJson(Map<String, dynamic> json){ 
        return AddOnBox(
            planName: json["plan_name"],
            addOnVerificationLimitPrice: json["add_on_verification_limit_price"] ?? 0,
            add_on_post_price : json['add_on_post_price'] ?? 0,
            add_on_owner_verification_limit_price : json['add_on_owner_verification_limit_price'] ?? 0,
             add_on_owner_roomPrice: json['pg_limit_price'] ?? 0
        );
    }

    Map<String, dynamic> toJson() => {
        "plan_name": planName,
        "add_on_verification_limit_price": addOnVerificationLimitPrice,
        "add_on_post_price": add_on_post_price,
        "add_on_owner_verification_limit_price": add_on_owner_verification_limit_price,
        "pg_limit_price": add_on_owner_roomPrice
    };

}

class AddOnHistory {
    AddOnHistory({
        required this.id,
        required this.userId,
        required this.status,
        required this.invoice,
        required this.planId,
        required this.role,
        required this.addOnPrice,
        required this.razorPayId,
        required this.propertyVerificationLimit,
        required this.createdAt,
        required this.expiryDate,
        required this.name,
        this.property_post_limit,
        this.property_owner_verification_limit
    });

    final int? id;
    final int? userId;
    final String? status;
    final String? invoice;
    final int? planId;
    final int? role;
    final String? addOnPrice;
    final String? razorPayId;
    final String? propertyVerificationLimit;
    final String? property_post_limit;
    final String? createdAt;
    final String? expiryDate;
    final String? name;
    final String? property_owner_verification_limit;

    factory AddOnHistory.fromJson(Map<String, dynamic> json){ 
        return AddOnHistory(
            id: json["id"],
            userId: json["user_id"],
            status: json["status"],
            invoice: json["invoice"],
            planId: json["plan_id"],
            role: json["role"],
            addOnPrice: json["add_on_price"],
            razorPayId: json["razor_pay_id"],
            propertyVerificationLimit: json["property_verification_limit"] ?? "",
            createdAt: json["created_at"],
            expiryDate: json["expiry_date"] ?? '',
            name: json["name"],
            property_post_limit : json['property_post_limit'] ?? "",
            property_owner_verification_limit : json['property_owner_verification_limit'] ?? "",
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "status": status,
        "invoice": invoice,
        "plan_id": planId,
        "role": role,
        "add_on_price": addOnPrice,
        "razor_pay_id": razorPayId,
        "property_verification_limit": propertyVerificationLimit,
        "created_at": createdAt,
        "expiry_date": expiryDate,
        "name": name,
        "property_owner_verification_limit": property_owner_verification_limit
    };

}

class User {
    User({
        required this.id,
        required this.role,
    });

    final int? id;
    final int? role;

    factory User.fromJson(Map<String, dynamic> json){ 
        return User(
            id: json["id"],
            role: json["role"],
        );
    }

    Map<String, dynamic> toJson() => {
        "id": id,
        "role": role,
    };

}

class UserCurrentActivePlan {
    UserCurrentActivePlan({
        required this.planId,
        required this.planPrice,
        required this.name,
        required this.expiryDate,
        required this.propertyVerificationLimit,
         this.addOnVerificationLimitPrice,
        this.add_on_post_price,
        this.property_post_limit,
        this.property_owner_verification_limit,
                required this.image,
        required this.colorCode,
        required this.limits,

        //   "Plan_id": 1,
        // "Plan_price": "0",
        // "name": "Bronze",
        // "expiry_date": null,
        // "property_post_limit": "1",
        // "add_on_post_price": 200
    });

    final int? planId;
    final String? planPrice;
    final String? name;
    final String? expiryDate;
    final String? propertyVerificationLimit;
    final String? property_post_limit;
    final String? addOnVerificationLimitPrice;
    final   String? add_on_post_price;
   final   String?  property_owner_verification_limit;
       final String? image;
    final String? colorCode;
     final Limits? limits;

    factory UserCurrentActivePlan.fromJson(Map<String, dynamic> json){ 
        return UserCurrentActivePlan(
            planId: json["Plan_id"],
            planPrice: json["Plan_price"],
            name: json["name"],
            expiryDate: json["expiry_date"],
            propertyVerificationLimit: json["property_verification_limit"].toString() ?? "",
            addOnVerificationLimitPrice: json["add_on_verification_limit_price"].toString() ?? "",
            property_post_limit: json["property_post_limit"].toString() ?? '',
            add_on_post_price: json['property_post_limit'].toString() ?? "",
            property_owner_verification_limit: json['property_owner_verification_limit'].toString() ?? "",
              image: json["image"],
            colorCode: json["color_code"],
            limits: json["Limits"] == null ? null : Limits.fromJson(json["Limits"]),
        );
    }

    Map<String, dynamic> toJson() => {
        "Plan_id": planId,
        "Plan_price": planPrice,
        "name": name,
        "expiry_date": expiryDate,
        "property_verification_limit": propertyVerificationLimit,
        "add_on_verification_limit_price": addOnVerificationLimitPrice,
        "property_owner_verification_limit": property_owner_verification_limit
    };

}

class Limits {
    Limits({
        required this.post,
        required this.verification,
    });

    final Post? post;
    final Post? verification;

    factory Limits.fromJson(Map<String, dynamic> json){ 
        return Limits(
            post: json["post"] == null ? null : Post.fromJson(json["post"]),
            verification: json["verification"] == null ? null : Post.fromJson(json["verification"]),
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

    factory Post.fromJson(Map<String, dynamic> json){ 
        return Post(
            used: json["used"],
            totalAllowed: json["total_allowed"],
            remaining: json["remaining"],
        );
    }

    Map<String, dynamic> toJson() => {
        "used": used,
        "total_allowed": totalAllowed,
        "remaining": remaining,
    };

}
