import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/savedVerificationDetailsModal.dart';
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
      required this.resubmitCount});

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
  final List<String> occupantTypesList = ['Family', 'Bachelor', 'Female Tenants'];
  final List<String> dietList = ['Vegetarian', 'Non-Vegetarian', 'Flexitarian'];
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
      vehicleController.text = "--select--";
      dietController.text = "--select--";
      physicalChallengeController.text = "--select--";
      jobStatusController.text = "--select--";
      occupantTypeController.text = "--select--";
      roomCategoryController.text = "--select--";
      genderController.text = "--select--";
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
      }
       else if(value == 400){
        widget.isResubmit == true && widget.resubmitCount >= 4 ? widget.onReSubmitCalculation!() : null;
      }
       else {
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
          );
        });
  }

  String _getResubmitMessage(int resubmitCount) {
    switch (resubmitCount) {
      case 1:
        return "This is your second attempt. Please review all details carefully before submitting. You have 2 attempts remaining.";
      case 2:
        return "This is your third attempt. Please review all details carefully before submitting. You have one attempt remaining.";
      case 3:
        return "This is your final attempt. Ensure all details are correct, or the property will be rejected.";
      default:
        return ""; // Default message if resubmitCount is not 2, 3, or 4.
    }
  }

  @override
  Widget build(BuildContext context) {
    return  Stack(
            children: [
              Container(
                height: MediaQuery.sizeOf(context).height * 0.8,
                width: MediaQuery.sizeOf(context).width * 0.90,
                margin: EdgeInsets.only(
                    top: MediaQuery.sizeOf(context).height * 0.05),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(
                    Radius.circular(8),
                  ),
                ),
                child:
                 isLoading
              ? Center(
                  child: CustomLoader(),
                )
              :
                 Column(
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: CloseButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    Center(
                      child: Text(
                        "Tenant information",
                        style: AppTextStyles.inputForm
                      ),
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
                                selectedValue: jobStatus,
                                title:
                                    'Employment status', // add result to jobStatus var
                                isMandatory: true,
                                list: jobTypesList,
                                controller: jobStatusController,
                                onChanged: (value) {
                                  setState(() {
                                    jobStatus = value;
                                  });
                                },
                              ),

                              if (_isPG && widget.propertyroomCategry == null)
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
                                            Text(
                                              'Room type',
                                              style: AppTextStyles.wowId()
                                            ),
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
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(12)),
                                              borderSide: BorderSide.none,
                                            ),
                                            fillColor: Color.fromRGBO(
                                                217, 217, 217, 0.2),
                                            filled: true,
                                            suffixIcon:
                                                Icon(Icons.keyboard_arrow_down),
                                          ),
                                          readOnly: true,
                                          onTap: () async {
                                            final result =
                                                await showModalBottomSheet(
                                              backgroundColor:
                                                  Colors.transparent,
                                              context: context,
                                              builder: (BuildContext context) {
                                                return StatefulBuilder(
                                                  builder: (BuildContext
                                                          context,
                                                      StateSetter setState) {
                                                    return Padding(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 20,
                                                              vertical: 30),
                                                      child: Stack(
                                                        clipBehavior: Clip.none,
                                                        alignment:
                                                            Alignment.topCenter,
                                                        children: [
                                                          Container(
                                                            padding:
                                                                EdgeInsets.only(
                                                              top: 35,
                                                            ),
                                                            color: Colors
                                                                .transparent,
                                                            child: Container(
                                                              padding: EdgeInsets
                                                                  .only(top: 8),
                                                              decoration:
                                                                  BoxDecoration(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                  14,
                                                                ),
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                              child: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  SizedBox(
                                                                    height: MediaQuery.sizeOf(context)
                                                                            .height *
                                                                        0.03,
                                                                  ),
                                                                  ListView
                                                                      .builder(
                                                                    shrinkWrap:
                                                                        true,
                                                                    physics:
                                                                        NeverScrollableScrollPhysics(),
                                                                    itemCount: widget.propertyroomCategry !=
                                                                            null
                                                                        ? widget
                                                                            .propertyroomCategry!
                                                                            .length
                                                                        : roomCategoryTypes
                                                                            .length,
                                                                    itemBuilder:
                                                                        (context,
                                                                            index) {
                                                                      final item =
                                                                          roomCategoryTypes[
                                                                              index];
                                                                      bool
                                                                          isChecked =
                                                                          selectedRoomCategories
                                                                              .contains(item.name);
                                                                      print(
                                                                          "getting same value==>${selectedRoomCategories}");
                                                                      return Theme(
                                                                        data: ThemeData(
                                                                            visualDensity:
                                                                                VisualDensity(horizontal: -4, vertical: -4)),
                                                                        child:
                                                                            CheckboxListTile(
                                                                          activeColor:
                                                                              AppColors.secondary_color,
                                                                          checkColor:
                                                                              Colors.white,
                                                                          controlAffinity:
                                                                              ListTileControlAffinity.leading,
                                                                          title:
                                                                              Text(
                                                                            item.name,
                                                                            style:
                                                                                GoogleFonts.nunito(
                                                                              fontSize: 18,
                                                                              fontWeight: FontWeight.w500,
                                                                              color: Colors.black,
                                                                            ),
                                                                          ),
                                                                          value:
                                                                              isChecked,
                                                                          onChanged:
                                                                              (bool? value) {
                                                                            setState(() {
                                                                              if (value!) {
                                                                                print("getting values==>${value}");
                                                                                selectedRoomCategories.add(item.name);
                                                                                // Add to your list
                                                                              } else {
                                                                                selectedRoomCategories.remove(item.name);
                                                                                // selectedValues.remove(item);
                                                                                // vehicles_types.remove(item); // Remove from your list
                                                                              }
                                                                              roomCategoryController.text = selectedRoomCategories.toList().join(', ');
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
                                                              child: Material(
                                                                color: Colors
                                                                    .transparent,
                                                                child: Card(
                                                                  shape:
                                                                      StadiumBorder(),
                                                                  elevation:
                                                                      10.0,
                                                                  child:
                                                                      CircleAvatar(
                                                                    radius: 30,
                                                                    backgroundColor:
                                                                        Colors
                                                                            .white,
                                                                    child:
                                                                        CircleAvatar(
                                                                      radius:
                                                                          20,
                                                                      backgroundColor: AppColors
                                                                          .secondary_color
                                                                          .withOpacity(
                                                                              0.8),
                                                                      child:
                                                                          Icon(
                                                                        Icons
                                                                            .close,
                                                                        color: Colors
                                                                            .white,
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
                                            Text(
                                              'Room type',
                                              style: AppTextStyles.wowId()
                                            ),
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
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(12)),
                                              borderSide: BorderSide.none,
                                            ),
                                            fillColor: Color.fromRGBO(
                                                217, 217, 217, 0.2),
                                            filled: true,
                                            suffixIcon:
                                                Icon(Icons.keyboard_arrow_down),
                                          ),
                                          readOnly: true,
                                          onTap: () async {
                                            final result =
                                                await showModalBottomSheet(
                                              backgroundColor:
                                                  Colors.transparent,
                                              context: context,
                                              builder: (BuildContext context) {
                                                return StatefulBuilder(
                                                  builder: (BuildContext
                                                          context,
                                                      StateSetter setState) {
                                                    return Padding(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 20,
                                                              vertical: 30),
                                                      child: Stack(
                                                        clipBehavior: Clip.none,
                                                        alignment:
                                                            Alignment.topCenter,
                                                        children: [
                                                          Container(
                                                            padding:
                                                                EdgeInsets.only(
                                                              top: 35,
                                                            ),
                                                            color: Colors
                                                                .transparent,
                                                            child: Container(
                                                              padding: EdgeInsets
                                                                  .only(top: 8),
                                                              decoration:
                                                                  BoxDecoration(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                  14,
                                                                ),
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                              child: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  SizedBox(
                                                                    height: MediaQuery.sizeOf(context)
                                                                            .height *
                                                                        0.03,
                                                                  ),
                                                                  ListView
                                                                      .builder(
                                                                    shrinkWrap:
                                                                        true,
                                                                    physics:
                                                                        NeverScrollableScrollPhysics(),
                                                                    itemCount: widget.propertyroomCategry !=
                                                                            null
                                                                        ? widget
                                                                            .propertyroomCategry!
                                                                            .length
                                                                        : roomCategoryTypes
                                                                            .length,
                                                                    itemBuilder:
                                                                        (context,
                                                                            index) {
                                                                      final item =
                                                                          widget
                                                                              .propertyroomCategry![index];
                                                                      bool
                                                                          isChecked =
                                                                          selectedRoomCategories
                                                                              .contains(item);
                                                                      print(
                                                                          "getting same value==>${selectedRoomCategories}");
                                                                      return Theme(
                                                                        data: ThemeData(
                                                                            visualDensity:
                                                                                VisualDensity(horizontal: -4, vertical: -4)),
                                                                        child:
                                                                            CheckboxListTile(
                                                                          activeColor:
                                                                              AppColors.secondary_color,
                                                                          checkColor:
                                                                              Colors.white,
                                                                          controlAffinity:
                                                                              ListTileControlAffinity.leading,
                                                                          title:
                                                                              Text(
                                                                            item,
                                                                            style:
                                                                                GoogleFonts.nunito(
                                                                              fontSize: 18,
                                                                              fontWeight: FontWeight.w500,
                                                                              color: Colors.black,
                                                                            ),
                                                                          ),
                                                                          value:
                                                                              isChecked,
                                                                          onChanged:
                                                                              (bool? value) {
                                                                            setState(() {
                                                                              if (value!) {
                                                                                print("getting values==>${value}");
                                                                                selectedRoomCategories.add(item);
                                                                                // Add to your list
                                                                              } else {
                                                                                selectedRoomCategories.remove(item);
                                                                                // selectedValues.remove(item);
                                                                                // vehicles_types.remove(item); // Remove from your list
                                                                              }
                                                                              roomCategoryController.text = selectedRoomCategories.toList().join(', ');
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
                                                              child: Material(
                                                                color: Colors
                                                                    .transparent,
                                                                child: Card(
                                                                  shape:
                                                                      StadiumBorder(),
                                                                  elevation:
                                                                      10.0,
                                                                  child:
                                                                      CircleAvatar(
                                                                    radius: 30,
                                                                    backgroundColor:
                                                                        Colors
                                                                            .white,
                                                                    child:
                                                                        CircleAvatar(
                                                                      radius:
                                                                          20,
                                                                      backgroundColor: AppColors
                                                                          .secondary_color
                                                                          .withOpacity(
                                                                              0.8),
                                                                      child:
                                                                          Icon(
                                                                        Icons
                                                                            .close,
                                                                        color: Colors
                                                                            .white,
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
                                  title:
                                      'Occupant type', // add result to occupantType var
                                  isMandatory: true,
                                  list: occupantTypesList,
                                  selectedValue: "",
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
                                          'No of occupants',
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
                                    Text(
                                      'Above 18 years',
                                      style: GoogleFonts.nunito(
                                          color: AppColors.secondary_color,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500),
                                    )
                                  ],
                                ),
                              if (!_isPG)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10.0),
                                  child: _buildCounterWidget(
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
                              if (!_isPG)
                                Visibility(
                                  visible: ocupantType == 'Family',
                                  child: SizedBox(
                                    height: 10,
                                  ),
                                ),
                              if (!_isPG)
                                Visibility(
                                  visible: ocupantType == 'Family',
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      'Below 18 years',
                                      style: GoogleFonts.nunito(
                                          color: AppColors.secondary_color,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ),
                              if (!_isPG)
                                Visibility(
                                  visible: ocupantType == 'Family',
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10.0),
                                    child: _buildCounterWidget(
                                      title: 'Kids',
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
                                  title:
                                      'Food preference', // add result to occupantType var
                                  isMandatory: true,
                                  list: dietList,
                                  controller: dietController,
                                  selectedValue: "",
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
                                          'Vehicle type ', //Vechicle Type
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
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(12)),
                                              borderSide: BorderSide.none,
                                            ),
                                            fillColor: Color.fromRGBO(
                                                217, 217, 217, 0.2),
                                            filled: true,
                                            suffixIcon:
                                                Icon(Icons.keyboard_arrow_down),
                                          ),
                                          readOnly: true,
                                          onTap: () async {
                                            final result =
                                                await showModalBottomSheet(
                                              backgroundColor:
                                                  Colors.transparent,
                                              context: context,
                                              builder: (BuildContext context) {
                                                return StatefulBuilder(
                                                  builder: (BuildContext
                                                          context,
                                                      StateSetter setState) {
                                                    return Padding(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 20,
                                                              vertical: 30),
                                                      child: Stack(
                                                        clipBehavior: Clip.none,
                                                        alignment:
                                                            Alignment.topCenter,
                                                        children: [
                                                          Container(
                                                            padding:
                                                                EdgeInsets.only(
                                                              top: 35,
                                                            ),
                                                            color: Colors
                                                                .transparent,
                                                            child: Container(
                                                              padding: EdgeInsets
                                                                  .only(top: 8),
                                                              decoration:
                                                                  BoxDecoration(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                  14,
                                                                ),
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                              child: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  SizedBox(
                                                                    height: MediaQuery.sizeOf(context)
                                                                            .height *
                                                                        0.03,
                                                                  ),
                                                                  ListView
                                                                      .builder(
                                                                    shrinkWrap:
                                                                        true,
                                                                    physics:
                                                                        NeverScrollableScrollPhysics(),
                                                                    itemCount:
                                                                        vehicleList
                                                                            .length,
                                                                    itemBuilder:
                                                                        (context,
                                                                            index) {
                                                                      final item =
                                                                          vehicleList[
                                                                              index];
                                                                      bool
                                                                          isChecked =
                                                                          selectedValues
                                                                              .contains(item);
                                                                      return Theme(
                                                                        data: ThemeData(
                                                                            visualDensity:
                                                                                VisualDensity(horizontal: -4, vertical: -4)),
                                                                        child:
                                                                            CheckboxListTile(
                                                                          activeColor:
                                                                              AppColors.secondary_color,
                                                                          checkColor:
                                                                              Colors.white,
                                                                          controlAffinity:
                                                                              ListTileControlAffinity.leading,
                                                                          title:
                                                                              Text(
                                                                            item,
                                                                            style:
                                                                                GoogleFonts.nunito(
                                                                              fontSize: 18,
                                                                              fontWeight: FontWeight.w500,
                                                                              color: Colors.black,
                                                                            ),
                                                                          ),
                                                                          value:
                                                                              isChecked,
                                                                          onChanged:
                                                                              (bool? value) {
                                                                            setState(() {
                                                                              if (value!) {
                                                                                selectedValues.add(item);
                                                                                vehicles_types.add(item); // Add to your list
                                                                              } else {
                                                                                selectedValues.remove(item);
                                                                                vehicles_types.remove(item); // Remove from your list
                                                                              }
                                                                              vehicleController.text = selectedValues.toList().join(', ');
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
                                                              child: Material(
                                                                color: Colors
                                                                    .transparent,
                                                                child: Card(
                                                                  shape:
                                                                      StadiumBorder(),
                                                                  elevation:
                                                                      10.0,
                                                                  child:
                                                                      CircleAvatar(
                                                                    radius: 30,
                                                                    backgroundColor:
                                                                        Colors
                                                                            .white,
                                                                    child:
                                                                        CircleAvatar(
                                                                      radius:
                                                                          20,
                                                                      backgroundColor: AppColors
                                                                          .secondary_color
                                                                          .withOpacity(
                                                                              0.5),
                                                                      child:
                                                                          Icon(
                                                                        Icons
                                                                            .close,
                                                                        color: Colors
                                                                            .white,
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

                              SizedBox(
                                height: 10,
                              ),
                              Text('Additional information (if any)',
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
                                      // enabled: widget.isFreeze,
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
                                        fillColor:
                                            Color.fromRGBO(217, 217, 217, 0.2),
                                        filled: true,
                                        hintText: "Enter here...",
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide.none,
                                          borderRadius:
                                              BorderRadius.circular(12.0),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (widget.isResubmit != null &&
                                  widget.isResubmit!)
                                SizedBox(
                                  height: 10,
                                ),
                              if (widget.isResubmit != null &&
                                  widget.isResubmit!)
                                Text('Resubmit reason (if any)',
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14.px,
                                        color: widget.isHighlight!
                                            ? Colors.black
                                            : Colors.black.withOpacity(.5))),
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
                                              RegExp(r"[a-zA-Z0-9\s@&_,-\.']")),
                                        ],
                                        decoration: InputDecoration(
                                          fillColor: Color.fromRGBO(
                                              217, 217, 217, 0.2),
                                          filled: true,
                                          hintText: "Enter here...",
                                          enabledBorder: OutlineInputBorder(
                                            borderSide: BorderSide.none,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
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
                                  child: Text(
                                    "Note : ${_getResubmitMessage(widget.resubmitCount)}",
                                    style: AppTextStyles.inputForm
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (!_isKeyboardVisible)
                      SingleButton(
                        title: "Submit",
                        onPress: () {
                          KeyboardUtil.hideKeyboard(context);
                          if (jobStatus == "") {
                            SnackBarUtils.showErrorSnackBar(context,
                                "Please select the Employment status ");
                          } else if (!_isPG && ocupantType == "") {
                            SnackBarUtils.showErrorSnackBar(
                                context, "Please select the occupant type");
                          } else if (!_isPG && adultCount == 0) {
                            SnackBarUtils.showErrorSnackBar(
                                context, "Please add the adult count");
                          } else if (!_isPG && dietryPrefrence == "") {
                            SnackBarUtils.showErrorSnackBar(
                                context, "Please select the Food preference");
                          } else if (_isPG && selectedRoomCategories.isEmpty) {
                            SnackBarUtils.showErrorSnackBar(
                                context, "Please select the room categories");
                          } else if (_isPG && gender == "") {
                            SnackBarUtils.showErrorSnackBar(
                                context, "Please select the gender");
                          } else {
                            _agreeBottomModel(context);
                          }
                        },
                      ),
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
                      child:
                       isLoading
              ? Center(
                  child:SizedBox.shrink(),
                )
              :
                       CachedNetworkImage(
                        imageUrl:
                            "${profile!.data!.userdetails!.profileImages!}",
                        fit: BoxFit.fitWidth,
                        errorWidget: (context, url, error) => Icon(
                          Icons.person,
                          color: Colors.white,
                        ),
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
  }) {
    return Column(
      children: [
        Container(
          width: MediaQuery.sizeOf(context).width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.0),
            color: Color.fromRGBO(217, 217, 217, 0.2),
          ),
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$title  ',
                  textScaleFactor: 1.2,
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500, color: Colors.black)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: onDecrement,
                    child: Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          border:
                              Border.all(color: Colors.black.withOpacity(0.5)),
                          shape: BoxShape.rectangle),
                      child: Icon(
                        Icons.remove,
                        size: 20,
                      ),
                    ),
                  ),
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
                  InkWell(
                    onTap: onIncrement,
                    child: Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          border:
                              Border.all(color: Colors.black.withOpacity(0.5)),
                          shape: BoxShape.rectangle),
                      child: Icon(
                        Icons.add,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
