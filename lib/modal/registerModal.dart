class RegisterModal {
  String? status;
  int? statuscode;
  String? message;
  Data? data;

  RegisterModal({this.status, this.statuscode, this.message, this.data});

  RegisterModal.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    statuscode = json['statuscode'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['statuscode'] = this.statuscode;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  String? whoweId;
  String? otp;
  int? userId;
  String? expireAt;

  Data({this.whoweId, this.otp, this.userId, this.expireAt});

  Data.fromJson(Map<String, dynamic> json) {
    whoweId = json['whowe_id'];
    otp = json['otp'];
    userId = json['user_id'];
    expireAt = json['expire_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['whowe_id'] = this.whoweId;
    data['otp'] = this.otp;
    data['user_id'] = this.userId;
    data['expire_at'] = this.expireAt;
    return data;
  }
}
