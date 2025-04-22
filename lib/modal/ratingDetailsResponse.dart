// class RatingDetailsResponse {
//   String? status;
//   int? statuscode;
//   String? message;
//   Data? data;

//   RatingDetailsResponse(
//       {this.status, this.statuscode, this.message, this.data});

//   RatingDetailsResponse.fromJson(Map<String, dynamic> json) {
//     status = json['status'];
//     statuscode = json['statuscode'];
//     message = json['message'];
//     data = json['data'] != null
//         ? Data.fromJson(json['data'])
//         : null;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['status'] = this.status;
//     data['statuscode'] = this.statuscode;
//     data['message'] = this.message;
//     if (this.data != null) {
//       data['data'] = this.data!.toJson();
//     }
//     return data;
//   }
// }

// class Data {
//   List<UserDetails>? userDetails;
//   List<VerificationDetails>? verificationDetails;
//   RatingDetails? ratingDetails;

//   Data({this.userDetails, this.verificationDetails, this.ratingDetails});

//   Data.fromJson(Map<String, dynamic> json) {
//     if (json['user_details'] != null) {
//       userDetails = <UserDetails>[];
//       json['user_details'].forEach((v) {
//         userDetails!.add(UserDetails.fromJson(v));
//       });
//     }
//     if (json['verification_details'] != null) {
//       verificationDetails = <VerificationDetails>[];
//       json['verification_details'].forEach((v) {
//         verificationDetails!.add(VerificationDetails.fromJson(v));
//       });
//     }
//     ratingDetails = json['rating_details'] != null
//         ? RatingDetails.fromJson(json['rating_details'])
//         : null;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     if (userDetails != null) {
//       data['user_details'] = userDetails!.map((v) => v.toJson()).toList();
//     }
//     if (verificationDetails != null) {
//       data['verification_details'] =
//           verificationDetails!.map((v) => v.toJson()).toList();
//     }
//     if (ratingDetails != null) {
//       data['rating_details'] = ratingDetails!.toJson();
//     }
//     return data;
//   }
// }

// class UserDetails {
//   int? id;
//   int? enrollmentId;
//   int? propertyId;
//   int? ownerId;
//   int? tenantId;
//   int? quarter;
//   int? rating;
//   String? reviews;
//   int? role;
//   int? status;
//   String? createdAt;
//   String? updatedAt;
//   int? categoryId;
//   List<int>? subcategoryId;
//   Enrollment? enrollment;
//   Tenant? tenant;
//   Category? category;

//   UserDetails(
//       {this.id,
//       this.enrollmentId,
//       this.propertyId,
//       this.ownerId,
//       this.tenantId,
//       this.quarter,
//       this.rating,
//       this.reviews,
//       this.role,
//       this.status,
//       this.createdAt,
//       this.updatedAt,
//       this.categoryId,
//       this.subcategoryId,
//       this.enrollment,
//       this.tenant,
//       this.category});

//   UserDetails.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     enrollmentId = json['enrollment_id'];
//     propertyId = json['property_id'];
//     ownerId = json['owner_id'];
//     tenantId = json['tenant_id'];
//     quarter = json['quarter'];
//     rating = json['rating'];
//     reviews = json['reviews'];
//     role = json['role'];
//     status = json['status'];
//     createdAt = json['created_at'];
//     updatedAt = json['updated_at'];
//     categoryId = json['category_id'];
//     subcategoryId = json['subcategory_id'].cast<int>();
//     enrollment = json['enrollment'] != null
//         ? Enrollment.fromJson(json['enrollment'])
//         : null;
//     tenant = json['tenant'] != null ? Tenant.fromJson(json['tenant']) : null;
//     category =
//         json['category'] != null ? Category.fromJson(json['category']) : null;
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = this.id;
//     data['enrollment_id'] = this.enrollmentId;
//     data['property_id'] = this.propertyId;
//     data['owner_id'] = this.ownerId;
//     data['tenant_id'] = this.tenantId;
//     data['quarter'] = this.quarter;
//     data['rating'] = this.rating;
//     data['reviews'] = this.reviews;
//     data['role'] = this.role;
//     data['status'] = this.status;
//     data['created_at'] = this.createdAt;
//     data['updated_at'] = this.updatedAt;
//     data['category_id'] = this.categoryId;
//     data['subcategory_id'] = this.subcategoryId;
//     if (this.enrollment != null) {
//       data['enrollment'] = this.enrollment!.toJson();
//     }
//     if (this.tenant != null) {
//       data['tenant'] = this.tenant!.toJson();
//     }
//     if (this.category != null) {
//       data['category'] = this.category!.toJson();
//     }
//     return data;
//   }
// }

