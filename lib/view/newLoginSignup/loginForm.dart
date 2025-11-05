import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/config/app_config_state.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/googleModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/custom_dialog_box.dart';
import 'package:who_we/utils/keyboardUtils.dart';
import 'package:who_we/utils/webviewUtils.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/widgets/custom_image.dart';

import '../../utils/updatedToastUtils.dart';
import '../bottom_modals/switchTenantorOwner.dart';
import 'package:google_sign_in/google_sign_in.dart';

const List<String> scopes = <String>[
  'email',
  'https://www.googleapis.com/auth/contacts.readonly',
];

// ignore: must_be_immutable
class LoginForm extends ConsumerStatefulWidget {
  TextEditingController textEditingController;
  final VoidCallback onRegisterTab;
  final onLogin;
  final String termsUrl;
  bool isSwitched;

  LoginForm({
    super.key,
    required this.textEditingController,
    required this.onRegisterTab,
    required this.onLogin,
    required this.termsUrl,
    required this.isSwitched,
  });

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: <String>[
      'email',
      'https://www.googleapis.com/auth/contacts.readonly',
    ],
  );

  String? validatePhoneNumber(String? value) {
    final phoneRegExp = RegExp(r'^\+?1?\d{9,15}$');
    if (value == null || value.isEmpty) {
      return 'Please enter a phone number';
    } else if (!phoneRegExp.hasMatch(value)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  bool isChecked = false;
  bool isGLoading = false;

  Future<void> _saveForLaterUse() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (isChecked) {
      await prefs.setString(
          'rememberUserNo', widget.textEditingController.text);
    }
  }

  Future<void> _removeLaterUse() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString('rememberUserNo', "");
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future<User?> _signInWithGoogle() async {
    setState(() => isGLoading = true);
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        setState(() => isGLoading = false);
        return null;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user != null) {
        String? token = await user.getIdToken();
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('signedin_with_google', true);
        await prefs.setString('user_token', token!);
      }
      return user;
    } catch (e) {
      setState(() => isGLoading = false);
      print('Google Sign-In Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to sign in with Google: ${e.toString()}')));
      return null;
    }
  }

  void getData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    widget.textEditingController.text =
        await prefs.getString("rememberUserNo") ?? "";
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    return SingleChildScrollView(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        width: width * 0.9,
        height: height * 0.73,
        //color: Colors.amber,
        child: Stack(
          children: [
            Card(
              elevation: 10.0,
              shadowColor: Colors.white,
              child: Container(
                width: width * 0.9,
                height: height * 0.63,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Colors.white, Color(0XFFE9EEFF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(12),
                  border: const Border(
                    top: BorderSide(
                        color: AppColors.app_primary_color, width: 2),
                    right: BorderSide(
                        color: AppColors.app_primary_color, width: 1.5),
                    left: BorderSide(
                        color: AppColors.app_primary_color, width: 1.5),
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                        bottom: 0,
                        child: SvgPicture.asset('assets/login_bg1.svg')),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(
                          height: 10,
                        ),
                        const Center(child: CustomImage()),
                        const SizedBox(
                          height: 20,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 15),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                "Welcome back!",
                                style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.app_primary_color),
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Login to continue",
                                style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 20),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Phone Number",
                              style: AppTextStyles.inputForm,
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: MyNewTextField(
                            isMobile: true,
                            placeholder: "Enter phone number...",
                            textEditingController: widget.textEditingController,
                            doNotAllowSpecialChars: false,
                            texttype: TextInputType.phone,
                            showSurfix: false,
                            logintype: TextInputType.number,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Checkbox(
                                value: isChecked,
                                activeColor: AppColors.app_primary_color,
                                side: WidgetStateBorderSide.resolveWith(
                                  (Set<WidgetState> states) {
                                    if (states.contains(WidgetState.selected)) {
                                      return const BorderSide(
                                          color: AppColors.secondary_color);
                                    }
                                    return BorderSide(
                                        width: 1.5,
                                        color: Colors.grey.withOpacity(0.8));
                                  },
                                ),
                                onChanged: (bool? value) {
                                  setState(() {
                                    isChecked = value!;
                                    if (isChecked) {
                                      _saveForLaterUse();
                                    } else {
                                      _removeLaterUse();
                                    }
                                  });
                                },
                              ),
                              const SizedBox(width: 0),
                              Text(
                                "Remember me",
                                style: AppTextStyles.remberMeText.copyWith(
                                    color: AppColors.app_primary_color),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 2,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Divider(),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Center(
                            child: Text("Login with",
                                style: AppTextStyles.loginWith)),
                        const SizedBox(
                          height: 10,
                        ),
                        GestureDetector(
                          onTap: () async {
                            var googleResponse = await _signInWithGoogle();
                            if (googleResponse == null) {
                              setState(() {
                                isGLoading = false;
                              });
                              return;
                            }
                            var response = await WebService.googleSignin(
                                displayName: googleResponse.displayName ?? '',
                                email: googleResponse.email ?? '',
                                photoUrl: googleResponse.photoURL ?? '');
                            if (response != null) {
                              setState(() {
                                isGLoading = false;
                              });
                              showModalBottomSheet(
                                  backgroundColor: Colors.transparent,
                                  isDismissible: false,
                                  enableDrag: false,
                                  context: context,
                                  builder: (context) {
                                    return CustomDialogBox(
                                        isRegister: false,
                                        title1: 'Logged In',
                                        title2: 'successfully !',
                                        subtitle: '',
                                        btnName: 'Ok',
                                        onTap: () async {
                                          Navigator.pop(context);
                                          SharedPreferences prefs =
                                              await SharedPreferences
                                                  .getInstance();
                                          await prefs.setBool(
                                              'isLoggedIn', true);
                                          if (response is GoogleUserModal) {
                                            _switchTenantOrOwner(true, true, {
                                              "email": googleResponse.email!,
                                              "first_name": response
                                                  .data!.userdetails!.firstName,
                                              "last_name": response
                                                  .data!.userdetails!.firstName,
                                              "photo_url": response.data!
                                                  .userdetails!.profileImages,
                                              "user_id": response
                                                  .data!.userdetails!.userId
                                            });
                                          } else {
                                            _switchTenantOrOwner(
                                                false, false, {});
                                          }
                                        },
                                        icon: const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                        ),
                                        color: Colors.green,
                                        singleBtn: true);
                                  });
                            }
                            setState(() {
                              isGLoading = false;
                            });
                            Logger().d("googleResponse==>${response}");
                          },
                          child: const SizedBox(
                            height: 36,
                            child: Center(
                              child: Image(
                                image:
                                    AssetImage("assets/icons/google_icon.png"),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25.0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: RichText(
                              text: TextSpan(
                                text: 'By continuing, you agree to our ',
                                style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Terms and Conditions',
                                    style: GoogleFonts.nunito(
                                      fontSize: 13.0,
                                      color: AppColors.app_primary_color,
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        Get.to(
                                          const WebViewLoader(
                                            loadUrl:
                                                "https://insakal.com/chennaiPG/api/public/api/terms",
                                            isBottomMenu: false,
                                          ),
                                          transition: Transition.rightToLeft,
                                          // Choose from various transition options
                                          duration:
                                              const Duration(milliseconds: 500),
                                        );
                                      },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 30,
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: width * 0.26,
              bottom: 55,
              child: InkWell(
                onTap: () async {
                  if (checkVaildLoginId(widget.textEditingController.text)) {
                    KeyboardUtil.hideKeyboard(context);
                    await widget.onLogin();
                  } else {
                    if (widget.textEditingController.text.isEmpty) {
                      SnackBarUtils.showErrorSnackBar(
                          context, "Please enter the phone no");
                    } else {
                      SnackBarUtils.showErrorSnackBar(
                          context, 'Invalid Phone number');
                    }
                  }
                },
                child: Card(
                  elevation: 10.0,
                  child: Container(
                    height: 53,
                    width: 130,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    decoration: BoxDecoration(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(8)),
                        color: AppColors.app_primary_color,
                        border: Border.all(
                            color: AppColors.app_primary_color, width: 2.0),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 1)
                        ]),
                    child: Center(
                      child: ref.watch(appConfigProvider).loginLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            )
                          : Text('Continue',
                              style: GoogleFonts.nunito(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              )),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: width * 0.4,
              child: InkWell(
                onTap: () {
                  Get.to(
                    const NewDashBoard(
                      isOwner: false,
                      isTenant: false,
                      isRegistered: false,
                    ),
                    transition: Transition.rightToLeft,
                    duration: const Duration(milliseconds: 500),
                  );
                },
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text("Skip",
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0XFFA9A9A9),
                          decoration: TextDecoration.underline,
                          // height: 1.7,
                        )),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _switchTenantOrOwner(
      bool isRegister, bool isGoogleSignin, Map<String, dynamic>? response) {
    showDialog(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          return SwitchTo(
            isRegister: isRegister,
            isGoogleSignin: isGoogleSignin,
            userData: response,
          );
        });
  }
}

bool isEmail(String input) {
  final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
  return emailRegex.hasMatch(input);
}

bool isPhoneNumber(String input) {
  final phoneRegex = RegExp(r'^\+?[0-9]{10,15}$');
  return phoneRegex.hasMatch(input);
}

bool checkVaildLoginId(String input) {
  if (isEmail(input)) {
    return true;
  } else if (isPhoneNumber(input)) {
    return true;
  } else {
    return false;
  }
}
