import 'dart:io';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/keyboardUtils.dart';
import 'package:who_we/utils/validators.dart';
import 'package:who_we/utils/webviewUtils.dart';
import 'package:who_we/view/bottom_modals/register_modal.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/viewmodal/register_view_modal.dart';
import 'package:who_we/widgets/loginGifController.dart';

import '../../utils/custom_country_codes.dart';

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
        child: Container(
          width: width * 0.9,
          height: height * 0.82,
          child: Stack(
            children: [
              Card(
                elevation: 10.0,
                child: Container(
                  width: width * 0.9,
                  height: height * 0.78,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 10,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            LogoGifS(),
                          ],
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                onTap: () {
                                  widget.onLoginTab();
                                },
                                child: Container(
                                  // height: height  * 0.06,
                                  width: width * 0.35,
                                  padding: EdgeInsets.symmetric(vertical: 6),

                                  decoration: BoxDecoration(
                                    color: Color(0xFFD9D9D9).withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Center(
                                    child: Text(
                                      "Login",
                                      style: AppTextStyles.signTitle,
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                // height: height  * 0.06,
                                width: width * 0.35,
                                padding: EdgeInsets.symmetric(vertical: 6),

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
                            padding: const EdgeInsets.only(left: 20,top: 20),
                            child: Text(
                                    "Complete your details to get started",
                                   style: AppTextStyles.inputForm,
                                  ),
                          ),
                        SizedBox(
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
                        SizedBox(
                          height: 5,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: MyNewTextField(
                            isMobile: false,
                            placeholder: "",
                            doNotAllowSpecialChars: true,
                            textEditingController: widget.nameController,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Name is required';
                              }
                              return null;
                            },
                            texttype: TextInputType.name,
                            showSurfix: false,
                          ),
                        ),
                        SizedBox(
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
                        SizedBox(
                          height: 5,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: MyNewTextField(
                            isMobile: false,
                            placeholder: "",
                            doNotAllowSpecialChars: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Name is required';
                              }
                              return null;
                            },
                            textEditingController: widget.secNameController,
                            texttype: TextInputType.name,
                            showSurfix: false,
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 20),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Text(
                                  "Date of Birth",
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
                        SizedBox(
                          height: 5,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: MyNewTextField(
                            isMobile: false,
                            placeholder: "",
                            validator: Validators.birthDateValidatorSignup,
                            textEditingController: widget.dobController,
                            texttype: TextInputType.datetime,
                            showSurfix: true,
                            readOnly: true,
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 20),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Text(
                                  "Phone No",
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
                        SizedBox(
                          height: 5,
                        ),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: SizedBox(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Container(
                                    //   width:
                                    //       70, // Ensure the Container has a width
                                    //   height:
                                    //       46, // Make the height same as the parent SizedBox
                                    //   decoration: BoxDecoration(
                                    //     color: AppColors.textfield_color
                                    //         .withOpacity(0.4),
                                    //     borderRadius: BorderRadius.circular(12),
                                    //   ),
                                    // ),
                                    // CountryCodePicker(
                                    //   onChanged: print,
                                    //   countryList: country_codes,
                                    //   initialSelection:
                                    //       'IN', // Changed to 'IN' for India
                                    //   favorite: [
                                    //     '+91'
                                    //   ], // Added '+91' for India as favorite
                                    //   showCountryOnly: false,
                                    //   showOnlyCountryWhenClosed: false,
                                    //   alignLeft: false,
                                    //   showFlag: false,
                                    //   padding: EdgeInsets.all(
                                    //       0), // Add padding if needed
                                    //   textStyle: TextStyle(
                                    //       color: Colors
                                    //           .black), // Adjust text style if needed
                                    // ),
                                           Stack(
                                                  alignment: Alignment.center,
                                                  children: [
                                                    Container(
                                                      width: 70,
                                                      height: 48,
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                                0xffD9D9D9)
                                                            .withOpacity(0.4),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                      ),
                                                    ),
                                                    Text(
                                                      '+91',
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                  ],
                                ),
                                SizedBox(
                                  width: 4,
                                ),
                                Expanded(
                                  // Use Expanded to fill the remaining space
                                  child: MyNewTextField(
                                    isMobile: true,
                                    placeholder: "",
                                    textEditingController: widget.phController,
                                    validator: Validators.phoneValidator,
                                    maxLength: 10,
                                    texttype: Platform.isIOS
                                        ? TextInputType.numberWithOptions(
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
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 20),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Text(
                                  "Email ID",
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
                        SizedBox(
                          height: 5,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: MyNewTextField(
                            isMobile: false,
                            placeholder: "",
                            validator: Validators.emailValidator,
                            textEditingController: widget.emailController,
                            texttype: TextInputType.emailAddress,
                            showSurfix: false,
                            doNotAllowSpecialChars: true,
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 20),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Text(
                                  "Pincode",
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
                        SizedBox(
                          height: 5,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: MyNewTextField(
                            isMobile: true,
                            placeholder: "",
                            validator: Validators.pincodeValidator,
                            textEditingController: widget.pincodeController,
                            maxLength: 6,
                            texttype: TextInputType.number,
                            showSurfix: false,
                          ),
                        ),

                        ///
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 24,
                                child: Transform.scale(
                                  scale: 0.75,
                                  child: Checkbox(
                                    activeColor: AppColors.secondary_color,
                                    side: WidgetStateBorderSide.resolveWith(
                                      (Set<WidgetState> states) {
                                        if (states
                                            .contains(WidgetState.selected)) {
                                          return BorderSide(
                                              color: AppColors.secondary_color);
                                        }
                                        return BorderSide(
                                            width: 1.5,
                                            color:
                                                Colors.grey.withOpacity(0.8));
                                      },
                                    ),
                                    value: agreeNote,
                                    onChanged: (value) {
                                      setState(() {
                                        agreeNote = value;
                                        widget.onchanged(value!);
                                      });
                                    },
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 4,
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.65,
                                  child: Text(
                                    'I agree to share my ID for my profile verification',
                                    overflow: TextOverflow.clip,
                                   style: AppTextStyles.loginWith,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          child: Visibility(
                            visible: agreeNote!,
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: Row(
                                children: [
                                  Text('ID proof',
                                      style: AppTextStyles.inputForm,),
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
                        ),
                        // SizedBox(width: 5,),
                        Visibility(
                          visible: agreeNote!,
                          child: const SizedBox(height: 12),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          child: Visibility(
                            visible: agreeNote!,
                            child: GovernmentIdDropdown(
                              onSelectionChanged: (int id) {
                                setState(() {
                                  widget.selectedID(id);
                                  _selectedID = id;
                                });
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25.0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: RichText(
                              text: TextSpan(
                                text: 'By continuing, you agree to our ',
                               style: AppTextStyles.loginWith,
                                children: [
                                  TextSpan(
                                    text: 'Terms and Conditions',
                                   style:AppTextStyles.remberMeText,
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        // Navigator.pop(context);
                                        // _registerBottomModal(context);
                                        Get.to(
                                          WebViewLoader(
                                            loadUrl: "${widget.termsUrl}",
                                            isBottomMenu: false,
                                          ),
                                          transition: Transition
                                              .rightToLeft, // Choose from various transition options
                                          duration: Duration(milliseconds: 500),
                                        );
                                        // Navigator.push(
                                        //   context,
                                        //   MaterialPageRoute(
                                        //     builder: (context) => WebViewLoader(
                                        //       loadUrl: "${widget.termsUrl}",
                                        //       isBottomMenu: false,
                                        //     ),
                                        //   ),
                                        // );
                                      },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25.0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: <Widget>[
                                Text(
                                  'Get updates on ',
                                  style:AppTextStyles.loginWith,
                                ),
                                Icon(FontAwesomeIcons.whatsapp,
                                    color: Colors.green),
                                Text(
                                  ' WhatsApp',
                                 style:AppTextStyles.loginWith,
                                ),
                                // SizedBox(width: 5), // Add some spacing between text and switch
                                Transform.scale(
                                  scale: 0.6,
                                  child: Switch(
                                    activeColor: AppColors.primary_color,
                                    value: widget.isSwitched,
                                    onChanged: widget.onChanged,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: _isKeyboardOpen
                              ? MediaQuery.sizeOf(context).height * 0.29
                              : MediaQuery.sizeOf(context).height * 0.09,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: width * 0.36,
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
                      decoration: BoxDecoration(
                        color: AppColors.primary_color,
                        border: Border.all(
                            strokeAlign: BorderSide.strokeAlignOutside,
                            color: Colors.white,
                            width: 8),
                        borderRadius: BorderRadius.circular(80),
                      ),
                      width: 60,
                      height: 60,
                      child: _isLoading
                          ? CircularProgressIndicator()
                          : Icon(Icons.arrow_forward),
                    ),
                  ),
                ),
              ),
            ],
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
        Text('Get updates on '),
        Icon(FontAwesomeIcons.whatsapp, color: Colors.green),
        Text(' WhatsApp'),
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
