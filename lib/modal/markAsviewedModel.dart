class MarkasviewedModel {
    MarkasviewedModel({
        required this.success,
        required this.status,
    });

    final bool? success;
    final int? status;

    factory MarkasviewedModel.fromJson(Map<String, dynamic> json){ 
        return MarkasviewedModel(
            success: json["success"],
            status: json["status"],
        );
    }

}
