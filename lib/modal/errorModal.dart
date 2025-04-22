class ErrorModal {
  final String status;
  final int statusCode;
  final String message;
  final String data;

  ErrorModal({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory ErrorModal.fromJson(Map<String, dynamic> json) {
    return ErrorModal(
        status: json['status'],
        statusCode: json['statuscode'],
        message: json['message'],
        data: json['data']);
  }
}
