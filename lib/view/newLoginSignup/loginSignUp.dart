import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart' as provider;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/config/app_config_state.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/controllers/UserController.dart';
import 'package:who_we/utils/keyboardActionUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newLoginSignup/loginForm.dart';
import 'package:who_we/view/newLoginSignup/otpSubmit.dart';
import 'package:who_we/view/newLoginSignup/registerForm.dart';
import 'package:who_we/viewmodal/login_view_modal.dart';
import 'package:who_we/viewmodal/register_view_modal.dart';import 'package:who_we/utils/no_leading_space_formatter.dart';

class LoginSignup extends ConsumerStatefulWidget {
  const LoginSignup({super.key, this.onBackPressed});

  final Function? onBackPressed;

  @override
  ConsumerState<LoginSignup> createState() => _LoginSignupState();
}

class _LoginSignupState extends ConsumerState<LoginSignup> {
  bool buttonStatus = true;
  TextEditingController _pHcontroller = TextEditingController();
  TextEditingController _controllerFirstName = TextEditingController();
  TextEditingController _controllerLastName = TextEditingController();
  TextEditingController _controllerDOB = TextEditingController();
  TextEditingController _controllerMobile = TextEditingController();
  TextEditingController _controllerEmail = TextEditingController();
  TextEditingController _controllerPincode = TextEditingController();
  bool _agreeNote = false;
  int _selectedId = 0;
  String _termsURL = "";
  bool isSwitched = false;
  bool isUpdated = false;

  @override
  void initState() {
    super.initState();
    _fetchAppconfig();
  }

