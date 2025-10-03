import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/keyboardUtils.dart';

import 'package:who_we/utils/validators.dart';
import 'package:who_we/view/newAddProp/util_addProperty_form.dart';

import 'package:who_we/viewmodal/viewProfile_view_modal.dart';
import 'package:who_we/widgets/customLoader.dart';

import 'updatedToastUtils.dart';

class EnrollmentForm extends StatefulWidget {
  final TextEditingController startDateController;
  final TextEditingController endDateController;
  final TextEditingController planTypeController;
  final MaskTextInputFormatter dateFormatter;

  final Function(String?) dateValidator;
  final Function(bool) onCheckboxChanged;
  final VoidCallback onSubmit;
  final bool isChecked;

  final int? verificationId;
  final String profileImage;
  final String profileName;
  final String wowId;
  final double ratings;
  final String userRated;
  final bool? isResubmit;
  final TextEditingController? resubmitReason;
  final List<String> roomCategory;
  final TextEditingController? selectedRoomCategory;
  final String? propertyCategory;
  final int resubmitCount;
  final bool? next;
  final VoidCallback? onRefrence;
  EnrollmentForm(
      {required this.startDateController,
      required this.endDateController,
      required this.planTypeController,
      required this.dateFormatter,
      required this.dateValidator,
      required this.onCheckboxChanged,
      required this.onSubmit,
      required this.isChecked,
      required this.verificationId,
      required this.profileImage,
      required this.profileName,
      required this.wowId,
      required this.ratings,
      required this.userRated,
      this.isResubmit,
      this.resubmitReason,
      required this.roomCategory,
      this.selectedRoomCategory,
      required this.propertyCategory,
      required this.resubmitCount,
      this.next,
      this.onRefrence});

  @override
  _EnrollmentFormState createState() => _EnrollmentFormState();
}

class _EnrollmentFormState extends State<EnrollmentForm> {
  late FocusNode _startDateFocusNode;
  late FocusNode _endDateFocusNode;
  late FocusNode _planTypeFocusNode;
  late FocusNode _resubmitFocusNode;
  late ViewProfileViewModel _viewProfileViewModel;
  ViewProfileResponse? userDetails;
  bool isLoading = false;
  List<String> roomCategoryTypes = [];
  String planname = "";
  // List? getStroreddate = [];

  @override
  void initState() {
    super.initState();
    // widget.startDateController.text = '';
    // widget.endDateController.text = '';
    // _viewProfileViewModel = ViewProfileViewModel();
    // _fetchProfile();

    _getProfileData();
    // _getDates();
    _startDateFocusNode = FocusNode();
    _endDateFocusNode = FocusNode();
    _planTypeFocusNode = FocusNode();
    _resubmitFocusNode = FocusNode();
  }

  Future<void> getSourcedata() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? roomCategoryType = await prefs.getString('roomCategory');

