class LoginResponse {
  final String status;
  final int statusCode;
  final String message;
  final LoginData data;

  LoginResponse({
    required this.status,
    required this.statusCode,
    required this.message,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      status: json['status'],
      statusCode: json['statuscode'],
      message: json['message'],
      data: LoginData.fromJson(json['data']),
    );
  }
}

class LoginData {
  final int userId;
  final String otp;
  final String expireAt;
  final String updatedAt;
  final String createdAt;
  final int id;

  LoginData({
    required this.userId,
    required this.otp,
    required this.expireAt,
    required this.updatedAt,
    required this.createdAt,
    required this.id,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      userId: json['user_id'],
      otp: json['otp'],
      expireAt: json['expire_at'],
      updatedAt: json['updated_at'],
      createdAt: json['created_at'],
      id: json['id'],
    );
  }
}
