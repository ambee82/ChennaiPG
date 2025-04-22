import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:keyboard_actions/external/keyboard_avoider/keyboard_avoider.dart';
import 'package:logger/logger.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/controllers/UserController.dart';
import 'package:who_we/modal/loginModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/custom_dialog_box.dart';
import 'package:who_we/utils/keyboardUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/bottom_modals/switchTenantorOwner.dart';
import 'package:who_we/viewmodal/authProvider.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';
import 'package:who_we/widgets/loginGifController.dart';

class OtpInputScreen extends StatefulWidget {
  final int userId;
  final String otp;
  final bool isLogin;
  final VoidCallback? isPhUpdate;
  final VoidCallback? isGoogleUpdateNo;

  const OtpInputScreen(
      {super.key,
      required this.userId,
      required this.otp,
      required this.isLogin,
      this.isPhUpdate, this.isGoogleUpdateNo});

  @override
  State<OtpInputScreen> createState() => _OtpInputScreenState();
}

class _OtpInputScreenState extends State<OtpInputScreen> {
  final pinController = TextEditingController();
  final focusNode = FocusNode();
  final formKey = GlobalKey<FormState>();

  int _start = 30; // Initial value changed to 25
  bool _isTimerRunning = true;

  late Timer _timer;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    startTimer();
    // pinController.text = widget.otp;
  }

  @override
  void dispose() {
    pinController.dispose();
    focusNode.dispose();
    _timer.cancel();
    super.dispose();
  }

  void startTimer() {
    const oneSec = Duration(seconds: 1);
    _timer = Timer.periodic(
      oneSec,
      (Timer timer) {
        if (_start == 0) {
          setState(() {
            timer.cancel();
            _isTimerRunning = false;
          });
        } else {
          setState(() {
            _start--;
          });
        }
      },
    );
  }

  Future<bool> _onWillPop() async {
    return (await showModalBottomSheet(
            isDismissible: false,
            enableDrag: false,
            context: context,
            backgroundColor: Colors.transparent,
            builder: (context) {
              return CustomDialogBox(
                  title1: '',
                  title2: '\nAre you sure you want to exit?',
                  subtitle: 'subtitle',
                  btnName: 'No',
                  btnName2: 'Yes',
                  isprimaryColor: true,
                  onTap: () => Navigator.of(context).pop(false),
                  onTap2: () => Navigator.of(context).pop(true),
                  icon: Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                  color: Colors.red,
                  singleBtn: false);
            })) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
     UserController userController = Get.find<UserController>();
    var viewModal = Provider.of<OtpViewModal>(context, listen: false);
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    Color focusedBorderColor = Color(0xffD9D9D9).withOpacity(0.3);
    Color fillColor = Color(0xffD9D9D9).withOpacity(0.3);
    Color borderColor = Color(0xffD9D9D9);
    var otp = Provider.of<UserProvider>(context).otp;

    final defaultPinTheme = PinTheme(
      width: width * 0.13,
      height: height * 0.06,
      textStyle: GoogleFonts.nunito(
        fontSize: 22,
        color: Color.fromRGBO(30, 60, 87, 1),
      ),
      decoration: BoxDecoration(
        color: AppColors.textfield_color,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: borderColor),
      ),
    );
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SingleChildScrollView(
          child: Container(
            height: height,
            child: Stack(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      height: height * 0.4,
                      width: width,
                      decoration: BoxDecoration(
                          image: DecorationImage(
                              fit: BoxFit.cover,
                              image: AssetImage(
                                'assets/decorationImage/Login background.png',
                              ))),
                    ),
                  ],
                ),
               
                //  top: height * 0.35,
                // left: width * 0.05,
                // right: width * 0.05,
                KeyboardAvoider(
                  child: Padding(
                    padding: EdgeInsets.only(top: height * 0.15),
                    child: Center(
                      child: Container(
                        width: width * 0.98,
                        height: widget.isPhUpdate == null
                            ? height * 0.45
                            : height * 0.55,
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Stack(
                          children: [
                            Card(
                              elevation: 10.0,
                              child: Container(
                                width: width * 0.98,
                                height: height * 0.40,
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8)),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      height: 10,
                                    ),
                                    LogoGifS(),
                                    SizedBox(
                                      height: 20,
                                    ),
                  
                                    if (widget.isPhUpdate == null || widget.isGoogleUpdateNo == null)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              // height: height  * 0.06,
                                              width: width * 0.38,
                                              padding: EdgeInsets.symmetric(
                                                  vertical: 6),
                  
                                              decoration: BoxDecoration(
                                                  color: widget.isLogin
                                                      ? AppColors.secondary_color
                                                      : Color(0xFFD9D9D9)
                                                          .withOpacity(0.5),
                                                  borderRadius:
                                                      BorderRadius.circular(4)),
                                              child: Center(
                                                child: Text(
                                                  "Login",
                                                  style: GoogleFonts.nunito(
                                                      fontSize: 20.0,
                                                      color: widget.isLogin
                                                          ? Colors.white
                                                          : Color(0xFF000000)
                                                              .withOpacity(0.3),
                                                      fontWeight:
                                                          FontWeight.w400),
                                                ),
                                              ),
                                            ),
                                            InkWell(
                                              onTap: () {},
                                              child: Container(
                                                // height: height  * 0.06,
                                                width: width * 0.38,
                                                padding: EdgeInsets.symmetric(
                                                    vertical: 6),
                  
                                                decoration: BoxDecoration(
                                                    color: !widget.isLogin
                                                        ? AppColors
                                                            .secondary_color
                                                        : Color(0xFFD9D9D9)
                                                            .withOpacity(0.5),
                                                    borderRadius:
                                                        BorderRadius.circular(4)),
                                                child: Center(
                                                  child: Text(
                                                    "Sign Up",
                                                    style: GoogleFonts.nunito(
                                                        fontSize: 20.0,
                                                        color: !widget.isLogin
                                                            ? Colors.white
                                                            : Color(0xFF000000)
                                                                .withOpacity(0.3),
                                                        fontWeight:
                                                            FontWeight.w400),
                                                  ),
                                                ),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    SizedBox(
                                      height: 20,
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(left: 20),
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              "Enter the OTP to continue",
                                              style: GoogleFonts.nunito(
                                                  fontSize: 16.0,
                                                  color: Color(0xFF000000),
                                                  fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                        ),
                                        // Padding(
                                        //   padding:
                                        //       const EdgeInsets.only(right: 20),
                                        //   child: Align(
                                        //     alignment: Alignment.centerRight,
                                        //     child: Obx(() => Text(
                                        //       "${userController.otp.value}",
                                        //     )),
                                        //     // child: Text(
                                        //     //   "${otp}",
                                        //     //   style: GoogleFonts.nunito(
                                        //     //       fontSize: 19.0,
                                        //     //       color: Color(0xFF000000)
                                        //     //           .withOpacity(0.3),
                                        //     //       fontWeight: FontWeight.w300),
                                        //     // ),
                                        //   ),
                                        // ),
                                      ],
                                    ),
                                    // SizedBox(
                                    //   height: 20,
                                    // ),
                                    SizedBox(height: 12),
                                    Directionality(
                                      // Specify direction if desired
                                      textDirection: TextDirection.ltr,
                                      child: Pinput(
                                        length: 6,
                                        controller: pinController,  
                                        focusNode: focusNode,
                                        androidSmsAutofillMethod :
                                            AndroidSmsAutofillMethod
                                                .smsUserConsentApi, //smsUserConsentApi
                                        listenForMultipleSmsOnAndroid: true,
                                        defaultPinTheme: defaultPinTheme,
                                        separatorBuilder: (index) =>
                                            const SizedBox(width: 5),
                                        // validator: (value) {
                                        //   return value == userController.otp.value
                                        //       ? null
                                        //       : 'OTP is incorrect';
                                        // },
                  
                                        hapticFeedbackType:
                                            HapticFeedbackType.lightImpact,
                                        onCompleted: (pin) {
                                          debugPrint('onCompleted: $pin');
                                        },
                                        onChanged: (value) {
                                          debugPrint('onChanged: $value');
                                        },
                                        cursor: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            Container(
                                              margin: const EdgeInsets.only(
                                                  bottom: 9),
                                              width: 20,
                                              height: 1,
                                              color: focusedBorderColor,
                                            ),
                                          ],
                                        ),
                                        focusedPinTheme: defaultPinTheme.copyWith(
                                          decoration: defaultPinTheme.decoration!
                                              .copyWith(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                                color: focusedBorderColor),
                                          ),
                                        ),
                                        submittedPinTheme:
                                            defaultPinTheme.copyWith(
                                          decoration: defaultPinTheme.decoration!
                                              .copyWith(
                                            color: fillColor,
                                            borderRadius:
                                                BorderRadius.circular(19),
                                            border: Border.all(
                                                color: focusedBorderColor),
                                          ),
                                        ),
                                        errorPinTheme:
                                            defaultPinTheme.copyBorderWith(
                                          border:
                                              Border.all(color: Colors.redAccent),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: _isTimerRunning
                                            ? Text(
                                                'Resend in $_start secs', // Display remaining time
                                                style: GoogleFonts.nunito(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w500,
                                                    color: AppColors
                                                        .textfield_color),
                                              )
                                            : TextButton(
                                                onPressed: () {
                                                  onResendOtp(
                                                      widget.userId.toString(),
                                                      context);
                                                },
                                                child: Text(
                                                  'Didn\'t get the code? Resend',
                                                  style: GoogleFonts.nunito(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w600,
                                                      color: AppColors
                                                          .secondary_color),
                                                )),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 10,
                                    )
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 10,
                              left: width * 0.3,
                              child: InkWell(
                                onTap: () async {
                                  KeyboardUtil.hideKeyboard(context);
                                  if (pinController.text == "") {
                                    SnackBarUtils.showErrorSnackBar(
                                        context, "Please enter the OTP");
                                  } else if (pinController.text != userController.otp.value) {
                                    SnackBarUtils.showErrorSnackBar(
                                        context, "Please enter the valid OTP");
                                  } else {
                                    setState(() {
                                      _isLoading = true;
                                    });
                                    // if(widget.isPhUpdate != null)
                                    await viewModal
                                        .otp(pinController.text, widget.userId,
                                            context)
                                        .then((value) {
                                      setState(() {
                                        _isLoading = false;
                                      });
                  
                                      if (viewModal.otpResponse!.statusCode ==
                                          200) {
                                        if (widget.isPhUpdate != null) {
                                          Navigator.pop(context);
                                          widget.isPhUpdate!();
                                        }
                                       
                                         else {
                                          if (widget.isLogin) {
                                            bool isOwner = viewModal.otpResponse!
                                                    .data.roleDetails.role ==
                                                1;
                                            bool isTenant = viewModal.otpResponse!
                                                    .data.roleDetails.role ==
                                                2;
                                            showModalBottomSheet(
                                                isDismissible: false,
                                                enableDrag: false,
                                                context: context,
                                                backgroundColor:
                                                    Colors.transparent,
                                                builder: (context) {
                                                  return CustomDialogBox(
                                                      title1: 'Logged in',
                                                      title2: 'successfully !',
                                                      subtitle: 'subtitle',
                                                      btnName: 'Ok',
                                                      onTap: () {
                                                        Navigator.pop(context);
                                                        _switchTenantOrOwner(
                                                            false);
                                                        // Navigator.of(context, rootNavigator: true).pushReplacement(MaterialPageRoute(builder: (context) => new         NewDashBoard(
                                                        //       isTenant: isTenant,
                                                        //       isRegistered: true,
                                                        //       isOwner: isOwner,
                                                        //     )));
                                                        // Navigator.pushReplacement(
                                                        //   context,
                                                        //   MaterialPageRoute(
                                                        //     builder: (context) =>
                                                        //         NewDashBoard(
                                                        //       isTenant: isTenant,
                                                        //       isRegistered: true,
                                                        //       isOwner: isOwner,
                                                        //     ),
                                                        //   ),
                                                        // );
                                                      },
                                                      icon: Icon(
                                                        Icons.check,
                                                        color: Colors.white,
                                                      ),
                                                      color: Colors.green,
                                                      singleBtn: true);
                                                });
                                          } else {
                                           
                                            showModalBottomSheet(
                                                backgroundColor:
                                                    Colors.transparent,
                                                isDismissible: false,
                                                enableDrag: false,
                                                context: context,
                                                builder: (context) {
                                                  return CustomDialogBox(
                                                      title1: 'Registered',
                                                      title2: 'successfully !',
                                                      subtitle: 'subtitle',
                                                      btnName: 'Ok',
                                                      onTap: () {
                                                        Navigator.pop(context);
                                                        _switchTenantOrOwner(
                                                            true);
                                                      },
                                                      icon: Icon(
                                                        Icons.check,
                                                        color: Colors.white,
                                                      ),
                                                      color: Colors.green,
                                                      singleBtn: true);
                                                });
                                          }
                                        }
                                      } else if (viewModal
                                              .otpResponse!.statusCode ==
                                          201) {
                                        // _switchTenantOrOwner(true);
                                          if(widget.isGoogleUpdateNo !=null){
                                             Navigator.pop(context);
                                          widget.isGoogleUpdateNo!();   

                                        }else
                                        showModalBottomSheet(
                                            backgroundColor: Colors.transparent,
                                            isDismissible: false,
                                            enableDrag: false,
                                            context: context,
                                            builder: (context) {
                                              return CustomDialogBox(
                                                  title1: 'Registered',
                                                  title2: 'successfully !',
                                                  subtitle: 'subtitle',
                                                  btnName: 'Ok',
                                                  onTap: () {
                                                    Navigator.pop(context);
                                                    _switchTenantOrOwner(true);
                                                  },
                                                  icon: Icon(
                                                    Icons.check,
                                                    color: Colors.white,
                                                  ),
                                                  color: Colors.green,
                                                  singleBtn: true);
                                            });
                                      } else {
                                        showModalBottomSheet(
                                            // barrierDismissible: false,
                                            isDismissible: false,
                                            enableDrag: false,
                                            context: context,
                                            builder: (context) {
                                              return CustomDialogBox(
                                                  title1: 'Login',
                                                  title2: 'failed !',
                                                  subtitle: 'subtitle',
                                                  btnName: 'Ok!',
                                                  onTap: () {
                                                    Navigator.pop(context);
                                                    Navigator.pop(context);
                                                  },
                                                  icon: Icon(
                                                    Icons.info_outlined,
                                                    color: Colors.white,
                                                  ),
                                                  color: Colors.red,
                                                  singleBtn: true);
                                            });
                                      }
                                    });
                                  }
                                  // onLogin();
                                },
                                child: Card(
                                  elevation: 10.0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.primary_color,
                                      border: Border.all(
                                          strokeAlign:
                                              BorderSide.strokeAlignOutside,
                                          color: Colors.white,
                                          width: 8),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    width: 115,
                                    height:55,
                                    child: _isLoading
                                        ? CircularProgressIndicator()
                                        //: Icon(Icons.arrow_forward),
                                        :Center(child: Text("Verify OTP",textAlign: TextAlign.center,style: AppTextStyles.propertyIndex,)),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                 Positioned(
                  top: 60,
                  left: 30,
                  child: InkWell(
                    onTap: ()async {
                      Logger().d('onTap');
            //               isDismissible: false,
            // enableDrag: false,
            // context: context,
            // backgroundColor: Colors.transparent,

                  Get.bottomSheet(

                    CustomDialogBox(
                  title1: '',
                  title2: '\nAre you sure you want to exit?',
                  subtitle: 'subtitle',
                  btnName: 'No',
                  btnName2: 'Yes',
                  isprimaryColor: true,
                  onTap: () {
                    Get.back();
                  },
                  onTap2: (){
                      Get.back();
                        Get.back();
                  },
                  icon: Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                  color: Colors.red,
                  singleBtn: false),isDismissible: false,enableDrag: false,backgroundColor: Colors.transparent
                  );


                      // _onWillPop();
                    },
                    child: CircleAvatar(
                      backgroundColor: Colors.grey.shade100,
                      radius: 20,
                      child: Center(
                        child: Icon(
                          Icons.arrow_back,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void onResendOtp(String userId, BuildContext context) async {
    try {
      LoginResponse reSendtresponse =
          await WebService.resendOtp(userId, context);
      if (reSendtresponse.statusCode == 200) {
            UserController userController = Get.find<UserController>();
      userController.setUserOtp(reSendtresponse.data.otp);
        // Provider.of<UserProvider>(context, listen: false)
        //     .setUserOtp(reSendtresponse.data!.otp!);
        setState(() {
          _start = 30;
          _isTimerRunning = true;
        });
        startTimer();
      } else {
        Logger().i(reSendtresponse.message);
      }
    } catch (e) {
      print(e);
    }
  }

  void _switchTenantOrOwner(bool isRegister) {
    showDialog(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          return SwitchTo(
            isRegister: isRegister,
          );
        });
  }
}
