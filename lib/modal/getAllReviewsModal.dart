class GetAllReviews {
  GetAllReviews({
    required this.status,
    required this.statuscode,
    required this.message,
    required this.data,
  });

  final String? status;
  final int? statuscode;
  final String? message;
  final Data? data;

  factory GetAllReviews.fromJson(Map<String, dynamic> json) {
    return GetAllReviews(
      status: json["status"],
      statuscode: json["statuscode"],
      message: json["message"],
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
    required this.rating,
    required this.userCount,
    required this.ratingCountsByCategory,
    required this.reviewList,
  });

  final String? rating;
  final int? userCount;
  final RatingCountsByCategory? ratingCountsByCategory;
  final List<ReviewList> reviewList;

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      rating: json["rating"].toString(),
      userCount: json["user_count"],
      ratingCountsByCategory: json["rating_counts_by_category"] == null
          ? null
          : RatingCountsByCategory.fromJson(json["rating_counts_by_category"]),
      reviewList: json["reviewList"] == null
          ? []
          : List<ReviewList>.from(
              json["reviewList"]!.map((x) => ReviewList.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "rating": rating,
        "user_count": userCount,
        "rating_counts_by_category": ratingCountsByCategory?.toJson(),
        "reviewList": reviewList.map((x) => x.toJson()).toList(),
      };
}

class RatingCountsByCategory {
  RatingCountsByCategory({
    required this.the5Star,
    required this.the4Star,
    required this.the3Star,
    required this.the2Star,
    required this.the1Star,
  });

  final int? the5Star;
  final int? the4Star;
  final int? the3Star;
  final int? the2Star;
  final int? the1Star;

  factory RatingCountsByCategory.fromJson(Map<String, dynamic> json) {
    return RatingCountsByCategory(
      the5Star: json["5_star"],
      the4Star: json["4_star"],
      the3Star: json["3_star"],
      the2Star: json["2_star"],
      the1Star: json["1_star"],
    );
  }

  Map<String, dynamic> toJson() => {
        "5_star": the5Star,
        "4_star": the4Star,
        "3_star": the3Star,
        "2_star": the2Star,
        "1_star": the1Star,
      };
}

class ReviewList {
  ReviewList({
    required this.tenantDetails,
    required this.reviews,
  });

  final TenantDetails? tenantDetails;
  final Reviews? reviews;

  factory ReviewList.fromJson(Map<String, dynamic> json) {
    return ReviewList(
      tenantDetails: json["user_details"] == null
          ? null
          : TenantDetails.fromJson(json["user_details"]),
      reviews:
          json["reviews"] == null ? null : Reviews.fromJson(json["reviews"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "tenant_details": tenantDetails?.toJson(),
        "reviews": reviews?.toJson(),
      };
}

class Reviews {
  Reviews({
    required this.quarter1,
    required this.quarter2,
    required this.quarter3,
    required this.quarter4,
  });

  final Quarter1? quarter1;
  final Quarter1? quarter2;
  final Quarter1? quarter3;
  final Quarter1? quarter4;

  factory Reviews.fromJson(Map<String, dynamic> json) {
    return Reviews(
      quarter1: json["quarter_1"] == null
          ? null
          : Quarter1.fromJson(json["quarter_1"]),
      quarter2: json["quarter_2"] == null
          ? null
          : Quarter1.fromJson(json["quarter_2"]),
      quarter3: json["quarter_3"] == null
          ? null
          : Quarter1.fromJson(json["quarter_3"]),
      quarter4: json["quarter_4"] == null
          ? null
          : Quarter1.fromJson(json["quarter_4"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "quarter_1": quarter1?.toJson(),
        "quarter_2": quarter2,
        "quarter_3": quarter3,
        "quarter_4": quarter4,
      };
}

class Quarter1 {
  Quarter1(
      {required this.review,
      required this.rating,
      required this.status,
      required this.categoryId,
      required this.createdAt,
      required this.subcategory,
      required this.propertyName,
      required this.category});

  final String? review;
  final String? rating;
  final int? status;
  final String? category;
  final int? categoryId;
  final List<String> subcategory;
  final String? propertyName;
  final DateTime? createdAt;

  factory Quarter1.fromJson(Map<String, dynamic> json) {
    return Quarter1(
      review: json["review"] ?? "",
      rating: json["rating"].toString(),
      status: json["status"],
      categoryId: json["category_id"],
      subcategory: json["subcategory"] == null
          ? []
          : List<String>.from(json["subcategory"]!.map((x) => x)),
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      propertyName: json["property_name"] ?? "",
      category: json["category"] ?? "", //property_name
    );
  }

  Map<String, dynamic> toJson() => {
        "review": review,
        "rating": rating,
        "status": status,
        "category_id": categoryId,
        "created_at": createdAt?.toIso8601String(),
      };
}

class TenantDetails {
  TenantDetails({
    required this.id,
    required this.firstName,
    required this.profileImage,
    required this.lastUpdatedReviewDate,
  });

  final int? id;
  final String? firstName;
  final dynamic profileImage;
  final String? lastUpdatedReviewDate;

  factory TenantDetails.fromJson(Map<String, dynamic> json) {
    return TenantDetails(
      id: json["id"],
      firstName: json["first_name"],
      profileImage: json["profile_image"],
      lastUpdatedReviewDate: json["last_updated_review_date"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "profile_image": profileImage,
        "last_updated_review_date": lastUpdatedReviewDate,
      };
}
