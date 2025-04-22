class RememberPropertyResponse3 {
  final String status;
  final int statusCode;
  final String message;
  final RememberPropertyDetail3 details;

  RememberPropertyResponse3({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.details,
  });

  factory RememberPropertyResponse3.fromJson(Map<String, dynamic> json) {
    return RememberPropertyResponse3(
      status: json['status'] ?? "",
      statusCode: json['statuscode'] ?? -1,
      message: json['message'] ?? "",
      details: json['details'] != null
          ? RememberPropertyDetail3.fromJson(json['details'])
          : RememberPropertyDetail3.fromJson({}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'statuscode': statusCode,
      'message': message,
      'details': details.toJson(),
    };
  }
}

class RememberPropertyDetail3 {
  final int id;
  final String rememberProperty;
  final String expectedRent;
  final String expectedDeposit;
  final String maintenance;
  final String community;
  final int availability;
  final List<RememberPropertyAmenity> amenities;

  RememberPropertyDetail3({
    required this.id,
    required this.rememberProperty,
    required this.expectedRent,
    required this.expectedDeposit,
    required this.maintenance,
    required this.community,
    required this.availability,
    required this.amenities,
  });

  factory RememberPropertyDetail3.fromJson(Map<String, dynamic> json) {
    var amenitiesList = json['amenities'] as List? ?? [];
    List<RememberPropertyAmenity> amenities =
        amenitiesList.map((i) => RememberPropertyAmenity.fromJson(i)).toList();

    return RememberPropertyDetail3(
      id: json['id'] ?? 0,
      rememberProperty: json['remember_property'] ?? "",
      expectedRent: json['expected_rent'] ?? "",
      expectedDeposit: json['expected_deposit'] ?? "",
      maintenance: json['maintenance'] ?? "",
      community: json['community'] ?? "",
      availability: json['availability'] ?? -1,
      amenities: amenities,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'remember_property': rememberProperty,
      'expected_rent': expectedRent,
      'expected_deposit': expectedDeposit,
      'maintenance': maintenance,
      'community': community,
      'availability': availability,
      'amenities': amenities.map((amenity) => amenity.toJson()).toList(),
    };
  }
}

class RememberPropertyAmenity {
  final int id;
  final int propertyId;
  final int amenityId;
  final int isSelected;
  final dynamic quantity;
  final dynamic description;
  final int isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  RememberPropertyAmenity({
    required this.id,
    required this.propertyId,
    required this.amenityId,
    required this.isSelected,
    this.quantity,
    this.description,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RememberPropertyAmenity.fromJson(Map<String, dynamic> json) {
    return RememberPropertyAmenity(
      id: json['id'] ?? -1,
      propertyId: json['property_id'] ?? -1,
      amenityId: json['amenity_id'] ?? -1,
      isSelected: json['is_selected'] ?? -1,
      quantity: json['quantity'],
      description: json['description'],
      isActive: json['is_active'] ?? -1,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'amenity_id': amenityId,
      'is_selected': isSelected,
      'quantity': quantity,
      'description': description,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

// class RememberPropertyResponse {
//   String status;
//   int statuscode;
//   String message;
//   RememberPropertyDetail details;

//   RememberPropertyResponse({
//     required this.status,
//     required this.statuscode,
//     required this.message,
//     required this.details,
//   });

//   factory RememberPropertyResponse.fromJson(Map<String, dynamic> json) =>
//       RememberPropertyResponse(
//         status: json["status"],
//         statuscode: json["statuscode"],
//         message: json["message"],
//         details: RememberPropertyDetail.fromJson(json["details"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "status": status,
//         "statuscode": statuscode,
//         "message": message,
//         "details": details.toJson(),
//       };
// }

// class RememberPropertyDetail {
//   int id;
//   int userId;
//   dynamic tenantId;
//   int propertyType;
//   String category;
//   String propertyName;
//   String shortName;
//   String description;
//   int bedrooms;
//   dynamic bathrooms;
//   String size;
//   String facing;
//   int age;
//   dynamic totalFloors;
//   dynamic floor;
//   String expectedRent;
//   String expectedDeposit;
//   String maintenance;
//   String community;
//   int availability;
//   int furnishing;
//   int tenantsType;
//   int status;
//   int isActive;
//   int isFavorite;
//   int draftstep;
//   dynamic reason;
//   dynamic query;
//   DateTime createdAt;
//   DateTime updatedAt;
//   String idProof;
//   String disabledPerson;
//   dynamic subscriptionPlanId;
//   String rememberProperty;

//   RememberPropertyDetail({
//     required this.id,
//     required this.userId,
//     required this.tenantId,
//     required this.propertyType,
//     required this.category,
//     required this.propertyName,
//     required this.shortName,
//     required this.description,
//     required this.bedrooms,
//     required this.bathrooms,
//     required this.size,
//     required this.facing,
//     required this.age,
//     required this.totalFloors,
//     required this.floor,
//     required this.expectedRent,
//     required this.expectedDeposit,
//     required this.maintenance,
//     required this.community,
//     required this.availability,
//     required this.furnishing,
//     required this.tenantsType,
//     required this.status,
//     required this.isActive,
//     required this.isFavorite,
//     required this.draftstep,
//     required this.reason,
//     required this.query,
//     required this.createdAt,
//     required this.updatedAt,
//     required this.idProof,
//     required this.disabledPerson,
//     required this.subscriptionPlanId,
//     required this.rememberProperty,
//   });

//   factory RememberPropertyDetail.fromJson(Map<String, dynamic> json) =>
//       RememberPropertyDetail(
//         id: json["id"],
//         userId: json["user_id"],
//         tenantId: json["tenant_id"],
//         propertyType: json["property_type"],
//         category: json["category"],
//         propertyName: json["property_name"],
//         shortName: json["short_name"],
//         description: json["description"],
//         bedrooms: json["bedrooms"],
//         bathrooms: json["bathrooms"],
//         size: json["size"],
//         facing: json["facing"],
//         age: json["age"],
//         totalFloors: json["total_floors"],
//         floor: json["floor"],
//         expectedRent: json["expected_rent"],
//         expectedDeposit: json["expected_deposit"],
//         maintenance: json["maintenance"],
//         community: json["community"],
//         availability: json["availability"],
//         furnishing: json["furnishing"],
//         tenantsType: json["tenants_type"],
//         status: json["status"],
//         isActive: json["is_active"],
//         isFavorite: json["is_favorite"],
//         draftstep: json["draftstep"],
//         reason: json["reason"],
//         query: json["query"],
//         createdAt: DateTime.parse(json["created_at"]),
//         updatedAt: DateTime.parse(json["updated_at"]),
//         idProof: json["id_proof"],
//         disabledPerson: json["disabled_person"],
//         subscriptionPlanId: json["subscription_plan_id"],
//         rememberProperty: json["remember_property"],
//       );

//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "user_id": userId,
//         "tenant_id": tenantId,
//         "property_type": propertyType,
//         "category": category,
//         "property_name": propertyName,
//         "short_name": shortName,
//         "description": description,
//         "bedrooms": bedrooms,
//         "bathrooms": bathrooms,
//         "size": size,
//         "facing": facing,
//         "age": age,
//         "total_floors": totalFloors,
//         "floor": floor,
//         "expected_rent": expectedRent,
//         "expected_deposit": expectedDeposit,
//         "maintenance": maintenance,
//         "community": community,
//         "availability": availability,
//         "furnishing": furnishing,
//         "tenants_type": tenantsType,
//         "status": status,
//         "is_active": isActive,
//         "is_favorite": isFavorite,
//         "draftstep": draftstep,
//         "reason": reason,
//         "query": query,
//         "created_at": createdAt.toIso8601String(),
//         "updated_at": updatedAt.toIso8601String(),
//         "id_proof": idProof,
//         "disabled_person": disabledPerson,
//         "subscription_plan_id": subscriptionPlanId,
//         "remember_property": rememberProperty,
//       };
// }

// class RememberPropertyResponse {
//   final String status;
//   final int statuscode;
//   final String message;
//   final RememberPropertyDetail details;

//   RememberPropertyResponse({
//     required this.status,
//     required this.statuscode,
//     required this.message,
//     required this.details,
//   });

//   factory RememberPropertyResponse.fromJson(Map<String, dynamic> json) {
//     return RememberPropertyResponse(
//       status: json['status'] ?? '',
//       statuscode: json['statuscode'] ?? 0,
//       message: json['message'] ?? '',
//       details: RememberPropertyDetail.fromJson(json['details'] ?? {}),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'status': status,
//       'statuscode': statuscode,
//       'message': message,
//       'details': details.toJson(),
//     };
//   }
// }

// class RememberPropertyDetail {
//   final int id;
//   final int userId;
//   final int? tenantId;
//   final int propertyType;
//   final String category;
//   final String propertyName;
//   final String shortName;
//   final String description;
//   final int bedrooms;
//   final int? bathrooms;
//   final String size;
//   final String facing;
//   final int age;
//   final int? totalFloors;
//   final int? floor;
//   final String expectedRent;
//   final String expectedDeposit;
//   final String maintenance;
//   final String community;
//   final int availability;
//   final int furnishing;
//   final int tenantsType;
//   final int status;
//   final int isActive;
//   final int isFavorite;
//   final int draftstep;
//   final String? reason;
//   final String? query;
//   final DateTime createdAt;
//   final DateTime updatedAt;
//   final String idProof;
//   final String disabledPerson;
//   final int? subscriptionPlanId;
//   final String rememberProperty;

//   RememberPropertyDetail({
//     required this.id,
//     required this.userId,
//     this.tenantId,
//     required this.propertyType,
//     required this.category,
//     required this.propertyName,
//     required this.shortName,
//     required this.description,
//     required this.bedrooms,
//     this.bathrooms,
//     required this.size,
//     required this.facing,
//     required this.age,
//     this.totalFloors,
//     this.floor,
//     required this.expectedRent,
//     required this.expectedDeposit,
//     required this.maintenance,
//     required this.community,
//     required this.availability,
//     required this.furnishing,
//     required this.tenantsType,
//     required this.status,
//     required this.isActive,
//     required this.isFavorite,
//     required this.draftstep,
//     this.reason,
//     this.query,
//     required this.createdAt,
//     required this.updatedAt,
//     required this.idProof,
//     required this.disabledPerson,
//     this.subscriptionPlanId,
//     required this.rememberProperty,
//   });

//   factory RememberPropertyDetail.fromJson(Map<String, dynamic> json) {
//     return RememberPropertyDetail(
//       id: json['id'] ?? 0,
//       userId: json['user_id'] ?? 0,
//       tenantId: json['tenant_id'],
//       propertyType: json['property_type'] ?? 0,
//       category: json['category'] ?? '',
//       propertyName: json['property_name'] ?? '',
//       shortName: json['short_name'] ?? '',
//       description: json['description'] ?? '',
//       bedrooms: json['bedrooms'] ?? 0,
//       bathrooms: json['bathrooms'],
//       size: json['size'] ?? '',
//       facing: json['facing'] ?? '',
//       age: json['age'] ?? 0,
//       totalFloors: json['total_floors'],
//       floor: json['floor'],
//       expectedRent: json['expected_rent'] ?? '',
//       expectedDeposit: json['expected_deposit'] ?? '',
//       maintenance: json['maintenance'] ?? '',
//       community: json['community'] ?? '',
//       availability: json['availability'] ?? 0,
//       furnishing: json['furnishing'] ?? 0,
//       tenantsType: json['tenants_type'] ?? 0,
//       status: json['status'] ?? 0,
//       isActive: json['is_active'] ?? 0,
//       isFavorite: json['is_favorite'] ?? 0,
//       draftstep: json['draftstep'] ?? 0,
//       reason: json['reason'],
//       query: json['query'],
//       createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
//       updatedAt: DateTime.parse(json['updated_at'] ?? DateTime.now().toIso8601String()),
//       idProof: json['id_proof'] ?? '',
//       disabledPerson: json['disabled_person']?.toString() ?? 'false',
//       subscriptionPlanId: json['subscription_plan_id'],
//       rememberProperty: json['remember_property'] ?? '',
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'user_id': userId,
//       'tenant_id': tenantId,
//       'property_type': propertyType,
//       'category': category,
//       'property_name': propertyName,
//       'short_name': shortName,
//       'description': description,
//       'bedrooms': bedrooms,
//       'bathrooms': bathrooms,
//       'size': size,
//       'facing': facing,
//       'age': age,
//       'total_floors': totalFloors,
//       'floor': floor,
//       'expected_rent': expectedRent,
//       'expected_deposit': expectedDeposit,
//       'maintenance': maintenance,
//       'community': community,
//       'availability': availability,
//       'furnishing': furnishing,
//       'tenants_type': tenantsType,
//       'status': status,
//       'is_active': isActive,
//       'is_favorite': isFavorite,
//       'draftstep': draftstep,
//       'reason': reason,
//       'query': query,
//       'created_at': createdAt.toIso8601String(),
//       'updated_at': updatedAt.toIso8601String(),
//       'id_proof': idProof,
//       'disabled_person': disabledPerson,
//       'subscription_plan_id': subscriptionPlanId,
//       'remember_property': rememberProperty,
//     };
//   }
// }
