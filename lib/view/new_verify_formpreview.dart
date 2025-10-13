import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:share_plus/share_plus.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/propertyDetailModal.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/enrollmentForm.dart';
import 'package:who_we/utils/new_preview_field.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/new_enrollment_preview.dart';
import 'package:who_we/utils/no_leading_space_formatter.dart';

class PreViewSheet extends StatefulWidget {
  // final Pending pendingValue;
  final Pending varification;
  VoidCallback onAccept;
  VoidCallback onReject;

  // final int currentIdex;
  final int tabIndex;
  final Function getVerificationLists;
  final bool? next;
  VoidCallback onRefrence;
  final PropertyDetail? propertyDetail;

  PreViewSheet(
      {super.key,
      required this.onAccept,
      required this.onReject,
      required this.varification,
      // required this.currentIdex,
      required this.tabIndex,
      required this.getVerificationLists,
      this.next,
      required this.onRefrence,
      this.propertyDetail});

  @override
  State<PreViewSheet> createState() => _PreViewSheetState();
}

class _PreViewSheetState extends State<PreViewSheet> {
  TextEditingController controller = TextEditingController();
  Completer<String?> completer = Completer();
  late TextEditingController _startDate;
  late TextEditingController _endDate;
  late TextEditingController _planType;
  late TextEditingController _selectedRoomCategoryType;
  bool _isChecked = false;

  final _dateFormatter = MaskTextInputFormatter(
    mask: '## | ## | ####',
    type: MaskAutoCompletionType.eager,
    filter: {"#": RegExp(r'[0-9]')},
  );

  void _handleCheckboxChanged(bool value) {
    setState(() {
      _isChecked = value;
    });
  }

  @override
  void initState() {
    super.initState();
    _startDate = TextEditingController();
    _endDate = TextEditingController();
    _planType = TextEditingController();
    _selectedRoomCategoryType = TextEditingController();
  }