    if (roomCategoryType != null) {
      List<dynamic> roomCategoryMaps = jsonDecode(roomCategoryType);

      setState(() {
        roomCategoryTypes = roomCategoryTypes =
            roomCategoryMaps.map((map) => map['name'].toString()).toList();
      });
    }
  }

  _getProfileData() async {
    setState(() {
      isLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? subscribedPlansJson = prefs.getString('subscribed_plans');
    if (subscribedPlansJson != null && subscribedPlansJson.isNotEmpty) {
      try {
        Map<String, dynamic> subscribedPlans = jsonDecode(subscribedPlansJson);
        setState(() {
          planname = subscribedPlans['name'] ?? '';
        });
      } catch (e) {
        print("Error decoding subscribed_plans: $e");
      }
    }

    await WebService.viewProfile(context).then((value) async {
      // Map<String, dynamic> userDetails =
      getSourcedata();

      // print("getting string values==>${getStroreddate![1]}");
      setState(() {
        userDetails = value;
        isLoading = false;
      });
      String jsonData = jsonEncode(value.data!.toJson());
      await prefs.setString('userdetails', jsonData);
    });
  }

  String _getResubmitMessage(int resubmitCount) {
    switch (resubmitCount) {
      case 1:
        return "This is your 1st attempt. Ensure all details are correct. You have two attempts remaining.";
      case 2:
        return "This is your 2nd attempt. Ensure all details are correct. You have one attempt remaining.";
      case 3:
        return "This is your final attempt. Ensure all details are correct, or the property will be rejected.";
      default:
        return ""; // Default message if resubmitCount is not 2, 3, or 4.
    }
  }

  @override
  void dispose() {
    _startDateFocusNode.dispose();
    _endDateFocusNode.dispose();
    _planTypeFocusNode.dispose();
    _resubmitFocusNode.dispose();
    super.dispose();
  }

  Future<void> _fetchProfile() async {
    final ViewProfileResponse? response =
        await _viewProfileViewModel.viewProfile(context);
    if (response != null) {
      userDetails = response;
    }
  }

  @override
  Widget build(BuildContext context) {
    // print("gettibjsbdjhjhddw===>${widget.roomCategory}");
    //  _getDates();
    return Container(
      // height: MediaQuery.sizeOf(context).height * 0.8,
      width: MediaQuery.sizeOf(context).width * 0.90,
      // margin: EdgeInsets.only(
      //     top: MediaQuery.sizeOf(context).height * 0.05),
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            colors: [Colors.white, Color(0XFFE9EEFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.all(
          Radius.circular(8),
        ),
      ),
      child: SingleChildScrollView(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: isLoading
            ? SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.65,
                child: const Center(
                  child: CustomLoader(),
                ),
              )
            : Column(
                // shrinkWrap: true,
                children: [
                  // SizedBox(
                  //   height: 35,
                  // ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        // height: 100,
                        // width: 120,
                        // color: Colors.amber,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Align(
                              alignment: Alignment.bottomLeft,
                              child: CircleAvatar(
                                radius: 40,
                                backgroundColor:
                                    AppColors.secondary_color.withOpacity(0.8),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(40),
                                  child: CachedNetworkImage(
                                    fit: BoxFit.cover,
                                    width: 75,
                                    height: 73,
                                    imageUrl:
                                        "${userDetails!.data!.userdetails!.profileImages}",
                                    errorWidget: (context, url, error) =>
                                        const CircleAvatar(
                                            radius: 58,
                                            //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                                            backgroundImage: AssetImage(
                                                    'assets/no_profile.jpg')
                                                as ImageProvider),
                                  ),
                                  // CachedNetworkImage(
                                  //   imageUrl:
                                  //       "${userDetails!.data!.userdetails!.profileImages ?? ""}",
                                  //   errorWidget: (context, url, error) => Icon(
                                  //     Icons.person,
                                  //     color: Colors.white,
                                  //   ),
                                  // ),
                                ),
                              ),
                            ),
                            //
                          ],
                        ),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(
                              height: 10,
                            ),
                            Text(
                              "Tenancy Enrollment",
                              softWrap: true,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(
                              height: 7,
                            ),
                            SizedBox(
                              width: 200,
                              child: Text(
                                "${userDetails!.data!.userdetails!.firstName} ${userDetails!.data!.userdetails!.lastName}",
                                softWrap: true,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.heading16,
                              ),
                            ),
                            const SizedBox(
                              height: 7,
                            ),
                            // Text(
                            //   "ID:${userDetails!.data!.userdetails!.whoweId}",
                            //   style: AppTextStyles.paragraph14Black,
                            // ),
                            // SizedBox(
                            //   height: 7,
                            // ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          IconButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.close)),
                          const SizedBox(
                            height: 50,
                          )
                        ],
                      )
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  const Divider(),
                  const SizedBox(
                    height: 10,
                  ),

                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          Text(
                            "Start date",
                            style: AppTextStyles.depositText,
                          ),
                          Text(
                            '*',
                            style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.red,
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    child: MyNewDateField(
                      readOnly: true,
                      isMobile: false,
                      placeholder: "Select a date",
                      validator: Validators.birthDateValidator,
                      textEditingController: widget.startDateController,
                      texttype: TextInputType.datetime,
                      showSurfix: true,
                      toChanged: (value) {
                        setState(() {
                          widget.startDateController.text = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          Text(
                            "End date",
                            style: AppTextStyles.depositText,
                          ),
                          Text(
                            '*',
                            style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.red,
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    child: MyNewDateField(
                      readOnly: true,
                      isMobile: false,
                      placeholder: "Select a date",
                      startDate: getStartDate()?.add(Duration(
                          days: widget.propertyCategory == "Home"
                              ? 90
                              : widget.propertyCategory == "Commercial"
                                  ? 365
                                  : 7)),
                      validator: Validators.birthDateValidator,
                      textEditingController: widget.endDateController,
                      texttype: TextInputType.datetime,
                      showSurfix: true,
                      toChanged: (value) {
                        DateTime? startDate;
                        DateTime? selectedEndDate;

                        try {
                          startDate =
                              DateTime.parse(widget.startDateController.text);
                          selectedEndDate = DateTime.parse(value);

                          final difference =
                              selectedEndDate.difference(startDate).inDays;

                          if (difference >= 7) {
                            setState(() {
                              widget.endDateController.text = value;
                            });
                          } else {
                            // Show error (e.g., using a Snackbar or Toast)
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    "End date must be at least 7 days after start date"),
                                backgroundColor: Colors.red,
                              ),
                            );
                            // Clear invalid date if needed
                            setState(() {
                              widget.endDateController.clear();
                            });
                          }
                        } catch (e) {
                          // Handle format or null error
                          // ScaffoldMessenger.of(context).showSnackBar(
                          //   SnackBar(
                          //     content: Text("Please select a valid start date first."),
                          //     backgroundColor: Colors.red,
                          //   ),
                          // );
                        }
                      },
                    ),
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Plan Type",
                        style: AppTextStyles.depositText,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    child: MyNewDateField(
                      // initialvalue: 'Bronze',
                      readOnly: true,
                      isMobile: false,
                      placeholder: planname,
                      validator: Validators.birthDateValidator,
                      textEditingController:
                          TextEditingController(text: planname),
                      texttype: TextInputType.datetime,
                      showSurfix: false,
                    ),
                  ),
                  if (widget.propertyCategory == "PG")
                    NewverifyFormField(
                      titleColor: Colors.black,
                      title: 'Room Type', // add result to occupantType var
                      isMandatory: true,
                      list: widget.roomCategory,
                      controller: widget.selectedRoomCategory!,
                      selectedValue: widget.selectedRoomCategory!.text,
                      onChanged: (value) {
                        setState(() {
                          widget.selectedRoomCategory!.text = value;
                        });
                      },
                    ),
                  if (widget.isResubmit != null && widget.isResubmit!)
                    const SizedBox(
                      height: 10,
                    ),
                  if (widget.isResubmit != null && widget.isResubmit!)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Row(
                          children: [
                            Text(
                              'Answer Query',
                              style: AppTextStyles.depositText,
                            ),
                            Text('*', style: AppTextStyles.isMandatory),
                          ],
                        ),
                      ),
                    ),
                  if (widget.isResubmit != null && widget.isResubmit!)
                    const SizedBox(
                      height: 8,
                    ),
                  if (widget.isResubmit != null && widget.isResubmit!)
                    Column(
                      children: [
                        TextFormField(
                          focusNode: _resubmitFocusNode,
                          // enabled: widget.isFreeze,
                          textInputAction: TextInputAction.done,
                          maxLines: 3,
                          onEditingComplete: () {
                            KeyboardUtil.hideKeyboard(context);
                          },
                          onFieldSubmitted: (value) {
                            KeyboardUtil.hideKeyboard(context);
                          },
                          onChanged: (value) {
                            setState(() {
                              widget.resubmitReason!.text = value;
                            });
                          },
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(
                                  r"[a-zA-Z0-9\s@&_.,'!?():;\/\-+*=<>#%^$|\\[\]{}]"),
                            ),
                          ],
                          decoration: InputDecoration(
                            fillColor: const Color.fromRGBO(217, 217, 217, 0.2),
                            filled: true,
                            hintText: "Enter here...",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                              borderSide:
                                  const BorderSide(color: Color(0XFFC7D5FF)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                              borderSide:
                                  const BorderSide(color: Color(0XFFC7D5FF)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                              borderSide: const BorderSide(
                                  color: Color(0XFFC7D5FF), width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(
                    height: 18,
                  ),
                  if (widget.isResubmit != null && widget.isResubmit!)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        "Note : ${_getResubmitMessage(widget.resubmitCount)}",
                        style: AppTextStyles.heading16,
                      ),
                    )
                  else
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.89,
                      child: Text(
                        'Note: By clicking Submit, I confirm that I have reviewed and discussed all property details with the concerned party and agree to proceed with the enrollment process.',
                        style: AppTextStyles.paragraph14Black,
                      ),
                    ),
                  const SizedBox(
                    height: 15,
                  ),
                  //    widget.next != null && widget.next!
                  //         ?SizedBox.shrink()
                  //  : Padding(
                  //     padding: const EdgeInsets.symmetric(horizontal: 4),
                  //     child: Column(
                  //       crossAxisAlignment: CrossAxisAlignment.start,
                  //       children: [
                  //         Row(
                  //           children: [
                  //             Icon(
                  //               Icons.warning_amber_outlined,
                  //               size: 20,
                  //               color: Color(0XFFFF9E14),
                  //             ),
                  //             Text(
                  //               "Caution:",
                  //               textAlign: TextAlign.left,
                  //               style: AppTextStyles.heading16,
                  //             ),
                  //           ],
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  //   widget.next != null && widget.next!
                  //       ?SizedBox.shrink()
                  // :SizedBox(
                  //   height: 10,
                  // ),
                  //  widget.next != null && widget.next!
                  //       ?SizedBox.shrink()
                  // :
                  // Padding(
                  //   padding: const EdgeInsets.symmetric(horizontal: 12),
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       Text(
                  //         "Be aware of common scams:",
                  //         textAlign: TextAlign.left,
                  //         style: GoogleFonts.nunito(
                  //           fontWeight: FontWeight.w600,
                  //           fontSize: 14,
                  //           color: Colors.black,
                  //         ),
                  //       ),
                  //       Padding(
                  //         padding: const EdgeInsets.only(left: 12),
                  //         child: Row(
                  //           children: [
                  //             Icon(
                  //               Icons.remove_circle_outline_outlined,
                  //               size: 15,
                  //             ),
                  //             SizedBox(
                  //               width: 5,
                  //             ),
                  //             Text(
                  //               "Enrollment fees",
                  //               textAlign: TextAlign.left,
                  //               style: GoogleFonts.nunito(
                  //                 fontWeight: FontWeight.w600,
                  //                 fontSize: 14,
                  //                 color: Colors.black,
                  //               ),
                  //             ),
                  //           ],
                  //         ),
                  //       ),
                  //       Padding(
                  //         padding: const EdgeInsets.only(left: 12),
                  //         child: Row(
                  //           children: [
                  //             Icon(
                  //               Icons.remove_circle_outline_outlined,
                  //               size: 15,
                  //             ),
                  //             SizedBox(
                  //               width: 5,
                  //             ),
                  //             Text(
                  //               "Property visit charges",
                  //               textAlign: TextAlign.left,
                  //               style: GoogleFonts.nunito(
                  //                 fontWeight: FontWeight.w600,
                  //                 fontSize: 14,
                  //                 color: Colors.black,
                  //               ),
                  //             ),
                  //           ],
                  //         ),
                  //       ),
                  //       Padding(
                  //         padding: const EdgeInsets.only(left: 12),
                  //         child: Row(
                  //           children: [
                  //             Icon(
                  //               Icons.remove_circle_outline_outlined,
                  //               size: 15,
                  //             ),
                  //             SizedBox(
                  //               width: 5,
                  //             ),
                  //             Text(
                  //               "Refundable enrollment deposits",
                  //               textAlign: TextAlign.left,
                  //               style: GoogleFonts.nunito(
                  //                 fontWeight: FontWeight.w600,
                  //                 fontSize: 14,
                  //                 color: Colors.black,
                  //               ),
                  //             ),
                  //           ],
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),

                  const SizedBox(height: 20),
                  // SingleButton(
                  //     title: "Submit",
                  //     onPress: () {
                  // if (widget.startDateController.text != "" &&
                  //     widget.endDateController.text != "" &&
                  //     ((DateFormat('dd | MM | yyyy').parse(
                  //             widget.endDateController.text.toString()))
                  //         .isBefore(DateFormat('dd | MM | yyyy').parse(
                  //             widget.startDateController.text
                  //                 .toString()))))
                  //   SnackBarUtils.showErrorSnackBar(context,
                  //       "The end date is earlier than start date");

                  // // _saveDates();
                  // else
                  //   widget.onSubmit();
                  //     })
                  InkWell(
                    onTap: () async {
                      if (widget.startDateController.text != "" &&
                          widget.endDateController.text != "" &&
                          ((DateFormat('dd | MM | yyyy').parse(
                                  widget.endDateController.text.toString()))
                              .isBefore(DateFormat('dd | MM | yyyy').parse(
                                  widget.startDateController.text.toString()))))
                        SnackBarUtils.showErrorSnackBar(
                            context, "The end date is earlier than start date");
                      // _saveDates();
                      else
                        //widget.onRefrence!();
                        widget.onSubmit();
                    },
                    child: Card(
                      elevation: 10.0,
                      child: Container(
                        height: 53,
                        width: 140,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 25, vertical: 0),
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
                          child: Text('Submit',
                              style: GoogleFonts.nunito(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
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

  getStartDate() {
    if (widget.startDateController.text == "")
      return DateTime.now();
    else {
      return DateFormat('dd | MM | yyyy')
          .parse(widget.startDateController.text.toString());
    }
  }
}

// ignore: must_be_immutable
class MyNewDateField extends StatefulWidget {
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
  final DateTime? startDate;

  MyNewDateField({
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
    this.startDate,
  });

  @override
  State<MyNewDateField> createState() => _MyNewDateFieldState();
}

class _MyNewDateFieldState extends State<MyNewDateField> {
  late List<TextInputFormatter> _inputFormatters;
  bool _isValid = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // widget.textEditingController = TextEditingController();
    _inputFormatters = [];
    if (widget.isMobile) {
      _inputFormatters.add(
        MaskTextInputFormatter(
          // mask: '##########',
          mask: '+91 | ##########',
          type: MaskAutoCompletionType.eager,
          filter: {"#": RegExp(r'[0-9]')},
        ),
      );
    } else if (widget.showSurfix) {
      _inputFormatters.add(
          // DobInputFormatter()
          MaskTextInputFormatter(
        mask: '## | ## | ####',
        type: MaskAutoCompletionType.eager,
        filter: {"#": RegExp(r'[0-9]')},
      ));
    } else {
      _inputFormatters = [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.textfield_color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12), // Set the border radius to 12
      ),
      child: TextFormField(
        textInputAction: TextInputAction.done,
        controller: widget.textEditingController,
        inputFormatters: _inputFormatters,
        maxLength: widget.maxLength != null ? widget.maxLength : null,
        keyboardType: widget.texttype,
        readOnly: widget.readOnly ?? false,
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
          isCollapsed: false,
          filled: true,
          fillColor: Colors.white,
          hintText: widget.placeholder,
          errorText: _isValid
              ? null
              : widget.validator!(widget.textEditingController.text),
          suffixIcon: widget.showSurfix
              ? IconButton(
                  icon: const Icon(Icons.calendar_month_rounded),
                  onPressed: () async {
                    final DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: widget.startDate ?? DateTime.now(),
                      firstDate: widget.startDate ?? DateTime.now(),
                      lastDate: DateTime(2101),
                      builder: (BuildContext context, Widget? child) {
                        return Theme(
                          data: ThemeData.light().copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: AppColors
                                  .secondary_color, // header background color
                              onPrimary: Colors.white, // header text color
                              onSurface: Colors.black, // body text color
                            ),
                            dialogTheme: const DialogThemeData(
                                backgroundColor: Colors
                                    .white), // background color of the dialog
                          ),
                          child: child!,
                        );
                      },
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
                  },
                )
              : null,
          hintStyle: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black.withOpacity(0.6)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: const BorderSide(color: Color(0XFFC7D5FF)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: const BorderSide(color: Color(0XFFC7D5FF)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: const BorderSide(color: Color(0XFFC7D5FF), width: 2),
          ),
          counterText: '',
        ),
        onChanged: (value) {
          setState(() {
            _isValid =
                widget.validator == null || widget.validator!(value) == null;
          });
        },
      ),
    );
  }
}