// class Enrollment {
//   int? id;
//   String? startDate;
//   String? endDate;
//   int? ownerId;
//   int? tenantId;
//   int? propertyId;
//   int? verificationId;
//   int? status;
//   String? rejectReason;
//   int? isCodeGenerated;
//   int? initiateRole;
//   String? createdAt;
//   String? updatedAt;

//   Enrollment(
//       {this.id,
//       this.startDate,
//       this.endDate,
//       this.ownerId,
//       this.tenantId,
//       this.propertyId,
//       this.verificationId,
//       this.status,
//       this.rejectReason,
//       this.isCodeGenerated,
//       this.initiateRole,
//       this.createdAt,
//       this.updatedAt});

//   Enrollment.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     startDate = json['start_date'];
//     endDate = json['end_date'];
//     ownerId = json['owner_id'];
//     tenantId = json['tenant_id'];
//     propertyId = json['property_id'];
//     verificationId = json['verification_id'];
//     status = json['status'];
//     rejectReason = json['reject_reason'];
//     isCodeGenerated = json['isCodeGenerated'];
//     initiateRole = json['initiate_role'];
//     createdAt = json['created_at'];
//     updatedAt = json['updated_at'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = this.id;
//     data['start_date'] = this.startDate;
//     data['end_date'] = this.endDate;
//     data['owner_id'] = this.ownerId;
//     data['tenant_id'] = this.tenantId;
//     data['property_id'] = this.propertyId;
//     data['verification_id'] = this.verificationId;
//     data['status'] = this.status;
//     data['reject_reason'] = this.rejectReason;
//     data['isCodeGenerated'] = this.isCodeGenerated;
//     data['initiate_role'] = this.initiateRole;
//     data['created_at'] = this.createdAt;
//     data['updated_at'] = this.updatedAt;
//     return data;
//   }
// }

// class Tenant {
//   int? id;
//   String? whoweId;
//   String? firstName;
//   String? lastName;
//   String? dob;
//   String? mobileNo;
//   String? email;
//   String? pincode;
//   String? profileImages;
//   int? governmentProof;
//   String? governmentProofImage;
//   int? termsAccepted;
//   String? service;
//   int? role;
//   int? subscriptionPlanId;
//   String? emailVerifiedAt;
//   String? otp;
//   int? isVerified;
//   int? isActive;
//   String? gender;
//   String? address1;
//   String? address2;
//   String? city;
//   String? state;
//   String? country;
//   String? createdAt;
//   String? updatedAt;
//   String? latitude;
//   String? longitude;
//   int? wVerfied;
//   String? fcmToken;

//   Tenant(
//       {this.id,
//       this.whoweId,
//       this.firstName,
//       this.lastName,
//       this.dob,
//       this.mobileNo,
//       this.email,
//       this.pincode,
//       this.profileImages,
//       this.governmentProof,
//       this.governmentProofImage,
//       this.termsAccepted,
//       this.service,
//       this.role,
//       this.subscriptionPlanId,
//       this.emailVerifiedAt,
//       this.otp,
//       this.isVerified,
//       this.isActive,
//       this.gender,
//       this.address1,
//       this.address2,
//       this.city,
//       this.state,
//       this.country,
//       this.createdAt,
//       this.updatedAt,
//       this.latitude,
//       this.longitude,
//       this.wVerfied,
//       this.fcmToken});

