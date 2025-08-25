import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:who_we/config/appConfig.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/RememberPropertyModel2.dart';
import 'package:who_we/modal/addEnrollResponseModal.dart';
import 'package:who_we/modal/addonModal.dart' show Addons;

import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/errorModal.dart';
import 'package:who_we/modal/getAllReviewsModal.dart';
import 'package:who_we/modal/googleLoggedModal.dart';
import 'package:who_we/modal/googleModal.dart';
import 'package:who_we/modal/googleNumberVerifyModal.dart';
import 'package:who_we/modal/guestHomeModal.dart';
import 'package:who_we/modal/mypaymentModal.dart';
import 'package:who_we/modal/nearByfacilityModal.dart';
import 'package:who_we/modal/notificationModal.dart';
import 'package:who_we/modal/ownerHomeModal.dart';
import 'package:who_we/modal/propertyListModal.dart';
import 'package:who_we/modal/propertyRateReview.dart';
import 'package:who_we/modal/ratingsCategoryModal.dart';
import 'package:who_we/modal/savedVerificationDetailsModal.dart';
import 'package:who_we/modal/tenantEnrolledPropertiesModal.dart';
import 'package:who_we/modal/tenantHomeModal.dart';
import 'package:who_we/modal/loginModal.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:who_we/modal/logoutModal.dart';
import 'package:who_we/modal/myPropertyModal.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/modal/propertyDetailModal.dart';
import 'package:who_we/modal/propertyModal.dart';
import 'package:who_we/modal/registerErrorModal.dart';
import 'package:who_we/modal/registerModal.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';
import 'package:who_we/modal/userPlanList.dart';
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/modal/verification_autoFillList_model.dart';
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/utils/app_constance.dart';
import 'package:who_we/utils/myRatingsModal.dart';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:who_we/utils/updatedToastUtils.dart';

import 'package:who_we/view/newDashBoard.dart';
import 'dart:math';

import '../modal/RememberPropertyModel1.dart';
import '../modal/RememberPropertyModel3.dart';
import '../modal/propertyTenantModel.dart';
import '../modal/remeberListModel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

class ValidationResult {
  final bool isValid;
  final int role;

  ValidationResult({required this.isValid, required this.role});
}

class WebService {
  // static String baseUrl = "http://hovee.in/app/public/api/"; //UAT
  static String baseUrl = APIConfig.urlsConfig();

