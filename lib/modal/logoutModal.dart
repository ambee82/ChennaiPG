class LogoutResponse {
  final String status;
  final int statusCode;
  final String message;

  LogoutResponse({
    required this.status,
    required this.statusCode,
    required this.message,
  });

  factory LogoutResponse.fromJson(Map<String, dynamic> json) {
    return LogoutResponse(
      status: json['status'],
      statusCode: json['statuscode'],
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'statuscode': statusCode,
      'message': message,
    };
  }
}
