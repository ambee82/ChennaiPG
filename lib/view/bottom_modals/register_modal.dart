import 'dart:convert';

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';

import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/keyboardUtils.dart';
import 'package:who_we/utils/textFieldUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/utils/webviewUtils.dart';
import 'package:who_we/viewmodal/register_view_modal.dart';

class RegisterBottomModal extends StatefulWidget {
  final VoidCallback onSubmitPressed;
  final RegisterViewModel viewModal;

  RegisterBottomModal(
      {super.key, required this.onSubmitPressed, required this.viewModal});

  @override
  State<RegisterBottomModal> createState() => _RegisterBottomModalState();
}

class _RegisterBottomModalState extends State<RegisterBottomModal> {
  int _selectedID = 0;
  TextEditingController _controllerFirstName = TextEditingController();
  TextEditingController _controllerLastName = TextEditingController();
  TextEditingController _controllerDOB = TextEditingController();
  TextEditingController _controllerMobile = TextEditingController();
  TextEditingController _controllerEmail = TextEditingController();
  TextEditingController _controllerPincode = TextEditingController();
  String? _aboutUsURL;

  static String? birthDateValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Date of Birth is required';
    }

    final DateTime now = DateTime.now();
    final DateFormat formatter = DateFormat('yyyy');
    final String formatted = formatter.format(now);
    String str1 = value;
    List<String> str2 = str1.split('|');
    if (str2.length != 3) {
      return 'Invalid Date of Birth format';
    }
    String month = str2[1].trim();
    String day = str2[0].trim();
    String year = str2[2].trim();
    if (int.tryParse(month) == null ||
        int.tryParse(day) == null ||
        int.tryParse(year) == null) {
      return 'Invalid Date of Birth format';
    }

    if (int.parse(month) > 12) {
      return 'Month is invalid';
    } else if (int.parse(day) > 31) {
      return 'Day is invalid';
    } else if ((int.parse(year) > int.parse(formatted))) {
      return 'Year is invalid';
    } else if ((int.parse(year) < 1920)) {
      return 'Year is invalid';
    }
    return null;
  }

  static String? phoneValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    return null;
  }

  static String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Invalid email format';
    }

    return null;
  }

  static String? pincodeValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Pincode is required';
    }

    if (!RegExp(r'^[1-9][0-9]{5}$').hasMatch(value)) {
      return 'Invalid pincode format';
    }

    return null;
  }

  bool _termsAccepted = false;
  bool _agreeNote = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _fetchCMS();
  }

  void _fetchCMS() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      print("get url v=====>${prefs.getString("TermsAndConditions")}");
      _aboutUsURL = prefs.getString("TermsAndConditions");
      print('url=====>$_aboutUsURL');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RegisterViewModel>(builder: (context, viewModal, child) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        body: SingleChildScrollView(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              width: MediaQuery.of(context).size.width,
              child: Padding(
                padding: const EdgeInsets.only(
                  bottom: 46,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(
                      height: 4.59,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 50,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8)),
                          child: SizedBox(
                              height: 50,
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
                              )),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),
                    Container(
                      height: 50,
                      child: Center(
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 80,
                            ),
                            Text(
                              'Knowing',
                              style: GoogleFonts.nunito(
                                  fontSize: 22.0,
                                  color: AppColors.primary_color),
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
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'User register',
                      style: GoogleFonts.nunito(
                          fontSize: 30,
                          fontWeight: FontWeight.w500,
                          color: Colors.black),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      placeholder: 'Enter the firstname',
                      title: 'First Name',
                      showSurfix: false,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Name is required';
                        }
                        return null;
                      },
                      texttype: TextInputType.name,
                      isMobile: false,
                      textEditingController: _controllerFirstName,
                    ),
                    const SizedBox(height: 18),
                    CustomTextField(
                      placeholder: 'Enter the lastname',
                      title: 'Last Name',
                      showSurfix: false,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Name is required';
                        }
                        return null;
                      },
                      texttype: TextInputType.name,
                      isMobile: false,
                      textEditingController: _controllerLastName,
                    ),
                    const SizedBox(height: 18),
                    CustomTextField(
                      placeholder: 'Enter the DOB',
                      title: 'Date of Birth',
                      showSurfix: true,
                      validator: birthDateValidator,
                      texttype: TextInputType.datetime,
                      isMobile: false,
                      textEditingController: _controllerDOB,
                    ),
                    const SizedBox(height: 18),
                    CustomTextField(
                      placeholder: 'Enter the  phone number',
                      title: 'Phone Number',
                      showSurfix: true,
                      validator: phoneValidator,
                      texttype: TextInputType.phone,
                      isMobile: true,
                      textEditingController: _controllerMobile,
                    ),
                    const SizedBox(height: 18),
                    CustomTextField(
                      placeholder: 'Enter the email',
                      title: 'Email',
                      showSurfix: false,
                      validator: emailValidator,
                      texttype: TextInputType.emailAddress,
                      isMobile: false,
                      textEditingController: _controllerEmail,
                    ),
                    const SizedBox(height: 18),
                    CustomTextField(
                      placeholder: 'Enter the pincode',
                      title: 'Pincode',
                      showSurfix: false,
                      validator: pincodeValidator,
                      texttype: TextInputType.number,
                      isMobile: false,
                      maxLength: 6,
                      textEditingController: _controllerPincode,
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Checkbox(
                          activeColor: AppColors.secondary_color,
                          value: _agreeNote,
                          onChanged: (newValue) {
                            setState(() {
                              FocusManager.instance.primaryFocus?.unfocus();
                              _agreeNote = newValue ?? false;
                            });
                          },
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.70,
                          child: Text(
                            'I allow to submit ID type to edit profile info',
                            overflow: TextOverflow.clip,
                            style: GoogleFonts.nunito(fontSize: 16),
                          ),
                        ),
                      ],
                    ),

                    Visibility(
                      visible: _agreeNote,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Text('ID Type',
                            style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black.withOpacity(0.5))),
                      ),
                    ),
                    // SizedBox(width: 5,),
                    Visibility(
                        visible: _agreeNote, child: const SizedBox(height: 12)),
                    Visibility(
                      visible: _agreeNote,
                      child: GovernmentIdDropdown(
                        onSelectionChanged: (int id) {
                          print('qwertyuiopasdfghjklzxcvbnm=====>${id}');
                          setState(() {
                            _selectedID = id;
                          });
                        },
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => WebViewLoader(
                                      loadUrl: _aboutUsURL!,
                                      isBottomMenu: false,
                                    )));
                      },
                      child: Row(
                        children: [
                          Checkbox(
                            activeColor: AppColors.secondary_color,
                            value: _termsAccepted,
                            onChanged: (newValue) {
                              setState(() {
                                _termsAccepted = newValue ?? false;
                              });
                            },
                          ),
                          InkWell(
                            onTap: () async {
                              SharedPreferences prefs =
                                  await SharedPreferences.getInstance();
                              String _privacyURL =
                                  prefs.getString("PrivacyPolicy")! ?? "";
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => WebViewLoader(
                                            loadUrl: "$_privacyURL",
                                            isBottomMenu: false,
                                          )));
                            },
                            child: Text(
                              'I accept to hovee T&C',
                              style: GoogleFonts.nunito(
                                  fontSize: 16,
                                  decoration: TextDecoration.underline,
                                  color: AppColors.secondary_color),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),
                    widget.viewModal.isLoading
                        ? const CircularProgressIndicator()
                        : CustomButtons(
                            title: 'REGISTER',
                            buttonTypeOutline: false,
                            borderPriColor: false,
                            onPress: () {
                              KeyboardUtil.hideKeyboard(context);
                              _handleSubmitPressed();
                            },
                            buttonfullwidth: true)

                    // CustomTextField()  widget.onSubmitPressed
                  ],
                ),
              ),
            )),
      );
    });
  }

  void _handleSubmitPressed() async {
    // Validate each field
    final firstNameIsValid = _controllerFirstName.text.isNotEmpty;
    final lastNameIsValid = _controllerLastName.text.isNotEmpty;
    final dobIsValid = _controllerDOB.text.isNotEmpty;
    final mobileIsValid = _controllerMobile.text.isNotEmpty;
    final emailIsValid = _controllerEmail.text.isNotEmpty;
    final pincodeIsValid = _controllerPincode.text.isNotEmpty;

    // Check if all fields are valid
    if (!firstNameIsValid &&
        !lastNameIsValid &&
        !dobIsValid &&
        !mobileIsValid &&
        !emailIsValid &&
        !pincodeIsValid) {
      setState(() {});
      // ToastUtil.show("Please fill in all required fields.", 0);
      SnackBarUtils.showErrorSnackBar(
          context, "Please fill in all required fields.");

      return;
    } else if (!firstNameIsValid) {
      SnackBarUtils.showErrorSnackBar(
          context, "Please fill in field firstname.");

      return;
    } else if (!lastNameIsValid) {
      SnackBarUtils.showErrorSnackBar(
          context, "Please fill in field lastname.");

      return;
    } else if (!dobIsValid) {
      SnackBarUtils.showErrorSnackBar(context, "Please fill in field DOB.");
      return;
    } else if (!mobileIsValid) {
      SnackBarUtils.showErrorSnackBar(
          context, "Please fill in field mobile number.");

      return;
    } else if (!emailIsValid) {
      SnackBarUtils.showErrorSnackBar(context, "Please fill in field email.");
      return;
    } else if (!pincodeIsValid) {
      SnackBarUtils.showErrorSnackBar(context, "Please fill in field pincode.");
      return;
    } else if (!_termsAccepted) {
      SnackBarUtils.showErrorSnackBar(
          context, "Please accept the terms and conditions");
      return;
    } else if (!_agreeNote) {
      SnackBarUtils.showErrorSnackBar(context, "Please accept the note");
      return;
    }
    // else if (_selectedID == 0) {
    //   SnackBarUtils.showErrorSnackBar(context, "Please select the Id proof");
    //   return;
    // }
    else
      await widget.viewModal
          .register(
              _controllerFirstName.text,
              _controllerLastName.text,
              _controllerDOB.text,
              _controllerMobile.text,
              _controllerEmail.text,
              _controllerPincode.text,
              _selectedID,
              false,
              context)
          .then((value) {
        if (widget.viewModal.registerResponse != null &&
            widget.viewModal.registerResponse?.statuscode == 200) {
          print(
              'satatuscode=====>${widget.viewModal.registerResponse?.statuscode}');
          widget.onSubmitPressed();
        }
      });
  }
}