  static Future<ValidationResult> validateToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      // 'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    try {
      final response = await http.get(
        Uri.parse('${baseUrl}authvalidate'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().i(responseData);
        Logger().i("getting values=${responseData}");

        return ValidationResult(
          isValid: responseData["data"] ?? false,
          role: responseData["role"] ?? 0,
        );

        // return RememberListModel.fromJson(responseData);
      } else {
        await prefs.setString("user_token", "");
        return ValidationResult(isValid: false, role: 0);
      }
    } catch (e) {
      return ValidationResult(isValid: false, role: 0);
    }
  }

  static Future<LoginResponse> resendOtp(
      String user_id, BuildContext context) async {
    try {
      var headers = {'Content-Type': 'application/json'};
      final response = await http.post(
        Uri.parse('${baseUrl}resend-otp'),
        headers: headers,
        body: json.encode({"user_id": "$user_id"}),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return LoginResponse.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);

        SnackBarUtils.showErrorSnackBar(context, responseData['message']);

        throw Exception('Failed to login: ${response.body}');
      }
    } catch (e) {
      Logger().e(e);
      throw Exception('Failed to resendOtp: $e');
    }
  }

  static Future<LoginResponse> login(
      String phoneNumber, BuildContext context) async {
    try {
      final response = await http.post(
        Uri.parse('${baseUrl}login'),
        body: {'identifier': phoneNumber},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().i(responseData);
        return LoginResponse.fromJson(responseData);
      } else if (response.statusCode == 400) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        //SnackBarUtils.showErrorSnackBar(context, 'Your account is currently locked.\n Reason: ${responseData['reason']} ');
        SnackBarUtils.showErrorSnackBar(context, responseData['message']);
        return LoginResponse.fromJson(responseData);
      } else {
        // ToastUtil.show(response.body.['message'], 0);
        final Map<String, dynamic> responseData = json.decode(response.body);
        // final modal = ErrorModal.fromJson(responseData);
        // ToastUtil.show(responseData['message'], 0);
        SnackBarUtils.showErrorSnackBar(context,
            'Your account is currently locked.\n Reason: ${responseData['reason']} ');
        //SnackBarUtils.showErrorSnackBar(context, responseData['message']);

        throw Exception('Failed to login: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to login: $e');
    }
  }

  static Future<GoogleMobileVerifyModal> googleLogin(
      String phoneNumber, BuildContext context, String user_id) async {
    try {
      final response = await http.post(
        Uri.parse('${baseUrl}mobileverify-otp'),
        body: {'mobile_no': phoneNumber, "user_id": user_id},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return GoogleMobileVerifyModal.fromJson(responseData);
      } else {
        // ToastUtil.show(response.body.['message'], 0);
        final Map<String, dynamic> responseData = json.decode(response.body);
        // final modal = ErrorModal.fromJson(responseData);
        // ToastUtil.show(responseData['message'], 0);

        SnackBarUtils.showErrorSnackBar(context, responseData['message']);
        Logger().e(response.body);

        throw Exception('Failed to login: ${response.body}');
      }
    } catch (e) {
      Logger().e('Failed to login: $e');
      throw Exception('Failed to login: $e');
    }
  }

  static Future<OtpResponse> otp(
      String otp, int user_id, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var fcmToken = await prefs.getString("FCM_TOKEN");
    Logger().i(fcmToken);
    String platform = "";
    if (Platform.isAndroid) {
      platform = "ANDROID";
    } else if (Platform.isIOS) {
      platform = "IOS";
    }

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}verifyOTP'),
        body: {
          "user_id": user_id.toString(),
          "otp": otp,
          "fcm_token": fcmToken,
          "platform": platform
        },
      );
      print("data==>${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        final result = OtpResponse.fromJson(responseData);
        // final userDataJson = responseData['data'].toJson();
        await prefs.setString('user_details', jsonEncode(responseData['data']));
        // SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        // return result;

        // SnackBarUtils.showSuccessSnackBar(context, "${result.message}");

        prefs.setString("user_token", result.data.token);
        prefs.setInt(
            "subcription_id", result.data.userDetails.subscriptionPlanId ?? 0);
        // Store 'subscribed_plans' in SharedPreferences
        if (responseData.containsKey('subscribed_plans')) {
          await prefs.setString(
              'subscribed_plans', jsonEncode(responseData['subscribed_plans']));
        }
        bool test = prefs.getBool("isLoggedIn")!;
        Logger().i(result.data);
        return result;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final modal = LogoutResponse.fromJson(responseData);

        // SnackBarUtils.showErrorSnackBar(context, modal.message);
        throw Exception('Failed to otp: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to otp: $e');
    }
  }

  static Future<OtpResponse> addAddress(
      String address1,
      String address2,
      String city,
      String state,
      String country,
      int userId,
      String first_name,
      String last_name,
      String dob,
      String mobile_no,
      String email,
      String pincode,
      int governmentproof,
      BuildContext context,
      String pincodel) async {
    // DateTime parsedDate = DateFormat('dd | MM | yyyy').parse(dob);

    // String formattedDate = DateFormat('yyyy-MM-dd').format(parsedDate);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    try {
      var headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${prefs.getString('user_token')}'
      };
      var data = json.encode({
        "first_name":
            first_name.substring(0, 1).toUpperCase() + first_name.substring(1),
        "last_name":
            last_name.substring(0, 1).toUpperCase() + last_name.substring(1),
        //"dob": formattedDate,
        "mobile_no": mobile_no
            .replaceAll(RegExp(r'\+91|\(|\)'), '')
            .replaceAll(RegExp(r'\D'), '')
            .substring(0, 10),
        "email": email,
        "pincode": pincodel,
        "governmentproof": governmentproof,
        "role": 1,
        "address1": address1,
        "address2": address2,
        "city": city,
        "state": state,
        "country": country,
        "pincode_l": pincodel,
      });

      final response = await http.post(Uri.parse('${baseUrl}addAddress'),
          body: data, headers: headers);
      Logger().d("data==>${data}");
      Logger().d("data==>${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        final result = OtpResponse.fromJson(responseData);
        await prefs.setString('user_details', jsonEncode(responseData['data']));
        await prefs.setBool('isLoggedIn', true);
        // SnackBarUtils.showSuccessSnackBar(context, "${result.message}");

        return result;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // final modal = LogoutResponse.fromJson(responseData);
        SnackBarUtils.showErrorSnackBar(
            context, responseData["message"].toString());

        throw Exception('else address: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to add address: $e');
    }
  }

  static Future<RegisterModal> register(
      String first_name,
      String last_name,
      String dob,
      String mobile_no,
      String email,
      String pincode,
      int governmentproof,
      BuildContext context,
      bool whatsVerify) async {
    // DateTime parsedDate = DateFormat('dd | MM | yyyy').parse(dob);

    // String formattedDate = DateFormat('yyyy-MM-dd').format(parsedDate);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? fcmToken = await prefs.getString("FCM_TOKEN");
    //  await prefs.setString("FCM_TOKEN", "${fcmToken}");

    var headers = {'Content-Type': 'application/json'};

    try {
      var data = json.encode({
        "first_name":
            first_name.substring(0, 1).toUpperCase() + first_name.substring(1),
        "last_name":
            last_name.substring(0, 1).toUpperCase() + last_name.substring(1),
        // "dob": '',
        "mobile_no": mobile_no
            .replaceAll(RegExp(r'\+91|\(|\)'), '')
            .replaceAll(RegExp(r'\D'), '')
            .substring(0, 10),
        // "email": email,
        // "pincode": pincode,
        // "governmentproof": governmentproof,
        "terms_accepted": true,
        "w_verify": whatsVerify,
        if (fcmToken != null) "fcm_token": fcmToken
      });
      print("getting data==>${data}");

      final response = await http.post(Uri.parse('${baseUrl}register'),
          body: data, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().d(responseData);
        return RegisterModal.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final modal = ErrorResponse.fromJson(responseData);
        if (modal.message.email != null && modal.message.mobileNo != null) {
          SnackBarUtils.showErrorSnackBar(context,
              '${modal.message.email!.join(", ")}\n${modal.message.mobileNo!.join(", ")}');
          // ToastUtil.show(
          //     '${modal.message.email!.join(", ")}\n${modal.message.mobileNo!.join(", ")}',
          //     0);
        } else if (modal.message.email != null) {
          // Check if only email error is present
          // ToastUtil.show('${modal.message.email!.join(", ")}', 0);
          SnackBarUtils.showErrorSnackBar(
              context, '${modal.message.email!.join(", ")}');
        } else if (modal.message.mobileNo != null) {
          // Check if only mobileNo error is present
          // ToastUtil.show('${modal.message.mobileNo!.join(", ")}', 0);
          SnackBarUtils.showErrorSnackBar(
              context, '${modal.message.mobileNo!.join(", ")}');
        } else {
          // Handle any other error case
          throw Exception('Failed to register: Unknown error');
        }

        throw Exception('Failed to register');

        // throw Exception('Failed to login: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to login: $e');
    }
  }

  static Future<dynamic> getRatingsList(int tenantId, int propertyId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    final Map<String, dynamic> body = {
      'tenant_id': tenantId,
      'property_id': propertyId,
      // Add other key-value pairs for your body
    };

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}getRatingDetails'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        // final Map<String, dynamic> responseData = json.decode(response.body);

        return json.decode(response.body)['data'];
      } else {
        //final Map<String, dynamic> responseData = json.decode(response.body);

        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      throw Exception('Failed getRatingDetails: $e');
    }
  }

  static Future<RememberPropertyResponse1> getRememberProperty1(
      int prop_id, int draft) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    // Map<String, dynamic> req_body = {
    //   "property_id": prop_id,
    // };

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}rememberProperty'),
        headers: headers,
        body: json.encode({
          "property_id": prop_id,
          "draft": draft,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return RememberPropertyResponse1.fromJson(responseData);
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception('Failed remeber property: $e');
    }
  }

  static Future<RememberPropertyResponse2> getRememberProperty2(
      int prop_id, int draft) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    // Map<String, dynamic> req_body = {
    //   "property_id": prop_id,
    // };

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}rememberProperty'),
        headers: headers,
        body: json.encode({
          "property_id": prop_id,
          "draft": draft,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return RememberPropertyResponse2.fromJson(responseData);
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception('Failed remeber property: $e');
    }
  }

  static Future<RememberPropertyResponse3> getRememberProperty3(
      int prop_id, int draft) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    // Map<String, dynamic> req_body = {
    //   "property_id": prop_id,
    // };

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}rememberProperty'),
        headers: headers,
        body: json.encode({
          "property_id": prop_id,
          "draft": draft,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return RememberPropertyResponse3.fromJson(responseData);
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception('Failed remeber property: $e');
    }
  }

  static Future<RememberListModel> getRememberList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    try {
      final response = await http.get(
        Uri.parse('${baseUrl}rememberDetails'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return RememberListModel.fromJson(responseData);
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception('Failed remeber list: $e');
    }
  }

  static Future<ViewProfileResponse> viewProfile(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    Logger().i(headers);

    try {
      final response = await http.get(
        Uri.parse('${baseUrl}viewProfile'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // Store 'subscribed_plans' in SharedPreferences
        if (responseData.containsKey('data') &&
            responseData['data'].containsKey('subscribed_plans')) {
          await prefs.setString('subscribed_plans',
              jsonEncode(responseData['data']['subscribed_plans']));
          Logger().i("message${prefs.getString('subscribed_plans')}");
        }
        return ViewProfileResponse.fromJson(responseData);
      } else {
        await prefs.setBool('isLoggedIn', false);
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => NewDashBoard(
                    isRegistered: false, isTenant: false, isOwner: false)));
        throw Exception('Failed to otp: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to otp: $e');
    }
  }

  static Future<int> editProfile(
      String first_name,
      String mobile_no,
      String email,
      String last_name,
      String dob,
      String pincode,
      String address1,
      String address2,
      String city,
      String state,
      String country,
      String profile_images,
      String government_proof_image,
      BuildContext context,
      int? enrollmentId,
      String pincodeL) async {
    int statuscode = 0;

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      File imageFile = File(government_proof_image);
      var headers = {
        'Authorization': 'Bearer ${prefs.getString('user_token')}'
      };
      var request =
          http.MultipartRequest('POST', Uri.parse('${baseUrl}editProfile'));
      request.fields.addAll({
        'first_name': first_name,
        'email': email,
        'last_name': last_name,
        'dob': dob,
        'pincode': pincode,
        'address1': address1,
        'address2': address2,
        'city': city,
        'state': state,
        'country': country,
        "enrollment_id": enrollmentId.toString(),
        "pincode_l": pincodeL
      });
      String profileImageFilename = profile_images;
      // .split('/').last;
      String governmentProofFilename = government_proof_image;
// .split('/').last;
      if (profile_images != "")
        request.files.add(await http.MultipartFile.fromPath(
            'profile_images', profile_images));
      governmentProofFilename != ""
          ? request.files.add(await http.MultipartFile.fromPath(
              'government_proof_image', governmentProofFilename))
          : '';

      request.headers.addAll(headers);

      var response = await request.send();

      if (response.statusCode == 200) {
        statuscode = response.statusCode;
      } else {
        SnackBarUtils.showErrorSnackBar(context, '${response.reasonPhrase}');
        // ToastUtil.show("${response.reasonPhrase}", 1);
      }
    } catch (e) {}

    return statuscode;
  }

  Future<File?> imageCompress(File file, String targetPath) async {
    try {
      var result = await FlutterImageCompress.compressAndGetFile(
        file.path,
        targetPath,
        minHeight: 1000,
        minWidth: 1000,
        quality: 70,
      );
      File _image = File(result!.path);

      return _image;
    } catch (e) {
      return null;
    }
  }

  // Future<File?> cropImage(String sourcePath) async {
  //   try {
  //     File? _croppedFile = await ImageCropper().cropImage(
  //       sourcePath: sourcePath,
  //       aspectRatio: CropAspectRatio(ratioX: 1, ratioY: 1),
  //       androidUiSettings: AndroidUiSettings(
  //         initAspectRatio: CropAspectRatioPreset.original,
  //         backgroundColor: Colors.white,
  //         toolbarColor: Colors.black,
  //         dimmedLayerColor: Colors.white,
  //         toolbarWidgetColor: Colors.white,
  //         cropGridColor: Colors.white,
  //         activeControlsWidgetColor: Color(0xFF46A9FC),
  //         cropFrameColor: Color(0xFF46A9FC),
  //         lockAspectRatio: true,
  //       ),
  //     );
  //     if (_croppedFile != null) {
  //       return _croppedFile;
  //     }
  //   } catch (e) {
  //     // print("Exception - businessRule.dart - _cropImage():" + e.toString());
  //   }
  //   return null;
  // }

  static Future<AppConfig> appconfig() async {
    try {
      final response = await http.get(
        Uri.parse('${baseUrl}appconfig'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().i(response.body);
        return AppConfig.fromJson(responseData);
      } else {
        throw Exception('Failed to appconfig: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to appconfig: $e');
    }
  }

  static Future<LogoutResponse> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Authorization': 'Bearer ${await prefs.getString('user_token')}'
    };
    try {
      final response = await http.post(
        Uri.parse('${baseUrl}logout'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        await prefs.setBool('isLoggedIn', false);

        return LogoutResponse.fromJson(responseData);
      } else {
        throw Exception('Failed to logout: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to appconfig: $e');
    }
  }

  static Future<PropertyTenantsListModel> getPropertyTenantsList(
      int prop_id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${await prefs.getString('user_token')}'
    };

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}getUserDetails'),
        headers: headers,
        body: jsonEncode({
          'property_id': prop_id, // Add your body parameters here
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return PropertyTenantsListModel.fromJson(
            responseData["data"]["Details"]);
      } else {
        throw Exception('Failed to fetch tenants: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to appconfig: $e');
    }
  }

  static Future<int> addProperty({
    required dynamic propertyPayload,
    required BuildContext context,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Authorization': 'Bearer ${await prefs.getString('user_token')}'
    };

    var uri = Uri.parse('${baseUrl}properties');
    // print("getting pauload==>${propertyPayload["other_property_commercial"]}");

    var request = http.MultipartRequest('POST', uri)..headers.addAll(headers);

    if (propertyPayload is HomePropertyPayload ||
        propertyPayload is CommercialPropertyPayload ||
        propertyPayload is PgPropertyPayload) {
      request.fields.addAll(propertyPayload.toJson());
      request.files.add(await http.MultipartFile.fromPath(
        'id_proof',
        propertyPayload.idProof.path,
      ));
    } else {
      throw ArgumentError('Invalid property payload type');
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        await prefs.setInt("property_id", responseData["data"]['property_id']);

        return responseData["statuscode"];
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> messages = responseData['message'];
        for (var message in messages) {
          SnackBarUtils.showErrorSnackBar(context, '${message.toString()}');
        }
        throw Exception('Failed to add property: ${responseData}');
      }
    } catch (e) {
      throw Exception('Failed to add property: ${e}');
    }
  }

  // static Future<int> addProperty({
  //   required dynamic propertyPayload,
  //   required BuildContext context,
  // }) async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   var headers = {
  //     'Content-Type': 'application/json',
  //     'Authorization': 'Bearer ${prefs.getString('user_token')}'
  //   };

  //   String data;
  //   if (propertyPayload is HomePropertyPayload ||
  //       propertyPayload is CommercialPropertyPayload) {
  //     data = json.encode(propertyPayload.toJson());
  //   } else {
  //     throw ArgumentError('Invalid property payload type');
  //   }

  //   print("data=====>${data}");

  //   try {
  //     final response = await http.post(
  //       Uri.parse('${baseUrl}properties'),
  //       body: data,
  //       headers: headers,
  //     );
  //     print("data getting=====>${response.body}");
  //     if (response.statusCode == 200) {
  //       final Map<String, dynamic> responseData = json.decode(response.body);
  //       prefs.setInt("property_id", responseData["data"]['property_id']);
  //       // SnackBarUtils.showSuccessSnackBar(
  //       //     context, '${responseData['message']}');
  //       return responseData["statuscode"];
  //     } else {
  //       final Map<String, dynamic> responseData = json.decode(response.body);
  //       final List<dynamic> messages = responseData['message'];
  //       for (var message in messages) {
  //         // SnackBarUtils.showErrorSnackBar(context, '${message.toString()}');
  //       }
  //       throw Exception('Failed to add property: ${responseData}');
  //     }
  //   } catch (e) {
  //     throw Exception('Failed to add property: ${e}');
  //   }
  // }

  // static Future<int> addPropertyRent(
  //     {required int property_id,
  //     required int expected_rent,
  //     required int expected_deposit,
  //     int? maintenance,
  //     required int availability,
  //     required Map<String, dynamic> amenities,
  //     required BuildContext context}) async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   var headers = {
  //     'Content-Type': 'application/json',
  //     'Authorization': 'Bearer ${prefs.getString('user_token')}'
  //   };
  //   var data = json.encode({
  //     "property_id": property_id,
  //     "expected_rent": expected_rent,
  //     "expected_deposit": expected_deposit,
  //     "maintenance": maintenance! ?? "",
  //     "availability": availability,
  //     "amenities": amenities
  //   });
  //   try {
  //     final response = await http.post(
  //         Uri.parse('${baseUrl}properties/addRentDetails'),
  //         body: data,
  //         headers: headers);
  //     if (response.statusCode == 200) {
  //       final Map<String, dynamic> responseData = json.decode(response.body);
  //       prefs.setInt("property_id", responseData["data"]['property_id']);
  //       // SnackBarUtils.showSuccessSnackBar(
  //       //     context, '${responseData['message']}');
  //       // ToastUtil.show(responseData['message'], 1);
  //       return responseData["statuscode"];
  //     } else {
  //       final Map<String, dynamic> responseData = json.decode(response.body);
  //       final List<dynamic> messages = responseData['message'];
  //       for (var message in messages) {
  //         // ToastUtil.show(message.toString(), 0);
  //         // SnackBarUtils.showErrorSnackBar(context, '${message.toString()}');
  //       }
  //       throw Exception('Failed to addproperty: ${responseData}');
  //     }
  //   } catch (e) {
  //     throw Exception('Failed to add property: $e');
  //   }
  // }

  static Future<int> addPGrent(Map<String, dynamic> payload) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    print("getting payload pg rent==>${payload.toString()}");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}properties/addRentDetails'),
        body: json.encode(payload), // Encode the whole data object
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        await prefs.setInt("property_id", responseData["data"]['property_id']);
        return responseData["statuscode"];
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        //final List<dynamic> messages = responseData['message'];
        Logger().e(responseData['message']);
        throw Exception('Failed to add property: ${responseData}');
      }
    } catch (e) {
      throw Exception('Failed to add property: ${e}');
    }
  }

  static Future<int> addPropertyRent(
      {required int property_id,
      required int expected_rent,
      required int expected_deposit,
      int? maintenance, // Make maintenance optional
      required int availability,
      required Map<String, dynamic> amenities,
      required BuildContext context,
      required String community}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    // Construct the data object
    var data = {
      "property_id": property_id,
      "expected_rent": expected_rent,
      "expected_deposit": expected_deposit,
      "availability": availability,
      "amenities": amenities,
      "community": community
    };

    // Add maintenance if it's not null
    if (maintenance != null) {
      data["maintenance"] = maintenance;
    }
    print("getting add rent section ===>${data}");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}properties/addRentDetails'),
        body: json.encode(data), // Encode the whole data object
        headers: headers,
      );
      print("getting add rent section ===>${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        await prefs.setInt("property_id", responseData["data"]['property_id']);
        return responseData["statuscode"];
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> messages = responseData['message'];

        throw Exception('Failed to add property: ${responseData}');
      }
    } catch (e) {
      throw Exception('Failed to add property: $e');
    }
  }

  static Future<int> addPropertyLocation({
    required int propertyId,
    required String address,
    required String street,
    required String area,
    required String latitude,
    required String longitude,
    required String pincode,
    required String city,
    required String state,
    required String country,
    required String landmark,
    required BuildContext context,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    var data = json.encode({
      "property_id": propertyId,
      "address": address,
      "street": street,
      "area": area,
      "latitude": latitude,
      "longitude": longitude,
      "pincode": pincode,
      "city": city,
      "state": state,
      "country": country,
      if (landmark.isNotEmpty) "landmark": landmark
    });

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}properties/addLocationDetails'),
        body: data,
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        await prefs.setInt("property_id", responseData["data"]['property_id']);
        // SnackBarUtils.showSuccessSnackBar(
        //     context, '${responseData['message']}');

        return responseData["statuscode"];
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> messages = responseData['message'];

        throw Exception('Failed to add property: ${responseData}');
      }
    } catch (e) {
      throw Exception('Failed to add property: $e');
    }
  }

  static Future<PropertyResponse> addPropertyMedia(
      List<File> images,
      List<File> panorama_images,
      int property_id,
      bool remember_property,
      bool isResubmit,
      String reSubmitCommands) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};

    var request = http.MultipartRequest(
        'POST', Uri.parse('${baseUrl}properties/addMediaDetails'));

    request.fields.addAll({
      'property_id': "$property_id",
      'remember_property': "$remember_property",
      if (isResubmit) "resubmit": "resubmitted",
      if (isResubmit) 'commands': reSubmitCommands
    });
    print("getting images===>${images.length}");
    print("getting images===>${panorama_images.length}");

    for (var image in images) {
      request.files
          .add(await http.MultipartFile.fromPath('file_path[]', image.path));
    }
    for (var pano_image in panorama_images) {
      request.files.add(
          await http.MultipartFile.fromPath('360_filepath[]', pano_image.path));
    }

    request.headers.addAll(headers);

    http.StreamedResponse response = await request.send();

    // print("wwwwwwwwwwwww1 ${response.stream.bytesToString()}");
    if (response.statusCode == 200) {
      Map<String, dynamic> jsonResponse =
          json.decode(await response.stream.bytesToString());

      if (jsonResponse.containsKey('status') &&
          jsonResponse['status'] == 'success') {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.remove('property_id');
        return PropertyResponse.fromJson(jsonResponse);
      } else {
        throw Exception('else address: ${response.statusCode}');
      }
    } else {
      throw Exception('else address: ${response.statusCode}');
    }
  }

  static Future<int> addDisabledMedia(
      List<File> images, int property_id, bool isResubmit) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};
    var request = http.MultipartRequest(
        'POST', Uri.parse('${baseUrl}properties/addpropertyimage'));
    request.fields.addAll({
      'property_id': "$property_id",
      if (isResubmit) "resubmit": "resubmitted",
    });

    for (var image in images) {
      request.files.add(
          await http.MultipartFile.fromPath('property_images[]', image.path));
    }
    request.headers.addAll(headers);

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 200) {
      Map<String, dynamic> jsonResponse =
          json.decode(await response.stream.bytesToString());

      if (jsonResponse.containsKey('status') &&
          jsonResponse['status'] == 'success') {
        return jsonResponse['statuscode'];
      } else {
        throw Exception('else address: ${response.statusCode}');
      }
    } else {
      throw Exception('else address: ${response.statusCode}');
    }
  }

  Future<List<Myproperty>> getProperty() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};
    try {
      final response = await http.get(
        Uri.parse(
            '$baseUrl/properties'), // Make sure to adjust the endpoint according to your API
        headers: headers,
      );

      if (response.statusCode == 200) {
        List<dynamic> jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => Myproperty.fromJson(data)).toList();
      } else {
        throw Exception('Failed to get properties: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to get properties: $e');
    }
  }

  static Future<PropertyDetail> propertyDetail(int propertyId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};

    try {
      final response = await http.get(
        Uri.parse('${baseUrl}properties/$propertyId'),
        headers: headers,
      );
      print(
          "getting headers for property detail ===>${propertyId} === ${headers}");

      if (response.statusCode == 200) {
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        //print("\n\n111111111 propertydetail====>${jsonResponse['data']['image360']}");
        print(response.body);

        return PropertyDetail.fromJson(jsonResponse['data']);
      } else {
        throw Exception('Failed to get properties: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to get properties: $e');
    }
  }

  static Future<LoginResponse> sendOtp(
      String phoneNumber, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({'identifier': phoneNumber.toString()});
    try {
      final response = await http.post(Uri.parse('${baseUrl}sendOTP'),
          body: data, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return LoginResponse.fromJson(responseData);
      } else {
        // ToastUtil.show(response.body.['message'], 0);
        final Map<String, dynamic> responseData = json.decode(response.body);
        final modal = ErrorModal.fromJson(responseData);

        // SnackBarUtils.showErrorSnackBar(context, '${modal.data}');

        throw Exception('Failed to sendOtp: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to sendOtp: $e');
    }
  }

  static Future<int> verifyOtpPhoneNO(
      int user_id, String otp, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({"user_id": user_id, "otp": otp});

    try {
      final response = await http.post(
          Uri.parse('${baseUrl}verifyOTPForPhoneNumber'),
          body: data,
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return responseData['statuscode'];
      } else {
        // ToastUtil.show(response.body.['message'], 0);
        final Map<String, dynamic> responseData = json.decode(response.body);
        final modal = ErrorModal.fromJson(responseData);

        // SnackBarUtils.showErrorSnackBar(context, '${modal.data}');
        // AnimatedToastUtils.showErrorToast(context, modal.message);

        throw Exception('Failed to sendOtp: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to verifyPhnumberOTP: $e');
    }
  }

  static Future<int> updatePhNo(
      String new_phone_number, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({"new_phone_number": new_phone_number});
    try {
      final response = await http.post(Uri.parse('${baseUrl}updatePhoneNumber'),
          body: data, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return responseData['statuscode'];
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);

        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');

        throw Exception('Failed to sendOtp: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to updatePh: $e');
    }
  }

  static Future<PropertyListModal> searchProperty(
      String locality,
      int property_type,
      int bedrooms,
      int tenants_type,
      String min_rent,
      String max_rent,
      int furnishing,
      int availability,
      BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    var data = json.encode({
      "locality": locality != "" ? locality : "",
      "property_type": property_type != 0 ? property_type : "",
      "bedrooms": bedrooms != 0 ? bedrooms : "",
      "tenants_type": tenants_type != 0 ? tenants_type : "",
      "min_rent": min_rent != "" ? min_rent : "",
      "max_rent": max_rent != "" ? max_rent : "",
      "furnishing": furnishing != 0 ? furnishing : "",
      "availability": availability != 0 ? availability : ""
    });

    try {
      final response = await http.post(Uri.parse('${baseUrl}properties/search'),
          body: data, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return PropertyListModal.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);

        //SnackBar(context, '${responseData["message"]}');

        throw Exception('Failed to sendOtp: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to sendOtp: ${e}');
    }
  }

  static Future<TenantHome> getHome(
      int role, String lat, String long, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    var data = json.encode({"role": role, "latitude": lat, "longitude": long});

    try {
      final response = await http.post(Uri.parse('${baseUrl}home'),
          body: data, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return TenantHome.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);

        // SnackBarUtils.showErrorSnackBar(context, 'Session has expired');
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => NewDashBoard(
                    isRegistered: false, isTenant: false, isOwner: false)));

        throw Exception('Failed to gettenanthome ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to gettenanthome: ${e}');
    }
  }

  static Future<GuestHomeMOdal> getGuestHome(
      String lat, String long, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
    };

    var data = json.encode({"latitude": lat, "longitude": long});
    try {
      final response = await http.post(Uri.parse('${baseUrl}guesthome'),
          body: data, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return GuestHomeMOdal.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        //SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');

        throw Exception('Failed to gettenanthome ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to getguesthome: ${e}');
    }
  }

  static Future<HomeData> getHomeowner(
      int role, String lat, String long, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    var data = json.encode({"role": role, "latitude": lat, "longitude": long});
    try {
      final response = await http.post(Uri.parse('${baseUrl}home'),
          body: data, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return HomeData.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);

        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');

        throw Exception('Failed to gettenanthome ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to gettenanthome: ${e}');
    }
  }

  static Future<int> postFavourite(int propertyId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}',
      'Cookie':
          'XSRF-TOKEN=eyJpdiI6IkROMStpd1dUM3g3RFE2SjVObEltMHc9PSIsInZhbHVlIjoiVFhUNEE4SGVhcXZOdEZ6Q1c0NDQ4MXF3T3ljTGZ0ZlZlUFVmeHFEY083Z3RSaW8zemFtcnlEdmRpZkRzNTM2a3IxTHU4aTI0cFFDZlB1RzNlalRsSGsxWEVsUmQ5WTVSK3N3M3RFUnluSk9ITkZRTlI3Unc5K0tyY09kcU04dGUiLCJtYWMiOiI1ZDE4M2IwNzUwNGIyMDI3MTA0MTdjOTI0MzY3ZjcwMWY1OGY3MjVlNTdmZDQ4MzYyZWJhMWU0MzQ2YTcyMGZiIiwidGFnIjoiIn0%3D; laravel_session=eyJpdiI6ImlxczlCdFpyTUQ0dVcrYzVwSkxPbGc9PSIsInZhbHVlIjoibnJudkxveHpGVzVSY0lRNTNOZ09VMzFJeS9iRWNBVDJ3a2I3SFhQVGRIRjdicWQ3bEJqdis5YXVJSzdGM1IrTVRtR2F0dVhvVytLTVo0Qm5XcVN2cjEvQjRSZGxuYUhUYkZoMnBJSGlCM3c2RVNMTUpsY05tU1FZU2ZkWncvTCsiLCJtYWMiOiI2NTkzZGNjZGEzMmE4M2Y1MDg1YzFlYmRlMmVjNDNlNGJlMWIwNjZlYjA2NDY2MGM0NDE2YWY0MGI2ZTA2ZGU2IiwidGFnIjoiIn0%3D'
    };
    var data = json.encode({
      "property_id": propertyId,
    });
    try {
      var response = await http.post(Uri.parse('${baseUrl}properties/favorite'),
          headers: headers, body: data);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return responseData["statuscode"];
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }
  //https://web.hoveerent.com/

  static Future<PropertyListModal> getMyFavourites() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    try {
      final response = await http.get(
          Uri.parse('http://hovee.in/app/public/apimyFavorites'),
          headers: headers);
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return PropertyListModal.fromJson(responseData);
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> postCommercialVerification(
      int user_id,
      int property_id,
      String businessName,
      String businessType,
      String regNo,
      String additional_information,
      bool saveforLater,
      BuildContext context,
      String? rejectCommand,
      [bool? isresubmit = false]) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({
      "user_id": user_id,
      "property_id": property_id,
      "companyName": businessName,
      "companyType": businessType,
      "officeRegistrationNumber": regNo,
      "saveForLaterUse": saveforLater,
      "additional_information": additional_information,
      "commands": rejectCommand ?? "",
      if (isresubmit!) "resubmit": "resubmitted"
    });
    print("getiing value==>${data}");
    var response = await http.post(Uri.parse('${baseUrl}verification'),
        headers: headers, body: data);
    print("getiing value==>${response.body}");

    if (response.statusCode == 200) {
      ;
      final Map<String, dynamic> responseData = json.decode(response.body);

      // SnackBarUtils.showSuccessSnackBar(context, '${responseData["message"]}');
      return responseData['status_code'];
    } else {
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (responseData["message"] != null && responseData["message"] != "")
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
      return responseData['status_code'];
      // throw Exception("error");
    }
  }

  static Future<int> postVerification(
      int user_id,
      int property_id,
      String job_status,
      String occupant_type,
      int no_of_occupants_adults,
      int no_of_occupants_kids,
      // bool has_disabled_person,
      String dietary_preference,
      List<String> types_of_vehicle,
      String additional_information,
      BuildContext context,
      String? rejectCommand,
      bool isPG,
      List<dynamic> roomCategory,
      String gender,
      [bool? isresubmit = false]) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    var data = json.encode({
      "user_id": user_id,
      "property_id": property_id,
      "job_status": job_status,
      if (!isPG) "occupant_type": occupant_type,
      if (!isPG) "no_of_occupants_adults": no_of_occupants_adults,
      if (!isPG) "no_of_occupants_kids": no_of_occupants_kids,
      //    if(!isPG)
      // "has_disabled_person": has_disabled_person,
      if (!isPG) "dietary_preference": dietary_preference,
      if (!isPG) "types_of_vehicle": types_of_vehicle,

      "additional_information": additional_information,

      "commands": rejectCommand ?? "",
      if (isPG) "room_category": roomCategory,
      if (isPG) "gender": gender ?? "",
      if (isresubmit!) "resubmit": "resubmitted"
    });
    print("gettingt payloadf==>${data}");

    var response = await http.post(Uri.parse('${baseUrl}verification'),
        headers: headers, body: data);
    print("gettingt payloadf==>${response.body}");

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = json.decode(response.body);

      // SnackBarUtils.showSuccessSnackBar(context, '${responseData["message"]}');
      return responseData['status_code'];
    } else {
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (responseData["message"] != null && responseData["message"] != "")
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
      return responseData['status_code'];
      // throw Exception("error");
    }
  }

  static Future<Map<String, dynamic>> activateProperty(
      int propertyId, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    try {
      final response = await http
          .put(Uri.parse('${baseUrl}properties/$propertyId'), headers: headers);
      final Map<String, dynamic> responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        if (responseData['type'] == "razorpay") {
          return {
            'status': 200,
            'type': responseData['type'] ?? '',
            'message': responseData['message'] ?? '',
          };
        }
        SnackBarUtils.showSuccessSnackBar(
            context, '${responseData["message"]}');
        return {
          'status': 200,
          'type': responseData['type'] ?? '',
          'message': responseData['message'] ?? '',
        };
      } else if (response.statusCode == 400) {
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        return {
          'status': response.statusCode,
          'type': responseData['type'] ?? '',
        };
      }
      else if (response.statusCode == 202) {
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        return {
          'status': 202,
          'type': responseData['type'] ?? '',
        };
      }

      else {
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        return {
          'status': response.statusCode,
          'type': responseData['type'] ?? '',
        };
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> deActivateProperty(int propertyId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    try {
      final response = await http.put(
          Uri.parse('${baseUrl}properties/deactivate/$propertyId'),
          headers: headers);
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return response.statusCode;
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<Verificationlist> getVerificationList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    print("getting header for the vaerifiucation values ==>${headers}");
    try {
      final response = await http.get(
          Uri.parse('${baseUrl}getTenantVerificationList'),
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        print("getting values");
        print(
            "gettin v alue from api ==>${responseData['verificationlist']["pg"]["all"]}");

        return Verificationlist.fromJson(responseData['verificationlist']);
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<Verificationlist> getVerificationListOwner() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    print("gettuing bhedaer==>${headers}");
    try {
      final response = await http.get(
          Uri.parse('${baseUrl}getOwnerVerificationList'),
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().d(responseData['verificationlist']);
        return Verificationlist.fromJson(responseData['verificationlist']);
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> resendVerification(
    int verificationId,
    BuildContext context,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    print("qwertyuio==>${verificationId}");

    try {
      final response = await http.put(
          Uri.parse('${baseUrl}verification/$verificationId'),
          headers: headers);

      print("getting on resend enrollmenyt==>${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return response.statusCode;
      } else {
        throw Exception("error");
      }
    } catch (e) {
      SnackBarUtils.showErrorSnackBar(context, 'Something went wrong');
      throw Exception(e);
    }
  }

  static Future<int> acceptVerification(int verificationId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    try {
      final response = await http.put(
          Uri.parse('${baseUrl}verification/${verificationId}/accept'),
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return response.statusCode;
      } else {
        // SnackBarUtils.showErrorSnackBar(context, response.body["message"]);
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> rejectPermanentVerification(
      int verificationId, String message) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({"reject_reason": "$message"});

    try {
      final response = await http.put(
          Uri.parse(
              '${baseUrl}verification/${verificationId}/rejectPermanently'),
          headers: headers,
          body: data);
      if (response.statusCode == 200) {
        // final Map<String, dynamic> responseData = json.decode(response.body);

        return response.statusCode;
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> rejectVerification(
      int verificationId, String message) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({"reject_reason": "$message"});

    try {
      final response = await http.put(
          Uri.parse('${baseUrl}verification/${verificationId}/reject'),
          headers: headers,
          body: data);
      print("response form query owner-==>${response.body}");
      if (response.statusCode == 200) {
        // final Map<String, dynamic> responseData = json.decode(response.body);

        return response.statusCode;
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> deleteProperty(
      int propertyId, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    try {
      final response = await http.delete(
        Uri.parse('${baseUrl}properties/$propertyId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showSuccessSnackBar(
        //     context, '${responseData["message"]}');

        return response.statusCode;
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception("$e");
    }
  }

//Cancel enrollmentby owner
  static Future<int> cancelEnrollmentOwner(
      BuildContext context, String cancelReason, int enrollmentId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode(
        {"enrollment_id": enrollmentId, "reject_reason": "$cancelReason"});

    try {
      final response = await http.post(Uri.parse('${baseUrl}cancelEnrollment'),
          body: data, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');

        throw Exception("error");
      }
    } catch (e) {
      throw Exception('Failed to addenrollment to this property ${e}');
    }
  }

  static Future<int> cancelEnrollmentTenant(
      BuildContext context, String cancelReason, int enrollmentId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode(
        {"enrollment_id": enrollmentId, "reject_reason": "$cancelReason"});

    try {
      final response = await http.post(
          Uri.parse('${baseUrl}cancelEnrollmentByTenant'),
          body: data,
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');

        throw Exception("error");
      }
    } catch (e) {
      throw Exception('Failed to addenrollment to this property ${e}');
    }
  }

//////////Enrollment by tenant //////
  static Future<dynamic> addEnrollment(
      BuildContext context,
      String startDate,
      endDate,
      int verificationId,
      String acceptanceCode,
      bool qr,
      String propertyCategory,
      String resubmitReason,
      String selectedRoomCategory) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({
      "start_date": startDate,
      "end_date": endDate,
      "verification_id": verificationId,
      "enrollment_accepted": 1,
      "acceptanceCode": acceptanceCode,
      "qr": qr,
      "type": propertyCategory.toString(),
      "commands": resubmitReason,
      if (propertyCategory == "PG") "room_category": selectedRoomCategory
    });
    print("add enrllment payload==>${data}");

    try {
      // object
      final response = await http.post(Uri.parse('${baseUrl}enrollments'),
          body: data, headers: headers);

      if (response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        print("add enrllment reposne==>${responseData}");

        return TenantEnrollResponse.fromJson(responseData);
      } else if (response.statusCode == 202) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        await prefs.setInt(
            "2ndEnrollmentId", responseData["data"]["enrollment_id"]);

        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');

        throw Exception("error");
      }
    } catch (e) {
      throw Exception('Failed to addenrollment to this property ${e}');
    }
  }

  static Future<int> submitEnrollment(BuildContext context, int enrollmentId,
      [bool? isResubmit]) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({
      "enrollment_id": enrollmentId,
      if (isResubmit != null && isResubmit) "resubmit": "resubmitted"
    });
    print("submit enrollemnt payload==>${data}");
    try {
      final response = await http.post(
          Uri.parse(
            '${baseUrl}sendTenantEnrollment',
          ),
          body: data,
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showSuccessSnackBar(
        //     context, "${responseData["message"]}");

        return responseData["status_code"];
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');

        throw Exception("error");
      }
    } catch (e) {
      throw Exception("error===>$e");
    }
  }

  static Future<TenantMyEnrollments> getEnrollmentListtenant() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    print("getting==Tenantvalue==>${headers}");

    try {
      final response = await http.get(
          Uri.parse('${baseUrl}getTenantEnrollmentList'),
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        print("getting==Tenantvalue==>${response.body}");

        return TenantMyEnrollments.fromJson(responseData);
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<TenantMyEnrollments> getEnrollmentListOwner(
    BuildContext context,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    try {
      final response = await http
          .get(Uri.parse('${baseUrl}getOwnerEnrollmentList'), headers: headers);
      print("getting value=====>${response.body}");
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().d(responseData);

        return TenantMyEnrollments.fromJson(responseData);
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> onGenerateCodeOwner(
    BuildContext context,
    int enrollmentId,
    bool isResubmit,
    bool? isinitiated,
    int role,
  ) async {
    // [bool? isResubmit= false,bool? isinitiated =  false]
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove("acceptance_code");

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({
      "enrollment_id": enrollmentId,
      if (isResubmit) "resubmit": "resubmitted",
      if (isinitiated!) "initiated": "Initiated",
      "submit_type": role == 2 ? "accept" : ""
    });
    Logger().d(data);
    try {
      final response = await http.post(
          Uri.parse('${baseUrl}generateAcceptanceCode'),
          body: data,
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        await prefs.setString(
            'acceptance_code', jsonEncode(responseData['acceptance_code']));
        // acceptance_code
        // SnackBarUtils.showSuccessSnackBar(
        //     context, "You'll be notified on acceptance");

        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        throw Exception("error==>${responseData["message"]}");
      }
    } catch (e) {
      throw Exception("error==>$e");
    }
  }

  static Future<VerificationlistS> getSavedVerificationDetail(
    BuildContext context,
    int verificationId,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({
      "verification_id": verificationId,
    });

    print("getting==id==>${data}");
    try {
      final response = await http.post(
          Uri.parse('${baseUrl}getTenantSingleVerificationList'),
          body: data,
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return VerificationlistS.fromJson(responseData["verificationlist"]);
      } else {
        // ToastUtil.show(response.body.['message'], 0);
        // final Map<String, dynamic> responseData = json.decode(response.body);
        // final modal = ErrorModal.fromJson(responseData);

        // SnackBarUtils.showErrorSnackBar(context, '${modal.data}');

        throw Exception('Failed to sendOtp: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to sendOtp: $e');
    }
  }

  static Future<int> rejectEnrollmentOwner(
      BuildContext context, int enrollmentId, String rejectReason) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode(
        {"enrollment_id": enrollmentId, "reject_reason": "$rejectReason"});

    try {
      final response = await http.post(Uri.parse('${baseUrl}rejectEnrollment'),
          body: data, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        // SnackBarUtils.showSuccessSnackBar(
        //     context, '${responseData["message"]}');

        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        //SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      throw Exception("error=== $e");
    }
  }

  static Future<int> rejectEnrollmentPermanentOwner(
      BuildContext context, int enrollmentId, String rejectReason) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode(
        {"enrollment_id": enrollmentId, "reject_reason": "$rejectReason"});

    try {
      final response = await http.post(
          Uri.parse('${baseUrl}rejectEnrollmentPermanently'),
          body: data,
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        // SnackBarUtils.showSuccessSnackBar(
        //     context, '${responseData["message"]}');
        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      throw Exception("error");
    }
  }

  static Future<int> resendEnrollmentTenant(
      BuildContext context, int enrollmentId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    var data = json.encode({"enrollment_id": enrollmentId});

    try {
      final response = await http.post(Uri.parse('${baseUrl}resendEnrollment'),
          body: data, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showSuccessSnackBar(
        //     context, "Enrollment re-requested successfully!");

        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        //SnackBar(context, '${responseData["message"]}');

        throw Exception("error");
      }
    } catch (e) {
      throw Exception("$e");
    }
  }

  static Future<int> submitAcceptanceCode(
      BuildContext context, int enrollmentId, String submitcode) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode(
        {"enrollment_id": enrollmentId, "acceptance_code": "$submitcode"});
    Logger().d(data);
    try {
      final response = await http.post(
          Uri.parse('${baseUrl}submitAcceptanceCode'),
          body: data,
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showSuccessSnackBar(
        //     context, '${responseData["message"]}');

        await prefs.remove("acceptance_code");
        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        return response.statusCode;
      }
    } catch (e) {
      throw Exception("error");
    }
  }

  static Future<int> rejectEnrollmentTenant(
      BuildContext context, int enrollmentId, String rejectReason) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode(
        {"enrollment_id": enrollmentId, "reject_reason": "$rejectReason"});

    try {
      final response = await http.post(
          Uri.parse('${baseUrl}rejectEnrollmentByTenant'),
          body: data,
          headers: headers);
      print("gegtting valuee=>${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');

        return response.statusCode;
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception("${e}");
    }
  }

  static Future<int> rejectEnrollmentPermanentTenant(
      BuildContext context, int enrollmentId, String rejectReason) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode(
        {"enrollment_id": enrollmentId, "reject_reason": "$rejectReason"});

    try {
      final response = await http.post(
          Uri.parse('${baseUrl}rejectEnrollmentPermanentlyByTenant'),
          body: data,
          headers: headers);
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        // print('response================>${responseData['data']}');
        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      throw Exception("$e");
    }
  }

  static Future<NotificationModal> getNotification() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    try {
      final response = await http.get(Uri.parse('${baseUrl}notifications'),
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        return NotificationModal.fromJson(responseData);
      } else {
        throw Exception("error");
      }
    } catch (e) {
      throw Exception("error");
    }
  }

  static Future<TenantEnrollResponse> addEnrollmentOwner(
    BuildContext context,
    String startDate,
    endDate,
    int verificationId,
    int accepted,
    String resubmitReason,
    String propertyCategory,
    String selectedRomCategory,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    print("gettiog propertycategopry==>?${propertyCategory}");
    var data = json.encode({
      "start_date": startDate,
      "end_date": endDate,
      "verification_id": verificationId,
      "enrollment_accepted": 1,
      "commands": resubmitReason,
      if (propertyCategory == "PG") "room_category": selectedRomCategory
    });
    print("getting payload for owner enrolment==>${data}");

    try {
      // object
      final response = await http.post(
          Uri.parse('${baseUrl}addOwnerEnrollment'),
          body: data,
          headers: headers);
      print("getting priunt add enrollment owner==>${response.body}");

      if (response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, responseData["message"]);

        return TenantEnrollResponse.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        SnackBarUtils.showSuccessSnackBar(context, responseData["message"]);

        throw Exception("error");
      }
    } catch (e) {
      throw Exception('Failed to addenrollment to this property ${e}');
    }
  }

  static Future<int> submitOwnerEnrollment(
      BuildContext context, int enrollmentId,
      [bool? isResubmit = false]) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({
      "enrollment_id": enrollmentId,
      if (isResubmit != null && isResubmit) "resubmit": "resubmitted",
      //"submit_type": "accept"
    });

    try {
      final response = await http.post(
          Uri.parse('${baseUrl}sendOwnerEnrollment'),
          body: data,
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showSuccessSnackBar(
        //     context, "${responseData["message"]}");

        return responseData["status_code"];
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');

        throw Exception("error ===>?${responseData["message"]}");
      }
    } catch (e) {
      throw Exception("error===>$e");
    }
  }

  static Future<int> ReadNotification(
      BuildContext context, int notificationId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    try {
      final response = await http.put(
          Uri.parse('${baseUrl}notifications/$notificationId/read'),
          headers: headers);
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showSuccessSnackBar(
        //     context, '${responseData["message"]}');

        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> ReadAllNotification(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};

    try {
      final response =
          await http.put(Uri.parse('${baseUrl}markAllRead'), headers: headers);
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showSuccessSnackBar(
        //     context, '${responseData["message"]}');

        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> changeRole(int role) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({"role": role});
    try {
      final response = await http.post(Uri.parse('${baseUrl}changeRole'),
          body: data, headers: headers);
      print('getting response for ===>${response.body}');
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showSuccessSnackBar(
        //     context, '${responseData["message"]}');

        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> deleteNotification(int notificationId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};
    try {
      final response = await http.delete(
          Uri.parse('${baseUrl}notifications/$notificationId'),
          headers: headers);
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showSuccessSnackBar(
        //     context, '${responseData["message"]}');

        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> deleteVerification(
      int verificationId, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    print("headers==>${headers}==>$verificationId");

    var data = json.encode({"verification_id": verificationId});
    try {
      final response = await http.post(
          Uri.parse('${baseUrl}verificationdelete'),
          headers: headers,
          body: data);
      print("getting status vode==>${response.statusCode}");
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        SnackBarUtils.showSuccessSnackBar(
            context, '${responseData["message"]}');

        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> deleteEnrollmentTenant(
      int enrollmentId, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    print("headers==>${headers}==>$enrollmentId");

    var data = json.encode({"enrollment_id": enrollmentId});
    try {
      final response = await http.post(
          Uri.parse('${baseUrl}deleteEnrollmentByTenant'),
          headers: headers,
          body: data);
      print("getting status vode==>${response.statusCode}");
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        SnackBarUtils.showSuccessSnackBar(
            context, '${responseData["message"]}');

        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<int> deleteEnrollmentOwner(
      int enrollmentId, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    print("headers==>${headers}==>$enrollmentId");

    var data = json.encode({"enrollment_id": enrollmentId});
    try {
      final response = await http.post(Uri.parse('${baseUrl}deleteEnrollment'),
          headers: headers, body: data);
      print("getting status vode==>${response.statusCode}");
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        SnackBarUtils.showSuccessSnackBar(
            context, '${responseData["message"]}');

        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      throw Exception(e);
    }
  }

  static Future<RatingsCategory> getRatingsCategory(int enrollmentId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};

    try {
      final response = await http.get(
          Uri.parse('${baseUrl}getRatingCategory/${enrollmentId}'),
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return RatingsCategory.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        throw Exception("error");
      }
    } catch (e) {
      throw Exception("$e");
    }
  }

  static Future<int> submitOwnerRatings(
      BuildContext context,
      int enrolmentId,
      int quater,
      double rating,
      int categoryId,
      List<int> subCategoryId,
      String? reviews) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({
      "enrollment_id": enrolmentId,
      "quarter": quater,
      "rating": rating,
      "category_id": categoryId,
      "subcategory_id": subCategoryId,
      "reviews": reviews
    });

    try {
      final response = await http.post(Uri.parse('${baseUrl}ownerRating'),
          body: data, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        // SnackBarUtils.showSuccessSnackBar(
        //     context, '${responseData["message"]}');
        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');

        throw Exception("error");
      }
    } catch (e) {
      throw Exception("$e");
    }
  }

  static Future<dynamic> googleSignin(
      {required String displayName,
      required String email,
      required String photoUrl}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Content-Type': 'application/json'};
    var data = json.encode({
      "displayName": displayName,
      "email": email,
      "photoURL": photoUrl,
    });
    Logger().d("getting status vode==>${data}");

    try {
      final response = await http.post(Uri.parse('${baseUrl}google/signin'),
          headers: headers, body: data);
      print("getting status vode==>${response.statusCode}");
      Logger().d("getting status vode==>${response.body}");
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showSuccessSnackBar(
        //     context, '${responseData["message"]}');
        // await prefs.setBool('isLoggedIn', true);
        // return result;

        // SnackBarUtils.showSuccessSnackBar(context, "${result.message}");

        prefs.setString("user_token", responseData["data"]["token"]);

        return GoogleUserModal.fromJson(responseData);
      } else if (response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        prefs.setString("user_token", responseData["data"]["token"]);
        return GoogleUserLoggedModal.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');

        return null;
      }
    } catch (e) {
      Logger().e("getting status vode==>${e}");
      throw Exception(e);
    }
  }

  static Future<int> submitTenantRatings(
      BuildContext context,
      int enrolmentId,
      int quater,
      double rating,
      int categoryId,
      List<int> subCategoryId,
      String? reviews) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({
      "enrollment_id": enrolmentId,
      "quarter": quater,
      "rating": rating,
      "category_id": categoryId,
      "subcategory_id": subCategoryId,
      "reviews": reviews
    });

    try {
      final response = await http.post(Uri.parse('${baseUrl}tenantRating'),
          body: data, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showSuccessSnackBar(
        //     context, '${responseData["message"]}');
        return response.statusCode;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');

        throw Exception("error");
      }
    } catch (e) {
      throw Exception("$e");
    }
  }

  static final _cache = <String, List<Map<String, String>>>{};
  static Future<List<Map<String, String>>> fetchNearbySimilarPlaces(
      double lat, double lng) async {
    final cacheKey = '${lat.toStringAsFixed(6)}_${lng.toStringAsFixed(6)}';

    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }

    // // First get the current neighborhood
    // final neighborhood = await _getNeighborhood(lat, lng);

    // // Then search for POIs within that area
    // final String url =
    //     'https://api.mapbox.com/geocoding/v5/mapbox.places/${lng},${lat}.json?'
    //     'types=poi,address&'
    //     'limit=10&'
    //     'radius=500&'
    //     'proximity=${lng},${lat}&'
    //     'access_token=${AppConstants().mapboxAccessToken}';

    // try {
    //   final response = await http.get(Uri.parse(url));
    //   if (response.statusCode == 200) {
    //     final result = json.decode(response.body);
    //     final features = result['features'] as List;

    //     final places = features.map<Map<String, String>>((feature) {
    //       final name = feature['text']?.toString() ?? '';
    //       final address = feature['place_name']?.toString() ?? '';
    //       final category = (feature['properties']?['category']?.toString() ?? '');

    //       return {
    //         'name': name,
    //         'address': address.replaceAll(neighborhood, '').trim(),
    //         'category': category,
    //         'neighborhood': neighborhood,
    //       };
    //     })
    //     .where((place) => place['name']!.isNotEmpty)
    //     .toList();

    //     _cache[cacheKey] = places;
    //     return places;
    //   } else {
    //     // Handle non-200 status codes
    //     final error = json.decode(response.body);
    //     throw Exception('Mapbox API error: ${error['message']} (${response.statusCode})');
    //   }
    // } catch (e) {
    //   throw Exception('Failed to fetch nearby places: $e');
    // }

    Logger().d('fetchNearbySimilarPlaces');
    final String url =
        'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=$lat,$lng&radius=5000&type=sublocality&key=${AppConstants().googleMapApk}';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final result = json.decode(response.body);
      if (result['status'] == 'OK') {
        return (result['results'] as List).map<Map<String, String>>((place) {
          return {
            'name': place['name']?.toString() ?? '',
            'vicinity': place['vicinity']?.toString() ?? '',
          };
        }).toList();
      } else {
        throw Exception(
            'Failed to fetch nearby places: ${result['error_message']}');
      }
    } else {
      throw Exception('Failed to fetch nearby places');
    }
  }

  static Future<String> _getNeighborhood(double lat, double lng) async {
    final String url =
        'https://api.mapbox.com/geocoding/v5/mapbox.places/${lng},${lat}.json?'
        'types=neighborhood,locality&'
        'limit=1&'
        'access_token=${AppConstants().mapboxAccessToken}';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        return result['features']?[0]?['text']?.toString() ?? '';
      } else {
        return '';
      }
    } catch (e) {
      return '';
    }
  }

  static Future<MyRatings> getOwnerRatings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};

    try {
      final response = await http.get(Uri.parse('${baseUrl}getOwnerRating'),
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return MyRatings.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        //  SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      throw Exception("$e");
    }
  }

  static Future<MyRatings?> getTenantRatings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};

    try {
      final response = await http.get(Uri.parse('${baseUrl}getTenantRating'),
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return MyRatings.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      throw Exception("$e");
    }
  }

  //post failed payment

  //   "duration_type": "monthly",
  // "duration":"1",
  // "plan_name":"silver",
  // "price":"1000"
  static Future<Map<String, dynamic>> postFailedPayment(String durationType,
      String duration, String planname, String price) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    var data = json.encode({
      "duration_type": durationType,
      "duration": duration,
      "plan_name": planname,
      "price": price
    });
    print("gettyijg the hgaeder==>${data}");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}paymentCancelled'),
        body: data,
        headers: headers,
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().e(responseData);
        throw Exception("error");
      }
    } catch (e) {
      Logger().e(e);
      throw Exception("$e");
    }
  }

  //postPayment
  static Future<Map<String, dynamic>> postPayment(
      String paymentId,
      String durationType,
      String duration,
      String planname,
      BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    var data = json.encode({
      "razorpay_payment_id": paymentId,
      "duration_type": durationType,
      "duration": duration,
      "plan_name": planname,
      "device": "mobile"
    });
    print("gettyijg the hgaeder==>${data}");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}razorpay-store-payments'),
        body: data,
        headers: headers,
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // Store the 'subscribed_plans' in SharedPreferences
        if (responseData.containsKey('subscribed_plans')) {
          await prefs.setString(
              'subscribed_plans', jsonEncode(responseData['subscribed_plans']));
        }
        return responseData;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().e(responseData);
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      Logger().e(e);
      throw Exception("$e");
    }
  }

  //PropertyRateReview
  static Future<PropertyRateReview> getPropertyRateReview(
      int propertyId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    var data = json.encode({"property_id": propertyId});
    print("gettyijg the hgaeder==>${data}");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}getPropertyRatingsAndReviews'),
        body: data,
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return PropertyRateReview.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        throw Exception("error");
      }
    } catch (e) {
      throw Exception("$e");
    }
  }

  static Future<MypaymentModal> getMyPaymentList(String type) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Authorization': 'Bearer ${prefs.getString('user_token')}',
      'Content-Type': 'application/json',
    };

    var data = json.encode({"type": type});
    Logger().d("Sending data: $data");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}razorpay-my-payments'),
        headers: headers,
        body: data,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return MypaymentModal.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().e("Error response: $responseData");
        throw Exception("Request failed with status: ${response.statusCode}");
      }
    } catch (e) {
      Logger().e("Exception: $e");
      throw Exception("Something went wrong: $e");
    }
  }

  //GetAllReviews
  static Future<GetAllReviews> getAllReviews() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};
    try {
      final response = await http.get(
          Uri.parse('${baseUrl}getAllRatingsAndReviews'),
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return GetAllReviews.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        throw Exception("error");
      }
    } catch (e) {
      throw Exception("$e");
    }
  }

  //get tenant enrollment list
  static Future<TenantEnrolledProperties> getTenantEnrollmentList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};
    try {
      final response = await http.get(
          Uri.parse('${baseUrl}getTenantEnrolledproperties'),
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return TenantEnrolledProperties.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        throw Exception("error");
      }
    } catch (e) {
      throw Exception("$e");
    }
  }

  //places api
  static Future<List<PlaceInfo>> fetchNearbyPlaces(
      double lat, double lng) async {
    final String apiKey =
        AppConstants().googleMapApk; // Replace with your API key
    final String types =
        'school|hospital|park|Gym|Petrol bunk|Hotel|Tution center'; // Example types, add more as needed
    final int radius = 1500; // Radius in meters

    final String url =
        'https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=$lat,$lng&radius=$radius&types=$types&key=$apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      Map<String, dynamic> jsonResponse = json.decode(response.body);
      List<dynamic> places = jsonResponse['results'];

      List<PlaceInfo> nearbyPlaces = [];
      for (var place in places) {
        String name = place['name'];
        String image = place["icon"];
        double placeLat = place['geometry']['location']['lat'];
        double placeLng = place['geometry']['location']['lng'];
        double distance = double.parse(
            _calculateDistance(lat, lng, placeLat, placeLng)
                .toString()); // Implement distance calculation
        nearbyPlaces.add(PlaceInfo(
          name: name,
          distance: distance,
          image: image,
        ));
      }

      return nearbyPlaces;
    } else {
      throw Exception('Failed to load nearby places');
    }
  }

  static int _calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371000; // Radius of the Earth in meters

    // Convert latitude and longitude from degrees to radians
    double lat1Rad = degreesToRadians(lat1);
    double lon1Rad = degreesToRadians(lon1);
    double lat2Rad = degreesToRadians(lat2);
    double lon2Rad = degreesToRadians(lon2);

    // Calculate differences
    double dLat = lat2Rad - lat1Rad;
    double dLon = lon2Rad - lon1Rad;

    // Calculate the central angle using the haversine formula
    double a = pow(sin(dLat / 2), 2) +
        cos(lat1Rad) * cos(lat2Rad) * pow(sin(dLon / 2), 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    // Calculate distance
    double distance = earthRadius * c;

    return distance.floor(); // Distance in meters
  }

  static double degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  static Future<File?> downloadImageAsFile(String imageUrl) async {
    try {
      // Fetch the image data
      final response = await http.get(Uri.parse(imageUrl));

      if (response.statusCode == 200) {
        // Get the temporary directory to store the file
        final tempDir = await getTemporaryDirectory();

        // Create a file path based on the image URL
        final filePath = join(tempDir.path, basename(imageUrl));

        // Write the image data to a file
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        return file; // Return the File
      } else {
        print(
            "Error downloading image: $imageUrl, Status Code: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Error occurred while downloading image: $e");
      return null;
    }
  }

  static Future<MyplansList> getUserPlanList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};
    try {
      final response = await http.get(
          Uri.parse('${baseUrl}subscriptionPlansStatus'),
          headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return MyplansList.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        throw Exception("error");
      }
    } catch (e) {
      throw Exception("$e");
    }
  }

  static Future<Addons> getAddonPlanList() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};
    try {
      final response =
          await http.get(Uri.parse('${baseUrl}addOnDetails'), headers: headers);
      Logger().d('${prefs.getString('user_token')}');
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().d(responseData);
        return Addons.fromJson(responseData);
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().e(responseData['message']);
        Get.snackbar(responseData['message'],
            colorText: Colors.white, backgroundColor: AppColors.primary_color);
        throw Exception("error");
      }
    } catch (e) {
      Logger().e(e);
      throw Exception("$e");
    }
  }

  static Future<dynamic> postAddon(
      {required String razorpay_payment_id,
      required String plan_id,
      required String add_on_price,
      required String property_post_limit,
      required String property_verification_limit,
      required String verification_owner_limit}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({
      "razorpay_payment_id": razorpay_payment_id,
      "plan_id": plan_id.toString(),
      "add_on_price": add_on_price.toString(),
      "property_post_limit":
          property_post_limit.isNotEmpty ? int.parse(property_post_limit) : '',
      "property_verification_limit": property_verification_limit.isNotEmpty
          ? int.parse(property_verification_limit)
          : '',
      "property_owner_verification_limit": verification_owner_limit.isNotEmpty
          ? int.parse(verification_owner_limit)
          : ''
    });

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}addOnPayment'),
        body: data,
        headers: headers,
      );

      Logger().i(response);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData['success'];
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData['message'];
        // throw Exception("error");
      }
    } catch (e) {
      Logger().e(e);
      throw Exception(e);
    }
  }

  static Future<int> onMarkedView(
      int verificationId, propertyId, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    var data = {"verification_id": verificationId, "property_id": propertyId};

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}mark-as-viewed'),
        body: json.encode(data),
        headers: headers,
      );

      final Map<String, dynamic> responseData =
          json.decode(response.body); // move here

      if (response.statusCode == 200) {
        return response.statusCode;
      } else {
        SnackBarUtils.showErrorSnackBar(context, responseData["message"]);
        throw Exception("API returned an error");
      }
    } catch (e) {
      throw Exception("Request failed: $e");
    }
  }

  static Future<bool> isLocationInDistrict(
      double lat, double lng, String district) async {
    // Google Maps Geocoding API endpoint
    String apiKey =
        AppConstants().googleMapApk; // Ensure this is your Google Maps API key
    final String url =
        'https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey';

    try {
      // Make HTTP GET request to the Geocoding API
      final response = await http.get(Uri.parse(url));

      // Check if the request was successful
      if (response.statusCode == 200) {
        // Parse the JSON response
        final Map<String, dynamic> data = jsonDecode(response.body);

        Logger().d('Geocoding API response: $data');

        // Check if the API returned a valid response
        if (data['status'] == 'OK' &&
            data['results'] != null &&
            data['results'].isNotEmpty) {
          // Get the first result (most relevant)
          final List<dynamic> addressComponents =
              data['results'][0]['address_components'];

          // Normalize the district name for comparison
          final String districtLower = district.toLowerCase();
          final String districtWithDistrict =
              '$districtLower district'; // e.g., "chennai district"

          // Check each address component for the district
          for (var component in addressComponents) {
            final List<String> types = List<String>.from(component['types']);
            // Check for locality, sublocality, neighborhood, or administrative_area_level_2
            if (types.contains('locality') ||
                types.contains('sublocality') ||
                types.contains('neighborhood') ||
                types.contains('administrative_area_level_2') ||
                types.contains('administrative_area_level_1')) {
              final String longName =
                  component['long_name']?.toLowerCase() ?? '';
              final String shortName =
                  component['short_name']?.toLowerCase() ?? '';

              // Check if the component matches the district or district with "district" suffix
              if (longName == districtLower ||
                  shortName == districtLower ||
                  longName == districtWithDistrict ||
                  shortName == districtWithDistrict ||
                  longName.contains(districtLower) ||
                  shortName.contains(districtLower)) {
                return true; // District found in the address components
              }
            }
          }
          // If no matching district is found
          return false;
        }
        // If API response is invalid
        print('Geocoding API returned invalid response: ${data['status']}');
        return false;
      } else {
        // Handle HTTP error (e.g., 403 Forbidden, 429 Too Many Requests)
        print('Geocoding API error: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      // Handle network or parsing errors
      print('Error in isLocationInDistrict: $e');
      return false;
    }
  }

  // Future<PropertyListModal?> searchProperties(
  //     {required Map<String, dynamic> payload}) async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   String? token = prefs.getString("token");
  //   var payload_data = await json.encode(payload);
  //   var headers = {
  //     'Content-Type': 'application/json',
  //     'Authorization': 'Bearer $token'
  //   };
  //   var response = await http.post(Uri.parse("${baseUrl}properties/search"),
  //       headers: headers, body: payload_data);
  // }

  static Future<VerificationAutoFillListModel> getSavedVerificationDetails(
    BuildContext context,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    try {
      final response = await http.get(
        Uri.parse('${baseUrl}autoFillList'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        // ✅ Pass the full map, not responseData["data"]
        return VerificationAutoFillListModel.fromJson(responseData);
      } else {
        throw Exception('Failed to fetch data: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to fetch data: $e');
    }
  }

  static Future<Map<String, dynamic>> postPaymentRatings(
      String paymentId, int price, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    var data = json.encode(
        {"razorpay_payment_id": paymentId, "price": price, "device": "app"});
    print("gettyijg the hgaeder==>${data}");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}storeRatingPayment'),
        body: data,
        headers: headers,
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // Store the 'subscribed_plans' in SharedPreferences
        // if (responseData.containsKey('subscribed_plans')) {
        //   await prefs.setString(
        //       'subscribed_plans', jsonEncode(responseData['subscribed_plans']));
        // }
        return responseData;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().e(responseData);
        SnackBarUtils.showErrorSnackBar(context, '${responseData["message"]}');
        throw Exception("error");
      }
    } catch (e) {
      Logger().e(e);
      throw Exception("$e");
    }
  }

  static Future<Map<String, dynamic>> postFailedAddonPayment(
      {required String add_on_price}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    var data = json.encode({"add_on_price": add_on_price});
    print("gettyijg the hgaeder==>${data}");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}addOnCancelled'),
        body: data,
        headers: headers,
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().e(responseData);
        throw Exception("error");
      }
    } catch (e) {
      Logger().e(e);
      throw Exception("$e");
    }
  }

  static Future<Map<String, dynamic>> postFailedRatingsPayment(
      String price) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    var data = json.encode({"price": price});
    print("gettyijg the hgaeder==>${data}");

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}ratingPaymentCancelled'),
        body: data,
        headers: headers,
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        Logger().e(responseData);
        throw Exception("error");
      }
    } catch (e) {
      Logger().e(e);
      throw Exception("$e");
    }
  }

  static Future<dynamic> postAddonForRoomCount(
      {required String razorpay_payment_id,
      required String property_id,
      required String total_price,
      required String status,
      required int addon_single_room_limit,
      required int addon_double_room_limit,
      required int addon_triple_room_limit}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
    var data = json.encode({
      "razorpay_id": razorpay_payment_id,
      "price": total_price,
      "property_id": property_id,
      "status": status,
      "addon_single_room_limit": addon_single_room_limit,
      "addon_double_room_limit": addon_double_room_limit,
      "addon_triple_room_limit": addon_triple_room_limit
    });

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}store-pg-payment'),
        body: data,
        headers: headers,
      );

      Logger().i(response.body);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData['success'];
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData['message'];
        // throw Exception("error");
      }
    } catch (e) {
      Logger().e(e);
      throw Exception(e);
    }
  }
}