  void _fetchAppconfig() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _termsURL =
          prefs.getString("TermsAndConditions")! ?? ""; //TermsAndConditions
    });
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.of(context).size.height;
    var width = MediaQuery.of(context).size.width;
    var loginModal = provider.Provider.of<LoginViewModel>(context, listen: false);
    var registerModal = provider.Provider.of<RegisterViewModel>(context, listen: false);
    return WillPopScope(
      onWillPop: () async {
        if (widget.onBackPressed != null) await widget.onBackPressed!();
        return true;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(top: height * 0.05),
              child: Center(
                child: LoginForm(
                  textEditingController: _pHcontroller,
                  onRegisterTab: () {},
                  onLogin: () {
                    _onLoginValidate(context, loginModal);
                  },
                  termsUrl: _termsURL,
                  isSwitched: isSwitched,
                ),
              ),
            )
          ],
        ),
      ),
    );
    // });
  }

  _onRegisterValidate(BuildContext context, RegisterViewModel viewModal) async {
    final firstNameIsValid = _controllerFirstName.text.isNotEmpty;
    final lastNameIsValid = _controllerLastName.text.isNotEmpty;
    //final dobIsValid = _controllerDOB.text.isNotEmpty;
    final mobileIsValid = _controllerMobile.text.isNotEmpty;
    String cleanedNumber = _controllerMobile.text.replaceAll(RegExp(r'\D'), '');
    // final emailIsValid = _controllerEmail.text.isNotEmpty;
    // final pincodeIsValid = _controllerPincode.text.isNotEmpty &&
    //     _controllerPincode.text.length == 6;

    // if (!firstNameIsValid &&
    //     !lastNameIsValid &&
    //     !dobIsValid &&
    //     !mobileIsValid &&
    //     !emailIsValid &&
    //     !pincodeIsValid) {
    //   setState(() {});
    //   SnackBarUtils.showErrorSnackBar(
    //       context, "Please fill in all required fields.");

    //   return;
    // }

    if (!firstNameIsValid) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter the first name.");

      return;
    } else if (!lastNameIsValid) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter the last name.");

      return;
    }
    // else if (!dobIsValid) {
    //   SnackBarUtils.showErrorSnackBar(context, "Please select the DOB.");
    //   return;
    // }
    // else if (Validators.birthDateValidatorSignup(_controllerDOB.text) !=
    //     null) {
    //   SnackBarUtils.showErrorSnackBar(context,
    //       "${Validators.birthDateValidatorSignup(_controllerDOB.text)}");
    //   return;
    // }
    else if (!mobileIsValid) {
      SnackBarUtils.showErrorSnackBar(
          context, "Please enter the mobile number.");

      return;
    } else if (cleanedNumber.length != 10) {
      SnackBarUtils.showErrorSnackBar(
          context, "Please enter a valid 10-digit mobile number");
      return;
    }

    // else if (!emailIsValid) {
    //   SnackBarUtils.showErrorSnackBar(context, "Please enter the email.");
    //   return;
    // } else if (!pincodeIsValid) {
    //   SnackBarUtils.showErrorSnackBar(context, "Please enter the pincode.");
    //   return;
    // } else if (!_agreeNote) {
    //   SnackBarUtils.showErrorSnackBar(
    //       context, "Please accept the checkbox to proceed");
    //   return;
    // }
    // else if (_selectedId == 0) {
    //   SnackBarUtils.showErrorSnackBar(context, "Please select the Id proof");
    //   return;
    // }
    else {
      await viewModal
          .register(
        _controllerFirstName.text,
        _controllerLastName.text,
        _controllerDOB.text,
        _controllerMobile.text,
        _controllerEmail.text,
        _controllerPincode.text,
        _selectedId,
        isUpdated,
        context,
      )
          .then((value) {
        // if (viewModal.registerResponse != null &&
        //     viewModal.registerResponse?.statuscode == 400) {
        //   SnackBarUtils.showErrorSnackBar(
        //       context, "Email or phone number may already exists.");
        // }
        if (viewModal.registerResponse != null &&
            viewModal.registerResponse?.statuscode == 200) {
          UserController userController = Get.find<UserController>();
          userController
              .setUserOtp(viewModal.registerResponse!.data!.otp!.toString());
          //   Provider.of<UserProvider>(context, listen: false)
          // .setUserOtp(viewModal.registerResponse!.data!.otp!.toString());
          Get.to(
            OtpInputScreen(
              userId: viewModal.registerResponse!.data!.userId!,
              otp: viewModal.registerResponse!.data!.otp!.toString(),
              isLogin: false,
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: const Duration(milliseconds: 500),
          );
          // Navigator.push(
          //     context,
          //     MaterialPageRoute(
          //         builder: (context) => OtpInputScreen(
          //               userId: viewModal.registerResponse!.data!.userId!,
          //               otp: viewModal.registerResponse!.data!.otp!.toString(),
          //               isLogin: false,
          //             )));
        } else if (viewModal.registerResponse?.statuscode == 204) {
          SnackBarUtils.showErrorSnackBar(
              context, viewModal.registerResponse!.message.toString());
        } else {
          SnackBarUtils.showErrorSnackBar(
              context, "Email or phone number may already exists.");
        }
      });
    }
  }

  // String cleanPhoneNumber(String input) {
  //   // Regular expression to match and remove everything except digits
  //   String cleanedNumber = input.replaceAll(RegExp(r'[^\d]'), '');
  //   // Remove the first two digits
  //   if (cleanedNumber.length > 2) {
  //     cleanedNumber = cleanedNumber.substring(2);
  //   }
  //   return cleanedNumber;
  // }

  _onLoginValidate(BuildContext context, LoginViewModel viewModal) async {
    if (_pHcontroller.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter the phone no");
    } else {
      try {
        ref.read(appConfigProvider.notifier).setLoginLoading(true);
        await viewModal.login(_pHcontroller.text, context);
        if (viewModal.loginResponse != null) {
          final response = viewModal.loginResponse!;
          if (response.statusCode == 200) {
            UserController userController = Get.find<UserController>();
            userController.setUserOtp(response.data.otp.toString());
            Get.to(
              OtpInputScreen(
                userId: response.data.userId,
                otp: response.data.otp.toString(),
                isLogin: true,
              ),
              transition: Transition.rightToLeft,
              duration: const Duration(milliseconds: 300),
            );
          }
        }
      } catch (e) {
        print(e);
      }finally{
        ref.read(appConfigProvider.notifier).setLoginLoading(false);
      }
    }
  }
}

