import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/modal/savedVerificationDetailsModal.dart';
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/modal/verification_autoFillList_model.dart';
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/custom_dialog_box.dart';

import 'package:who_we/utils/keyboardUtils.dart';
import 'package:who_we/utils/new_preview_field.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/bottom_modals/agreeBottomModel.dart';
import 'package:who_we/view/bottom_modals/submittedModel.dart';
import 'package:who_we/view/multi_select_dropdown.dart';
import 'package:who_we/view/newAddProp/util_addProperty_form.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/new_pg_list_screen.dart';
import 'package:who_we/view/pg/submit_dialog_box.dart';
import 'package:who_we/view/verification/state_management/tenant_enquiries_state.dart';
import 'package:who_we/widgets/customLoader.dart';

class VerifyPreview extends ConsumerStatefulWidget {
  int propertyId;
  int userId;
  final bool? isResubmit;
  final Pending? verification;
  final String? category;
  final List<String>? propertyroomCategry;
  final int resubmitCount;
  final VoidCallback? onReSubmitCalculation;
  final SavedVerificationData? savedVerificationData;
  final int? verificationId;

  VerifyPreview(
      {super.key,
      required this.ishandleShow,
      this.isFreeze,
      this.isHighlight,
      this.verification,
      required this.propertyId,
      required this.userId,
      this.isResubmit,
      this.propertyroomCategry,
      this.category,
      this.onReSubmitCalculation,
      required this.resubmitCount,
      this.verificationId,
      this.savedVerificationData});

  final ishandleShow;
  final bool? isHighlight;
  final bool? isFreeze;

  @override
  ConsumerState<VerifyPreview> createState() => _VerifyPreviewState();
}

