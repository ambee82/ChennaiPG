class SavedVerificationDetail {
  SavedVerificationDetail({
    required this.status,
    required this.statuscode,
    required this.message,
    required this.verificationlist,
  });

  final String? status;
  final int? statuscode;
  final String? message;
  final VerificationlistS? verificationlist;

  factory SavedVerificationDetail.fromJson(Map<String, dynamic> json) {
    return SavedVerificationDetail(
      status: json["status"],
      statuscode: json["statuscode"],
      message: json["message"],
      verificationlist: json["verificationlist"] == null
          ? null
          : VerificationlistS.fromJson(json["verificationlist"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "status": status,
        "statuscode": statuscode,
        "message": message,
        "verificationlist": verificationlist?.toJson(),
      };
}

class VerificationlistS {
  VerificationlistS(
      {required this.id,
      required this.userId,
      required this.propertyId,
      required this.jobStatus,
      required this.occupantType,
      required this.noOfOccupantsAdults,
      required this.noOfOccupantsKids,
      required this.hasDisabledPerson,
      required this.dietaryPreference,
      required this.typesOfVehicle,
      required this.companyName,
      required this.companyType,
      required this.officeRegistrationNumber,
      required this.saveForLaterUse,
      required this.additionalInformation,
      required this.createdAt,
      required this.updatedAt,
      required this.status,
      required this.rejectReason,
      required this.isArchived,
      this.roomCategory,
      required this.gender});

  final int? id;
  final int? userId;
  final int? propertyId;
  final String? jobStatus;
  final String? occupantType;
  final int? noOfOccupantsAdults;
  final int? noOfOccupantsKids;
  final int? hasDisabledPerson;
  final String? dietaryPreference;
  final List<String> typesOfVehicle;
  final dynamic companyName;
  final dynamic companyType;
  final dynamic officeRegistrationNumber;
  final int? saveForLaterUse;
  final dynamic additionalInformation;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? status;
  final dynamic rejectReason;
  final dynamic isArchived;
  final List<dynamic>? roomCategory;
  final String? gender;

  factory VerificationlistS.fromJson(Map<String, dynamic> json) {
    return VerificationlistS(
        id: json["id"],
        userId: json["user_id"],
        propertyId: json["property_id"],
        jobStatus: json["job_status"],
        occupantType: json["occupant_type"],
        noOfOccupantsAdults: json["no_of_occupants_adults"],
        noOfOccupantsKids: json["no_of_occupants_kids"],
        hasDisabledPerson: json["has_disabled_person"],
        dietaryPreference: json["dietary_preference"],
        typesOfVehicle: json["types_of_vehicle"] == null
            ? []
            : List<String>.from(json["types_of_vehicle"]!.map((x) => x)),
        companyName: json["companyName"],
        companyType: json["companyType"],
        officeRegistrationNumber: json["OfficeRegistrationNumber"],
        saveForLaterUse: json["saveForLaterUse"],
        additionalInformation: json["additional_information"],
        createdAt: DateTime.tryParse(json["created_at"] ?? ""),
        updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
        status: json["status"],
        rejectReason: json["reject_reason"],
        isArchived: json["is_archived"],
        roomCategory: json["room_category"] ?? [],
        gender: json["gender"] ?? "");
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "property_id": propertyId,
        "job_status": jobStatus,
        "occupant_type": occupantType,
        "no_of_occupants_adults": noOfOccupantsAdults,
        "no_of_occupants_kids": noOfOccupantsKids,
        "has_disabled_person": hasDisabledPerson,
        "dietary_preference": dietaryPreference,
        "types_of_vehicle": typesOfVehicle.map((x) => x).toList(),
        "companyName": companyName,
        "companyType": companyType,
        "OfficeRegistrationNumber": officeRegistrationNumber,
        "saveForLaterUse": saveForLaterUse,
        "additional_information": additionalInformation,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "status": status,
        "reject_reason": rejectReason,
        "is_archived": isArchived,
      };
}
