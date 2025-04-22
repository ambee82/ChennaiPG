import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/new_preview_field.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/enrollment/owner_myEnrollment.dart';
import 'package:who_we/view/enrollment/tenant_myEnrollment.dart';

class EnrollmentPreview extends StatefulWidget {
  final Enrolling enrollmentData;
  final int userType;
  final int filterType;
  final bool? isShowBottom;
  final bool? isHome;
  final bool? isResubmit;
  final VoidCallback? onSubmitAcceptancecode;
  final VoidCallback? onReject;
  final VoidCallback? onGenarateCode;
  final VoidCallback? onResendEnrollment;
  final VoidCallback? onResubmitEnrollment;
  final VoidCallback? onCancelEnrollment;
    final VoidCallback? onReasonView;

  const EnrollmentPreview({
    super.key,
    required this.enrollmentData,
    required this.userType,
    required this.filterType,
    this.isShowBottom,
    required this.isHome,
    this.isResubmit,
    this.onSubmitAcceptancecode,
    this.onReject,
    this.onGenarateCode,
    this.onResendEnrollment,
    this.onResubmitEnrollment,
    this.onCancelEnrollment,
     this.onReasonView,
  });

  @override
  State<EnrollmentPreview> createState() => _EnrollmentPreviewState();
}

class _EnrollmentPreviewState extends State<EnrollmentPreview> {
  TextEditingController controller = TextEditingController();
  Completer<String?> completer = Completer();

  late TextEditingController _startDate;
  late TextEditingController _endDate;
  late TextEditingController _planType;
  bool _isChecked = false;

  final _dateFormatter = MaskTextInputFormatter(
    mask: '## | ## | ####',
    type: MaskAutoCompletionType.eager,
    filter: {"#": RegExp(r'[0-9]')},
  );

  @override
  void initState() {
    print("from tenant==>${widget.enrollmentData.status}");
    super.initState();
    _startDate = TextEditingController();
    _endDate = TextEditingController();
    _planType = TextEditingController();
  }

  @override
  void dispose() {
    _startDate.dispose();
    _endDate.dispose();
    _planType.dispose();

    super.dispose();
  }

  void _handleCheckboxChanged(bool value) {
    setState(() {
      _isChecked = value;
    });
  }

