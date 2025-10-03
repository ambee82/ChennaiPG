import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/keyboardUtils.dart';
import 'package:who_we/utils/validators.dart';
import 'package:who_we/utils/webviewUtils.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/viewmodal/register_view_modal.dart';
import 'package:who_we/widgets/custom_image.dart';
import 'package:who_we/widgets/gifController.dart';

// ignore: must_be_immutable
class RegisterForm extends StatefulWidget {
  TextEditingController nameController;
  TextEditingController secNameController;
  TextEditingController dobController;
  TextEditingController emailController;
  TextEditingController pincodeController;
  final TextEditingController phController;
  final Function(bool) onchanged;

  final Function(int) selectedID;

  final VoidCallback onLoginTab;
  final onRegister;
  final String termsUrl;
  final bool isSwitched;
  final Function(bool) onChanged;

  RegisterForm(
      {super.key,
      required this.nameController,
      required this.onLoginTab,
      required this.secNameController,
      required this.dobController,
      required this.emailController,
      required this.pincodeController,
      required this.phController,
      required this.onRegister,
      required this.onchanged,
      required this.selectedID,
      required this.termsUrl,
      required this.isSwitched,
      required this.onChanged});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm>
    with WidgetsBindingObserver {
  bool? agreeNote = false;
  int _selectedID = 0;
  bool _isKeyboardOpen = false;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    final viewInsets = WidgetsBinding.instance.window.viewInsets.bottom;
    setState(() {
      _isKeyboardOpen = viewInsets > 0;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Builder(builder: (context) {
      var height = MediaQuery.of(context).size.height;
      var width = MediaQuery.of(context).size.width;
      var registerModal =
          Provider.of<RegisterViewModel>(context, listen: false);
      return SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          child: Container(
            width: width * 0.9,
            height: height * 0.82,
            //height: 120,
            // color: Colors.amber,
            child: Stack(
              children: [
                Card(
                  elevation: 10.0,
                  child: Container(
                    width: width * 0.9,
                    height: height * 0.78,
                    decoration: BoxDecoration(
                      //color: Color(0XFFE9EEFF),
                      gradient: const LinearGradient(
                          colors: [Colors.white, Color(0XFFE9EEFF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(8),
                      border:
                          Border.all(color: const Color(0XFF91A9FF), width: 2),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            height: 10,
                          ),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomImage(),
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                InkWell(
                                  onTap: () {
                                    widget.onLoginTab();
                                  },
                                  child: Container(
                                    // height: height  * 0.06,
                                    width: width * 0.3,
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 6),

                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: AppColors
                                              .secondary_color, //AppColors.secondary_color
                                        )),
                                    child: Center(
                                      child: Text("Login",
                                          //textAlign: TextAlign.center,
                                          style: GoogleFonts.nunito(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w400,
                                            color: AppColors.secondary_color,
                                          )),
                                    ),
                                  ),
                                ),
                                Container(
                                  // height: height  * 0.06,
                                  width: width * 0.3,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),

                                  decoration: BoxDecoration(
                                      color: AppColors
                                          .secondary_color, //AppColors.secondary_color
                                      borderRadius: BorderRadius.circular(4)),
                                  child: Center(
                                    child: Text(
                                      "Sign up",
                                      style: AppTextStyles.loginTitle,
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.only(left: 20, top: 20),
                            child: Text("Complete your details to get started",
                                style: GoogleFonts.nunito(
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black54,
                                )),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 20),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  Text(
                                    "First Name",
                                    style: AppTextStyles.inputForm,
                                  ),
                                  Text(
                                    '*',
                                    style: GoogleFonts.nunito(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.red.withOpacity(0.6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: MyNewTextField(
                              isMobile: false,
                              placeholder: "Enter here...",
                              doNotAllowSpecialChars: true,
                              textEditingController: widget.nameController,
                              // validator: (value) {
                              //   if (value == null || value.isEmpty) {
                              //     return 'Name is required';
                              //   }
                              //   return null;
                              // },
                              texttype: TextInputType.name,
                              showSurfix: false,
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 20),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  Text(
                                    "Last Name",
                                    style: AppTextStyles.inputForm,
                                  ),
                                  Text(
                                    '*',
                                    style: GoogleFonts.nunito(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.red.withOpacity(0.6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: MyNewTextField(
                              isMobile: false,
                              placeholder: "Enter here...",
                              doNotAllowSpecialChars: true,
                              // validator: (value) {
                              //   if (value == null || value.isEmpty) {
                              //     return 'Name is required';
                              //   }
                              //   return null;
                              // },
                              textEditingController: widget.secNameController,
                              texttype: TextInputType.name,
                              showSurfix: false,
                            ),
                          ),
                          // SizedBox(
                          //   height: 10,
                          // ),
                          // Padding(
                          //   padding: const EdgeInsets.only(left: 20),
                          //   child: Align(
                          //     alignment: Alignment.centerLeft,
                          //     child: Row(
                          //       children: [
                          //         Text(
                          //           "Date of Birth",
                          //           style: AppTextStyles.inputForm,
                          //         ),
                          //         Text(
                          //           '*',
                          //           style: GoogleFonts.nunito(
                          //             fontSize: 18,
                          //             fontWeight: FontWeight.w600,
                          //             color: Colors.red.withOpacity(0.6),
                          //           ),
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                          // SizedBox(
                          //   height: 5,
                          // ),
                          // Padding(
                          //   padding: const EdgeInsets.symmetric(horizontal: 20),
                          //   child: MyNewTextField(
                          //     isMobile: false,
                          //     placeholder: "",
                          //     validator: Validators.birthDateValidatorSignup,
                          //     textEditingController: widget.dobController,
                          //     texttype: TextInputType.datetime,
                          //     showSurfix: true,
                          //     readOnly: true,
                          //   ),
                          // ),
                          const SizedBox(
                            height: 10,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 20),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  Text(
                                    "Phone Number",
                                    style: AppTextStyles.inputForm,
                                  ),
                                  Text('*',
                                      style: GoogleFonts.nunito(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.red.withOpacity(0.6))),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),

                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 5),
                            child: SizedBox(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(
                                            width: 70,
                                            height: 48,
                                            decoration: BoxDecoration(
                                              color:
                                                  // const Color(
                                                  //         0xffD9D9D9)
                                                  //     .withOpacity(0.4),
                                                  Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(7),
                                              border: Border.all(
                                                  color:
                                                      const Color(0xffC7D5FF),
                                                  width: 1.0),
                                            ),
                                          ),
                                          const Text(
                                            '+91',
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    width: 4,
                                  ),
                                  Expanded(
                                    // Use Expanded to fill the remaining space
                                    child: MyNewTextField(
                                      isMobile: true,
                                      placeholder: "Enter here...",
                                      textEditingController:
                                          widget.phController,
                                      validator: Validators.phoneValidator,
                                      maxLength: 10,
                                      texttype: Platform.isIOS
                                          ? const TextInputType
                                              .numberWithOptions(
                                              signed: true,
                                            )
                                          : TextInputType.number,
                                      showSurfix: false,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // SizedBox(
                          //   height: 10,
                          // ),
                          // Padding(
                          //   padding: const EdgeInsets.only(left: 20),
                          //   child: Align(
                          //     alignment: Alignment.centerLeft,
                          //     child: Row(
                          //       children: [
                          //         Text(
                          //           "Email ID",
                          //           style: AppTextStyles.inputForm,
                          //         ),
                          //         Text(
                          //           '*',
                          //           style: GoogleFonts.nunito(
                          //             fontSize: 18,
                          //             fontWeight: FontWeight.w600,
                          //             color: Colors.red.withOpacity(0.6),
                          //           ),
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                          // SizedBox(
                          //   height: 5,
                          // ),
                          // Padding(
                          //   padding: const EdgeInsets.symmetric(horizontal: 20),
                          //   child: MyNewTextField(
                          //     isMobile: false,
                          //     placeholder: "",
                          //     validator: Validators.emailValidator,
                          //     textEditingController: widget.emailController,
                          //     texttype: TextInputType.emailAddress,
                          //     showSurfix: false,
                          //     doNotAllowSpecialChars: true,
                          //   ),
                          // ),
                          // SizedBox(
                          //   height: 10,
                          // ),
                          // Padding(
                          //   padding: const EdgeInsets.only(left: 20),
                          //   child: Align(
                          //     alignment: Alignment.centerLeft,
                          //     child: Row(
                          //       children: [
                          //         Text(
                          //           "Pincode",
                          //           style: AppTextStyles.inputForm,
                          //         ),
                          //         Text('*',
                          //             style: GoogleFonts.nunito(
                          //                 fontSize: 18,
                          //                 fontWeight: FontWeight.w600,
                          //                 color: Colors.red.withOpacity(0.6))),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                          // SizedBox(
                          //   height: 5,
                          // ),
                          // Padding(
                          //   padding: const EdgeInsets.symmetric(horizontal: 20),
                          //   child: MyNewTextField(
                          //     isMobile: true,
                          //     placeholder: "",
                          //     validator: Validators.pincodeValidator,
                          //     textEditingController: widget.pincodeController,
                          //     maxLength: 6,
                          //     texttype: TextInputType.number,
                          //     showSurfix: false,
                          //   ),
                          // ),
                          //   const SizedBox(height: 5),
                          // ///
                          // Padding(
                          //   padding: const EdgeInsets.symmetric(horizontal: 15),
                          //   child: Row(
                          //     crossAxisAlignment: CrossAxisAlignment.center,
                          //     children: [
                          //       Container(
                          //        // color: Colors.black,
                          //         width: 24,
                          //          height: 28,
                          //         child: Checkbox(
                          //           activeColor: AppColors.secondary_color,
                          //           side: WidgetStateBorderSide.resolveWith(
                          //             (Set<WidgetState> states) {
                          //               if (states
                          //                   .contains(WidgetState.selected)) {
                          //                 return BorderSide(
                          //                     color: AppColors.secondary_color);
                          //               }
                          //               return BorderSide(
                          //                   width: 1.5,
                          //                   color:
                          //                       Colors.grey.withOpacity(0.8));
                          //             },
                          //           ),
                          //           value: agreeNote,
                          //           onChanged: (value) {
                          //             setState(() {
                          //               agreeNote = value;
                          //               widget.onchanged(value!);
                          //             });
                          //           },
                          //         ),
                          //       ),
                          //       SizedBox(
                          //         width: 4,
                          //       ),
                          //       SizedBox(
                          //         width:
                          //             MediaQuery.of(context).size.width * 0.7,
                          //         child: Text(
                          //           'I agree to share my ID for profile verification',
                          //           overflow: TextOverflow.clip,
                          //           style: GoogleFonts.nunito(
                          //             fontSize: 12,
                          //             fontWeight: FontWeight.w500,
                          //             color: Colors.black,
                          //           ),
                          //         ),
                          //       ),
                          //     ],
                          //   ),
                          // ),
                          // agreeNote!
                          //     ? Padding(
                          //         padding: const EdgeInsets.symmetric(
                          //             horizontal: 22),
                          //         child: Visibility(
                          //           visible: agreeNote!,
                          //           child: Align(
                          //             alignment: Alignment.topLeft,
                          //             child: Row(
                          //               children: [
                          //                 Text(
                          //                   'Select ID Proof',
                          //                   style: AppTextStyles.inputForm,
                          //                 ),
                          //                 Text(
                          //                   '*',
                          //                   style: GoogleFonts.nunito(
                          //                     fontSize: 18,
                          //                     fontWeight: FontWeight.w600,
                          //                     color:
                          //                         Colors.red.withOpacity(0.6),
                          //                   ),
                          //                 ),
                          //               ],
                          //             ),
                          //           ),
                          //         ),
                          //       )
                          //     : SizedBox.shrink(),
                          // // SizedBox(width: 5,),
                          // agreeNote!
                          //     ? Visibility(
                          //         visible: agreeNote!,
                          //         child: const SizedBox(height: 12),
                          //       )
                          //     : SizedBox.shrink(),
                          // agreeNote!
                          //     ? Padding(
                          //         padding: const EdgeInsets.symmetric(
                          //             horizontal: 22),
                          //         child: Visibility(
                          //           visible: agreeNote!,
                          // child: GovernmentIdDropdown(
                          //   onSelectionChanged: (int id) {
                          //     setState(() {
                          //       widget.selectedID(id);
                          //       _selectedID = id;
                          //     });
                          //   },
                          // ),
                          //         ),
                          //       )
                          //     : SizedBox.shrink(),

                          const SizedBox(height: 8),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 15.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: <Widget>[
                                Container(
                                  width: 24,
                                  height: 24,
                                  child: Checkbox(
                                    focusColor: Colors.amber,
                                    activeColor: AppColors.secondary_color,
                                    side: WidgetStateBorderSide.resolveWith(
                                      (Set<WidgetState> states) {
                                        if (states
                                            .contains(WidgetState.selected)) {
                                          return const BorderSide(
                                              color: AppColors.secondary_color);
                                        }
                                        return BorderSide(
                                            width: 1.5,
                                            color:
                                                Colors.grey.withOpacity(0.8));
                                      },
                                    ),
                                    value: widget.isSwitched,
                                    onChanged: (value) {
                                      widget.onChanged(value!);
                                    },
                                  ),
                                ),
                                const SizedBox(
                                  width: 4,
                                ),
                                Text(
                                  'Get updates on ',
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                                const Icon(FontAwesomeIcons.whatsapp,
                                    color: Colors.green),
                                Text(
                                  ' WhatsApp',
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 5),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 18.0),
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
                                        color: const Color(0XFF3659D7),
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
                                            duration: const Duration(
                                                milliseconds: 500),
                                          );
                                        },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // SizedBox(height: 10),
                          //  SizedBox(
                          //   height: _isKeyboardOpen
                          //       ? MediaQuery.sizeOf(context).height * 0.29
                          //       : MediaQuery.sizeOf(context).height * 0.09,
                          // ),
                          SvgPicture.asset('assets/login_bg1.svg'),
                          //SizedBox(height: 10),
                          SizedBox(
                            height: _isKeyboardOpen
                                ? MediaQuery.sizeOf(context).height * 0.29
                                : MediaQuery.sizeOf(context).height * 0.0,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Image.asset(name)
                Align(
                  alignment: Alignment.bottomCenter,
                  // bottom: 0,
                  // left: width * 0.31,
                  child: InkWell(
                    onTap: () async {
                      setState(() {
                        _isLoading = true;
                      });
                      KeyboardUtil.hideKeyboard(context);
                      await widget.onRegister();

                      setState(() {
                        _isLoading = false;
                      });
                    },
                    child: Card(
                      elevation: 10.0,
                      child: Container(
                        height: 53,
                        width: 130,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 0),
                        decoration: BoxDecoration(
                            borderRadius:
                                const BorderRadius.all(Radius.circular(8)),
                            color: const Color(0XFFFF9E14),
                            border: Border.all(
                                color: const Color(0XFFFF9E14), width: 2.0),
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
              ],
            ),
          ),
        ),
      );
    });
  }
}

class GetUpdatesRow extends StatefulWidget {
  @override
  _GetUpdatesRowState createState() => _GetUpdatesRowState();
}

class _GetUpdatesRowState extends State<GetUpdatesRow> {
  bool isSwitched = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        const Text('Get updates on '),
        const Icon(FontAwesomeIcons.whatsapp, color: Colors.green),
        const Text(' WhatsApp'),
        // SizedBox(width: 5), // Add some spacing between text and switch
        Transform.scale(
          scale: 0.6,
          child: Switch(
            activeColor: AppColors.secondary_color,
            value: isSwitched,
            onChanged: (value) {
              setState(() {
                isSwitched = value;
              });
            },
          ),
        ),
      ],
    );
  }
}
