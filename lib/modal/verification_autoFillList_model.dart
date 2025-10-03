class VerificationAutoFillListModel {
  String? status;
  int? statusCode;
  String? message;
  SavedVerificationData? data;

  VerificationAutoFillListModel(
      {this.status, this.statusCode, this.message, this.data});

  VerificationAutoFillListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statusCode = json['status_code'];
    message = json['message'];
    data = json['data'] != null
        ? new SavedVerificationData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['status_code'] = this.statusCode;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class SavedVerificationData {
  Home? home;
  Home? commercial;
  Home? pG;

  SavedVerificationData({this.home, this.commercial, this.pG});

  SavedVerificationData.fromJson(Map<String, dynamic> json) {
    home = json['Home'] != null ? new Home.fromJson(json['Home']) : null;
    commercial = json['Commercial'] != null
        ? new Home.fromJson(json['Commercial'])
        : null;
    ;
    pG = json['PG'] != null ? new Home.fromJson(json['PG']) : null;
    ;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.home != null) {
      data['Home'] = this.home!.toJson();
    }
    data['Commercial'] = this.commercial;
    data['PG'] = this.pG;
    return data;
  }
}

class Home {
  int? id;
  int? userId;
  int? ownerId;
  int? propertyId;
  String? category;
  String? jobStatus;
  String? occupantType;
  int? noOfOccupantsAdults;
  int? noOfOccupantsKids;
  int? hasDisabledPerson;
  String? dietaryPreference;
  String? typesOfVehicle;
  String? companyName;
  String? companyType;
  String? officeRegistrationNumber;
  int? saveForLaterUse;
  String? additionalInformation;
  String? createdAt;
  String? updatedAt;
  int? status;
  int? viewStatus;
  Null rejectReason;
  Null isArchived;
  String? roomCategory;
  String? gender;
  int? resubmitCount;

  Home(
      {this.id,
      this.userId,
      this.ownerId,
      this.propertyId,
      this.category,
      this.jobStatus,
      this.occupantType,
      this.noOfOccupantsAdults,
      this.noOfOccupantsKids,
      this.hasDisabledPerson,
      this.dietaryPreference,
      this.typesOfVehicle,
      this.companyName,
      this.companyType,
      this.officeRegistrationNumber,
      this.saveForLaterUse,
      this.additionalInformation,
      this.createdAt,
      this.updatedAt,
      this.status,
      this.viewStatus,
      this.rejectReason,
      this.isArchived,
      this.roomCategory,
      this.gender,
      this.resubmitCount});

  Home.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    ownerId = json['owner_id'];
    propertyId = json['property_id'];
    category = json['category'];
    jobStatus = json['job_status'];
    occupantType = json['occupant_type'];
    noOfOccupantsAdults = json['no_of_occupants_adults'];
    noOfOccupantsKids = json['no_of_occupants_kids'];
    hasDisabledPerson = json['has_disabled_person'];
    dietaryPreference = json['dietary_preference'];
    typesOfVehicle = json['types_of_vehicle'];
    companyName = json['companyName'];
    companyType = json['companyType'];
    officeRegistrationNumber = json['OfficeRegistrationNumber'];
    saveForLaterUse = json['saveForLaterUse'];
    additionalInformation = json['additional_information'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    status = json['status'];
    viewStatus = json['view_status'];
    //rejectReason = json['reject_reason'] != null ? json['reject_reason'] : '';
    isArchived = json['is_archived'];
    roomCategory = json['room_category'];
    gender = json['gender'];
    resubmitCount = json['resubmit_count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    data['owner_id'] = this.ownerId;
    data['property_id'] = this.propertyId;
    data['category'] = this.category;
    data['job_status'] = this.jobStatus;
    data['occupant_type'] = this.occupantType;
    data['no_of_occupants_adults'] = this.noOfOccupantsAdults;
    data['no_of_occupants_kids'] = this.noOfOccupantsKids;
    data['has_disabled_person'] = this.hasDisabledPerson;
    data['dietary_preference'] = this.dietaryPreference;
    data['types_of_vehicle'] = this.typesOfVehicle;
    data['companyName'] = this.companyName;
    data['companyType'] = this.companyType;
    data['OfficeRegistrationNumber'] = this.officeRegistrationNumber;
    data['saveForLaterUse'] = this.saveForLaterUse;
    data['additional_information'] = this.additionalInformation;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['status'] = this.status;
    data['view_status'] = this.viewStatus;
    data['reject_reason'] = this.rejectReason;
    data['is_archived'] = this.isArchived;
    data['room_category'] = this.roomCategory;
    data['gender'] = this.gender;
    data['resubmit_count'] = this.resubmitCount;
    return data;
  }
}