  _showRejectionReasonDialog(BuildContext context, int type) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          surfaceTintColor: Colors.white,
          backgroundColor: Colors.white,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: type == 1
                    ? Text("Enter query reason")
                    : Text(
                        "Note: If you block, the tenant cannot resubmit their enrollments.",
                        style: GoogleFonts.nunito(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        softWrap: true,
                      ),
              ),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: () {
                  if (controller.text.isEmpty) {
                    SnackBarUtils.showErrorSnackBar(
                        context, "Please fill the reason");
                  } else
                    Navigator.of(context).pop();
                },
              ),
            ],
          ),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(hintText: "Enter reason here"),
          ),
          actions: <Widget>[
            CustomButtons(
                title: "Submit",
                buttonTypeOutline: false,
                borderPriColor: false,
                onPress: () {
                  Navigator.of(context).pop();
                  // completer.complete(controller.text);
                  onRejection(type);
                },
                buttonfullwidth: false),
          ],
        );
      },
    );
  }

  void onRejection(int type) async {
    print("textgetting=====>${controller.text}");

    if (widget.userType == 0) {
      if (type == 0)
        await WebService.rejectEnrollmentOwner(
                context, widget.enrollmentData.id!, controller.text)
            .then((value) {
          if (value == 200) {
            Get.off(
              OwnerMyEnrollments(isBottomMenu: false, homeFilterIndex: 2),
              transition: Transition
                  .rightToLeft, // Choose from various transition options
              duration: Duration(milliseconds: 500),
            );
            // Navigator.pushReplacement(
            //     context,
            //     MaterialPageRoute(
            //         builder: (context) => OwnerMyEnrollments(
            //             isBottomMenu: false, homeFilterIndex: 2)));
          }
        });
      else
        await WebService.rejectEnrollmentPermanentOwner(
                context, widget.enrollmentData.id!, controller.text)
            .then((value) {
          if (value == 200) {
            Get.off(
              OwnerMyEnrollments(
                isBottomMenu: false,
                homeFilterIndex: 3,
              ),
              transition: Transition
                  .rightToLeft, // Choose from various transition options
              duration: Duration(milliseconds: 500),
            );
            // Navigator.pushReplacement(
            //     context,
            //     MaterialPageRoute(
            //         builder: (context) => OwnerMyEnrollments(
            //               isBottomMenu: false,
            //               homeFilterIndex: 3,
            //             )));
          }
        });
    } else {
      if (type == 0)
        await WebService.rejectEnrollmentTenant(
                context, widget.enrollmentData.id!, controller.text)
            .then((value) {
          if (value == 200) {
            Get.off(
              MyEnrollments(
                currentindex: 1,
                homeFilterIndex: 3,
                isBottomMenu: false,
              ),
              transition: Transition
                  .rightToLeft, // Choose from various transition options
              duration: Duration(milliseconds: 500),
            );
            // Navigator.pushReplacement(
            //     context,
            //     MaterialPageRoute(
            //         builder: (context) => MyEnrollments(
            //               currentindex: 1,
            //               homeFilterIndex: 3,
            //               isBottomMenu: false,
            //             )));
          }
        });
      else
        await WebService.rejectEnrollmentPermanentTenant(
                context, widget.enrollmentData.id!, controller.text)
            .then((value) {
          if (value == 200) {
            Get.off(
              MyEnrollments(
                currentindex: 1,
                homeFilterIndex: 3,
                isBottomMenu: false,
              ),
              transition: Transition
                  .rightToLeft, // Choose from various transition options
              duration: Duration(milliseconds: 500),
            );
            // Navigator.pushReplacement(
            //     context,
            //     MaterialPageRoute(
            //         builder: (context) => MyEnrollments(
            //               currentindex: 1,
            //               homeFilterIndex: 3,
            //               isBottomMenu: false,
            //             )));
          }
        });
    }
  }

  static String convertDateString(String inputDate) {
    DateFormat inputFormat = DateFormat('dd | MM | yyyy');
    DateFormat outputFormat = DateFormat('yyyy-MM-dd');
    DateTime dateTime = inputFormat.parse(inputDate);
    String outputDate = outputFormat.format(dateTime);
    return outputDate;
  }

  static String? birthDateValidator(String? value) {
    print("value getting====>${value}");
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
    print("year===>${int.parse(year)} > ${int.parse(formatted)})");

    if (int.parse(month) > 12) {
      return 'Month is invalid';
    } else if (int.parse(day) > 31) {
      return 'Day is invalid';
    } else if ((int.parse(formatted) > int.parse(year))) {
      return 'Year is invalid';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    print("iscode generated==>${widget.enrollmentData.isCodeGenerated}");

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
          child: Stack(
            children: [
              Container(
                height: MediaQuery.sizeOf(context).height * 0.8,
                margin: EdgeInsets.only(
                    top: MediaQuery.sizeOf(context).height * 0.05),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(
                    Radius.circular(8),
                  ),
                ),
                child: ListView(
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
                        "Enrollment preview",
                        style: GoogleFonts.nunito(
                            fontSize:20.px,
                            fontWeight: FontWeight.w600,
                            color: Colors.black),
                      ),
                    ),
                    SizedBox(height: 10),
                    Container(
                     
                      // decoration: BoxDecoration( color: AppColors.primary_color.withOpacity(0.5),
                      
                      // borderRadius: BorderRadius.circular(10)
                      //  ),
                      padding: EdgeInsets.all(8),
                      child: Row(children: [
                        CircleAvatar(
                          radius: 35,
                          backgroundColor:
                              AppColors.secondary_color.withOpacity(0.3),
                          child: ClipOval(
                            child: CachedNetworkImage(
                                fit: BoxFit.cover,
                         width: 80,
                                          height: 70,
                              imageUrl:
                                  "${widget.enrollmentData.property!.media[0].filePath ?? ""}",
                              errorWidget: (context, url, error) =>
                                  Icon(Icons.person),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                            child: Column(
                              
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                          Text(
                            "${widget.enrollmentData.property!.propertyName ?? ""}",
                            style: GoogleFonts.nunito(
                                fontSize: 18.px,
                                fontWeight: FontWeight.w600,
                                color: Colors.black),
                          ),
                          Text(
                            "${widget.enrollmentData.property!.category ?? ""}",
                            style: GoogleFonts.nunito(
                                fontSize: 14.px,
                                fontWeight: FontWeight.w600,
                                color: Colors.black.withOpacity(0.5)),
                          ),
                          Text(
                            "${widget.enrollmentData.property!.size ?? ""}",
                            style: GoogleFonts.nunito(
                                fontSize: 14.px,
                                fontWeight: FontWeight.w600,
                                color: Colors.black.withOpacity(0.5)),
                          ),
                          Container(
                      
                            width: MediaQuery.of(context).size.width * 0.6,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "${widget.enrollmentData.property!.location!.street ?? ""},${widget.enrollmentData.property!.location!.city ?? ""},${widget.enrollmentData.property!.location!.state ?? ""}",
                                
                                style: GoogleFonts.nunito(
                                    fontSize: 14.px,
                                    fontWeight: FontWeight.w600,
                                   
                                    color: Colors.black.withOpacity(0.5)),
                              ),
                            ),
                          ),
                        ]))
                      ]),
                    ),
                    Divider(),
                    // Center(
                    // child: Text(
                    //   "Property name : ${widget.enrollmentData.property!.propertyName ?? ""}",
                    //   style: GoogleFonts.nunito(
                    //       fontSize: 14.px,
                    //       fontWeight: FontWeight.w600,
                    //       color: Colors.black),
                    // ),
                    // ),
                    NewPreviewField(
                      title: 'Name',
                      value:
                          "${widget.enrollmentData.tenant!.firstName} ${widget.enrollmentData.tenant!.lastName}",
                    ),
                    NewPreviewField(
                      title: 'Email ID',
                      value: "${widget.enrollmentData.tenant!.email}",
                    ),
                    NewPreviewField(
                      title: 'Phone number',
                      value: "${widget.enrollmentData.tenant!.mobileNo}",
                    ),
                    if (widget.isHome! &&
                            widget.enrollmentData.verification!.jobStatus !=
                                null &&
                            widget.enrollmentData.verification!.jobStatus!
                                .isNotEmpty ||
                        widget.enrollmentData.property!.category == "PG")
                      NewPreviewField(
                        title: 'Employment status',
                        value:
                            "${widget.enrollmentData.verification!.jobStatus}",
                      ),
                    if (widget.isHome! &&
                        widget.enrollmentData.verification!.occupantType !=
                            null &&
                        widget.enrollmentData.verification!.occupantType!
                            .isNotEmpty)
                      NewPreviewField(
                        title: 'Occupant type',
                        value:
                            "${widget.enrollmentData.verification!.occupantType}",
                      ),
                    if (widget.isHome! &&
                        widget.enrollmentData.verification!
                                .noOfOccupantsAdults !=
                            null &&
                        widget.enrollmentData.verification!
                                .noOfOccupantsAdults !=
                            0)
                      NewPreviewField(
                        title: 'No of adults',
                        value:
                            "${widget.enrollmentData.verification!.noOfOccupantsAdults}",
                      ),
                    if (widget.isHome! &&
                        widget.enrollmentData.verification!.noOfOccupantsKids !=
                            null &&
                        widget.enrollmentData.verification!.noOfOccupantsKids !=
                            0)
                      NewPreviewField(
                        title: 'No of kids',
                        value:
                            "${widget.enrollmentData.verification!.noOfOccupantsKids}",
                      ),
                    if (widget.isHome! &&
                        widget.enrollmentData.verification!.hasDisabledPerson !=
                            null &&
                        widget.enrollmentData.verification!.hasDisabledPerson !=
                            0)
                      NewPreviewField(
                        title: 'Are there any individuals with disabilities?',
                        value:
                            "${widget.enrollmentData.verification!.hasDisabledPerson != 0 ? "Yes" : "No"}",
                      ),
                    if (widget.isHome! &&
                        widget.enrollmentData.verification!.typesOfVehicle
                            .isNotEmpty)
                      NewPreviewField(
                        title: 'Vechicle type ',
                        value:
                            "${widget.enrollmentData.verification!.typesOfVehicle.join(', ')}",
                      ),
                    if (!widget.isHome! &&
                        widget.enrollmentData.verification!.companyName !=
                            null &&
                        widget.enrollmentData.verification!.companyName!
                            .isNotEmpty)
                      NewPreviewField(
                        title: 'Business name',
                        value:
                            "${widget.enrollmentData.verification!.companyName}",
                      ),
                    if (!widget.isHome! &&
                        widget.enrollmentData.verification!.companyType !=
                            null &&
                        widget.enrollmentData.verification!.companyType!
                            .isNotEmpty)
                      NewPreviewField(
                        title: 'Business type',
                        value:
                            "${widget.enrollmentData.verification!.companyType}",
                      ),
                    if (!widget.isHome! &&
                        widget.enrollmentData.verification!
                                .officeRegistrationNumber !=
                            null &&
                        widget.enrollmentData.verification!
                            .officeRegistrationNumber!.isNotEmpty)
                      NewPreviewField(
                        title: 'Business registration Number',
                        value:
                            "${widget.enrollmentData.verification!.officeRegistrationNumber}",
                      ),
                    if (widget.enrollmentData.property!.category == "PG")
                      NewPreviewField(
                        title: 'Room type',
                        value: "${widget.enrollmentData.room_category}",
                      ),
                    if (widget.enrollmentData.property!.category == "PG")
                      NewPreviewField(
                        title: 'Gender',
                        value:
                            "${widget.enrollmentData.verification!.gender ?? ""}",
                      ),

                    //      NewPreviewField(
                    //   title: 'Vechicle type ',
                    //   value: "${widget.enrollmentData.verification!.}",
                    // ),
                    NewPreviewField(
                      title: 'Address',
                      value:
                          "${widget.enrollmentData.tenant!.address1},\n${widget.enrollmentData.tenant!.address2}, ${widget.enrollmentData.tenant!.city},\n${widget.enrollmentData.tenant!.state} - ${widget.enrollmentData.tenant!.pincode}",
                    ),
                    NewPreviewField(
                      title: 'Enrollment start date',
                      value:
                          "${DateFormat('dd-MM-yyyy').format(DateTime.parse(widget.enrollmentData.startDate!))}",
                    ),
                    NewPreviewField(
                      title: 'Enrollment end date',
                      value:
                          "${DateFormat('dd-MM-yyyy').format(DateTime.parse(widget.enrollmentData.endDate!))}",
                    ),
                    SizedBox(
                      height: 80,
                    ),

                    //                 Padding(
                    //   padding: const EdgeInsets.symmetric( vertical: 20),
                    //   child:
                    // ),
                  ],
                ),
              ),
              Positioned(
                bottom: 0,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.93,
                  height: 60,
                  // decoration: BoxDecoration(
                  //   color: AppColors.primary_color,
                  //   border: Border.all(color: Colors.white),
                  // ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        if (widget.enrollmentData.initiate_role == 2 &&
                            widget.enrollmentData.status == 1 &&
                            widget.userType == 0 &&
                            widget.enrollmentData.isCodeGenerated == 0)
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                widget.userType == 0
                                    ? widget.onGenarateCode!()
                                    : widget.onSubmitAcceptancecode!();
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  // borderRadius: BorderRadius.only(topLeft: Radius.circular(12),bottomLeft:  Radius.circular(12)),
                                  border: Border.all(
                                      color: AppColors.primary_color),
                                ),
                                child: Center(
                                  child: Text(
                                    'Accept',
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20.px,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          )
                        else if (widget.enrollmentData.initiate_role == 1 &&
                            widget.enrollmentData.status == 1 &&
                            widget.userType == 1 &&
                            widget.enrollmentData.isCodeGenerated == 1)
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                // widget.userType == 0
                                //     ? widget.onGenarateCode!()
                                //     :

                                widget.onSubmitAcceptancecode!();
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  //borderRadius: BorderRadius.circular(8),
                                  //border: Border.all(color: AppColors.primary_color),
                                ),
                                child: Center(
                                  child: Text(
                                    'Submit',
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20.px,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          )
                        else if (widget.enrollmentData.initiate_role == 2 &&
                            widget.enrollmentData.status == 1 &&
                            widget.userType == 1 &&
                            widget.enrollmentData.isCodeGenerated == 1)
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                // widget.userType == 0
                                //     ? widget.onGenarateCode!()
                                //     :

                                widget.onSubmitAcceptancecode!();
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  //borderRadius: BorderRadius.circular(8),
                                  //border: Border.all(color: AppColors.primary_color),
                                ),
                                child: Center(
                                  child: Text(
                                    'Submit',
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20.px,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (widget.enrollmentData.initiate_role == 2 &&
                            widget.enrollmentData.status == 1 &&
                            widget.userType == 1 &&
                            widget.enrollmentData.isCodeGenerated == 1)
                          Container(
                            color: Colors.white,
                            height: 50,
                            width: 0.25,
                          ),
                        if (widget.enrollmentData.initiate_role == 2 &&
                            widget.enrollmentData.status == 1 &&
                            widget.userType == 0 &&
                            widget.enrollmentData.isCodeGenerated != 0)
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                if (widget.onGenarateCode != null) {
                                  widget.onGenarateCode!();
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  // borderRadius: BorderRadius.only(topLeft: Radius.circular(12),bottomLeft:  Radius.circular(12)),
                                  border: Border.all(
                                      color: AppColors.primary_color),
                                ),
                                child: Center(
                                  child: Text(
                                    'Re-request',
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20.px,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (widget.enrollmentData.initiate_role == 2 &&
                            widget.enrollmentData.status == 1 &&
                            widget.userType == 1)
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                if (widget.onResendEnrollment != null) {
                                  widget.onResendEnrollment!();
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  // borderRadius: BorderRadius.only(topLeft: Radius.circular(12),bottomLeft:  Radius.circular(12)),
                                  border: Border.all(
                                      color: AppColors.primary_color),
                                ),
                                child: Center(
                                  child: Text(
                                    'Re-request',
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20.px,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (widget.enrollmentData.initiate_role == 1 &&
                            widget.enrollmentData.status == 1 &&
                            widget.userType == 0)
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                if (widget.onGenarateCode != null) {
                                  widget.onGenarateCode!();
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  // borderRadius: BorderRadius.only(topLeft: Radius.circular(12),bottomLeft:  Radius.circular(12)),
                                  border: Border.all(
                                      color: AppColors.primary_color),
                                ),
                                child: Center(
                                  child: Text(
                                    'Re-request',
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20.px,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Container(
                          color: Colors.white,
                          height: 50,
                          width: 0.25,
                        ),
                        if (widget.enrollmentData.initiate_role == 2 &&
                            widget.enrollmentData.status == 1 &&
                            widget.enrollmentData.isCodeGenerated == 0 &&
                            widget.userType == 0)
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                widget.onReject!();
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                ),
                                child: Center(
                                  child: Text(
                                    'Query',
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20.px,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          )
                        else if (widget.enrollmentData.initiate_role == 1 &&
                            widget.enrollmentData.status == 1 &&
                            widget.enrollmentData.isCodeGenerated == 1 &&
                            widget.userType == 1)
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                widget.onReject!();
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                ),
                                child: Center(
                                  child: Text(
                                    'Query',
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20.px,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (widget.enrollmentData.status == 3 &&
                            widget.userType == 0 &&
                            widget.enrollmentData.initiate_role == 1)
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                if (widget.onResubmitEnrollment != null) {
                                  widget.onResubmitEnrollment!();
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  // borderRadius: BorderRadius.only(topLeft: Radius.circular(12),bottomLeft:  Radius.circular(12)),
                                  border: Border.all(
                                      color: AppColors.primary_color),
                                ),
                                child: Center(
                                  child: Text(
                                    'Resubmit',
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20.px,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (widget.enrollmentData.status == 3 &&
                            widget.userType == 1 &&
                            widget.enrollmentData.initiate_role == 2)
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                if (widget.onResubmitEnrollment != null) {
                                  widget.onResubmitEnrollment!();
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  // borderRadius: BorderRadius.only(topLeft: Radius.circular(12),bottomLeft:  Radius.circular(12)),
                                  border: Border.all(
                                      color: AppColors.primary_color),
                                ),
                                child: Center(
                                  child: Text(
                                    'Resubmit',
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20.px,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (widget.enrollmentData.status == 2)
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                if (widget.onCancelEnrollment != null)
                                  widget.onCancelEnrollment!();
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  // borderRadius: BorderRadius.only(topLeft: Radius.circular(12),bottomLeft:  Radius.circular(12)),
                                  border: Border.all(
                                      color: AppColors.primary_color),
                                ),
                                child: Center(
                                  child: Text(
                                    'Close',
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20.px,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ),
                            if (widget.enrollmentData.status == 5)
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                if(widget.onReasonView != null)
                                widget.onReasonView!();
                               
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  // borderRadius: BorderRadius.only(topLeft: Radius.circular(12),bottomLeft:  Radius.circular(12)),
                                  border: Border.all(
                                      color: AppColors.primary_color),
                                ),
                                child: Center(
                                  child: Text(
                                    'Reason',
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 20.px,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          )
                      ],
                    ),
                  ),
                ),
              ),
              // Positioned(
              //   top: 5,
              //   left: MediaQuery.sizeOf(context).width * 0.35,
              //   child: CircleAvatar(
              //     radius: 40,
              //     backgroundColor: Colors.grey.withOpacity(0.5),
              //     child: CircleAvatar(
              //       radius: 35,
              //       backgroundColor: AppColors.secondary_color.withOpacity(0.3),
              //       backgroundImage: widget
              //                   .enrollmentData.tenant!.profile_images !=
              //               null
              //           ? CachedNetworkImageProvider(
              //               "${widget.enrollmentData.tenant!.profile_images}")
              //           : null,
              //       child: widget.enrollmentData.tenant!.profile_images ==
              //                   null ||
              //               widget.enrollmentData.tenant!.profile_images == ""
              //           ? Icon(Icons.person, color: Colors.white)
              //           : null,
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ],
    );
  }

  void onGenerateCode() async {
    await WebService.onGenerateCodeOwner(
            context, widget.enrollmentData.id!, false, false)
        .then((value) {
      if (value == 200) {
        showModalBottomSheet(
            // useRootNavigator: true,
            barrierColor: Colors.black.withOpacity(0.8),
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                  top: Radius.circular(0.0)), // Set border radius
            ),
            builder: (BuildContext context) {
              return SubmittedModel(type: 0, tabIndex: 1);
            });
      }
    });
  }

  Widget buildDetailRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 16),
        // height: 75,
        color: color,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              // color: Colors.amber,
              // width: 140,
              child: Text(
                label,
                overflow: TextOverflow.clip,
                style: GoogleFonts.nunito(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black),
              ),
            ),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                overflow: TextOverflow.clip,
                style: GoogleFonts.nunito(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: Colors.black.withOpacity(0.4)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisibility({
    required bool visible,
    required VoidCallback? onTap,
    required String text,
    bool isPrimary = true,
    double width = 100,
  }) {
    return Visibility(
      visible: visible,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 4,
          ),
          child: Container(
            height: 36,
            width: width,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(8)),
              color: isPrimary
                  ? AppColors.secondary_color
                  : Colors.black.withOpacity(0.4),
              border: isPrimary
                  ? null
                  : Border.all(color: Colors.white, width: 2.0),
            ),
            child: Center(
              child: Text(
                text,
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RejectConfirmationModal extends StatelessWidget {
  final VoidCallback onReject;
  final VoidCallback onRejectPermanently;
  const RejectConfirmationModal(
      {super.key, required this.onReject, required this.onRejectPermanently});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: 12,
            width: 60,
            decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(12)),
          ),
          SizedBox(
            height: 15,
          ),
          Text(
            'Enrollment rejection confirmation',
            style: GoogleFonts.nunito(
                fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
          ),
          SizedBox(
            height: 10,
          ),
          Text(
            'Do you want to query or reject the enrollment request?',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
                fontSize: 16, fontWeight: FontWeight.w400, color: Colors.black),
          ),
          SizedBox(
            height: 15,
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    onReject();
                  },
                  child: Container(
                    // height: 70,
                    // width: ,
                    padding: EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.secondary_color)),
                    child: Center(
                      child: Text(
                        "Query",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.black),
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    // onAccept();

                    onRejectPermanently();
                  },
                  child: Container(
                    // height: 50,
                    // width: ,
                    padding: EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                    decoration: BoxDecoration(
                        color: AppColors.secondary_color,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.secondary_color)),
                    child: Center(
                      child: Text(
                        "Reject",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

class RemoveVerificationModal extends StatelessWidget {
  final VoidCallback onAccept;
  const RemoveVerificationModal({super.key, required this.onAccept});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: 12,
            width: 60,
            decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(12)),
          ),
          SizedBox(
            height: 15,
          ),
          Text(
            'Enrollment generation confirmation',
            style: GoogleFonts.nunito(
                fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
          ),
          SizedBox(
            height: 10,
          ),
          Text(
            'Do you want to reject all pending verification request?',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
                fontSize: 16, fontWeight: FontWeight.w400, color: Colors.black),
          ),
          SizedBox(
            height: 15,
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    // height: 70,
                    // width: ,
                    padding: EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.secondary_color)),
                    child: Center(
                      child: Text(
                        "Cancel",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.black),
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    onAccept();
                  },
                  child: Container(
                    // height: 70,
                    // width: ,
                    padding: EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                    decoration: BoxDecoration(
                        color: AppColors.secondary_color,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.secondary_color)),
                    child: Center(
                      child: Text(
                        "Accept",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

class SubmittedModel extends StatefulWidget {
  final int type;
  final int tabIndex;
  final bool? isPreview;

  const SubmittedModel({
    super.key,
    required this.type,
    required this.tabIndex,
    this.isPreview,
  });

  @override
  State<SubmittedModel> createState() => _SubmittedModelState();
}

class _SubmittedModelState extends State<SubmittedModel> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    print('12345678=>${widget.type}');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * .55,
      width: MediaQuery.of(context).size.width,
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 5.59,
            ),
            Container(
              width: 54,
              height: 10,
              decoration: BoxDecoration(
                  color: AppColors.textfield_color,
                  border: Border(),
                  borderRadius: BorderRadius.circular(25)),
            ),
            SizedBox(
              height: 20,
            ),
            Image.asset(
              'assets/sampleUse/submit.png',
              height: 180,
              width: 180,
            ),
            SizedBox(
              height: 20,
            ),
            Text('Your action have been',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500,
                    fontSize: 20.px,
                    color: Colors.black)),
            Text('submitted',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500,
                    fontSize: 20.px,
                    color: Colors.black)),
            SizedBox(
              height: 10,
            ),
            Text('Thank You',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500,
                    fontSize: 20.px,
                    color: Colors.black)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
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
                          ? 'You have generated the code succesfully'
                          : "You have succesfully started the enrollment",
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w400,
                          fontSize: 14.px,
                          color: Colors.black)),
                ),
              ],
            ),
            SizedBox(
              height: 15,
            ),
            CustomButtons(
                title: "DONE",
                buttonTypeOutline: false,
                borderPriColor: false,
                onPress: () {
                  Navigator.pop(context);
                  if (widget.isPreview != null) {
                    widget.type == 0
                        ? Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => OwnerMyEnrollments(
                                      isBottomMenu: false,
                                      homeFilterIndex: 4,
                                    )))
                        : Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => MyEnrollments(
                                      currentindex: 1,
                                      homeFilterIndex: 3,
                                      isBottomMenu: false,
                                    )));
                  }
                  // Navigator.pop(context);
                },
                buttonfullwidth: false),
            SizedBox(
              height: 15,
            ),
          ],
        ),
      ),
    );
  }
}
