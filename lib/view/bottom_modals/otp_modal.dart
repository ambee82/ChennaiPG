import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:pinput/pinput.dart';
import 'package:who_we/service/webservice.dart';
import 'dart:async';

import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';

class OtpBottomModal extends StatefulWidget {
  final VoidCallback onSubmitPressed;

  OtpViewModal otpViewModal;
  final int userId;
  final String otp;
  final bool islogin;
  final bool? isUpdateNumber;

  OtpBottomModal(
      {super.key,
      required this.onSubmitPressed,
      required this.otpViewModal,
      required this.islogin,
      required this.userId,
      required this.otp,
      this.isUpdateNumber});

  @override
  State<OtpBottomModal> createState() => _OtpBottomModalState();
}

class _OtpBottomModalState extends State<OtpBottomModal> {
  final pinController = TextEditingController();
  final focusNode = FocusNode();
  final formKey = GlobalKey<FormState>();

  int _start = 30; // Initial value changed to 25
  bool _isTimerRunning = true;

  late Timer _timer;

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

  @override
  Widget build(BuildContext context) {
    Color focusedBorderColor = const Color(0xffD9D9D9).withOpacity(0.3);
    Color fillColor = const Color(0xffD9D9D9).withOpacity(0.3);
    Color borderColor = const Color(0xffD9D9D9);

    final defaultPinTheme = PinTheme(
      width: 60,
      height: 54,
      textStyle: GoogleFonts.nunito(
        fontSize: 22,
        color: const Color.fromRGBO(30, 60, 87, 1),
      ),
      decoration: BoxDecoration(
        color: AppColors.textfield_color,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: borderColor),
      ),
    );
    return SingleChildScrollView(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: formKey,
        child: Container(
          color: Colors.white,
          // padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 46, right: 18, left: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  height: 4.59,
                ),
                Container(
                  width: 54,
                  height: 10,
                  decoration: BoxDecoration(
                      color: AppColors.textfield_color,
                      border: const Border(),
                      borderRadius: BorderRadius.circular(25)),
                ),
                const SizedBox(
                  height: 21,
                ),
                //  SvgPicture.asset(AppImages().applogo),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 50,
                      // width: 110,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12.0),
                            child: Image.asset(
                                'assets/updatedIcons/Whowe_curvededge.png'),
                          ),
                          const SizedBox(
                            width: 6,
                          ),
                          Image.asset(
                            'assets/updatedIcons/hovee.png',
                            height: 60,
                            width: 97,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                Container(
                  height: 50,
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 80,
                      ),
                      Text(
                        'Knowing',
                        style: GoogleFonts.nunito(
                            fontSize: 22.0, color: AppColors.primary_color),
                      ),
                      const SizedBox(
                        width: 2,
                      ),
                      DefaultTextStyle(
                        style: GoogleFonts.nunito(
                            fontSize: 22.0, color: AppColors.secondary_color),
                        child: AnimatedTextKit(
                          animatedTexts: [
                            RotateAnimatedText(' me and you',
                                textStyle: GoogleFonts.nunito(
                                  color: AppColors.secondary_color,
                                )),
                            RotateAnimatedText(' me and you',
                                textStyle: GoogleFonts.nunito(
                                  color: AppColors.secondary_color,
                                )),
                          ],
                          isRepeatingAnimation: true,
                          repeatForever: true,
                          onTap: () {
                            print("Tap Event");
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'OTP Verification',
                  style: GoogleFonts.nunito(
                      fontSize: 30,
                      fontWeight: FontWeight.w500,
                      color: Colors.black),
                ),
                // SizedBox(height: 10),
                Text(
                  'Please enter the OTP received on your\n mobile number',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(fontSize: 16, color: Colors.black),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Align(
                    //   alignment: Alignment.centerLeft,
                    //   child: Text(
                    //     'Enter OTP',
                    //     style: GoogleFonts.nunito(
                    //         fontSize: 20,
                    //         fontWeight: FontWeight.w500,
                    //         color: Colors.black),
                    //   ),
                    // ),
                    Text(
                      widget.otp,
                      style: GoogleFonts.nunito(fontSize: 15),
                    )
                  ],
                ),
                const SizedBox(height: 12),
                Directionality(
                  // Specify direction if desired
                  textDirection: TextDirection.ltr,
                  child: Pinput(
                    length: 6,
                    controller: pinController,
                    focusNode: focusNode,
                    androidSmsAutofillMethod:
                        AndroidSmsAutofillMethod.none, //smsUserConsentApi
                    listenForMultipleSmsOnAndroid: true,
                    defaultPinTheme: defaultPinTheme,
                    separatorBuilder: (index) => const SizedBox(width: 17),
                    validator: (value) {
                      return value == widget.otp ? null : 'Pin is incorrect';
                    },

                    hapticFeedbackType: HapticFeedbackType.lightImpact,
                    onCompleted: (pin) {
                      debugPrint('onCompleted: $pin');
                    },
                    onChanged: (value) {
                      debugPrint('onChanged: $value');
                    },
                    cursor: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(bottom: 9),
                          width: 22,
                          height: 1,
                          color: focusedBorderColor,
                        ),
                      ],
                    ),
                    focusedPinTheme: defaultPinTheme.copyWith(
                      decoration: defaultPinTheme.decoration!.copyWith(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: focusedBorderColor),
                      ),
                    ),
                    submittedPinTheme: defaultPinTheme.copyWith(
                      decoration: defaultPinTheme.decoration!.copyWith(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(19),
                        border: Border.all(color: focusedBorderColor),
                      ),
                    ),
                    errorPinTheme: defaultPinTheme.copyBorderWith(
                      border: Border.all(color: Colors.redAccent),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: _isTimerRunning
                      ? Text(
                          'Resend in $_start secs', // Display remaining time
                          style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textfield_color),
                        )
                      : TextButton(
                          onPressed: () {},
                          child: Text(
                            'Didn\'t receive OTP? Resend OTP',
                            style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.secondary_color),
                          )),
                ),
                const SizedBox(height: 9),
                CustomButtons(
                    title: 'SUBMIT',
                    buttonTypeOutline: false,
                    borderPriColor: false,
                    onPress: () async {
                      if (pinController.text == "") {
                        SnackBarUtils.showErrorSnackBar(
                            context, "Please enter the PIN");
                      } else if (widget.isUpdateNumber != null &&
                          widget.isUpdateNumber!) {
                        if (widget.isUpdateNumber != null &&
                            widget.isUpdateNumber!) {
                          print('calling phnoupdate');
                          await WebService.verifyOtpPhoneNO(
                                  widget.userId, pinController.text, context)
                              .then((value) {
                            if (value == 200) {
                              Navigator.pop(context);
                              widget.onSubmitPressed();
                            } else {
                              print('unexpected Error');
                            }
                          });
                        }
                      } else {
                        await widget.otpViewModal
                            .otp(pinController.text, widget.userId)
                            .then((value) {
                          if (widget.otpViewModal.otpResponse!.statusCode ==
                              200) {
                            print('gettedvalue===>');
                            widget.onSubmitPressed();
                          }
                        });
                      }
                      // if (widget.isUpdateNumber != null &&
                      //     widget.isUpdateNumber!) {
                      //   print('calling phnoupdate');
                      //   await WebService.verifyOtpPhoneNO(
                      //           widget.userId, pinController.text, context)
                      //       .then((value) {
                      //     if (value == 200) {
                      //       Navigator.pop(context);
                      //       widget.onSubmitPressed();
                      //     } else {
                      //       print('unexpected Error');
                      //     }
                      //   });
                      // } else if (pinController != "") {
                      //   print('calling login');
                      // await widget.otpViewModal
                      //     .otp(pinController.text, widget.userId, context)
                      //     .then((value) {
                      //   if (widget.otpViewModal.otpResponse!.statusCode ==
                      //       200) {
                      //     print('gettedvalue===>');
                      //     widget.onSubmitPressed();
                      //   }
                      // });
                      // } else {
                      //   // ToastUtil.show("Please enter the PIN", 0);
                      // SnackBarUtils.showErrorSnackBar(
                      //     context, "Please enter the PIN");
                      // }
                    },
                    buttonfullwidth: true)
              ],
            ),
          ),
        ),
      ),
    );
  }
}