  @override
  void dispose() {
    _startDate.dispose();
    _endDate.dispose();
    _planType.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.8;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
      child: Container(
        margin: EdgeInsets.only(top: MediaQuery.sizeOf(context).height * 0.05),
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(
            Radius.circular(8),
          ),
        ),
        // 👇 Added ConstrainedBox here
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: maxHeight,
            minHeight: 100, // optional, prevents collapsing
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 10),
                  Text(
                    "Enquiry Form",
                    style: GoogleFonts.nunito(
                      fontSize: 20.px,
                      fontWeight: FontWeight.w600,
                      color: const Color(0XFF070059),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      widget.onRefrence();
                    },
                    child: const Icon(Icons.close),
                  )
                ],
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: const BoxDecoration(),
                        child: CachedNetworkImage(
                          imageUrl:
                              "${widget.varification.verification!.property!.media[0].filePath ?? ""}",
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              const CircularProgressIndicator(),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Text(
                                  "${widget.varification.verification!.property!.propertyName ?? ""}",
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 18.px,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.6,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "${widget.varification.verification!.property!.location!.city ?? ""}, ${widget.varification.verification!.property!.location!.state ?? ""}",
                                style: GoogleFonts.nunito(
                                  fontSize: 14.px,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black.withOpacity(0.5),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              const Divider(),
              NewPreviewField(
                title: 'Name',
                value: widget.varification.verification?.userName ?? '',
              ),
              NewPreviewField(
                title: 'Email ID',
                value: widget.varification.verification?.email ?? '',
              ),
              NewPreviewField(
                title: 'Phone Number',
                value: widget.varification.verification?.mobileNo ?? '',
              ),
              if (widget.tabIndex == 3)
                NewPreviewField(
                  title: 'Room Type',
                  value: widget.varification.verification!.roomcategory!
                      .join(", "),
                ),
              NewPreviewField(
                title: 'Address',
                value: widget.varification.verification!.status == 1
                    ? "${widget.varification.verification!.user!.address1 ?? ""}, ${widget.varification.verification!.user!.address2 ?? ""}, ${widget.varification.verification!.user!.city ?? ""}, ${widget.varification.verification!.user!.state ?? ""}"
                    : "${widget.varification.verification!.user!.address2 ?? ""},${widget.varification.verification!.user!.city ?? ""}, ${widget.varification.verification!.user!.state ?? ""}",
              ),
              if (widget.varification.verification!.additionalInformation !=
                      null &&
                  widget.varification.verification!.additionalInformation!
                      .isNotEmpty)
                NewPreviewField(
                  title: 'Additional Info',
                  value:
                      widget.varification.verification!.additionalInformation!,
                ),
              const SizedBox(height: 5),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 1, vertical: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.varification.verification!.status == 0)
                      SizedBox(
                        height: 60,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  Navigator.pop(context);
                                  widget.onAccept();
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal:
                                        MediaQuery.sizeOf(context).width * 0.12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(12)),
                                    color: AppColors.app_primary_color,
                                    border: Border.all(
                                      color: AppColors.app_primary_color,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    'Accept',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 18.px,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: InkWell(
                                onTap: () async {
                                  Navigator.pop(context);
                                  widget.onReject();
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal:
                                        MediaQuery.sizeOf(context).width * 0.12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(12)),
                                    border: Border.all(
                                        color: AppColors.app_primary_color),
                                  ),
                                  child: Text(
                                    'Query',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 18.px,
                                      color: AppColors.app_primary_color,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<int> onAcceptVerification(
      int verificationId, BuildContext context) async {
    // setState(() {
    //   isLoading = true;
    // });

    try {
      int finalValue = await WebService.acceptVerification(verificationId);

      // setState(() {
      //   isLoading = false;
      // });
      // getVerificationLists(0);
      widget.getVerificationLists(1, widget.tabIndex);

      // Future.delayed(Duration.zero, () {
      //   showBottomSheet(
      //     enableDrag: false,
      //     context: context,
      //     builder: (context) => SubmittedModel(type: 0),
      //   );
      // });

      return finalValue;
    } catch (error) {
      // setState(() {
      //   isLoading = false;
      // });

      // Handle error if necessary

      return 0; // Or any default value
    }
  }

  Future<int> onRejectPermanentVerification(int verificationId,
      BuildContext scaffoldContext, String reasonValue) async {
    int finalvalue = 0;

    try {
      await WebService.rejectPermanentVerification(verificationId, reasonValue)
          .then((value) {
        if (value == 200) {
          setState(() {
            finalvalue = 200;
          });

          return value;
        } else {
          setState(() {
            finalvalue = 0;
          });
          return 0;
        }

        // getVerificationLists();
      });
    } catch (e) {
      // Handle any exceptions that might occur during navigation

      throw Exception("$e");
    }
    return finalvalue;
  }

//rejectPermanentVerification
  Future<int> onRejectVerification(int verificationId,
      BuildContext scaffoldContext, String reasonValue) async {
    int finalvalue = 0;

    try {
      await WebService.rejectVerification(verificationId, reasonValue)
          .then((value) {
        if (value == 200) {
          setState(() {
            finalvalue = 200;
          });

          return value;
        } else {
          setState(() {
            finalvalue = 0;
          });
          return 0;
        }

        // getVerificationLists();
      });
    } catch (e) {
      // Handle any exceptions that might occur during navigation
      print("Error during navigation: $e");
      throw Exception("$e");
    }
    return finalvalue;
  }

  Future<String?> _showRejectionReasonDialog(BuildContext context, int type) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          surfaceTintColor: Colors.white,
          backgroundColor: Colors.white,
          title: const Text("Enter query reason"),
          content: TextField(
            controller: controller,
            inputFormatters: [NoLeadingSpaceFormatter()],
            decoration: const InputDecoration(hintText: "Enter reason here"),
          ),
          actions: <Widget>[
            CustomButtons(
                title: "Submit",
                buttonTypeOutline: false,
                borderPriColor: false,
                onPress: () {
                  if (controller.text.isEmpty) {
                    SnackBarUtils.showErrorSnackBar(
                        context, "Please fill the query reason");
                  } else
                    Navigator.of(context).pop();
                  completer.complete(controller.text);
                },
                buttonfullwidth: false),
          ],
        );
      },
    );

    return completer.future;
  }

  static String convertDateString(String inputDate) {
    DateFormat inputFormat = DateFormat('dd | MM | yyyy');
    DateFormat outputFormat = DateFormat('yyyy-MM-dd');

    DateTime dateTime = inputFormat.parse(inputDate);

    String outputDate = outputFormat.format(dateTime);

    return outputDate;
  }

  void postEnrollment(
    BuildContext context,
    String startDate,
    endDate,
    int verificationId,
    int accepted,
    String selectedRomCategory,
    String propertyCategory,
  ) async {
    print("getting valuee==>${propertyCategory}---${selectedRomCategory}");

    await WebService.addEnrollmentOwner(
            context,
            convertDateString(startDate),
            convertDateString(endDate),
            verificationId,
            accepted,
            "",
            propertyCategory,
            selectedRomCategory)
        .then((value) {
      try {
        if (value.statuscode == 200) {
          Navigator.pop(context);
          showModalBottomSheet(
            isDismissible: false,
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) {
              return NewEnrollmentPreview(
                  onRefrence: widget.onRefrence,
                  selectedRoomCatyegory: _selectedRoomCategoryType.text,
                  previewDetails: value,
                  userType: 0,
                  isHome: widget.tabIndex == 1 ? true : false,
                  tenantProfile:
                      widget.varification.verification!.user!.profileImages ??
                          "",
                  category:
                      widget.varification.verification!.property!.category!);
            },
          );
        } else {
          print("unexpectedError");
        }
      } catch (e) {
        print(e);
      }
    });
  }

  static String? birthDateValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Date is required';
    }

    final DateTime now = DateTime.now();
    final DateFormat formatter = DateFormat('yyyy');
    final String formatted = formatter.format(now);
    String str1 = value;
    List<String> str2 = str1.split('|');
    if (str2.length != 3) {
      return 'Invalid Date format';
    }
    String month = str2[1].trim();
    String day = str2[0].trim();
    String year = str2[2].trim();
    if (int.tryParse(month) == null ||
        int.tryParse(day) == null ||
        int.tryParse(year) == null) {
      return 'Invalid Date format';
    }

    if (int.parse(month) > 12) {
      return 'Month is invalid';
    } else if (int.parse(day) > 31) {
      return 'Day is invalid';
    } else if ((int.parse(formatted) > int.parse(year))) {
      return 'Year is invalid';
    }
    return null;
  }

  checkEnrolled(List<Enrolling> enrollmentList, int? verification_id) {
    if (enrollmentList.length == 0) return false;

    for (int i = 0; i < enrollmentList.length; i++) {
      if (enrollmentList[i].verificationId == verification_id &&
          enrollmentList[i].status! > 0) return true;
    }
    return false;
  }

  static Future<void> showAccountConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onAccountSetup,
    required VoidCallback onQrCodeSetup,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: GoogleFonts.nunito(
                color: Colors.black, fontSize: 20, fontWeight: FontWeight.w400),
          ),
          content: Text(
            content,
            style: GoogleFonts.nunito(color: Colors.black),
          ), // Text(content,),
          actions: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop(); // Close the dialog
                    onQrCodeSetup(); // Call the onDelete callback
                  },
                  child: Container(
                    height: 50,
                    width: 100,
                    decoration: BoxDecoration(
                        // color: Colors.white,
                        border: Border.all(
                            color: AppColors.secondary_color, width: 1.5),
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(
                        'QR Code',
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondary_color,
                            fontSize: 16),
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop(); // Close the dialog
                    onAccountSetup(); // Call the onDelete callback
                  },
                  child: Container(
                    height: 50,
                    width: 100,
                    decoration: BoxDecoration(
                        // color: AppColors.secondary_color,
                        border: Border.all(
                            color: AppColors.secondary_color, width: 1.5),
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(
                        'Form',
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondary_color,
                            fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showQrCodeBottomSheet(
      BuildContext context, String qrCodeUrl, String propertyName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (context) {
        return SizedBox(
          width: MediaQuery.of(context).size.width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text(
                "${propertyName}",
                style: AppTextStyles.submissionMessage,
              ),
              CachedNetworkImage(
                imageUrl: qrCodeUrl,
                placeholder: (context, url) =>
                    const CircularProgressIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.error),
                width: 200,
                height: 200,
              ),
              const SizedBox(height: 16),
              Text(
                "Scan QR to enroll",
                style: AppTextStyles.iconTextStyle,
              ),
              const SizedBox(
                height: 10,
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Share.share(qrCodeUrl, subject: 'QR Code');
                },
                icon: const Icon(Icons.share),
                label: const Text('Share'),
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 16),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

class SubmittedModel extends StatefulWidget {
  final int type;
  final int tabIndex;

  const SubmittedModel({
    super.key,
    required this.type,
    required this.tabIndex,
  });

  @override
  State<SubmittedModel> createState() => _SubmittedModelState();
}

class _SubmittedModelState extends State<SubmittedModel> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * .75,
      width: MediaQuery.of(context).size.width,
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(
              height: 5.59,
            ),
            Container(
              width: 54,
              height: 10,
              decoration: BoxDecoration(
                  color: AppColors.textfield_color,
                  border: const Border(),
                  borderRadius: BorderRadius.circular(25)),
            ),
            const SizedBox(
              height: 20,
            ),
            Image.asset(
              'assets/sampleUse/submit.png',
              height: 180,
              width: 180,
            ),
            const SizedBox(
              height: 20,
            ),
            Text(
                widget.type == 0
                    ? 'Tenancy request accepted.'
                    : 'Tenancy request rejected.',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500,
                    fontSize: 20.px,
                    color: Colors.black)),
            const SizedBox(
              height: 10,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text('Note :',
                //     style: GoogleFonts.nunito(
                //         fontWeight: FontWeight.w400,
                //         fontSize: 14.px,
                //         color: Colors.red)),
                Container(
                  width: MediaQuery.of(context).size.width * 0.75,
                  child: Text(
                      widget.type == 0
                          ? "Upon acceptance,complete property details are now\naccessible to the tenant."
                          : "Check 'My Verifications' to manage pending verifications.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w400,
                          fontSize: 14.px,
                          color: Colors.black)),
                ),
              ],
            ),
            const SizedBox(
              height: 15,
            ),
            CustomButtons(
                title: "DONE",
                buttonTypeOutline: false,
                borderPriColor: false,
                onPress: () {
                  Navigator.pop(context);
                  //  Navigator.pop(context);

                  // // widget.type == 0
                  // //     ? Navigator.pushReplacement(
                  // //         context,
                  // //         MaterialPageRoute(
                  // //             builder: (context) => OwnerVerficationList(
                  // //                   homeFilterIndex: 1,
                  // //                   tabIndex: widget.tabIndex,
                  // //                   isBottomMenu: false,
                  // //                 )))
                  // //     : widget.type == 1
                  // //         ? Navigator.pushReplacement(
                  // //             context,
                  // //             MaterialPageRoute(
                  // //                 builder: (context) => OwnerVerficationList(
                  // //                       homeFilterIndex: 2,
                  // //                       tabIndex: widget.tabIndex,
                  // //                       isBottomMenu: false,
                  // //                     )))
                  // //         : null;

                  //      widget.type == 0
                  //     ? Navigator.pushReplacement(
                  //         context,
                  //         MaterialPageRoute(
                  //             builder: (context) => NewDashBoard(isRegistered: true, isTenant: false, isOwner: true,bottomSelectedIndex: 2,)))
                  //     : widget.type == 1
                  //         ? Navigator.pushReplacement(
                  //             context,
                  //             MaterialPageRoute(
                  //                 builder: (context) => NewDashBoard(isRegistered: true, isTenant: false, isOwner: true,bottomSelectedIndex: 2,)))
                  //         : null;

                  // _verifyFormBottomModel(context);
                },
                buttonfullwidth: false),
            const SizedBox(
              height: 15,
            ),
          ],
        ),
      ),
    );
  }
}
