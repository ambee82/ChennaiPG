import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:google_sign_in/google_sign_in.dart';
import 'package:logger/logger.dart';
//
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/googleModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/custom_dialog_box.dart';
import 'package:who_we/utils/keyboardUtils.dart';
import 'package:who_we/utils/webviewUtils.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/viewmodal/login_view_modal.dart';
import 'package:who_we/widgets/gifController.dart';
import 'package:who_we/widgets/loginGifController.dart';

import '../../utils/updatedToastUtils.dart';
import '../bottom_modals/switchTenantorOwner.dart';
import 'package:google_sign_in/google_sign_in.dart';

const List<String> scopes = <String>[
  'email',
  'https://www.googleapis.com/auth/contacts.readonly',
];

// ignore: must_be_immutable
class LoginForm extends StatefulWidget {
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
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    // clientId: "370743326679-0i8t7v9trofsvd7vji44lpl04frcg35r.apps.googleusercontent.com",
    scopes: <String>[
      'email',
      'https://www.googleapis.com/auth/contacts.readonly',
    ],
  );

  String? validatePhoneNumber(String? value) {
    // Define the regular expression for phone number validation
    final phoneRegExp = RegExp(r'^\+?1?\d{9,15}$');
    if (value == null || value.isEmpty) {
      return 'Please enter a phone number';
    } else if (!phoneRegExp.hasMatch(value)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  bool isChecked = false;
  bool _isLoading = false;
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
        return null; // User canceled the sign-in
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
      // Show user-friendly error message
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to sign in with Google: ${e.toString()}')));
      return null;
    }
  }

  // Future<User?> _signInWithGoogle() async {
  //   setState(() {
  //     isGLoading = true;
  //   });
  //   try {
  //     final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
  //     final GoogleSignInAuthentication googleAuth =
  //         await googleUser!.authentication;

  //     final AuthCredential credential = GoogleAuthProvider.credential(
  //       accessToken: googleAuth.accessToken,
  //       idToken: googleAuth.idToken,
  //     );

  //     final UserCredential userCredential =
  //         await _auth.signInWithCredential(credential);
  //     final User? user = userCredential.user;

  //     if (user != null) {
  //       print('Successfully signed in with Google: ${user.uid}');

  //       String? token = await user.getIdToken();
  //       print('Firebase User Token: $token');

  //       SharedPreferences prefs = await SharedPreferences.getInstance();

  //       // await prefs.setString('user_details', jsonEncode(user));

  //       // await prefs.setBool('isLoggedIn', true);

  //       await prefs.setBool('signedin_with_google', true);

  //       // Save the token securely
  //       await prefs.setString('user_token', token!);

  //       print("google token $token");

  //       // showModalBottomSheet(
  //       //     isDismissible: false,
  //       //     enableDrag: false,
  //       //     context: context,
  //       //     backgroundColor: Colors.transparent,
  //       //     builder: (context) {
  //       //       return CustomDialogBox(
  //       //           title1: 'Logged in',
  //       //           title2: 'successfully !',
  //       //           subtitle: 'subtitle',
  //       //           btnName: 'Ok',
  //       //           onTap: () {
  //       //             Navigator.pop(context);
  //       //             _switchTenantOrOwner(false);
  //       //           },
  //       //           icon: Icon(
  //       //             Icons.check,
  //       //             color: Colors.white,
  //       //           ),
  //       //           color: Colors.green,
  //       //           singleBtn: true);
  //       //     });
  //     }
  //     return user;
  //   } catch (e) {
  //     print('Failed to sign in with Google: $e');

  //     // Get.snackbar('Error', 'Failed to sign in with Google: $e');
  //   }
  //   return null;
  // }

  void getData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    widget.textEditingController.text =
        await prefs.getString("rememberUserNo") ?? "";
    // setState(() {
    //   if (widget.textEditingController.text.isNotEmpty) {
    //     print("getting string===>${widget.textEditingController.text}");
    //     isChecked = true;
    //   } else {
    //     isChecked = false;
    //   }
    // });
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    var loginModal = Provider.of<LoginViewModel>(context, listen: false);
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
                  gradient: LinearGradient(
                      colors: [Colors.white, Color(0XFFE9EEFF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(12),
                  border: Border(
                    top: BorderSide(color: Color(0XFF91A9FF), width: 2),
                    right: BorderSide(color: Color(0XFF91A9FF), width: 1.5),
                    left: BorderSide(color: Color(0XFF91A9FF), width: 1.5),
                  ),
                ),
                child: Stack(
                  children: [
                      Positioned(
                        bottom: 0,
                        child: SvgPicture.asset('assets/login_bg1.svg')),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 10,
                        ),
                        LogoGif(),
                        SizedBox(
                          height: 20,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Container(
                                // height: height  * 0.06,
                                width: width * 0.3,
                                padding: EdgeInsets.symmetric(vertical: 6),

                                decoration: BoxDecoration(
                                    color: AppColors.secondary_color,
                                    borderRadius: BorderRadius.circular(4)),
                                child: Center(
                                  child: Text(
                                    "Login",
                                    style: AppTextStyles.loginTitle,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  widget.onRegisterTab();
                                },
                                child: Container(
                                  // height: height  * 0.06,
                                  width: width * 0.3,
                                  padding: EdgeInsets.symmetric(vertical: 6),

                                  decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: AppColors.secondary_color,
                                      )),
                                  child: Center(
                                    child: Text("Sign up",
                                        style: GoogleFonts.nunito(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.secondary_color,
                                        )),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 15,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 20),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Enter Phone Number / Email ID",
                              style: AppTextStyles.inputForm,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 15,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: MyNewTextField(
                            isMobile: false,
                            placeholder: "Enter here...",
                            textEditingController: widget.textEditingController,
                            doNotAllowSpecialChars: false,
                            // validator: Validators.phoneValidator,
                            // maxLength: 10,
                            texttype: TextInputType.emailAddress,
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
                                // checkColor: Colors.white,
                                activeColor: AppColors.secondary_color,
                                side: WidgetStateBorderSide.resolveWith(
                                  (Set<WidgetState> states) {
                                    if (states.contains(WidgetState.selected)) {
                                      return BorderSide(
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
                              SizedBox(width: 0),
                              Text(
                                "Remember me",
                                style: AppTextStyles.remberMeText,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 2,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: Divider(),
                        ),
                        SizedBox(
                          height: 10,
                        ),

                        // SizedBox(
                        //   height: 15,
                        // ),
                        Text("Login with", style: AppTextStyles.loginWith),
                        SizedBox(
                          height: 10,
                        ),
                        GestureDetector(
                          onTap: () async {
                            var googleResponse = await _signInWithGoogle();
                            var response = await WebService.googleSignin(
                                displayName: googleResponse!.displayName!,
                                email: googleResponse.email!,
                                photoUrl: googleResponse.photoURL!);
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
                                        title1: response is GoogleUserModal
                                            ? "Registered"
                                            : 'Logged In',
                                        title2: 'successfully !',
                                        subtitle: 'subtitle',
                                        btnName: 'Ok',
                                        onTap: () {
                                          // if(response.data.userdetails.)
                                          Navigator.pop(context);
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
                                        icon: Icon(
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
                        SizedBox(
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
                                      color: Color(0XFF3659D7),
                                      decoration: TextDecoration.underline,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        Get.to(
                                          WebViewLoader(
                                            loadUrl: "${widget.termsUrl}",
                                            isBottomMenu: false,
                                          ),
                                          transition: Transition
                                              .rightToLeft, // Choose from various transition options
                                          duration: Duration(milliseconds: 500),
                                        );
                                      },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        SizedBox(
                          height: 30,
                        )
                      ],
                    ),
                  
                  ],
                ),
              ),
            ),
            Positioned(
              // bottom: 0,
              left: width * 0.26,
              bottom: 55,
              child: InkWell(
                onTap: () async {
                  if (checkVaildLoginId(widget.textEditingController.text)) {
                    KeyboardUtil.hideKeyboard(context);
                    setState(() {
                      _isLoading = true;
                    });
                    await widget.onLogin();
                    setState(() {
                      _isLoading = false;
                    });
                  } else {
                    if (widget.textEditingController.text.isEmpty) {
                      SnackBarUtils.showErrorSnackBar(
                          context, "Please enter the phone no / email ID");
                    } else {
                      SnackBarUtils.showErrorSnackBar(
                          context, 'Invalid Phone number or Email ID');
                    }
                  }
                },
                child: Card(
                  elevation: 10.0,
                  child: Container(
                    height: 53,
                    width: 130,
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    decoration: BoxDecoration(
                        borderRadius:
                            const BorderRadius.all(Radius.circular(8)),
                        color: const Color(0XFFFF9E14),
                        border:
                            Border.all(color: Color(0XFFFF9E14), width: 2.0),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 1)
                        ]),
                    child: Center(
                      child: Text('Continue',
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
              left: width * 0.3,
              child: InkWell(
                onTap: () {
                  Get.to(
                    NewDashBoard(
                      isOwner: false,
                      isTenant: false,
                      isRegistered: false,
                    ),
                    transition: Transition
                        .rightToLeft, // Choose from various transition options
                    duration: Duration(milliseconds: 500),
                  );
                },
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text("Skip for now",
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0XFFA9A9A9),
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