class _VerifyPreviewState extends ConsumerState<VerifyPreview>
    with WidgetsBindingObserver {
  TextEditingController jobStatusController = TextEditingController();
  TextEditingController occupantTypeController = TextEditingController();
  TextEditingController physicalChallengeController = TextEditingController();
  TextEditingController vehicleController = TextEditingController();
  TextEditingController dietController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneNoController = TextEditingController();
  final List<String> phyChallengeList = ['Yes', 'No'];
  final List<String> jobTypesList = ['Employed', 'Business', 'Student'];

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
  bool isLoading = false;

  bool _isKeyboardVisible = false;
  bool _isPG = false;

  //PG Module
  List<TenantType> roomCategoryTypes = [];
  List<String> selectedRoomCategories = [];
  final TextEditingController nameController = TextEditingController();
  List<TenantType> prefferedgenderTypes = [];
  TextEditingController genderController = TextEditingController();
  String gender = "";

  ViewProfileResponse? viewprofile;
  VerificationlistS? savedverification;
  SavedVerificationData? savedVerificationData;
  bool isLoading1 = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    getViewProfileData();
    setState(() {
      if (widget.verification != null) {
        jobStatusController.text = jobStatus;
        gender = widget.verification!.verification?.gender ?? '';
        genderController.text = widget.verification!.verification?.gender ?? '';
        selectedRoomCategories =
            widget.verification!.verification?.roomcategory ?? [];
        widget.verification?.verification?.additionalInformation != null
            ? additionalInformation =
                widget.verification!.verification!.additionalInformation!
            : '';
        nameController.text = widget.verification?.verification?.userName ?? '';
        emailController.text = widget.verification?.verification?.email ?? '';
        phoneNoController.text =
            widget.verification?.verification?.mobileNo ?? '';
      } else {
        vehicleController.text = "select";
        dietController.text = "select";
        physicalChallengeController.text = "select";
        jobStatusController.text = "select";
        occupantTypeController.text = "select";
        genderController.text = "Select";
      }
    });
    getSourcedata();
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

  Future<void> getViewProfileData() async {
    setState(() {
      isLoading = true;
    });

    await WebService.viewProfile(context).then((value) {
      setState(() {
        viewprofile = value;
        if (widget.verification == null) {
          nameController.text =
              '${viewprofile?.data?.userdetails?.firstName ?? ""} ${viewprofile?.data?.userdetails?.lastName ?? ''}';
          phoneNoController.text = value.data?.userdetails?.mobileNo ?? '';
          emailController.text = value.data?.userdetails?.email ?? '';
        }
        getSavedVerificationList();
        if (widget.verificationId != null && widget.verificationId != 0) {
          gettenantVerificationList();
        } else {
          isLoading = false;
        }
      });
    });
  }

  Future<void> gettenantVerificationList() async {
    try {
      await WebService.getSavedVerificationDetail(
              context, widget.verificationId!)
          .then((value) {
        setState(() {
          savedverification = value;
          isLoading = false;
        });
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print(e);
    }
  }

  Future<void> getSavedVerificationList() async {
    try {
      await WebService.getSavedVerificationDetails(context).then((value) {
        setState(() {
          savedVerificationData = value.data!;
        });
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> getSourcedata() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? roomCategoryType = await prefs.getString('roomCategory');
    String? prefferedgenderType = await prefs.getString('prefferedgender');

    if (roomCategoryType != null && prefferedgenderType != null) {
      List<dynamic> roomCategoryMaps = jsonDecode(roomCategoryType);
      List<dynamic> genderMaps = jsonDecode(prefferedgenderType);
      setState(() {
        _isPG = widget.category == "PG";
        roomCategoryTypes =
            roomCategoryMaps.map((map) => TenantType.fromJson(map)).toList();
        prefferedgenderTypes =
            genderMaps.map((map) => TenantType.fromJson(map)).toList();
      });
    }
  }

  Future<void> addVerification() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("home_verify_jobStatus", "");
    await prefs.setString("home_verify_ocupantType", "");
    await prefs.setString("home_verify_adultCount", "");

    if (!mounted) return;
    setState(() => isLoading1 = true);

    try {
      final value = await WebService.postVerification(
        widget.userId,
        widget.propertyId,
        jobStatus,
        additionalInformation,
        context,
        widget.isResubmit! ? rejectReason : "",
        emailController.text,
        phoneNoController.text,
        nameController.text,
        _isPG,
        selectedRoomCategories,
        gender,
        widget.isResubmit!,
      );

      if (value == 200) {
        _submittedBottomModel(context);
      } else if (value == 400) {
        if (widget.isResubmit == true && widget.resubmitCount >= 4) {
          widget.onReSubmitCalculation?.call();
        }
      } else {
        if (!mounted) return;
        Navigator.pop(context);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const NewDashBoard(
              isRegistered: true,
              isTenant: true,
              isOwner: false,
            ),
          ),
        );
      }
    } catch (e, st) {
      debugPrint("addVerification error: $e\n$st");
    } finally {
      if (mounted) {
        setState(() => isLoading1 = false);
      }
    }
  }

  void _submittedBottomModel(BuildContext context) {
    showModalBottomSheet(
      isDismissible: false,
      enableDrag: false,
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted && Navigator.of(context).canPop()) {
            if (widget.isResubmit == true) {
              Navigator.pop(context);
              Navigator.pop(context);
              ref
                  .read(tenantEnquiriesProvider.notifier)
                  .fetchVerificationList();
            } else {
              Navigator.pop(context);
              Navigator.pop(context);
              Navigator.pop(context);
            }
          }
        });

        return SubmitDialogBox(
          title1:
              '${widget.isResubmit ?? false ? 'Query' : 'Enquiry'} submitted successfully',
          title2: '\nWe\'ve shared your details with property owner.',
          subtitle: 'subtitle',
          btnName: 'OK',
          onTap: () async {
            if (widget.isResubmit == true) {
              Navigator.pop(context);
              Navigator.pop(context);
              ref
                  .read(tenantEnquiriesProvider.notifier)
                  .fetchVerificationList();
            } else {
              Navigator.pop(context);
              Navigator.pop(context);
              Navigator.pop(context);
            }
          },
          icon: const Icon(
            Icons.check,
            color: Colors.white,
          ),
          color: Colors.green,
        );
      },
    );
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
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.all(
              Radius.circular(8),
            ),
          ),
          child: isLoading
              ? const Center(
                  child: CustomLoader(),
                )
              : Column(
                  children: [
                    const SizedBox(height: 50),
                    Center(
                      child:
                          Text("Enquiry form", style: AppTextStyles.inputForm1),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Padding(
                        padding: MediaQuery.of(context).viewInsets,
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TenancyCustomTextField(
                                label: 'Name',
                                controller: nameController,
                                isMandatory: true,
                              ),
                              TenancyCustomTextField(
                                label: 'Email',
                                controller: emailController,
                                isMandatory: true,
                              ),
                              TenancyCustomTextField(
                                label: 'Phone Number',
                                controller: phoneNoController,
                                isMandatory: true,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'[0-9]')),
                                  LengthLimitingTextInputFormatter(10),
                                ],
                              ),
                              if (_isPG && widget.propertyroomCategry != null)
                                MultiSelectDropdown<String>(
                                  title: "Room Type",
                                  values: widget.propertyroomCategry ?? [],
                                  initialSelected: selectedRoomCategories,
                                  onChanged: (values) {
                                    setState(() {
                                      selectedRoomCategories = values;
                                    });
                                  },
                                  itemLabel: (value) => value,
                                ),
                              CustomDropdownField(
                                title: 'Gender',
                                isMandatory: true,
                                selectedValue: gender,
                                controller: genderController,
                                onChanged: (value) {
                                  setState(() {
                                    gender = value;
                                  });
                                },
                                items: genderList,
                                itemLabel: (String value) {
                                  return value;
                                },
                              ),
                              if (widget.isResubmit != null &&
                                  widget.isResubmit!)
                                const SizedBox(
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
                                const SizedBox(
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
                              const SizedBox(
                                height: 10,
                              ),
                              Text('Additional Information (if any)',
                                  style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14.px,
                                      color: widget.isHighlight!
                                          ? Colors.black
                                          : Colors.black.withOpacity(.5))),
                              const SizedBox(
                                height: 10,
                              ),
                              Column(
                                children: [
                                  SizedBox(
                                      child: TextFormField(
                                    textInputAction: TextInputAction.done,
                                    initialValue: additionalInformation,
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
                              const SizedBox(
                                height: 20,
                              )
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
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 25, vertical: 0),
                                decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(8)),
                                    color: Colors.white,
                                    border: Border.all(
                                        color: AppColors.app_primary_color,
                                        width: 2.0),
                                    boxShadow: [
                                      BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 1)
                                    ]),
                                child: Center(
                                  child: Text('Close',
                                      style: GoogleFonts.nunito(
                                        fontSize: 18,
                                        color: AppColors.app_primary_color,
                                        fontWeight: FontWeight.w700,
                                      )),
                                ),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () async {
                              if (isLoading1) return;
                              KeyboardUtil.hideKeyboard(context);
                              if (nameController.text.isEmpty) {
                                SnackBarUtils.showErrorSnackBar(
                                    context, "Please enter name");
                                return;
                              } else if (emailController.text.isEmpty) {
                                SnackBarUtils.showErrorSnackBar(
                                    context, "Please enter email id");
                                return;
                              }
                              if (phoneNoController.text.isEmpty) {
                                SnackBarUtils.showErrorSnackBar(
                                    context, "Please enter phone no");
                                return;
                              }
                              if (phoneNoController.text.isNotEmpty &&
                                  phoneNoController.text.length != 10) {
                                SnackBarUtils.showErrorSnackBar(
                                    context, "Please enter valid phone no");
                                return;
                              } else if (_isPG &&
                                  selectedRoomCategories.isEmpty) {
                                SnackBarUtils.showErrorSnackBar(
                                    context, "Please select the room type");
                                return;
                              } else if (_isPG && gender == "") {
                                SnackBarUtils.showErrorSnackBar(
                                    context, "Please select the gender");
                                return;
                              } else if (widget.isResubmit! &&
                                  rejectReason == "") {
                                SnackBarUtils.showErrorSnackBar(
                                    context, "Enter the answer for Query");
                                return;
                              } else {
                                addVerification();
                              }
                            },
                            child: Card(
                              elevation: 10.0,
                              child: Container(
                                height: 53,
                                width: 140,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 25, vertical: 0),
                                decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(8)),
                                    color: AppColors.app_primary_color,
                                    border: Border.all(
                                        color: AppColors.app_primary_color,
                                        width: 2.0),
                                    boxShadow: [
                                      BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 1)
                                    ]),
                                child: Center(
                                  child: isLoading1
                                      ? const CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 3,
                                        )
                                      : Text('Submit',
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
              child: ClipRRect(
                borderRadius: BorderRadius.circular(45),
                child: isLoading
                    ? const SizedBox.shrink()
                    : CachedNetworkImage(
                        fit: BoxFit.cover,
                        width: 73,
                        height: 73,
                        imageUrl:
                            viewprofile?.data?.userdetails?.profileImages ?? '',
                        cacheKey:
                            viewprofile?.data?.userdetails?.profileImages ?? '',
                        errorWidget: (context, url, error) {
                          CachedNetworkImage.evictFromCache(url);
                          return const CircleAvatar(
                            radius: 58,
                            backgroundImage:
                                AssetImage('assets/no_profile.jpg'),
                          );
                        }),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
