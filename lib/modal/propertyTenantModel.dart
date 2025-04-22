class PropertyTenantsListModel {
  final List<PropertyTenantModel> details;

  PropertyTenantsListModel({required this.details});

  factory PropertyTenantsListModel.fromJson(List<dynamic> jsonList) {
    List<PropertyTenantModel> details =
        jsonList.map((json) => PropertyTenantModel.fromJson(json)).toList();
    return PropertyTenantsListModel(details: details);
  }
}

class PropertyTenantModel {
  PropertyTenantModel({
    this.tenantId,
    this.enrollmentId,
    this.startDate,
    this.endDate,
    this.firstName,
    this.lastName,
    this.propertyId,
    this.profileImage,
  });

  final int? tenantId;
  final int? enrollmentId;
  final String? startDate;
  final String? endDate;
  final String? firstName;
  final String? lastName;
  final int? propertyId;
  final String? profileImage;

  factory PropertyTenantModel.fromJson(Map<String, dynamic> json) {
    return PropertyTenantModel(
      tenantId: json["tenant_id"] ?? -1,
      enrollmentId: json["enrollment_id"] ?? -1,
      startDate: json["start_date"] ?? "",
      endDate: json["end_date"] ?? "",
      firstName: json["first_name"] ?? "",
      lastName: json["last_name"] ?? "",
      propertyId: json["property_id"] ?? -1,
      profileImage: json["profile_images"] ?? "",
    );
  }

  static List<PropertyTenantModel> fromJsonList(List<dynamic> jsonList) {
    if (jsonList.isEmpty) {
      return [];
    }
    return jsonList.map((json) => PropertyTenantModel.fromJson(json)).toList();
  }
}
