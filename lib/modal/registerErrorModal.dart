class ErrorResponse {
  String status;
  int statusCode;
  ErrorMessage message;

  ErrorResponse({
    required this.status,
    required this.statusCode,
    required this.message,
  });

  factory ErrorResponse.fromJson(Map<String, dynamic> json) {
    return ErrorResponse(
      status: json['status'],
      statusCode: json['statuscode'],
      message: ErrorMessage.fromJson(json['message']),
    );
  }
}

class ErrorMessage {
  List<String>? mobileNo;
  List<String>? email;

  ErrorMessage({
    this.mobileNo,
    this.email,
  });

  factory ErrorMessage.fromJson(Map<String, dynamic> json) {
    return ErrorMessage(
      mobileNo: json['mobile_no'] != null
          ? List<String>.from(json['mobile_no'])
          : null,
      email: json['email'] != null ? List<String>.from(json['email']) : null,
    );
  }
}
