import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/savedVerificationDetailsModal.dart';
import 'package:who_we/modal/verification_autoFillList_model.dart';
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';

import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/keyboardUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/bottom_modals/agreeBottomModel.dart';
import 'package:who_we/view/bottom_modals/submittedModel.dart';
import 'package:who_we/view/newAddProp/util_addProperty_form.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/widgets/customLoader.dart';

class VerifyPreview extends StatefulWidget {
  int propertyId;
  int userId;
  final bool? isResubmit;
  final VerificationlistS? savedVerification;
  final String? category;
  final List<String>? propertyroomCategry;
  final int resubmitCount;
  final VoidCallback? onReSubmitCalculation;
  final SavedVerificationData? savedVerificationData;
  VerifyPreview(
      {super.key,
      required this.ishandleShow,
      this.isFreeze,
      this.isHighlight,
      required this.propertyId,
      required this.userId,
      this.savedVerification,
      this.isResubmit,
      this.propertyroomCategry,
      this.category,
      this.onReSubmitCalculation,
      required this.resubmitCount,
      this.savedVerificationData});

  // final VoidCallback? onPress;

  final ishandleShow;
  final bool? isHighlight;
  final bool? isFreeze;

  @override
  State<VerifyPreview> createState() => _VerifyPreviewState();
}

