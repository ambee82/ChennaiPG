class RememberPropertyResponse1 {
  final String status;
  final int statusCode;
  final String message;
  final RememberPropertyDetail1 details;

  RememberPropertyResponse1({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.details,
  });

  factory RememberPropertyResponse1.fromJson(Map<String, dynamic> json) {
    return RememberPropertyResponse1(
      status: json['status'] ?? "",
      statusCode: json['statuscode'] ?? -1,
      message: json['message'] ?? "",
      details: json['details'] != null
          ? RememberPropertyDetail1.fromJson(json['details'])
          : RememberPropertyDetail1.fromJson({}),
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

class RememberPropertyDetail1 {
  final int id;
  final int userId;
  final int tenantId;
  final int propertyType;
  final String category;
  final String propertyName;
  final String shortName;
  final String description;
  final int bedrooms;
  final dynamic bathrooms;
  final String size;
  final String facing;
  final int age;
  final dynamic totalFloors;
  final dynamic floor;
  final String rememberProperty;
  final int furnishing;
  final int tenantsType;

  RememberPropertyDetail1({
    required this.id,
    required this.userId,
    required this.tenantId,
    required this.propertyType,
    required this.category,
    required this.propertyName,
    required this.shortName,
    required this.description,
    required this.bedrooms,
    this.bathrooms,
    required this.size,
    required this.facing,
    required this.age,
    this.totalFloors,
    this.floor,
    required this.rememberProperty,
    required this.furnishing,
    required this.tenantsType,
  });

  factory RememberPropertyDetail1.fromJson(Map<String, dynamic> json) {
    return RememberPropertyDetail1(
      id: json['id'] ?? -1,
      userId: json['user_id'] ?? -1,
      tenantId: json['tenant_id'] ?? -1,
      propertyType: json['property_type'] ?? -1,
      category: json['category'] ?? "",
      propertyName: json['property_name'] ?? "",
      shortName: json['short_name'] ?? "",
      description: json['description'] ?? "",
      bedrooms: json['bedrooms'] ?? -1,
      bathrooms: json['bathrooms'],
      size: json['size'] ?? "",
      facing: json['facing'] ?? "",
      age: json['age'] ?? -1,
      totalFloors: json['total_floors'],
      floor: json['floor'],
      rememberProperty: json['remember_property'] ?? "",
      furnishing: json['furnishing'] ?? -1,
      tenantsType: json['tenants_type'] ?? -1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'tenant_id': tenantId,
      'property_type': propertyType,
      'category': category,
      'property_name': propertyName,
      'short_name': shortName,
      'description': description,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'size': size,
      'facing': facing,
      'age': age,
      'total_floors': totalFloors,
      'floor': floor,
      'remember_property': rememberProperty,
      'furnishing': furnishing,
      'tenants_type': tenantsType,
    };
  }
}