class HomePropertyPayload {
  final String category;
  final int propertyType;
  final int userId;
  final int subscriptionPlanId;
  final String propertyName;
  final String shortName;
  final int bedrooms;
  final String size;
  final String facing;
  final int furnishing;
  final int age;
  final int tenantsType;
  final String description;
  final File idProof;
  final String property_id;

  HomePropertyPayload({
    required this.category,
    required this.propertyType,
    required this.userId,
    required this.subscriptionPlanId,
    required this.propertyName,
    required this.shortName,
    required this.bedrooms,
    required this.size,
    required this.facing,
    required this.furnishing,
    required this.age,
    required this.tenantsType,
    required this.description,
    required this.idProof,
    required this.property_id,
  });

  Map<String, String> toJson() {
    return {
      "category": category,
      "property_type": propertyType.toString(),
      "user_id": userId.toString(),
      "subscription_plan_id": subscriptionPlanId.toString(),
      "property_name": propertyName,
      "short_name": shortName,
      "bedrooms": bedrooms.toString(),
      "size": size,
      "facing": facing.toLowerCase(),
      "furnishing": furnishing.toString(),
      "age": age.toString(),
      "tenants_type": tenantsType.toString(),
      "description": description,
      "property_id": property_id,
    };
  }
}

class CommercialPropertyPayload {
  final String category;
  final int propertyType;
  final int userId;
  final int subscriptionPlanId;
  final String propertyName;
  final String shortName;
  final String size;
  final String facing;
  final int age;
  final int furnishing;
  final String description;
  final File idProof;
  final String property_id;
  final String other_property_commercial;
  // final String idProof;