//   Tenant.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     whoweId = json['whowe_id'];
//     firstName = json['first_name'];
//     lastName = json['last_name'];
//     dob = json['dob'];
//     mobileNo = json['mobile_no'];
//     email = json['email'];
//     pincode = json['pincode'];
//     profileImages = json['profile_images'] ?? "";
//     governmentProof = json['government_proof'];
//     governmentProofImage = json['government_proof_image'];
//     termsAccepted = json['terms_accepted'];
//     service = json['service'];
//     role = json['role'];
//     subscriptionPlanId = json['subscription_plan_id'];
//     emailVerifiedAt = json['email_verified_at'];
//     otp = json['otp'];
//     isVerified = json['is_verified'];
//     isActive = json['is_active'];
//     gender = json['gender'];
//     address1 = json['address1'];
//     address2 = json['address2'];
//     city = json['city'];
//     state = json['state'];
//     country = json['country'];
//     createdAt = json['created_at'];
//     updatedAt = json['updated_at'];
//     latitude = json['latitude'];
//     longitude = json['longitude'];
//     wVerfied = json['w_verfied'];
//     fcmToken = json['fcm_token'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = this.id;
//     data['whowe_id'] = this.whoweId;
//     data['first_name'] = this.firstName;
//     data['last_name'] = this.lastName;
//     data['dob'] = this.dob;
//     data['mobile_no'] = this.mobileNo;
//     data['email'] = this.email;
//     data['pincode'] = this.pincode;
//     data['profile_images'] = this.profileImages;
//     data['government_proof'] = this.governmentProof;
//     data['government_proof_image'] = this.governmentProofImage;
//     data['terms_accepted'] = this.termsAccepted;
//     data['service'] = this.service;
//     data['role'] = this.role;
//     data['subscription_plan_id'] = this.subscriptionPlanId;
//     data['email_verified_at'] = this.emailVerifiedAt;
//     data['otp'] = this.otp;
//     data['is_verified'] = this.isVerified;
//     data['is_active'] = this.isActive;
//     data['gender'] = this.gender;
//     data['address1'] = this.address1;
//     data['address2'] = this.address2;
//     data['city'] = this.city;
//     data['state'] = this.state;
//     data['country'] = this.country;
//     data['created_at'] = this.createdAt;
//     data['updated_at'] = this.updatedAt;
//     data['latitude'] = this.latitude;
//     data['longitude'] = this.longitude;
//     data['w_verfied'] = this.wVerfied;
//     data['fcm_token'] = this.fcmToken;
//     return data;
//   }
// }

// class Category {
//   int? id;
//   int? starRating;
//   String? category;
//   String? createdAt;
//   String? updatedAt;

//   Category(
//       {this.id,
//       this.starRating,
//       this.category,
//       this.createdAt,
//       this.updatedAt});

//   Category.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     starRating = json['star_rating'];
//     category = json['category'];
//     createdAt = json['created_at'];
//     updatedAt = json['updated_at'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = this.id;
//     data['star_rating'] = this.starRating;
//     data['category'] = this.category;
//     data['created_at'] = this.createdAt;
//     data['updated_at'] = this.updatedAt;
//     return data;
//   }
// }

// class VerificationDetails {
//   int? id;
//   int? userId;
//   int? propertyId;
//   String? jobStatus;
//   String? occupantType;
//   int? noOfOccupantsAdults;
//   int? noOfOccupantsKids;
//   int? hasDisabledPerson;
//   String? dietaryPreference;
//   List<String>? typesOfVehicle;
//   String? companyName;
//   String? companyType;
//   String? officeRegistrationNumber;
//   int? saveForLaterUse;
//   String? additionalInformation;
//   String? createdAt;
//   String? updatedAt;
//   int? status;
//   String? rejectReason;
//   String? isArchived;

//   VerificationDetails(
//       {this.id,
//       this.userId,
//       this.propertyId,
//       this.jobStatus,
//       this.occupantType,
//       this.noOfOccupantsAdults,
//       this.noOfOccupantsKids,
//       this.hasDisabledPerson,
//       this.dietaryPreference,
//       this.typesOfVehicle,
//       this.companyName,
//       this.companyType,
//       this.officeRegistrationNumber,
//       this.saveForLaterUse,
//       this.additionalInformation,
//       this.createdAt,
//       this.updatedAt,
//       this.status,
//       this.rejectReason,
//       this.isArchived});