// ignore: must_be_immutable
class MyNewTextField extends StatefulWidget {
  TextEditingController textEditingController;
  final bool isMobile;
  final String placeholder;
  final TextInputType texttype;
  Function(dynamic)? toChanged;
  final bool showSurfix;
  final int? maxLength;
  final String? Function(String?)? validator;
  final bool? readOnly;
  final bool? showFuture;
  final bool? showPast;
  final bool? doNotAllowSpecialChars;
  final FocusNode? focusNode;
  final Color? fillcolor;
  final double? borderRadius;
  final TextInputType? logintype;
  final int? maxlines;

  MyNewTextField({
    super.key,
    required this.isMobile,
    this.toChanged,
    required this.placeholder,
    required this.textEditingController,
    required this.texttype,
    required this.showSurfix,
    this.maxLength,
    this.validator,
    this.readOnly,
    this.showFuture,
    this.showPast,
    this.doNotAllowSpecialChars,
    this.focusNode,
    this.fillcolor,
    this.borderRadius,
    this.logintype,
    this.maxlines,
  });

  @override
  State<MyNewTextField> createState() => _MyNewTextFieldState();
}

class _MyNewTextFieldState extends State<MyNewTextField> {
  //late List<TextInputFormatter> _inputFormatters;
  FocusNode _focusNode = FocusNode();
  bool _isValid = true;

  String? _errorMessage;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    widget.textEditingController = TextEditingController();
    if (widget.focusNode != null) {
      _focusNode = widget.focusNode!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardActions(
      disableScroll: true,
      config: KeyboardActionsUtils.getKeyboardActionsConfig(_focusNode,
          widget.logintype != null ? widget.logintype! : widget.texttype),
      child: TextFormField(
        maxLines: widget.maxlines,
        textInputAction: TextInputAction.done,
        focusNode: _focusNode,
        controller: widget.textEditingController,
        inputFormatters: [
          if (widget.isMobile) FilteringTextInputFormatter.digitsOnly,
          if (widget.isMobile) LengthLimitingTextInputFormatter(10),
          if (widget.showSurfix)
            MaskTextInputFormatter(
              mask: '## | ## | ####',
              type: MaskAutoCompletionType.eager,
              filter: {"#": RegExp(r'[0-9]')},
            ),
          if (widget.doNotAllowSpecialChars ?? false)
            FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z0-9\s@&_,-\.']")),
          NoLeadingSpaceFormatter()
          // if (widget.allowSpace ?? true)
          //   FilteringTextInputFormatter.allow(RegExp(r'[\s]')),
        ],
        maxLength: widget.maxLength != null ? widget.maxLength : null,
        keyboardType: widget.texttype,
        readOnly: widget.readOnly ?? false,
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
          isCollapsed: false,
          filled: true,
          fillColor: widget.fillcolor != null ? widget.fillcolor : Colors.white,
          hintText: widget.placeholder,
          errorText: _isValid ? null : _errorMessage,
          suffixIcon: widget.showSurfix
              ? IconButton(
                  icon: const Icon(
                    Icons.calendar_month_rounded,
                    color: AppColors.app_primary_color,
                  ),
                  onPressed: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (pickedDate != null) {
                      setState(() {
                        widget.textEditingController.text =
                            DateFormat('dd | MM | yyyy').format(pickedDate);
                      });
                    }
                    if (widget.toChanged != null) {
                      widget.toChanged!(widget.textEditingController.text);
                    }
                    if (widget.validator != null) {
                      _errorMessage =
                          widget.validator!(widget.textEditingController.text);
                      _isValid = _errorMessage == null;
                    }
                  },
                )
              : null,
          hintStyle: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black.withOpacity(0.6)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: const BorderSide(color: AppColors.app_primary_color),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: const BorderSide(color: AppColors.app_primary_color),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide:
                const BorderSide(color: AppColors.app_primary_color, width: 2),
          ),
          counterText: '',
        ),
        onChanged: (value) {
          setState(() {
            if (widget.validator != null) {
              _errorMessage = widget.validator!(value);
              _isValid = _errorMessage == null;
            }
            // _isValid =
            //     widget.validator == null || widget.validator!(value) == null;
          });
        },
      ),
    );
  }
}
