import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/addEnrollResponseModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/custom_dialog_box.dart';
import 'package:who_we/utils/new_preview_field.dart';
import 'package:who_we/utils/textFieldUtils.dart';
import 'package:who_we/view/bottom_modals/submittedModel.dart';
import 'package:who_we/view/preview.dart';

class NewEnrollmentPreview extends StatefulWidget {
  final TenantEnrollResponse previewDetails;
  final int userType;
  final bool isHome;
  final String tenantProfile;
  final bool? qrFlow;
  final bool? isResubmit;
  final String category;
  final String? selectedRoomCatyegory;
  final VoidCallback? onRefrence;
  NewEnrollmentPreview(
      {super.key,
      required this.previewDetails,
      required this.userType,
      required this.isHome,
      required this.tenantProfile,
      this.qrFlow,
      this.isResubmit,
      required this.category,
      this.selectedRoomCatyegory,
      this.onRefrence});

  @override
  State<NewEnrollmentPreview> createState() => _NewEnrollmentPreviewState();
}

class _NewEnrollmentPreviewState extends State<NewEnrollmentPreview> {
  late TabController _tabCont;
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

  Data? enrollmentPreview;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    setState(() {
      enrollmentPreview = widget.previewDetails.data;
    });
  }
  // void _showBottomSheet(Pending previewValue) {
  //   showModalBottomSheet(
  //     isDismissible: false,
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     // builder: (context) => DraggableScrollableSheet(
  //     //   initialChildSize: 0.8,
  //     //   minChildSize: 0.6,
  //     //   maxChildSize: 0.8,
  //       builder: (context) {
  //         return PreViewSheet(pendingValue: pendingValue)
  //       },
  //     );

  // }
  // Widget buildDetailRow(String label, String value) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     mainAxisSize: MainAxisSize.min,
  //     children: [
  //       Padding(
  //         padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 5.0),
  //         child: Text(
  //           label,
  //           style: GoogleFonts.nunito(
  //               fontSize: 14.px,
  //               fontWeight: FontWeight.w600,
  //               color: Colors.black.withOpacity(0.5)),
  //         ),
  //       ),
  //       Container(
  //         padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  //         width: MediaQuery.sizeOf(context).width,
  //         decoration: BoxDecoration(
  //           borderRadius: BorderRadius.circular(12),
  //           color: Color(0xffD9D9D9).withOpacity(0.3),
  //         ),
  //         child: Text(
  //           value,
  //           style: GoogleFonts.nunito(
  //               fontSize: 14.px,
  //               fontWeight: FontWeight.w400,
  //               color: Colors.black.withOpacity(0.7)),
  //         ),
  //       )
  //     ],
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
        child: Stack(children: [
          Container(
            height: MediaQuery.sizeOf(context).height * 0.8,
            margin:
                EdgeInsets.only(top: MediaQuery.sizeOf(context).height * 0.05),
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
            child: ListView(
              // controller: scrollController,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: CloseButton(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onRefrence!();
                    },
                  ),
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: Text(
                    'Tenancy Enrollment Preview',
                    style: AppTextStyles.heading18,
                  ),
                ),

                NewPreviewField(
                  title: "Name",
                  value:
                      "${widget.previewDetails.data!.tenantdetails!.firstName} ${widget.previewDetails.data!.tenantdetails!.lastName}",
                ),
                NewPreviewField(
                  title: "Email ID",
                  value: "${widget.previewDetails.data!.tenantdetails!.email}",
                ),
                NewPreviewField(
                  title: "Phone Number",
                  value:
                      "${widget.previewDetails.data!.tenantdetails!.mobileNo}",
                ),
                ////home
                if (widget.isHome || widget.category == "PG")
                  NewPreviewField(
                    title: "Employment Status",
                    value:
                        "${widget.previewDetails.data!.verificationdetails!.jobStatus}",
                  ),
                if (widget.isHome && !(widget.category == "PG"))
                  NewPreviewField(
                    title: "Occupant Type",
                    value:
                        "${widget.previewDetails.data!.verificationdetails!.occupantType}",
                  ),
                if (widget.isHome && !(widget.category == "PG"))
                  NewPreviewField(
                    title: "No Of Adults",
                    value:
                        "${widget.previewDetails.data!.verificationdetails!.noOfOccupantsAdults}",
                  ),

                if (widget.isHome &&
                    widget.previewDetails.data!.verificationdetails!
                        .noOfOccupantsKids!
                        .toString()
                        .isNotEmpty &&
                    !(widget.category == "PG") &&
                    widget.previewDetails.data!.verificationdetails!
                            .noOfOccupantsKids! >
                        0)
                  NewPreviewField(
                    title: "No.of Children",
                    value:
                        "${widget.previewDetails.data!.verificationdetails!.noOfOccupantsKids}",
                  ),
                // if (widget.isHome && !(widget.category == "PG"))
                //   NewPreviewField(
                //     title: "Are there any individuals with disabilities?",
                //     value:
                //         "${widget.previewDetails.data!.verificationdetails!.hasDisabledPerson != 0 ? "Yes" : "No"}",
                //   ),
                if (widget.isHome && !(widget.category == "PG"))
                  NewPreviewField(
                    title: "Food Preference",
                    value:
                        "${widget.previewDetails.data!.verificationdetails!.dietaryPreference}",
                  ),
                if (widget.isHome &&
                    widget.previewDetails.data!.verificationdetails!
                        .typesOfVehicle
                        .join(', ')
                        .isNotEmpty &&
                    !(widget.category == "PG"))
                  NewPreviewField(
                    title: "Vehicles Owned",
                    value:
                        "${widget.previewDetails.data!.verificationdetails!.typesOfVehicle.join(', ')}",
                  ),
                if (!widget.isHome && !(widget.category == "PG"))
                  NewPreviewField(
                    title: "Business Name",
                    value:
                        "${widget.previewDetails.data!.verificationdetails!.companyName}",
                  ),
                if (!widget.isHome && !(widget.category == "PG"))
                  NewPreviewField(
                    title: "Business Type",
                    value:
                        "${widget.previewDetails.data!.verificationdetails!.companyType}",
                  ),
                if (!widget.isHome &&
                    widget.previewDetails.data!.verificationdetails!
                        .officeRegistrationNumber
                        .toString()
                        .isNotEmpty &&
                    !(widget.category == "PG"))
                  NewPreviewField(
                    title: "Business Registration Number",
                    value:
                        "${widget.previewDetails.data!.verificationdetails!.officeRegistrationNumber}",
                  ),
                if (widget.category == "PG")
                  NewPreviewField(
                    title: "Room Type",
                    value: widget.selectedRoomCatyegory != null &&
                            widget.selectedRoomCatyegory!.isNotEmpty
                        ? widget.selectedRoomCatyegory!
                        : "${widget.previewDetails.data!.verificationdetails!.roomcategory!.join(", ")}",
                  ),
                if (widget.category == "PG")
                  NewPreviewField(
                    title: "Gender",
                    value:
                        "${widget.previewDetails.data!.verificationdetails!.gender}",
                  ),

                NewPreviewField(
                  title: "Address",
                  value:
                      "${widget.previewDetails.data!.tenantdetails!.address1},\n${widget.previewDetails.data!.tenantdetails!.address2}, ${widget.previewDetails.data!.tenantdetails!.city},\n${widget.previewDetails.data!.tenantdetails!.state}",
                ),
                NewPreviewField(
                  title: "Tenancy Enrollment start date",
                  value:
                      "${formatDateString(widget.previewDetails.data!.enrollmentdetails!.startDate!)}", //formatDateString(originalDate)  widget.previewDetails.data!.enrollmentdetails!.startDate
                ),
                NewPreviewField(
                  title: "Tenancy Enrollment end date",
                  value:
                      "${formatDateString(widget.previewDetails.data!.enrollmentdetails!.endDate!)}",
                ),

                const SizedBox(height: 15),

                Container(
                  height: 60,
                  //width: MediaQuery.of(context).size.width * 0.9,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            showDialog(
                                barrierDismissible: false,
                                context: context,
                                builder: (context) {
                                  return CustomDialogBox(
                                      isRegister: false,
                                      title1: 'Do you want to close this form?',
                                      title2: "",
                                      subtitle:
                                          "Note: Manual punching can be available only for tutor",
                                      btnName: "No",
                                      onTap: () async {
                                        print("qqqqqqqqqqqqqqqq3");
                                        Navigator.pop(context);
                                      },
                                      icon: const Icon(
                                        Icons.info,
                                        color: Colors.white,
                                      ),
                                      btnName2: 'Yes',
                                      onTap2: () {
                                        // Step 1: Close the dialog
                                        Navigator.of(context)
                                            .pop(); // closes dialog

                                        // Step 2: Close BottomSheet 2 (NewEnrollmentPreview)
                                        Navigator.of(context)
                                            .pop(); // closes bottom sheet 2

                                        // Step 3: Close BottomSheet 1 (EnrollmentForm)
                                        Navigator.of(context)
                                            .pop(); // closes bottom sheet 1
                                      },
                                      color: AppColors.secondary_color,
                                      singleBtn: false);
                                });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal:
                                    MediaQuery.sizeOf(context).width * 0.12,
                                vertical:
                                    MediaQuery.sizeOf(context).height * 0.015),
                            decoration: BoxDecoration(
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(12)),
                              color: Colors.white,
                              border: Border.all(
                                  color: AppColors.secondary_color, width: 1.5),
                            ),
                            child: Center(
                              child: Text(
                                'Cancel',
                                style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 18.px,
                                    color: AppColors.secondary_color),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            if (widget.userType == 0) {
                              int gettedValue =
                                  await WebService.submitOwnerEnrollment(
                                      context,
                                      enrollmentPreview!.enrollmentdetails!.id!,
                                      widget.isResubmit != null
                                          ? widget.isResubmit
                                          : false);
                              if (gettedValue == 200) {
                                await WebService.onGenerateCodeOwner(
                                        context,
                                        enrollmentPreview!
                                            .enrollmentdetails!.id!,
                                        false,
                                        true,
                                        1)
                                    .then((value) {
                                  if (value == 200) {
                                    showModalBottomSheet(
                                        // useRootNavigator: true,
                                        barrierColor:
                                            Colors.black.withOpacity(.8),
                                        context: context,
                                        enableDrag: false,
                                        isDismissible: false,
                                        // showDragHandle: false,

                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(
                                                  8.0)), // Set border radius
                                        ),
                                        builder: (context) {
                                          // ignore: deprecated_member_use
                                          return WillPopScope(
                                            onWillPop: () async {
                                              // Returning false to prevent the bottom sheet from closing
                                              return false;
                                            },
                                            child: SubmittedModel(
                                              isResubmit: false,
                                              isVerify: false,
                                              userType: 0,
                                              onRefrence: widget.onRefrence,
                                            ),
                                          );
                                        });
                                  }
                                });
                              }
                            } else {
                              await WebService.submitEnrollment(
                                      context,
                                      enrollmentPreview!.enrollmentdetails!.id!,
                                      widget.isResubmit != null
                                          ? widget.isResubmit
                                          : false)
                                  .then((value) async {
                                SharedPreferences prefs =
                                    await SharedPreferences.getInstance();
                                if (value == 200) {
                                  if (widget.qrFlow != null && widget.qrFlow!) {
                                    //  print("enrollmentId===>${ enrollmentPreview!.enrollmentdetails!.id!}");
                                    String? dummyCode =
                                        prefs.getString("acceptance_code");
                                    int statuscode =
                                        await WebService.submitAcceptanceCode(
                                            context,
                                            enrollmentPreview!
                                                .enrollmentdetails!.id!,
                                            dummyCode!);
                                    if (statuscode == 200) {
                                      Navigator.pop(context);

                                      showModalBottomSheet(
                                          // useRootNavigator: true,
                                          barrierColor:
                                              Colors.black.withOpacity(0.8),
                                          context: context,
                                          isScrollControlled: true,
                                          isDismissible: false,
                                          enableDrag: false,
                                          shape: const RoundedRectangleBorder(
                                            borderRadius: BorderRadius.vertical(
                                                top: Radius.circular(
                                                    0.0)), // Set border radius
                                          ),
                                          builder: (BuildContext context) {
                                            return const EnrollSuccessPopUp(
                                              userType: 1,
                                              isQR: true,
                                            );
                                          });
                                    }
                                  } else
                                    showModalBottomSheet(
                                        // useRootNavigator: true,
                                        barrierColor:
                                            Colors.black.withOpacity(.8),
                                        context: context,
                                        enableDrag: false,
                                        isDismissible: false,
                                        // showDragHandle: false,

                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(
                                                  8.0)), // Set border radius
                                        ),
                                        builder: (context) {
                                          return const SubmittedModel(
                                            isResubmit: false,
                                            userType: 1,
                                            isVerify: false,
                                            // isOwner: true,
                                          );
                                        });
                                  // Navigator.pop(context);
                                }
                              });
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal:
                                    MediaQuery.sizeOf(context).width * 0.12,
                                vertical:
                                    MediaQuery.sizeOf(context).height * 0.015),
                            decoration: BoxDecoration(
                                color: AppColors.secondary_color,
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(12)),
                                border: Border.all(
                                    color: AppColors.secondary_color)),
                            child: Center(
                              child: Text(
                                widget.userType == 0 ? "Submit" : 'Submit',
                                style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 18.px,
                                    color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Positioned(
          //   bottom: 0,
          //   right: 0,
          //   left: 0,
          //   child: Container(
          //     height: 60,
          //     //width: MediaQuery.of(context).size.width * 0.9,
          //     child: Row(
          //       mainAxisAlignment: MainAxisAlignment.spaceAround,
          //       children: [
          //         Expanded(
          //           child: InkWell(
          //             onTap: () async {
          //                showDialog(
          //                   barrierDismissible: false,
          //                   context: context,
          //                   builder: (context) {
          //                     return CustomDialogBox(
          //                         isRegister: false,
          //                         title1: 'Do you want to close this form?',
          //                         title2: "",
          //                         subtitle:
          //                             "Note: Manual punching can be available only for tutor",
          //                         btnName: "No",
          //                         onTap: () async {
          //                              print("qqqqqqqqqqqqqqqq3");
          //                           Navigator.pop(context);
          //                         },
          //                         icon: const Icon(
          //                           Icons.info,
          //                           color: Colors.white,
          //                         ),
          //                         btnName2: 'Yes',
          //                         onTap2: () {
          //                            // Step 1: Close the dialog
          //                           Navigator.of(context).pop(); // closes dialog

          //                           // Step 2: Close BottomSheet 2 (NewEnrollmentPreview)
          //                           Navigator.of(context)
          //                               .pop(); // closes bottom sheet 2

          //                           // Step 3: Close BottomSheet 1 (EnrollmentForm)
          //                           Navigator.of(context)
          //                               .pop(); // closes bottom sheet 1
          //                         },
          //                         color: AppColors.secondary_color,
          //                         singleBtn: false);
          //                   });
          //             },
          //             child: Container(
          //               padding: EdgeInsets.symmetric(
          //                   horizontal: MediaQuery.sizeOf(context).width * 0.12,
          //                   vertical: MediaQuery.sizeOf(context).height * 0.015),
          //               decoration: BoxDecoration(
          //                   borderRadius: BorderRadius.only(topLeft: Radius.circular(12.0),),
          //                   color: Colors.white,
          //                   border: Border.all(color: AppColors.secondary_color,width: 1.5),),
          //               child: Center(
          //                 child: Text(
          //                   'Cancel',
          //                   style: GoogleFonts.nunito(
          //                       fontWeight: FontWeight.w500,
          //                       fontSize: 20.px,
          //                       color: AppColors.secondary_color),
          //                 ),
          //               ),
          //             ),
          //           ),
          //         ),
          //         Expanded(
          //           child: InkWell(
          //             onTap: () async {
          //                                     if (widget.userType == 0) {
          //                 int gettedValue =
          //                     await WebService.submitOwnerEnrollment(
          //                         context,
          //                         enrollmentPreview!.enrollmentdetails!.id!,
          //                         widget.isResubmit != null
          //                             ? widget.isResubmit
          //                             : false);
          //                 if (gettedValue == 200) {
          //                   await WebService.onGenerateCodeOwner(
          //                           context,
          //                           enrollmentPreview!.enrollmentdetails!.id!,
          //                           false,
          //                           true,1)
          //                       .then((value) {
          //                     if (value == 200) {
          //                       showModalBottomSheet(
          //                           // useRootNavigator: true,
          //                           barrierColor: Colors.black.withOpacity(.8),
          //                           context: context,
          //                           enableDrag: false,
          //                           isDismissible: false,
          //                           // showDragHandle: false,

          //                           shape: const RoundedRectangleBorder(
          //                             borderRadius: BorderRadius.vertical(
          //                                 top: Radius.circular(
          //                                     8.0)), // Set border radius
          //                           ),
          //                           builder: (context) {
          //                             // ignore: deprecated_member_use
          //                             return WillPopScope(
          //                               onWillPop: () async {
          //                                 // Returning false to prevent the bottom sheet from closing
          //                                 return false;
          //                               },
          //                               child: SubmittedModel(
          //                                 isVerify: false,
          //                                 userType: 0,
          //                                 onRefrence: widget.onRefrence,
          //                               ),
          //                             );
          //                           });
          //                     }
          //                   });
          //                 }
          //               } else {
          //                 await WebService.submitEnrollment(
          //                         context,
          //                         enrollmentPreview!.enrollmentdetails!.id!,
          //                         widget.isResubmit != null
          //                             ? widget.isResubmit
          //                             : false)
          //                     .then((value) async {
          //                   SharedPreferences prefs =
          //                       await SharedPreferences.getInstance();
          //                   if (value == 200) {
          //                     if (widget.qrFlow != null && widget.qrFlow!) {
          //                       //  print("enrollmentId===>${ enrollmentPreview!.enrollmentdetails!.id!}");
          //                       String? dummyCode =
          //                           prefs.getString("acceptance_code");
          //                       int statuscode =
          //                           await WebService.submitAcceptanceCode(
          //                               context,
          //                               enrollmentPreview!.enrollmentdetails!.id!,
          //                               dummyCode!);
          //                       if (statuscode == 200) {
          //                         Navigator.pop(context);

          //                         showModalBottomSheet(
          //                             // useRootNavigator: true,
          //                             barrierColor: Colors.black.withOpacity(0.8),
          //                             context: context,
          //                             isScrollControlled: true,
          //                             isDismissible: false,
          //                             enableDrag: false,
          //                             shape: const RoundedRectangleBorder(
          //                               borderRadius: BorderRadius.vertical(
          //                                   top: Radius.circular(
          //                                       0.0)), // Set border radius
          //                             ),
          //                             builder: (BuildContext context) {
          //                               return EnrollSuccessPopUp(
          //                                 userType: 1,
          //                                 isQR: true,
          //                               );
          //                             });
          //                       }
          //                     } else
          //                       showModalBottomSheet(
          //                           // useRootNavigator: true,
          //                           barrierColor: Colors.black.withOpacity(.8),
          //                           context: context,
          //                           enableDrag: false,
          //                           isDismissible: false,
          //                           // showDragHandle: false,

          //                           shape: const RoundedRectangleBorder(
          //                             borderRadius: BorderRadius.vertical(
          //                                 top: Radius.circular(
          //                                     8.0)), // Set border radius
          //                           ),
          //                           builder: (context) {
          //                             return SubmittedModel(
          //                               userType: 1,
          //                               isVerify: false,
          //                               // isOwner: true,
          //                             );
          //                           });
          //                     // Navigator.pop(context);
          //                   }
          //                 });
          //               }
          //             },
          //             child: Container(
          //               padding: EdgeInsets.symmetric(
          //                   horizontal: MediaQuery.sizeOf(context).width * 0.12,
          //                   vertical: MediaQuery.sizeOf(context).height * 0.015),
          //               decoration: BoxDecoration(
          //                 color: AppColors.secondary_color,
          //                   borderRadius: BorderRadius.only(topRight: Radius.circular(12)),
          //                   border: Border.all(color: AppColors.secondary_color)),
          //               child: Center(
          //                 child: Text(
          //                   widget.userType == 0 ? "Submit" : 'Submit',
          //                   style: GoogleFonts.nunito(
          //                       fontWeight: FontWeight.w500,
          //                       fontSize: 20.px,
          //                       color: Colors.white),
          //                 ),
          //               ),
          //             ),
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          // ),

          Positioned(
              top: 5,
              left: MediaQuery.sizeOf(context).width * 0.35,
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Colors.grey.withOpacity(0.75), //
                child: CircleAvatar(
                  radius: 35,
                  backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                  // backgroundImage: CachedNetworkImageProvider(url),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child:
                        //  CachedNetworkImage(
                        //   imageUrl: "${widget.tenantProfile}",
                        //   fit: BoxFit.cover,
                        //   placeholder: (context, url) =>
                        //       CircularProgressIndicator(),
                        //   errorWidget: (context, url, error) => Icon(
                        //     Icons.person_4,
                        //     color: Colors.white,
                        //   ),
                        // ),
                        CachedNetworkImage(
                      fit: BoxFit.cover,
                      width: 73,
                      height: 73,
                      imageUrl: "${widget.tenantProfile}",
                      errorWidget: (context, url, error) => const CircleAvatar(
                          radius: 58,
                          //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                          backgroundImage:
                              AssetImage('assets/no_profile.jpg')
                                  as ImageProvider),
                    ),
                  ),
                ),
              )),
        ]));
  }

  String formatDateString(String dateString) {
    DateTime parsedDate = DateTime.parse(dateString);
    DateFormat formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(parsedDate);
  }

  Widget _enroll3() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Container(
        height: 450,
        child: Column(
          children: [
            CustomTextField(
              placeholder: 'Enter start date',
              title: 'Tenancy Enrollment start date',
              showSurfix: false,
              validator: birthDateValidator,
              texttype: TextInputType.datetime,
              isMobile: false,
              textEditingController: TextEditingController(),
            ),
            const SizedBox(
              height: 20,
            ),
            CustomTextField(
              placeholder: 'Enter end date',
              title: 'Enrollment end date',
              showSurfix: false,
              validator: birthDateValidator,
              texttype: TextInputType.datetime,
              isMobile: false,
              textEditingController: TextEditingController(),
            ),
            const SizedBox(
              height: 20,
            ),
            CustomTextField(
              placeholder: 'Bronze',
              title: 'Tenancy Enrollment plan',
              showSurfix: false,
              validator: (value) {
                return '';
              },
              texttype: TextInputType.datetime,
              isMobile: false,
              textEditingController: TextEditingController(),
            ),
            const SizedBox(
              height: 20,
            ),
            const Expanded(child: SizedBox()),
            CustomButtons(
                title: 'Requst Enrollments',
                buttonTypeOutline: false,
                borderPriColor: false,
                onPress: () {
                  showAgreeAlert();
                },
                buttonfullwidth: true)
          ],
        ),
      ),
    );
  }

  void showAgreeAlert() {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            content: AlertBox(),
          );
        });
  }
}

class AlertBox extends StatelessWidget {
  AlertBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(),
      height: 200,
      width: 300,
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: CloseButton(
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
          Text(
            'Do you agree to share your\ndetails with the owner?',
            style: AppTextStyles.heading16,
            textAlign: TextAlign.center,
          ),
          const SizedBox(
            height: 20,
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const PreviewDetails()));
            },
            child: Container(
              height: 50,
              width: 90,
              decoration: BoxDecoration(
                  color: AppColors.primary_color,
                  borderRadius: BorderRadius.circular(12.0)),
              child: Center(
                  child: Text(
                'Yes',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500,
                    fontSize: 16.px,
                    color: Colors.white),
              )),
            ),
          ),
        ],
      ),
    );
  }
}