class _VerifyPreviewState extends State<VerifyPreview>
    with WidgetsBindingObserver {
  TextEditingController jobStatusController = TextEditingController();
  TextEditingController occupantTypeController = TextEditingController();
  TextEditingController physicalChallengeController = TextEditingController();
  TextEditingController vehicleController = TextEditingController();
  TextEditingController dietController = TextEditingController();
  final List<String> phyChallengeList = ['Yes', 'No'];
  final List<String> jobTypesList = ['Employed', 'Business', 'Student'];
  final List<String> occupantTypesList = [
    'Family',
    'Bachelor',
    'Female Tenant'
  ];
  final List<String> dietList = [
    'Vegetarian',
    'Non-Vegetarian',
    'No Preference'
  ];
  final List<String> vehicleList = ['Two-wheeler', 'Four-wheeler'];
  final List<String> genderList = ['Male', 'Female'];

  int adultCount = 0;
  int kidsCount = 0;
  int jobStatusIndex = 0;
  int occupationTypeIndex = 0;
  int disabledTypeIndex = 0;
  int dietTypeIndex = 0;
  int vechileTypeIndex = 0;
  String jobStatus = "",
      ocupantType = "",
      dietryPrefrence = "",
      vechileType = "",
      additionalInformation = "",
      rejectReason = "";
  bool disabled = false;
  List<String> vehicles_types = [];
  Set<String> selectedValues = {};
  ViewProfileResponse? profile;
  bool isLoading = false;

  bool _isKeyboardVisible = false;
  bool _isPG = false;

  //PG Module
  List<TenantType> roomCategoryTypes = [];
  List<dynamic> selectedRoomCategories = [];
  final TextEditingController roomCategoryController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  List<TenantType> prefferedgenderTypes = [];
  TextEditingController genderController = TextEditingController();
  String gender = "";

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    setState(() {
      if (widget.savedVerificationData != null) {
        if (widget.category == "Home") {
          if (widget.savedVerificationData!.home != null) {
            // Autofill the value from savedVerificationData
            jobStatus = widget.savedVerificationData!.home!.jobStatus ?? "";
            jobStatusController.text = jobStatus;
            ocupantType =
                widget.savedVerificationData!.home!.occupantType ?? "";
            occupantTypeController.text = ocupantType;
            dietryPrefrence =
                widget.savedVerificationData!.home!.dietaryPreference ?? "";
            dietController.text = dietryPrefrence;
            if (widget.savedVerificationData!.home!.typesOfVehicle != null &&
                widget
                    .savedVerificationData!.home!.typesOfVehicle!.isNotEmpty) {
              vehicles_types = widget
                  .savedVerificationData!.home!.typesOfVehicle!
                  .split(',')
                  .map((e) => e.trim())
                  .toList();
              selectedValues = vehicles_types.toSet();
              vehicleController.text = selectedValues.toList().join(', ');
            } else {
              vehicleController.text = 'select';
            }

            adultCount =
                widget.savedVerificationData!.home!.noOfOccupantsAdults ?? 0;
            kidsCount =
                widget.savedVerificationData!.home!.noOfOccupantsKids ?? 0;
            additionalInformation =
                widget.savedVerificationData!.home!.additionalInformation ?? "";
          } else {
            // Old flow
            jobStatusController.text = "select";
            vehicleController.text = "select";
            dietController.text = "select";
            physicalChallengeController.text = "select";
            jobStatusController.text = "select";
            occupantTypeController.text = "select";
          }
        } else {
          if (widget.savedVerificationData!.pG != null) {
            // Autofill the value from savedVerificationData
            jobStatus = widget.savedVerificationData!.pG!.jobStatus ?? "";
            jobStatusController.text = jobStatus;
            widget.savedVerificationData!.pG!.roomCategory != null
                ? roomCategoryController.text =
                    widget.savedVerificationData!.pG!.roomCategory!
                : roomCategoryController.text =
                    widget.savedVerificationData!.pG!.roomCategory ?? "";
            selectedRoomCategories = widget
                .savedVerificationData!.pG!.roomCategory!
                .split(",")
                .map((e) => e.trim())
                .toList();
            gender = widget.savedVerificationData!.pG!.gender ?? "";
            genderController.text = gender;
            widget.savedVerificationData!.pG!.additionalInformation != null
                ? additionalInformation =
                    widget.savedVerificationData!.pG!.additionalInformation!
                : additionalInformation =
                    widget.savedVerificationData!.pG!.additionalInformation ??
                        "";
          } else {
            jobStatusController.text = "select";
            roomCategoryController.text = "select";
            genderController.text = "select";
          }
        }
      } else {
        vehicleController.text = "select";
        dietController.text = "select";
        physicalChallengeController.text = "select";
        jobStatusController.text = "select";
        occupantTypeController.text = "select";
        roomCategoryController.text = "select";
        genderController.text = "select";
      }
    });
    print("getting category add verification===>${widget.category}");
    if (widget.category != null && widget.category == "PG") getSourcedata();
    getData();
    if (widget.savedVerification != null) setDataSaved();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final bottomInset = WidgetsBinding.instance.window.viewInsets.bottom;
    setState(() {
      _isKeyboardVisible = bottomInset > 0;
    });
  }

  Future<void> getSourcedata() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? roomCategoryType = await prefs.getString('roomCategory');
    String? prefferedgenderType = await prefs.getString('prefferedgender');

    if (roomCategoryType != null && prefferedgenderType != null) {
      List<dynamic> roomCategoryMaps = jsonDecode(roomCategoryType);
      List<dynamic> genderMaps = jsonDecode(prefferedgenderType);
      setState(() {
        _isPG = widget.category == "PG" ?? false;
        roomCategoryTypes =
            roomCategoryMaps.map((map) => TenantType.fromJson(map)).toList();
        Logger().d('roomCategoryTypes ${roomCategoryTypes.length}');
        prefferedgenderTypes =
            genderMaps.map((map) => TenantType.fromJson(map)).toList();
      });
    }
  }

  Future<void> setDataSaved() async {
    setState(() {
      jobStatusController.text = widget.savedVerification!.jobStatus ?? "";
      jobStatus = jobStatusController.text;
      dietController.text = widget.savedVerification!.dietaryPreference ?? "";
      dietryPrefrence = dietController.text;

      physicalChallengeController.text =
          widget.savedVerification!.hasDisabledPerson == 0 ? "No" : "Yes";
      disabled = physicalChallengeController.text == "Yes" ? true : false;

      occupantTypeController.text =
          widget.savedVerification!.occupantType ?? "";
      ocupantType = occupantTypeController.text;
      vehicleController.text =
          widget.savedVerification!.typesOfVehicle.join(', ');
      vehicles_types = widget.savedVerification!.typesOfVehicle;

      adultCount = widget.savedVerification!.noOfOccupantsAdults != null
          ? widget.savedVerification!.noOfOccupantsAdults!
          : 0;

      kidsCount = widget.savedVerification!.noOfOccupantsKids != null
          ? widget.savedVerification!.noOfOccupantsKids!
          : 0;
      additionalInformation =
          widget.savedVerification!.additionalInformation ?? "";
      selectedRoomCategories =
          widget.savedVerification!.roomCategory!.map((word) {
        return word[0].toUpperCase() + word.substring(1);
      }).toList();
      roomCategoryController.text =
          widget.savedVerification!.roomCategory!.isNotEmpty
              ? widget.savedVerification!.roomCategory!.join(", ")
              : "";
      genderController.text = widget.savedVerification!.gender != null
          ? widget.savedVerification!.gender!
          : "";
      gender = widget.savedVerification!.gender != null
          ? widget.savedVerification!.gender!
          : "";
      print("testtydsjwbhd==>${widget.savedVerification!.gender}");
    });
  }

  Future<void> getData() async {
    setState(() {
      isLoading = true;
    });
    await WebService.viewProfile(context).then((value) {
      setState(() {
        profile = value;
        isLoading = false;
      });
    });
  }

  Future<void> addVerification() async {
    // if (jobStatus == "" &&
    //     ocupantType == "" &&
    //     adultCount == 0 &&
    //     dietryPrefrence == "" &&
    //     vechileType == "") {
    //   ToastUtil.show("Please fill the required fields", 1);
    // } else {

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("home_verify_jobStatus", "");
    await prefs.setString("home_verify_ocupantType", "");
    await prefs.setString("home_verify_adultCount", "");
    await prefs.setString("home_verify_jobStatus", "");
    await prefs.setString("home_verify_jobStatus", "");
    await prefs.setString("home_verify_jobStatus", "");
    await prefs.setString("home_verify_jobStatus", "");
    print("priunt==>${widget.propertyId}");

    await WebService.postVerification(
            widget.userId,
            widget.propertyId,
            jobStatus,
            ocupantType,
            adultCount,
            kidsCount,
            // disabled,
            dietryPrefrence,
            vehicles_types,
            additionalInformation,
            context,
            widget.isResubmit! ? rejectReason : "",
            _isPG,
            selectedRoomCategories,
            gender,
            widget.isResubmit!)
        .then((value) {
      if (value == 200) {
        _submittedBottomModel(context);
      } else if (value == 400) {
        widget.isResubmit == true && widget.resubmitCount >= 4
            ? widget.onReSubmitCalculation!()
            : null;
      } else {
        Navigator.pop(context);
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => NewDashBoard(
                    isRegistered: true, isTenant: true, isOwner: false)));
      }
    });
  }

  void _agreeBottomModel(BuildContext context) {
    showModalBottomSheet(
        // useRootNavigator: true,
        barrierColor: Colors.black.withOpacity(.8),
        context: context,
        isScrollControlled: true,
        // showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(0.0)), // Set border radius
        ),
        builder: (BuildContext context) {
          return AgreeBottomModel(
            isResubmit: widget.isResubmit!,
            postVerification: () {
              addVerification();
            },
          );
        });
  }

  void _submittedBottomModel(BuildContext context) {
    showModalBottomSheet(
        // useRootNavigator: true,
        barrierColor: Colors.black.withOpacity(.8),
        context: context,
        isScrollControlled: true,
        enableDrag: false,
        isDismissible: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(0.0)), // Set border radius
        ),
        builder: (BuildContext context) {
          return SubmittedModel(
            userType: 1,
            isVerify: true,
            isResubmit: widget.isResubmit!,
          );
        });
  }

  String _getResubmitMessage(int resubmitCount) {
    switch (resubmitCount) {
      case 1:
        return "${resubmitCount} /3 \nNote: This is your 1st attempt.Please review all details carefully before submitting.You have 2 attempts remaining.";
      case 2:
        return "${resubmitCount} /3\nNote: This is your 2nd attempt.Make sure everything is accurate before submitting.You have 1 final attempt left.";
      case 3:
        return "${resubmitCount} /3\nNote: This is your final attempt.Ensure all details are correct before submitting.If the Owner rejects this response, you will not be able to proceed with this property, and the verification will be automatically closed.";
      default:
        return ""; // Default message if resubmitCount is not 2, 3, or 4.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: MediaQuery.sizeOf(context).height * 0.8,
          width: MediaQuery.sizeOf(context).width * 0.90,
          margin:
              EdgeInsets.only(top: MediaQuery.sizeOf(context).height * 0.05),
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.all(
              Radius.circular(8),
            ),
          ),
          child: isLoading
              ? Center(
                  child: CustomLoader(),
                )
              : Column(
                  children: [
                    // Align(
                    //   alignment: Alignment.topRight,
                    //   child: CloseButton(
                    //     onPressed: () {
                    //       Navigator.pop(context);
                    //     },
                    //   ),
                    // ),

                    SizedBox(height: 50),
                    Center(
                      child: Text("Tenant information",
                          style: AppTextStyles.inputForm),
                    ),
                    Expanded(
                      child: Padding(
                        padding: MediaQuery.of(context).viewInsets,
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            // padding: EdgeInsets.only(
                            //     bottom: MediaQuery.of(context).viewInsets.bottom),
                            // shrinkWrap: true,
                            children: [
                              NewverifyFormField(
                                isResubmit: widget.isResubmit,
                                selectedValue: jobStatus,
                                title:
                                    'Employment Status', // add result to jobStatus var
                                isMandatory: true,
                                list: jobTypesList,
                                controller: jobStatusController,
                                onChanged: (value) {
                                  setState(() {
                                    jobStatus = value;
                                  });
                                },
                              ),

                              // if (_isPG && widget.propertyroomCategry == null)
                              //   Padding(
                              //     padding:
                              //         const EdgeInsets.symmetric(vertical: 2),
                              //     child: Column(
                              //       crossAxisAlignment:
                              //           CrossAxisAlignment.start,
                              //       children: [
                              //         Padding(
                              //           padding: const EdgeInsets.symmetric(
                              //               vertical: 5.0),
                              //           child: Row(
                              //             children: [
                              //               Text('Room Type',
                              //                   style: AppTextStyles.wowId()),
                              //               Text(
                              //                 '*',
                              //                 style: GoogleFonts.nunito(
                              //                   fontSize: 16,
                              //                   fontWeight: FontWeight.w500,
                              //                   color: Colors.red,
                              //                 ),
                              //               ),
                              //             ],
                              //           ),
                              //         ),
                              //         Padding(
                              //           padding: const EdgeInsets.symmetric(
                              //               vertical: 5.0),
                              //           child: TextFormField(
                              //             textInputAction: TextInputAction.done,
                              //             controller: roomCategoryController,
                              //             decoration: InputDecoration(
                              //               contentPadding:
                              //                   EdgeInsets.symmetric(
                              //                       vertical: 14,
                              //                       horizontal: 12),
                              //               border: OutlineInputBorder(
                              //                 borderRadius:
                              //                     BorderRadius.circular(5),
                              //                 borderSide: const BorderSide(
                              //                     color: Color(0XFFC7D5FF)),
                              //               ),
                              //               enabledBorder: OutlineInputBorder(
                              //                 borderRadius:
                              //                     BorderRadius.circular(5),
                              //                 borderSide: const BorderSide(
                              //                     color: Color(0XFFC7D5FF)),
                              //               ),
                              //               focusedBorder: OutlineInputBorder(
                              //                 borderRadius:
                              //                     BorderRadius.circular(5),
                              //                 borderSide: const BorderSide(
                              //                     color: Color(0XFFC7D5FF),
                              //                     width: 2),
                              //               ),
                              //               fillColor: Colors.white,
                              //               filled: true,
                              //               suffixIcon: Icon(
                              //                 Icons.keyboard_arrow_down,
                              //                 color: Color(0XFFC7D5FF),
                              //               ),
                              //             ),
                              //             readOnly: true,
                              //             onTap: widget.isResubmit == true
                              //                 ? null
                              //                 : () async {
                              //                     // ✅ Clean old 'select' and initialize list properly
                              //                     if (roomCategoryController
                              //                             .text.isNotEmpty &&
                              //                         roomCategoryController
                              //                                 .text
                              //                                 .toLowerCase() !=
                              //                             'select') {
                              //                       selectedRoomCategories =
                              //                           roomCategoryController
                              //                               .text
                              //                               .split(',')
                              //                               .map(
                              //                                   (e) => e.trim())
                              //                               .where((e) =>
                              //                                   e.toLowerCase() !=
                              //                                   'select')
                              //                               .toList();
                              //                     } else {
                              //                       selectedRoomCategories = [];
                              //                     }

                              //                     await showModalBottomSheet(
                              //                       backgroundColor:
                              //                           Colors.transparent,
                              //                       context: context,
                              //                       builder:
                              //                           (BuildContext context) {
                              //                         return StatefulBuilder(
                              //                           builder: (BuildContext
                              //                                   context,
                              //                               StateSetter
                              //                                   setStateModal) {
                              //                             return Padding(
                              //                               padding:
                              //                                   const EdgeInsets
                              //                                       .symmetric(
                              //                                       horizontal:
                              //                                           20,
                              //                                       vertical:
                              //                                           30),
                              //                               child: Stack(
                              //                                 clipBehavior:
                              //                                     Clip.none,
                              //                                 alignment:
                              //                                     Alignment
                              //                                         .topCenter,
                              //                                 children: [
                              //                                   Container(
                              //                                     padding:
                              //                                         const EdgeInsets
                              //                                             .only(
                              //                                             top:
                              //                                                 35),
                              //                                     color: Colors
                              //                                         .transparent,
                              //                                     child:
                              //                                         Container(
                              //                                       padding: const EdgeInsets
                              //                                           .only(
                              //                                           top: 8),
                              //                                       decoration:
                              //                                           BoxDecoration(
                              //                                         borderRadius:
                              //                                             BorderRadius.circular(
                              //                                                 14),
                              //                                         color: Colors
                              //                                             .white,
                              //                                       ),
                              //                                       child:
                              //                                           Column(
                              //                                         mainAxisSize:
                              //                                             MainAxisSize
                              //                                                 .min,
                              //                                         children: [
                              //                                           SizedBox(
                              //                                               height:
                              //                                                   MediaQuery.sizeOf(context).height * 0.03),
                              //                                           ListView
                              //                                               .builder(
                              //                                             shrinkWrap:
                              //                                                 true,
                              //                                             physics:
                              //                                                 const NeverScrollableScrollPhysics(),
                              //                                             itemCount: widget.propertyroomCategry != null
                              //                                                 ? widget.propertyroomCategry!.length
                              //                                                 : roomCategoryTypes.length,
                              //                                             itemBuilder:
                              //                                                 (context, index) {
                              //                                               final item =
                              //                                                   roomCategoryTypes[index];
                              //                                               final isChecked =
                              //                                                   selectedRoomCategories.contains(item.name);

                              //                                               return Theme(
                              //                                                 data: ThemeData(visualDensity: const VisualDensity(horizontal: -4, vertical: -4)),
                              //                                                 child: CheckboxListTile(
                              //                                                   activeColor: AppColors.secondary_color,
                              //                                                   checkColor: Colors.white,
                              //                                                   controlAffinity: ListTileControlAffinity.leading,
                              //                                                   title: Text(
                              //                                                     item.name,
                              //                                                     style: GoogleFonts.nunito(
                              //                                                       fontSize: 18,
                              //                                                       fontWeight: FontWeight.w500,
                              //                                                       color: Colors.black,
                              //                                                     ),
                              //                                                   ),
                              //                                                   value: isChecked,
                              //                                                   onChanged: (bool? value) {
                              //                                                     setStateModal(() {
                              //                                                       if (value!) {
                              //                                                         selectedRoomCategories.add(item.name);
                              //                                                       } else {
                              //                                                         selectedRoomCategories.remove(item.name);
                              //                                                       }

                              //                                                       // ✅ Only show 'select' if empty
                              //                                                       roomCategoryController.text = selectedRoomCategories.isEmpty ? 'select' : selectedRoomCategories.join(', ');
                              //                                                     });
                              //                                                   },
                              //                                                 ),
                              //                                               );
                              //                                             },
                              //                                           ),
                              //                                         ],
                              //                                       ),
                              //                                     ),
                              //                                   ),
                              //                                   // Close button
                              //                                   Positioned(
                              //                                     top: 0,
                              //                                     left: MediaQuery.sizeOf(
                              //                                                 context)
                              //                                             .width *
                              //                                         0.35,
                              //                                     child:
                              //                                         GestureDetector(
                              //                                       onTap: () {
                              //                                         Navigator.pop(
                              //                                             context);
                              //                                       },
                              //                                       child:
                              //                                           Material(
                              //                                         color: Colors
                              //                                             .transparent,
                              //                                         child:
                              //                                             Card(
                              //                                           shape:
                              //                                               const StadiumBorder(),
                              //                                           elevation:
                              //                                               10.0,
                              //                                           child:
                              //                                               CircleAvatar(
                              //                                             radius:
                              //                                                 30,
                              //                                             backgroundColor:
                              //                                                 Colors.white,
                              //                                             child:
                              //                                                 CircleAvatar(
                              //                                               radius:
                              //                                                   20,
                              //                                               backgroundColor:
                              //                                                   AppColors.secondary_color.withOpacity(0.8),
                              //                                               child:
                              //                                                   const Icon(Icons.close, color: Colors.white),
                              //                                             ),
                              //                                           ),
                              //                                         ),
                              //                                       ),
                              //                                     ),
                              //                                   ),
                              //                                 ],
                              //                               ),
                              //                             );
                              //                           },
                              //                         );
                              //                       },
                              //                     );
                              //                   },
                              //           ),
                              //         ),
                              //       ],
                              //     ),
                              //   ),
                              if (_isPG && widget.propertyroomCategry != null)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 5.0),
                                        child: Row(
                                          children: [
                                            Text('Room Type',
                                                style: AppTextStyles.wowId()),
                                            Text(
                                              '*',
                                              style: GoogleFonts.nunito(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.red,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 5.0),
                                        child: TextFormField(
                                          textInputAction: TextInputAction.done,
                                          controller: roomCategoryController,
                                          decoration: InputDecoration(
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                    vertical: 14,
                                                    horizontal: 12),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              borderSide: const BorderSide(
                                                  color: Color(0XFFC7D5FF)),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              borderSide: const BorderSide(
                                                  color: Color(0XFFC7D5FF)),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              borderSide: const BorderSide(
                                                  color: Color(0XFFC7D5FF),
                                                  width: 2),
                                            ),
                                            fillColor: Colors.white,
                                            filled: true,
                                            suffixIcon: Icon(
                                              Icons.keyboard_arrow_down,
                                              color: Color(0XFF9BADE0),
                                            ),
                                          ),
                                          readOnly: true,
                                          onTap: widget.isResubmit == true
                                              ? null
                                              : () async {
                                                  // ✅ Clean old 'select' and initialize list properly
                                                  if (roomCategoryController
                                                          .text.isNotEmpty &&
                                                      roomCategoryController
                                                              .text
                                                              .toLowerCase() !=
                                                          'select') {
                                                    selectedRoomCategories =
                                                        roomCategoryController
                                                            .text
                                                            .split(',')
                                                            .map(
                                                                (e) => e.trim())
                                                            .where((e) =>
                                                                e.toLowerCase() !=
                                                                'select')
                                                            .toList();
                                                  } else {
                                                    selectedRoomCategories = [];
                                                  }

                                                  await showModalBottomSheet(
                                                    backgroundColor:
                                                        Colors.transparent,
                                                    context: context,
                                                    builder:
                                                        (BuildContext context) {
                                                      return StatefulBuilder(
                                                        builder: (BuildContext
                                                                context,
                                                            StateSetter
                                                                setStateModal) {
                                                          return Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        20,
                                                                    vertical:
                                                                        30),
                                                            child: Stack(
                                                              clipBehavior:
                                                                  Clip.none,
                                                              alignment:
                                                                  Alignment
                                                                      .topCenter,
                                                              children: [
                                                                Container(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .only(
                                                                          top:
                                                                              35),
                                                                  color: Colors
                                                                      .transparent,
                                                                  child:
                                                                      Container(
                                                                    padding: const EdgeInsets
                                                                        .only(
                                                                        top: 8),
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              14),
                                                                      color: Colors
                                                                          .white,
                                                                    ),
                                                                    child:
                                                                        Column(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .min,
                                                                      children: [
                                                                        SizedBox(
                                                                            height:
                                                                                MediaQuery.sizeOf(context).height * 0.03),
                                                                        ListView
                                                                            .builder(
                                                                          shrinkWrap:
                                                                              true,
                                                                          physics:
                                                                              const NeverScrollableScrollPhysics(),
                                                                          itemCount:
                                                                              widget.propertyroomCategry?.length ?? roomCategoryTypes.length,
                                                                          itemBuilder:
                                                                              (context, index) {
                                                                            dynamic
                                                                                item;
                                                                            if (widget.propertyroomCategry !=
                                                                                null) {
                                                                              if (widget.propertyroomCategry![index] is String) {
                                                                                item = TenantType(name: widget.propertyroomCategry![index], id: 0);
                                                                              }
                                                                            } else {
                                                                              item = roomCategoryTypes[index];
                                                                            }

                                                                            final itemName = item is TenantType
                                                                                ? item.name
                                                                                : item.toString();
                                                                            final isChecked =
                                                                                selectedRoomCategories.contains(itemName);

                                                                            return Theme(
                                                                              data: ThemeData(visualDensity: const VisualDensity(horizontal: -4, vertical: -4)),
                                                                              child: CheckboxListTile(
                                                                                activeColor: AppColors.secondary_color,
                                                                                checkColor: Colors.white,
                                                                                controlAffinity: ListTileControlAffinity.leading,
                                                                                title: Text(
                                                                                  itemName,
                                                                                  style: GoogleFonts.nunito(
                                                                                    fontSize: 18,
                                                                                    fontWeight: FontWeight.w500,
                                                                                    color: Colors.black,
                                                                                  ),
                                                                                ),
                                                                                value: isChecked,
                                                                                onChanged: (bool? value) {
                                                                                  setStateModal(() {
                                                                                    if (value!) {
                                                                                      selectedRoomCategories.add(itemName);
                                                                                    } else {
                                                                                      selectedRoomCategories.remove(itemName);
                                                                                    }

                                                                                    // ✅ Only show 'select' if empty
                                                                                    roomCategoryController.text = selectedRoomCategories.isEmpty ? 'select' : selectedRoomCategories.join(', ');
                                                                                  });
                                                                                },
                                                                              ),
                                                                            );
                                                                          },
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                                // Close button
                                                                Positioned(
                                                                  top: 0,
                                                                  left: MediaQuery.sizeOf(
                                                                              context)
                                                                          .width *
                                                                      0.35,
                                                                  child:
                                                                      GestureDetector(
                                                                    onTap: () {
                                                                      Navigator.pop(
                                                                          context);
                                                                    },
                                                                    child:
                                                                        Material(
                                                                      color: Colors
                                                                          .transparent,
                                                                      child:
                                                                          Card(
                                                                        shape:
                                                                            const StadiumBorder(),
                                                                        elevation:
                                                                            10.0,
                                                                        child:
                                                                            CircleAvatar(
                                                                          radius:
                                                                              30,
                                                                          backgroundColor:
                                                                              Colors.white,
                                                                          child:
                                                                              CircleAvatar(
                                                                            radius:
                                                                                20,
                                                                            backgroundColor:
                                                                                AppColors.secondary_color.withOpacity(0.8),
                                                                            child:
                                                                                const Icon(Icons.close, color: Colors.white),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          );
                                                        },
                                                      );
                                                    },
                                                  );
                                                },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              //              PGPropertyForm<TenantType>(
                              //   title: 'Room categories',
                              //   list: roomCategoryTypes,
                              //   controller: roomCategoryController,
                              //   nameController: nameController,
                              //   displayValue: (TenantType propertyAge) =>
                              //       propertyAge.name,
                              //   getId: (TenantType furnish) => furnish.id,
                              //   onValuesUpdated: (values) {
                              //     setState(() {
                              //       selectedRoomCategories.clear();
                              //       selectedRoomCategories.addAll(values);
                              //       // isOtherSelected =
                              //       //     selectedRoomCategories.contains('Others');
                              //       // for (int i = 0;
                              //       //     i < selectedRoomCategories.length;
                              //       //     i++) {
                              //       //   rentControllers.add(TextEditingController());
                              //       //   depositControllers.add(TextEditingController());

                              //       // }
                              //     });
                              //     print(
                              //         "geTTING ARRAU BVALUES==>${selectedRoomCategories.length}");
                              //   },
                              // ),
                              if (_isPG)
                                NewverifyFormField(
                                  isResubmit: widget.isResubmit,
                                  title:
                                      'Gender', // add result to occupantType var
                                  isMandatory: true,
                                  list: genderList,
                                  selectedValue: gender,
                                  controller: genderController,
                                  onChanged: (value) {
                                    setState(() {
                                      gender = value;
                                    });
                                  },
                                ),
                              if (!_isPG)
                                NewverifyFormField(
                                  isResubmit: widget.isResubmit,
                                  title:
                                      'Occupant Type', // add result to occupantType var
                                  isMandatory: true,
                                  list: occupantTypesList,
                                  selectedValue: ocupantType,
                                  controller: occupantTypeController,
                                  onChanged: (value) {
                                    setState(() {
                                      ocupantType = value;
                                    });
                                  },
                                ),
                              if (!_isPG)
                                SizedBox(
                                  height: 10,
                                ),
                              if (!_isPG)
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'No. of Occupants',
                                          style: GoogleFonts.nunito(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14.px,
                                            color: widget.isHighlight!
                                                ? Colors.black
                                                : Colors.black.withOpacity(.5),
                                          ),
                                        ),
                                        Text(
                                          '*',
                                          style: GoogleFonts.nunito(
                                              color: Colors.red, fontSize: 16),
                                        )
                                      ],
                                    ),
                                    // Text(
                                    //   'Above 18 years',
                                    //   style: GoogleFonts.nunito(
                                    //       color: AppColors.secondary_color,
                                    //       fontSize: 12,
                                    //       fontWeight: FontWeight.w500),
                                    // )
                                  ],
                                ),
                              if (!_isPG)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10.0),
                                  child: _buildCounterWidget(
                                    isResubmit: widget.isResubmit,
                                    title: 'Adults',
                                    count: adultCount,
                                    onIncrement: () {
                                      setState(() {
                                        adultCount++;
                                      });
                                    },
                                    onDecrement: () {
                                      if (adultCount > 0) {
                                        setState(() {
                                          adultCount--;
                                        });
                                      }
                                    },
                                  ),
                                ),
                              // if (!_isPG)
                              //   Visibility(
                              //     visible: ocupantType == 'Family',
                              //     child: SizedBox(
                              //       height: 10,
                              //     ),
                              //   ),
                              // if (!_isPG)
                              //   Visibility(
                              //     visible: ocupantType == 'Family',
                              //     child: Align(
                              //       alignment: Alignment.centerRight,
                              //       child: Text(
                              //         'Below 18 years',
                              //         style: GoogleFonts.nunito(
                              //             color: AppColors.secondary_color,
                              //             fontSize: 12,
                              //             fontWeight: FontWeight.w500),
                              //       ),
                              //     ),
                              //   ),
                              if (!_isPG)
                                Visibility(
                                  visible: ocupantType == 'Family',
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10.0),
                                    child: _buildCounterWidget(
                                      isResubmit: widget.isResubmit,
                                      title: 'No.of Children',
                                      count: kidsCount,
                                      onIncrement: () {
                                        setState(() {
                                          kidsCount++;
                                        });
                                      },
                                      onDecrement: () {
                                        if (kidsCount > 0) {
                                          setState(() {
                                            kidsCount--;
                                          });
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              // if (!_isPG)
                              //   NewverifyFormField(
                              //     title:
                              //         'Are there any individuals with disabilities?', // add result to occupantType var
                              //     isMandatory: false,
                              //     list: phyChallengeList,
                              //     selectedValue: "",
                              //     controller: physicalChallengeController,
                              //     onChanged: (value) {
                              //       setState(() {
                              //         disabled = value == "Yes";
                              //       });
                              //     },
                              //   ),
                              if (!_isPG)
                                NewverifyFormField(
                                  isResubmit: widget.isResubmit,
                                  title:
                                      'Food Preference', // add result to occupantType var
                                  isMandatory: true,
                                  list: dietList,
                                  controller: dietController,
                                  selectedValue: dietryPrefrence,
                                  onChanged: (value) {
                                    setState(() {
                                      dietryPrefrence = value;
                                    });
                                  },
                                ),
                              //ChekBox for vehicle
                              //
                              if (!_isPG)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 5.0),
                                        child: Text(
                                          'Vehicles Owned', //Vechicle Type
                                          style: GoogleFonts.nunito(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 5.0),
                                        child: TextFormField(
                                          textInputAction: TextInputAction.done,
                                          controller: vehicleController,
                                          decoration: InputDecoration(
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                    vertical: 14,
                                                    horizontal: 12),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              borderSide: const BorderSide(
                                                  color: Color(0XFFC7D5FF)),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              borderSide: const BorderSide(
                                                  color: Color(0XFFC7D5FF)),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                              borderSide: const BorderSide(
                                                  color: Color(0XFFC7D5FF),
                                                  width: 2),
                                            ),
                                            fillColor: Colors.white,
                                            filled: true,
                                            suffixIcon: Icon(
                                              Icons.keyboard_arrow_down,
                                              color: Color(0XFF9BADE0),
                                            ),
                                          ),
                                          readOnly: true,
                                          onTap: widget.isResubmit == true
                                              ? null
                                              : () async {
                                                  // Ensure previously selected values are reflected in checkboxes
                                                  if (vehicleController
                                                          .text.isNotEmpty &&
                                                      vehicleController.text
                                                              .toLowerCase() !=
                                                          'select') {
                                                    vehicles_types =
                                                        vehicleController.text
                                                            .split(',')
                                                            .map(
                                                                (e) => e.trim())
                                                            .where((e) =>
                                                                e.toLowerCase() !=
                                                                'select')
                                                            .toList();
                                                    selectedValues =
                                                        vehicles_types.toSet();
                                                  } else {
                                                    selectedValues.clear();
                                                  }

                                                  await showModalBottomSheet(
                                                    backgroundColor:
                                                        Colors.transparent,
                                                    context: context,
                                                    builder:
                                                        (BuildContext context) {
                                                      return StatefulBuilder(
                                                        builder: (BuildContext
                                                                context,
                                                            StateSetter
                                                                setStateModal) {
                                                          return Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        20,
                                                                    vertical:
                                                                        30),
                                                            child: Stack(
                                                              clipBehavior:
                                                                  Clip.none,
                                                              alignment:
                                                                  Alignment
                                                                      .topCenter,
                                                              children: [
                                                                Container(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .only(
                                                                          top:
                                                                              35),
                                                                  color: Colors
                                                                      .transparent,
                                                                  child:
                                                                      Container(
                                                                    padding: const EdgeInsets
                                                                        .only(
                                                                        top: 8),
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              14),
                                                                      color: Colors
                                                                          .white,
                                                                    ),
                                                                    child:
                                                                        Column(
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .min,
                                                                      children: [
                                                                        SizedBox(
                                                                            height:
                                                                                MediaQuery.sizeOf(context).height * 0.03),
                                                                        ListView
                                                                            .builder(
                                                                          shrinkWrap:
                                                                              true,
                                                                          physics:
                                                                              const NeverScrollableScrollPhysics(),
                                                                          itemCount:
                                                                              vehicleList.length,
                                                                          itemBuilder:
                                                                              (context, index) {
                                                                            final item =
                                                                                vehicleList[index];
                                                                            final isChecked =
                                                                                selectedValues.contains(item);

                                                                            return Theme(
                                                                              data: ThemeData(
                                                                                visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
                                                                              ),
                                                                              child: CheckboxListTile(
                                                                                activeColor: AppColors.secondary_color,
                                                                                checkColor: Colors.white,
                                                                                controlAffinity: ListTileControlAffinity.leading,
                                                                                title: Text(
                                                                                  item,
                                                                                  style: GoogleFonts.nunito(
                                                                                    fontSize: 18,
                                                                                    fontWeight: FontWeight.w500,
                                                                                    color: Colors.black,
                                                                                  ),
                                                                                ),
                                                                                value: isChecked,
                                                                                onChanged: (bool? value) {
                                                                                  setStateModal(() {
                                                                                    if (value!) {
                                                                                      selectedValues.add(item);
                                                                                      vehicles_types.add(item);
                                                                                    } else {
                                                                                      selectedValues.remove(item);
                                                                                      vehicles_types.remove(item);
                                                                                    }

                                                                                    vehicleController.text = selectedValues.isEmpty ? 'select' : selectedValues.join(', ');
                                                                                  });
                                                                                },
                                                                              ),
                                                                            );
                                                                          },
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                                Positioned(
                                                                  top: 0,
                                                                  left: MediaQuery.sizeOf(
                                                                              context)
                                                                          .width *
                                                                      0.35,
                                                                  child:
                                                                      GestureDetector(
                                                                    onTap: () {
                                                                      Navigator.pop(
                                                                          context);
                                                                    },
                                                                    child:
                                                                        Material(
                                                                      color: Colors
                                                                          .transparent,
                                                                      child:
                                                                          Card(
                                                                        shape:
                                                                            const StadiumBorder(),
                                                                        elevation:
                                                                            10.0,
                                                                        child:
                                                                            CircleAvatar(
                                                                          radius:
                                                                              30,
                                                                          backgroundColor:
                                                                              Colors.white,
                                                                          child:
                                                                              CircleAvatar(
                                                                            radius:
                                                                                20,
                                                                            backgroundColor:
                                                                                AppColors.secondary_color.withOpacity(0.5),
                                                                            child:
                                                                                const Icon(
                                                                              Icons.close,
                                                                              color: Colors.white,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          );
                                                        },
                                                      );
                                                    },
                                                  );
                                                },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                              //    NewverifyFormField(
                              //   isResubmit: widget.isResubmit,
                              //   title:
                              //       'Vehicles Owned', // add result to occupantType var
                              //   isMandatory: true,
                              //   list: vehicleList,
                              //   selectedValue: vechileType,
                              //   controller: vehicleController,
                              //   onChanged: (value) {
                              //     setState(() {
                              //       vechileType = value;
                              //     });
                              //   },
                              // ),
                              SizedBox(
                                height: 10,
                              ),
                              Text('Additional Information (if any)',
                                  style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14.px,
                                      color: widget.isHighlight!
                                          ? Colors.black
                                          : Colors.black.withOpacity(.5))),
                              SizedBox(
                                height: 10,
                              ),
                              Column(
                                children: [
                                  SizedBox(
                                      // height: 50,
                                      child: TextFormField(
                                    textInputAction: TextInputAction.done,
                                    initialValue: additionalInformation,
                                    enabled: widget.isResubmit ==
                                        false, // Only editable when isResubmit is false
                                    maxLines: 3,
                                    onChanged: (value) {
                                      setState(() {
                                        additionalInformation = value;
                                      });
                                    },
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                          RegExp(r"[a-zA-Z0-9\s@&_,-\.']")),
                                    ],
                                    decoration: InputDecoration(
                                      fillColor: Colors.white,
                                      filled: true,
                                      hintText: "Enter here...",
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(5),
                                        borderSide: const BorderSide(
                                            color: Color(0XFFC7D5FF)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(5),
                                        borderSide: const BorderSide(
                                            color: Color(0XFFC7D5FF)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(5),
                                        borderSide: const BorderSide(
                                            color: Color(0XFFC7D5FF), width: 2),
                                      ),
                                      disabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(5),
                                        borderSide: const BorderSide(
                                            color: Color(0XFFC7D5FF),
                                            width:
                                                1.5), // Grey border for disabled state
                                      ),
                                    ),
                                  )),
                                ],
                              ),
                              if (widget.isResubmit != null &&
                                  widget.isResubmit!)
                                SizedBox(
                                  height: 10,
                                ),
                              if (widget.isResubmit != null &&
                                  widget.isResubmit!)
                                Row(
                                  children: [
                                    Text('Answer Query',
                                        style: GoogleFonts.nunito(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14.px,
                                            color: widget.isHighlight!
                                                ? Colors.black
                                                : Colors.black
                                                    .withOpacity(.5))),
                                    Text('*', style: AppTextStyles.isMandatory),
                                  ],
                                ),
                              if (widget.isResubmit != null &&
                                  widget.isResubmit!)
                                SizedBox(
                                  height: 10,
                                ),
                              if (widget.isResubmit != null &&
                                  widget.isResubmit!)
                                Column(
                                  children: [
                                    SizedBox(
                                      // height: 50,
                                      child: TextFormField(
                                        // enabled: widget.isFreeze,
                                        textInputAction: TextInputAction.done,
                                        maxLines: 3,
                                        onChanged: (value) {
                                          setState(() {
                                            rejectReason = value;
                                          });
                                        },
                                        inputFormatters: [
                                          FilteringTextInputFormatter.allow(
                                            RegExp(
                                                r"[a-zA-Z0-9\s@&_.,'!?():;\/\-+*=<>#%^$|\\[\]{}]"),
                                          ),
                                        ],
                                        decoration: InputDecoration(
                                          fillColor: Colors.white,
                                          filled: true,
                                          hintText: "Enter here...",
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(5),
                                            borderSide: const BorderSide(
                                                color: Color(0XFFC7D5FF)),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(5),
                                            borderSide: const BorderSide(
                                                color: Color(0XFFC7D5FF)),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(5),
                                            borderSide: const BorderSide(
                                                color: Color(0XFFC7D5FF),
                                                width: 2),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              if (widget.isResubmit != null &&
                                  widget.isResubmit!)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                            "${_getResubmitMessage(widget.resubmitCount)}",
                                            style: AppTextStyles.inputForm),
                                      ),
                                          GestureDetector(
                                            onTap: () {
                                                               showModalBottomSheet(
                                  context: context,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(20)),
                                  ),
                                  backgroundColor: Colors.white,
                                  builder: (BuildContext context) {
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Container(
                                        color: Colors.white,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                SizedBox(
                                                  height: 5.59,
                                                ),
                                                Container(
                                                  width: 54,
                                                  height: 10,
                                                  decoration: BoxDecoration(
                                                      color: AppColors
                                                          .textfield_color,
                                                      border: Border(),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              25)),
                                                ),
                                                SizedBox(
                                                  height: 20,
                                                ),
                                                Text('Please note',
                                                    textAlign: TextAlign.center,
                                                    style: GoogleFonts.nunito(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 20.px,
                                                        color: Colors.black)),
                                                SizedBox(
                                                  height: 8,
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          left: 7, right: 7),
                                                  child: Text(
                                                      "You can send up to 3 queries per request. After the third, the system will automatically reject the request.",
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: GoogleFonts.nunito(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          fontSize: 14.px,
                                                          color: Colors.black)),
                                                ),
                                                SizedBox(
                                                  height: 15,
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    Navigator.pop(context);
                                                  },
                                                  child: Container(
                                                    width: 110,
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 20,
                                                            vertical: 8),
                                                    decoration: BoxDecoration(
                                                        color: AppColors
                                                            .secondary_color,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                    12.0)),
                                                    child: Center(
                                                      child: Text(
                                                        'Got it',
                                                        style:
                                                            GoogleFonts.nunito(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                fontSize: 20.px,
                                                                color: Colors
                                                                    .white),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: 20,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                                            },
                                            child: Icon(Icons.info, color: AppColors.secondary_color,)),
                                    ],
                                  ),
                                ),
                              SizedBox(
                                height: 20,
                              )
                              // SvgPicture.asset('assets/login_bg1.svg'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (!_isKeyboardVisible)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          InkWell(
                            onTap: () async {
                              Navigator.pop(context);
                            },
                            child: Card(
                              elevation: 10.0,
                              child: Container(
                                height: 53,
                                width: 130,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 25, vertical: 0),
                                decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(8)),
                                    color: Colors.white,
                                    border: Border.all(
                                        color: AppColors.secondary_color,
                                        width: 2.0),
                                    boxShadow: [
                                      BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 1)
                                    ]),
                                child: Center(
                                  child: Text('Back',
                                      style: GoogleFonts.nunito(
                                        fontSize: 18,
                                        color: AppColors.secondary_color,
                                        fontWeight: FontWeight.w700,
                                      )),
                                ),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () async {
                              KeyboardUtil.hideKeyboard(context);
                              if (jobStatus == "") {
                                SnackBarUtils.showErrorSnackBar(context,
                                    "Please select the Employment status ");
                              } else if (!_isPG && ocupantType == "") {
                                SnackBarUtils.showErrorSnackBar(
                                    context, "Please select the occupant type");
                              } else if (!_isPG && adultCount == 0) {
                                SnackBarUtils.showErrorSnackBar(
                                    context, "Enter the number of adults");
                              } else if (!_isPG && dietryPrefrence == "") {
                                SnackBarUtils.showErrorSnackBar(
                                    context, "Please select the Food Type");
                              } else if (_isPG &&
                                  selectedRoomCategories.isEmpty) {
                                SnackBarUtils.showErrorSnackBar(context,
                                    "Please select the room categories");
                              } else if (_isPG && gender == "") {
                                SnackBarUtils.showErrorSnackBar(
                                    context, "Please select the gender");
                              } else if (widget.isResubmit! &&
                                  rejectReason == "") {
                                // if (rejectReason == "") {
                                SnackBarUtils.showErrorSnackBar(
                                    context, "Enter the reason for Query");

                                // }
                              } else {
                                _agreeBottomModel(context);
                              }
                            },
                            child: Card(
                              elevation: 10.0,
                              child: Container(
                                height: 53,
                                width: 140,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 25, vertical: 0),
                                decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(8)),
                                    color: AppColors.secondary_color,
                                    border: Border.all(
                                        color: AppColors.secondary_color,
                                        width: 2.0),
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

                    // SingleButton(
                    //   title: "Submit",
                    //   onPress: () {
                    //   KeyboardUtil.hideKeyboard(context);
                    //   if (jobStatus == "") {
                    //     SnackBarUtils.showErrorSnackBar(context,
                    //         "Please select the Employment status ");
                    //   } else if (!_isPG && ocupantType == "") {
                    //     SnackBarUtils.showErrorSnackBar(
                    //         context, "Please select the occupant type");
                    //   } else if (!_isPG && adultCount == 0) {
                    //     SnackBarUtils.showErrorSnackBar(
                    //         context, "Please add the adult count");
                    //   } else if (!_isPG && dietryPrefrence == "") {
                    //     SnackBarUtils.showErrorSnackBar(
                    //         context, "Please select the Food preference");
                    //   } else if (_isPG && selectedRoomCategories.isEmpty) {
                    //     SnackBarUtils.showErrorSnackBar(
                    //         context, "Please select the room categories");
                    //   } else if (_isPG && gender == "") {
                    //     SnackBarUtils.showErrorSnackBar(
                    //         context, "Please select the gender");
                    //   } else {
                    //     _agreeBottomModel(context);
                    //   }
                    // },
                    // ),
                  ],
                ),
        ),
        Positioned(
          top: 5,
          left: MediaQuery.sizeOf(context).width * 0.35,
          child: CircleAvatar(
            radius: 40,
            backgroundColor: Colors.grey.withOpacity(0.6),
            child: CircleAvatar(
              radius: 35,
              backgroundColor: AppColors.secondary_color.withOpacity(0.8),
              // backgroundImage: CachedNetworkImageProvider(url),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(45),
                child: isLoading
                    ? Center(
                        child: SizedBox.shrink(),
                      )
                    :
                    // CachedNetworkImage(
                    //     imageUrl:
                    //         "${profile!.data!.userdetails!.profileImages!}",
                    //     fit: BoxFit.fitWidth,
                    //     errorWidget: (context, url, error) => Icon(
                    //       Icons.person,
                    //       color: Colors.white,
                    //     ),
                    //   ),
                    CachedNetworkImage(
                        fit: BoxFit.cover,
                        width: 73,
                        height: 73,
                        imageUrl:
                            "${profile!.data!.userdetails!.profileImages!}?v=${DateTime.now().millisecondsSinceEpoch}",
                        errorWidget: (context, url, error) => CircleAvatar(
                            radius: 58,
                            //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                            backgroundImage:
                                AssetImage('assets/guest_profile.png')
                                    as ImageProvider),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCounterWidget({
    required String title,
    required int count,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
    bool? isResubmit,
  }) {
    return Column(
      children: [
        Container(
          width: MediaQuery.sizeOf(context).width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.0),
            color: Colors.white,
          ),
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: isResubmit == true ? null : onDecrement,
                    child: Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                          color: Color(0XFFDBE3FF),
                          borderRadius: BorderRadius.circular(30),
                          // border:
                          //     Border.all(color: Colors.black.withOpacity(0.5)),
                          shape: BoxShape.rectangle),
                      child: Icon(
                        Icons.remove,
                        size: 20,
                        color: AppColors.secondary_color,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.sizeOf(context).width * 0.02),
                    child: Container(
                      child: Text(count.toString(),
                          textScaleFactor: 1.4,
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w500, color: Colors.grey)),
                    ),
                  ),
                  SizedBox(width: 10),
                  InkWell(
                    onTap: isResubmit == true ? null : onIncrement,
                    child: Container(
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                          color: Color(0XFFDBE3FF),
                          borderRadius: BorderRadius.circular(30),
                          // border:
                          //     Border.all(color: Colors.black.withOpacity(0.5)),
                          shape: BoxShape.rectangle),
                      child: Icon(
                        Icons.add,
                        size: 20,
                        color: AppColors.secondary_color,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                width: 85,
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color(0XFFDBE3FF),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text('$title  ',
                    textAlign: TextAlign.center,
                    textScaleFactor: 1.2,
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500, color: Colors.black)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
