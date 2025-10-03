import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/keyboardUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/bottom_modals/otp_modal.dart';
import 'package:who_we/view/bottom_modals/register_modal.dart';
import 'package:who_we/view/bottom_modals/success_modal.dart';
import 'package:who_we/viewmodal/login_view_modal.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';
import 'package:who_we/viewmodal/register_view_modal.dart';

class LoginModal extends StatefulWidget {
  final VoidCallback onSubmitPressed;
  final LoginViewModel viewModel;

  const LoginModal({
    super.key,
    required this.onSubmitPressed,
    required this.viewModel,
  });

  @override
  State<LoginModal> createState() => _LoginModalState();
}

class _LoginModalState extends State<LoginModal> {
  TextEditingController _controller = TextEditingController();
  static String? phoneValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LoginViewModel>(builder: (context, viewModal, child) {
      return SingleChildScrollView(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          color: Colors.white,
          width: MediaQuery.of(context).size.width,
          // padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 46, right: 18, left: 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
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

                    const SizedBox(height: 16),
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

                    const SizedBox(height: 16),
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
                                fontSize: 22.0,
                                color: AppColors.secondary_color),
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
                    const SizedBox(height: 0),
                    Text(
                      'Login',
                      style: GoogleFonts.nunito(
                          fontSize: 40,
                          fontWeight: FontWeight.w500,
                          color: Colors.black),
                    ),
                    const SizedBox(height: 15),
                    TextFormLogin(
                      controller: _controller,
                      title: '',
                    ),

                    const SizedBox(height: 18),
                    // const SizedBox(height: 8),
                    widget.viewModel.isLoading
                        ? const CircularProgressIndicator()
                        : CustomButtons(
                            title: 'SEND OTP',
                            buttonTypeOutline: false,
                            borderPriColor: false,
                            onPress: () async {
                              KeyboardUtil.hideKeyboard(context);
                              print('textpoiuytre===>${_controller.text}');
                              if (_controller.text.isEmpty) {
                                // ToastUtils.show("Please fill in field mobile number or WOWID.", 0);
                                // AnimatedToastUtils.showErrorToast(context,
                                //     'Please fill in field mobile number or WOWID.');
                                SnackBarUtils.showSuccessSnackBar(context,
                                    "Please fill in field mobile number or WOWID.");
                                return;
                              } else {
                                try {
                                  print('login number===>${_controller.text}');
                                  // Call the login method from the view model
                                  await widget.viewModel
                                      .login(_controller.text, context);

                                  // Check the login response
                                  if (widget.viewModel.loginResponse != null) {
                                    final response =
                                        widget.viewModel.loginResponse!;
                                    if (response.statusCode == 200) {
                                      // Navigate to next screen if status code is 200
                                      widget.onSubmitPressed();
                                    } else {
                                      // Show toast message for other status codes
                                      // AnimatedToastUtils.showErrorToast(
                                      //     context,
                                      //     response.message ??
                                      //         'Failed to login');
                                    }
                                  }
                                } catch (e) {
                                  // Handle exception
                                  print('Error in loginmodal: $e');
                                  //  SnackBarUtils.showErrorSnackBar(context, "$e");
                                  // ToastUtil.show('$e', 0);
                                }
                              }
                            },
                            buttonfullwidth: true,
                          ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Don\'t have an account?',
                          // textScaler: TextScaler.linear(1.2),
                        ),
                        TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _registerBottomModal(context);
                            },
                            child: Text(
                              'Register!',
                              textScaler: const TextScaler.linear(1.2),
                              style: GoogleFonts.nunito(
                                  color: AppColors.secondary_color,
                                  fontWeight: FontWeight.w600),
                            ))
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _registerBottomModal(BuildContext context) {
    showModalBottomSheet(
        barrierColor: Colors.black.withOpacity(0.8),
        // useRootNavigator: true,

        backgroundColor: Colors.white,
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(0.0)), // Set border radius
        ),
        builder: (BuildContext context) {
          return RegisterBottomModal(
            onSubmitPressed: () {
              Navigator.pop(context);
              _otpBottomModal(context, false);
              // _successBottomModal(context, 'Registered');
            },
            viewModal: Provider.of<RegisterViewModel>(context, listen: false),
          );
        });
  }

  void _otpBottomModal(BuildContext context, bool login) {
    showModalBottomSheet(
        // useRootNavigator: true,
        barrierColor: Colors.black.withOpacity(0.8),
        context: context,
        enableDrag: false,
        isScrollControlled: true,
        isDismissible: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(0.0)), // Set border radius
        ),
        builder: (BuildContext context) {
          return OtpBottomModal(
            onSubmitPressed: () {
              // Provider.of<LoginViewModel>(context, listen: false)
              Navigator.pop(context);
              _successBottomModal(
                  context,
                  login ? 'Login' : "Register",
                  Provider.of<OtpViewModal>(context, listen: false)
                      .otpResponse!
                      .data
                      .userDetails
                      .firstName);
            },
            otpViewModal: Provider.of<OtpViewModal>(context, listen: false),
            islogin: login,
            userId: login
                ? Provider.of<LoginViewModel>(context, listen: false)
                    .loginResponse!
                    .data
                    .userId
                : Provider.of<RegisterViewModel>(context, listen: false)
                    .registerResponse!
                    .data!
                    .userId!,
            otp: login
                ? Provider.of<LoginViewModel>(context, listen: false)
                    .loginResponse!
                    .data
                    .otp
                    .toString()
                : Provider.of<RegisterViewModel>(context, listen: false)
                    .registerResponse!
                    .data!
                    .otp!,
          );
        });
  }

  void _successBottomModal(BuildContext context, String title, String name) {
    showModalBottomSheet(
        barrierColor: Colors.black.withOpacity(0.8),
        // useRootNavigator: true,
        isDismissible: false,
        enableDrag: false,
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(0.0)), // Set border radius
        ),
        builder: (BuildContext context) {
          return SuccessBottomModal(
            title: title,
            name: name,
            isRegister: true,
          );
        });
  }
}

class TextFormLogin extends StatefulWidget {
  final TextEditingController controller;
  final String title;
  TextFormLogin({super.key, required this.controller, required this.title});

  @override
  State<TextFormLogin> createState() => _TextFormLoginState();
}

class _TextFormLoginState extends State<TextFormLogin> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Text(widget.title,
          //     style: GoogleFonts.nunito(
          //         fontSize: 16,
          //         fontWeight: FontWeight.w600,
          //         color: Colors.black.withOpacity(0.5))),
          // const SizedBox(
          //   height: 10,
          // ),
          TextFormField(
            textInputAction: TextInputAction.done,
            autofocus: true,
            controller: widget.controller,
            decoration: InputDecoration(
              isCollapsed: false,
              filled: true,
              fillColor: AppColors.textfield_color.withOpacity(0.2),
              hintText: "Enter Mobile No / WOW Id",
              hintStyle: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black.withOpacity(0.5)),
              border: OutlineInputBorder(
                borderSide: BorderSide(
                  color: AppColors.textfield_color.withOpacity(0.2),
                ),
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
