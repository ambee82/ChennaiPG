class NotificationModal {
  NotificationModal({
    required this.status,
    required this.statuscode,
    required this.notifications,
  });

  final String? status;
  final int? statuscode;
  final List<NotificationG> notifications;

  factory NotificationModal.fromJson(Map<String, dynamic> json) {
    return NotificationModal(
      status: json["status"],
      statuscode: json["statuscode"],
      notifications: json["notifications"] == null
          ? []
          : List<NotificationG>.from(
              json["notifications"]!.map((x) => NotificationG.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "status": status,
        "statuscode": statuscode,
        "notifications": notifications.map((x) => x.toJson()).toList(),
      };
}

class NotificationG {
  NotificationG(
      {required this.id,
      required this.module,
      required this.tenantId,
      required this.ownerId,
      required this.message,
      required this.title,
      required this.read,
      required this.createdAt,
      required this.updatedAt,
      required this.send_role,
      required this.received_role,
      required this.acceptance_code,
      required this.propertymedia,
      required this.verification_status,
      required this.type,
      // required this.propertymedia
      required this.enrollment_status});

  final int? id;
  final String? module;
  final int? tenantId;
  final int? ownerId;
  final String? message;
  final String? title;
  final int? read;
  final int? send_role;
  final int? received_role;
  final dynamic acceptance_code;
  final int? verification_status;
  final int? enrollment_status;
  final String? type;

  final String? createdAt;
  final String? updatedAt;
  final Propertymedia? propertymedia;
  // final Propertymedia? propertymedia;

  factory NotificationG.fromJson(Map<String, dynamic> json) {
    return NotificationG(
      id: json["id"],
      module: json["module"],
      tenantId: json["tenant_id"],
      ownerId: json["owner_id"],
      message: json["message"],
      title: json["title"],
      read: json["read"],
      createdAt: json["created_at"],
      updatedAt: json["updated_at"],
      send_role: json["send_role"],
      received_role: json["received_role"],
      acceptance_code: json["acceptance_code"] ?? "",
      propertymedia: json["propertymedia"] == null
          ? null
          : Propertymedia.fromJson(json["propertymedia"] ?? ""),
      verification_status: json["verification_status"] ?? 0,
      enrollment_status: json["enrollment_status"] ?? 0,
      type: json["type"] ?? "",
      // propertymedia: json["propertymedia"] != null ?  Propertymedia(physicalfilepath:json["propertymedia"] ?? "" ) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "module": module,
        "tenant_id": tenantId,
        "owner_id": ownerId,
        "message": message,
        "title": title,
        "read": read,
        "created_at": createdAt,
        "updated_at": updatedAt,
      };
}

class Propertymedia {
  Propertymedia({
    required this.id,
    required this.propertyId,
    required this.fileName,
    required this.filePath,
    required this.createdAt,
    required this.updatedAt,
    required this.the360Filepath,
    required this.physicalFilepath,
  });

  final int? id;
  final int? propertyId;
  final dynamic fileName;
  final dynamic filePath;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final dynamic the360Filepath;
  final String? physicalFilepath;

  factory Propertymedia.fromJson(Map<String, dynamic> json) {
    return Propertymedia(
      id: json["id"],
      propertyId: json["property_id"],
      fileName: json["file_name"],
      filePath: json["file_path"] ?? "",
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      the360Filepath: json["360_filepath"],
      physicalFilepath: json["Physical_filepath"] ?? "",
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "property_id": propertyId,
        "file_name": fileName,
        "file_path": filePath,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "360_filepath": the360Filepath,
        "Physical_filepath": physicalFilepath,
      };
}