class GovernmentIdDropdown extends StatefulWidget {
  final Function(int) onSelectionChanged;
  final Color? fillcolor;
  final int? selectedId;

  const GovernmentIdDropdown(
      {Key? key,
      required this.onSelectionChanged,
      this.fillcolor,
      this.selectedId})
      : super(key: key);

  @override
  _GovernmentIdDropdownState createState() => _GovernmentIdDropdownState();
}

class _GovernmentIdDropdownState extends State<GovernmentIdDropdown> {
  List<GovernmentProof>? _governmentProofs;
  int? _selectedGovernmentProofId;
  static String? governmentID;

  @override
  void initState() {
    super.initState();
    debugPrint("getting galue====>${widget.selectedId}");
    _loadGovernmentProofs();
  }

  Future<void> _loadGovernmentProofs() async {
    // Simulating API call to fetch government proofs
    await Future.delayed(const Duration(seconds: 1));
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonString = await prefs.getString('govermentProofTypes');
    if (jsonString != null) {
      List<dynamic> governmentProofTypeMaps = jsonDecode(jsonString);
      List<GovernmentProof> proofs = governmentProofTypeMaps
          .map((item) => GovernmentProof.fromJson(item))
          .toList();

      // Remove the "Select ID proof" item (based on name or ID)
      proofs.removeWhere((item) => item.name == 'Select ID Type');

      setState(() {
        _governmentProofs = proofs;
        _selectedGovernmentProofId = widget.selectedId ??
            (_governmentProofs!.isNotEmpty
                ? _governmentProofs!.first.id
                : null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: _governmentProofs == null
          ? const CircularProgressIndicator(
              color: AppColors.app_primary_color,
            ) // Show loading indicator
          : Theme(
              data: ThemeData(
                  visualDensity:
                      const VisualDensity(vertical: -4, horizontal: -4)),
              child: DropdownButtonFormField<int>(
                style: GoogleFonts.nunito(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.black),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: widget.fillcolor ??
                      AppColors.textfield_color.withOpacity(0.2),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide:
                        const BorderSide(color: AppColors.app_primary_color),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide:
                        const BorderSide(color: AppColors.app_primary_color),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: const BorderSide(
                        color: AppColors.app_primary_color, width: 2),
                  ),
                ),
                isExpanded: true,
                // Set to true for full width
                value: _selectedGovernmentProofId,
                items: _governmentProofs!.map((governmentProof) {
                  governmentID = governmentProof.name;
                  return DropdownMenuItem<int>(
                    value: governmentProof.id,
                    child: Text(governmentProof.name),
                  );
                }).toList(),
                dropdownColor: Colors.white,
                onChanged: (int? newValue) {
                  setState(() {
                    _selectedGovernmentProofId = newValue!;
                    widget.onSelectionChanged(_selectedGovernmentProofId!);
                  });
                },
              ),
            ),
    );
  }
}

class GovernmentProof {
  final int id;
  final String name;

  GovernmentProof({required this.id, required this.name});

  factory GovernmentProof.fromJson(Map<String, dynamic> json) {
    return GovernmentProof(
      id: json['id'],
      name: json['name'],
    );
  }
}