//   VerificationDetails.fromJson(Map<String, dynamic> json) {
//     id = json['id'];
//     userId = json['user_id'];
//     propertyId = json['property_id'];
//     jobStatus = json['job_status'];
//     occupantType = json['occupant_type'];
//     noOfOccupantsAdults = json['no_of_occupants_adults'];
//     noOfOccupantsKids = json['no_of_occupants_kids'];
//     hasDisabledPerson = json['has_disabled_person'];
//     dietaryPreference = json['dietary_preference'];
//     typesOfVehicle = json['types_of_vehicle'].cast<String>();
//     companyName = json['companyName'];
//     companyType = json['companyType'];
//     officeRegistrationNumber = json['OfficeRegistrationNumber'];
//     saveForLaterUse = json['saveForLaterUse'];
//     additionalInformation = json['additional_information'];
//     createdAt = json['created_at'];
//     updatedAt = json['updated_at'];
//     status = json['status'];
//     rejectReason = json['reject_reason'];
//     isArchived = json['is_archived'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['id'] = this.id;
//     data['user_id'] = this.userId;
//     data['property_id'] = this.propertyId;
//     data['job_status'] = this.jobStatus;
//     data['occupant_type'] = this.occupantType;
//     data['no_of_occupants_adults'] = this.noOfOccupantsAdults;
//     data['no_of_occupants_kids'] = this.noOfOccupantsKids;
//     data['has_disabled_person'] = this.hasDisabledPerson;
//     data['dietary_preference'] = this.dietaryPreference;
//     data['types_of_vehicle'] = this.typesOfVehicle;
//     data['companyName'] = this.companyName;
//     data['companyType'] = this.companyType;
//     data['OfficeRegistrationNumber'] = this.officeRegistrationNumber;
//     data['saveForLaterUse'] = this.saveForLaterUse;
//     data['additional_information'] = this.additionalInformation;
//     data['created_at'] = this.createdAt;
//     data['updated_at'] = this.updatedAt;
//     data['status'] = this.status;
//     data['reject_reason'] = this.rejectReason;
//     data['is_archived'] = this.isArchived;
//     return data;
//   }
// }

// class RatingDetails {
//   int? rating;
//   int? userCount;
//   List<LatestReviews>? latestReviews;

//   RatingDetails({this.rating, this.userCount, this.latestReviews});

//   RatingDetails.fromJson(Map<String, dynamic> json) {
//     rating = json['rating'];
//     userCount = json['user_count'];
//     if (json['latest_reviews'] != null) {
//       latestReviews = <LatestReviews>[];
//       json['latest_reviews'].forEach((v) {
//         latestReviews!.add(LatestReviews.fromJson(v));
//       });
//     }
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['rating'] = this.rating;
//     data['user_count'] = this.userCount;
//     if (this.latestReviews != null) {
//       data['latest_reviews'] =
//           this.latestReviews!.map((v) => v.toJson()).toList();
//     }
//     return data;
//   }
// }

// class LatestReviews {
//   String? review;
//   int? rating;
//   int? status;
//   String? category;
//   List<String>? subcategory;
//   int? quarter;

//   LatestReviews(
//       {this.review,
//       this.rating,
//       this.status,
//       this.category,
//       this.subcategory,
//       this.quarter});

//   LatestReviews.fromJson(Map<String, dynamic> json) {
//     review = json['review'];
//     rating = json['rating'];
//     status = json['status'];
//     category = json['category'];
//     subcategory = json['subcategory'].cast<String>();
//     quarter = json['quarter'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['review'] = this.review;
//     data['rating'] = this.rating;
//     data['status'] = this.status;
//     data['category'] = this.category;
//     data['subcategory'] = this.subcategory;
//     data['quarter'] = this.quarter;
//     return data;
//   }
// }