  CommercialPropertyPayload({
    required this.category,
    required this.propertyType,
    required this.userId,
    required this.subscriptionPlanId,
    required this.propertyName,
    required this.shortName,
    required this.size,
    required this.facing,
    required this.furnishing,
    required this.age,
    required this.description,
    required this.idProof,
    required this.property_id,
    required this.other_property_commercial,
  });

  Map<String, String> toJson() {
    return {
      "category": category,
      "property_type": propertyType.toString(),
      "user_id": userId.toString(),
      "subscription_plan_id": subscriptionPlanId.toString(),
      "property_name": propertyName,
      "short_name": shortName,
      "size": size,
      "facing": facing.toLowerCase(),
      "furnishing": furnishing.toString(),
      "age": age.toString(),
      "description": description,
      "property_id": property_id,
      "other_property_commercial": other_property_commercial
    };
  }
}

//pg module
class PgPropertyPayload {
  final String category;
  final int userId;
  final int subscriptionPlanId;
  final String propertyName;
  final String shortName;

  final int age;
  final int genderType;
  final String community;
  final String description;
  final File idProof;
  final String property_id;

  PgPropertyPayload({
    required this.category,
    required this.userId,
    required this.subscriptionPlanId,
    required this.propertyName,
    required this.shortName,
    required this.genderType,
    required this.age,
    required this.community,
    required this.description,
    required this.idProof,
    required this.property_id,
  });

  Map<String, String> toJson() {
    return {
      "category": category,
      "preferred_gender": genderType.toString(),
      "user_id": userId.toString(),
      "subscription_plan_id": subscriptionPlanId.toString(),
      "property_name": propertyName,
      "short_name": shortName,
      "community": community.toString(),
      "age": age.toString(),
      "description": description,
      "property_id": property_id,
    };
  }
}
