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

  @override
  Widget build(BuildContext context) {
    print(
        "gettinsahgdfajhsfdjahsgchjksdgCHJKsadbvkjvghad,====>${widget.varification.verification!.roomcategory!}");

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
                  gradient: LinearGradient(colors: [Colors.white, Color(0XFFE9EEFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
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
                         widget.onRefrence();
                         
                        },
                      ),
                    ),
                    Center(
                      child: Text(
                        "Verification preview",
                        style: GoogleFonts.nunito(
                            fontSize: 20.px,
                            fontWeight: FontWeight.w600,
                            color: Color(0XFF070059)),
                      ),
                    ),
                        SizedBox(height: 10),
                    Container(
                     
                      // decoration: BoxDecoration( color: AppColors.primary_color.withOpacity(0.5),
                      
                      // borderRadius: BorderRadius.circular(10)
                      //  ),
                      padding: EdgeInsets.all(8),
                      child: Row(children: [
                        ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                        ),
                        child: CachedNetworkImage(
                          imageUrl: "${widget.varification.verification!.property!.media[0].filePath ?? ""}",
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              const CircularProgressIndicator(),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      ),
                    ),
                        SizedBox(width: 10),
                        Expanded(
                            child: Column(
                              
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                          // Row(
                          //   children: [
                          //     Text(
                          //       "${widget.varification.verification!.property!.propertyName ?? ""}",
                          //       style: GoogleFonts.nunito(
                          //           fontSize: 18.px,
                          //           fontWeight: FontWeight.w600,
                          //           color: Colors.black),
                          //     ),
                          //     SizedBox(width: 4),
                          //      Text(
                          //   "(${widget.varification.verification!.property!.category ?? ""})",
                          //   style: GoogleFonts.nunito(
                          //       fontSize: 14.px,
                          //       fontWeight: FontWeight.w600,
                          //       color: Colors.black.withOpacity(0.5)),
                          // ),
                          //   ],
                          // ),
                                                     Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      "${widget.varification.verification!.property!.propertyName ?? ""}",
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.nunito(
        fontWeight: FontWeight.w600,
        fontSize: 18.px,
        color: Colors.black,
      ),
    ),
    //SizedBox(height: 4),
    Text(
     "(${widget.varification.verification!.property!.category ?? ""})",
      style: GoogleFonts.nunito(
    fontWeight: FontWeight.w600,
    fontSize: 15.px,
    color: Colors.grey
                                                            
  )
    ),
  ],
),
                         
                          // Text(
                          //   widget.varification.verification!.property!.category == "PG" ? "${widget.varification.verification!.property!.roomCategory ?? ""}":
                          //   "${widget.varification.verification!.property!.size ?? ""}",
                          //   style: GoogleFonts.nunito(
                          //       fontSize: 14.px,
                          //       fontWeight: FontWeight.w600,
                          //       color: Colors.black.withOpacity(0.5)),
                          // ),
                          Container(
                      
                            width: MediaQuery.of(context).size.width * 0.6,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                               // "${widget.varification.verification!.property!.location!.street ?? ""},${widget.varification.verification!.property!.location!.city ?? ""},${widget.varification.verification!.property!.location!.state ?? ""}",
                                "${widget.varification.verification!.property!.location!.city ?? ""}, ${widget.varification.verification!.property!.location!.state ?? ""}",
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
                    NewPreviewField(
                      title: 'Name',
                      value: widget.varification.verification!.user!.firstName!,
                    ),
                    NewPreviewField(
                      title: 'Email ID',
                      value: widget.varification.verification!.user!.email ?? "",
                    ),
                    widget.varification.verification!.status == 1?
                    NewPreviewField(
                      title: 'Phone Number',
                      value: widget.varification.verification!.user!.mobileNo!,
                    ):SizedBox.shrink(),
                    if (widget.tabIndex == 1 || widget.tabIndex == 3)
                      NewPreviewField(
                        title: 'Employment Status',
                        value: widget.varification.verification!.jobStatus!,
                      ),
                    if (widget.tabIndex == 1)
                      NewPreviewField(
                        title: 'Occupant Type',
                        value: widget.varification.verification!.occupantType!,
                      ),
                    if (widget.tabIndex == 3)
                      NewPreviewField(
                        title: 'Room Type',
                        value: widget.varification.verification!.roomcategory!
                            .join(", "),
                      ),
                    if (widget.tabIndex == 3)
                      NewPreviewField(
                        title: 'Gender',
                        value: widget.varification.verification!.gender!,
                      ),
                    if (widget.tabIndex == 1)
                      NewPreviewField(
                        title: 'No Of Adults',
                        value: widget
                            .varification.verification!.noOfOccupantsAdults!
                            .toString(),
                      ),
                    if (widget.tabIndex == 1 &&
                        widget.varification.verification!.noOfOccupantsKids!
                            .toString()
                            .isNotEmpty &&
                        widget.varification.verification!.noOfOccupantsKids !=
                            null && widget.varification.verification!.noOfOccupantsKids! > 0)
                      NewPreviewField(
                        title: 'Children',
                        value: widget
                            .varification.verification!.noOfOccupantsKids!
                            .toString(),
                      ),
                    // if (widget.tabIndex == 1)
                    //   NewPreviewField(
                    //     title: 'Are there any individuals with disabilities?',
                    //     value: widget.varification.verification!
                    //                 .hasDisabledPerson! ==
                    //             1
                    //         ? " Yes"
                    //         : "No",
                    //   ),
                    if (widget.tabIndex == 1)
                      NewPreviewField(
                        title: 'Food Type',
                        value: widget
                            .varification.verification!.dietaryPreference!,
                      ),
                    if (widget.tabIndex == 1 &&
                        widget.varification.verification!.typesOfVehicle
                            .join(', ')
                            .isNotEmpty)
                      NewPreviewField(
                        title: 'Vehicles Owned',
                        value: widget.varification.verification!.typesOfVehicle
                            .join(', '),
                      ),
                    if (widget.tabIndex == 2)
                      NewPreviewField(
                        title: 'Business Name',
                        value:
                            "${widget.varification.verification!.companyName}",
                      ),
                    if (widget.tabIndex == 2)
                      NewPreviewField(
                        title: 'Business Type',
                        value:
                            "${widget.varification.verification!.companyType}",
                      ),
                    if (widget.tabIndex == 2 &&
                        widget.varification.verification!
                            .officeRegistrationNumber.isNotEmpty)
                      NewPreviewField(
                        title: "Business Registration Number",
                        value:
                            "${widget.varification.verification!.officeRegistrationNumber}",
                      ),
                    NewPreviewField(
                      title: 'Address',
                      value:
                             widget.varification.verification!.status == 1?
                          "${widget.varification.verification!.user!.address1 ?? ""}, ${widget.varification.verification!.user!.address2 ?? ""}, ${widget.varification.verification!.user!.city ?? ""}, ${widget.varification.verification!.user!.state ?? ""}"
                          :"${widget.varification.verification!.user!.address2 ?? ""},${widget.varification.verification!.user!.city ?? ""}, ${widget.varification.verification!.user!.state ?? ""}",
                    ),
                    if (widget.varification.verification!.additionalInformation!
                            .isNotEmpty &&
                        widget.varification.verification!
                                .additionalInformation !=
                            null)
                      NewPreviewField(
                        title: 'Additional Info',
                        value: widget
                            .varification.verification!.additionalInformation!,
                      ),
                    SizedBox(height:35)
                    // SvgPicture.asset('assets/login_bg1.svg'),
                    // SizedBox(height: 10),
                  ],
                ),
              ),
              // Positioned(
              //   top: 5,
              //   left: MediaQuery.sizeOf(context).width * 0.35,
              //   child: CircleAvatar(
              //     radius: 40,
              //     backgroundColor: AppColors.secondary_color.withOpacity(0.3),
              //     child: CircleAvatar(
              //       radius: 40,
              //       backgroundColor: AppColors.secondary_color.withOpacity(0.3),
              //       child: CircleAvatar(
              //         radius: 35,
              //         backgroundColor:
              //             AppColors.secondary_color.withOpacity(0.3),
              //         child: ClipRRect(
              //           borderRadius: BorderRadius.circular(20),
              //           child: CachedNetworkImage(
              //             imageUrl:
              //                 "${widget.varification.verification!.user!.profileImages}",
              //             errorWidget: (context, url, error) =>
              //                 Icon(Icons.person),
              //           ),
              //         ),
              //         // backgroundImage: CachedNetworkImageProvider(widget
              //         //             .varification
              //         //             .verification!
              //         //             .user!
              //         //             .profileImages !=
              //         //         null
              //         //     ? "${widget.varification.verification!.user!.profileImages}"
              //         //     : ""),
              //         // child: widget.varification.verification!.user!
              //         //             .profileImages ==
              //         //         null
              //         //     ? Center(
              //         //         child: Icon(Icons.person),
              //         //       )
              //         //     : null,

              //         //  backgroundImage: CachedNetworkImageProvider(url),
              //         // child: ClipRRect(
              //         //   borderRadius: BorderRadius.circular(30),
              //         //   child: CachedNetworkImage(
              //         //     imageUrl: widget.varification.verification!.user!
              //         //                 .profileImages !=
              //         //             null
              //         //         ? "${widget.varification.verification!.user!.profileImages}"
              //         //         : "",

              //         //   ),
              //         // ),
              //       ),
              //     ),
              //   ),
              //   // Positioned(
              //   //   top: 5,
              //   //   left: MediaQuery.sizeOf(context).width * 0.35,
              //   //   child: CircleAvatar(
              //   //     radius: 40,
              //   //     backgroundColor: Colors.white.withOpacity(0.5),
              //   //     child: CircleAvatar(
              //   //       radius: 35,
              //   //       backgroundColor: Colors.white,
              //   //       backgroundImage: CachedNetworkImageProvider(widget
              //   //                   .varification.verification!.user!.profileImages !=
              //   //               null
              //   //           ? "${widget.varification.verification!.user!.profileImages}"
              //   //           : 'https://uxwing.com/wp-content/themes/uxwing/download/peoples-avatars/avatar-icon.png'),
              //   //       //  backgroundImage: CachedNetworkImageProvider(url),
              //   //       // child: ClipRRect(
              //   //       //   borderRadius: BorderRadius.circular(30),
              //   //       //   child: CachedNetworkImage(
              //   //       //     imageUrl: widget.varification.verification!.user!
              //   //       //                 .profileImages !=
              //   //       //             null
              //   //       //         ? "${widget.varification.verification!.user!.profileImages}"
              //   //       //         : "",

              //   //       //   ),
              //   //       // ),
              //   //     ),
              //   //   ),
              //   // ),
              // )
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.varification.verification!.status == 0)
                Container(
                  height: 60,
                  // decoration: BoxDecoration(
                  //     color: AppColors.primary_color,
                  //     borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context);
                            widget.onAccept();
                          } /*() {
                                showDialog(
                                    barrierDismissible: false,
                                    context: context,
                                    builder: (context) {
                                      return CustomDialogBox(
                                        title1: ' Are you sure you want to ',
                                        title2: "accept ?",
                                        subtitle:
                                            "Note: Manual punching can be available only for tutor",
                                        btnName: "Yes",
                                        onTap: () async {
                                          Navigator.pop(context);
                                          Navigator.pop(context);
                                          var result = await onAcceptVerification(
                                              widget.varification.verificationId!,
                                              context);
                                          if (result == 200) {
                                            print(
                                                "getting true while after onaccept");
                                            // Navigator.pop(context);
                                            await showModalBottomSheet(
                                              context: context,
                                              isDismissible: false,
                                              enableDrag: false,
                                              builder: (context) => SubmittedModel(
                                                type: 0,
                                                tabIndex: widget.tabIndex,
                                              ),
                                            );
                                          }
                                        },
                                        icon: const Icon(
                                          Icons.info,
                                          color: Colors.white,
                                        ),
                                        btnName2: 'No',
                                        onTap2: () {
                                          Navigator.pop(context);
                                        },
                                        color: AppColors.secondary_color,
                                        singleBtn: false,
                                      );
                                    });
                                  
                                // Navigator.pop(context);
                                // widget.onAccept();
                              }*/
                          ,
                          child: 
                          // Container(
                          //   padding: EdgeInsets.symmetric(
                          //       horizontal:
                          //           MediaQuery.sizeOf(context).width * 0.12,
                          //       vertical:
                          //           MediaQuery.sizeOf(context).height * 0.015),
                          //   decoration: BoxDecoration(
                          //           color: AppColors.secondary_color,
                          //           borderRadius: BorderRadius.only(topLeft: Radius.circular(12)),
                          //           border: Border.all(
                          //               color: AppColors.secondary_color),
                          //         ),
                          //   child: Center(
                          //     child: Text(
                          //       'Accept',
                          //       style: GoogleFonts.nunito(
                          //         fontSize: 16,
                          //         fontWeight: FontWeight.w700,
                          //         color: Colors.white,
                          //       ),
                          //     ),
                          //   ),
                          // ),
                          Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: MediaQuery.sizeOf(context).width * 0.12,
                            vertical: MediaQuery.sizeOf(context).height * 0.015),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(topLeft: Radius.circular(12.0),),
                            color: AppColors.secondary_color,
                            border: Border.all(color: AppColors.secondary_color,width: 1.5),),
                        child: Center(
                          child: Text(
                            'Accept',
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w500,
                                 fontSize: 16,
                                color: Colors.white),
                          ),
                        ),
                      ),
                        ),
                      ),
                      // Container(
                      //   height: 40,
                      //   width: 2.0,
                      //   color: Colors.white,
                      // ),
                      Expanded(
                        child: InkWell(
                            onTap: () async {
                              Navigator.pop(context);
                        
                              widget.onReject();
                            },
                            child: 
                            // Container(
                            //   padding: EdgeInsets.symmetric(
                            //       horizontal:
                            //           MediaQuery.sizeOf(context).width * 0.12,
                            //       vertical:
                            //           MediaQuery.sizeOf(context).height * 0.015),
                            //   decoration: BoxDecoration(
                            //         color: Colors.white,
                            //         borderRadius: BorderRadius.only(topRight: Radius.circular(12)),
                            //         border: Border.all(color: AppColors.secondary_color),
                            //       ),
                            //   child: Center(
                            //     child: Text(
                            //       'Query',
                            //       style: GoogleFonts.nunito(
                            //           fontSize: 16,
                            //           fontWeight: FontWeight.w700,
                            //           color: AppColors.secondary_color),
                            //     ),
                            //   ),
                            // )
                            Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: MediaQuery.sizeOf(context).width * 0.12,
                            vertical: MediaQuery.sizeOf(context).height * 0.015),
                        decoration: BoxDecoration(
                          color: Colors.white,
                            borderRadius: BorderRadius.only(topRight: Radius.circular(12)),
                            border: Border.all(color: AppColors.secondary_color)),
                        child: Center(
                          child: Text(
                           'Query',
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w500,
                                fontSize: 20.px,
                                color: AppColors.secondary_color),
                          ),
                        ),
                      ),
                            ),
                      ),
                    ],
                  ),
                )
              else if (!checkEnrolled(
                      widget.varification.verification!.enrollmentList,
                      widget.varification.verification!.id) &&
                  widget.varification.verification!.status! == 1)
               InkWell(
                      onTap: () async {
                           _planType.clear();
                      _startDate.clear();
                      _endDate.clear();
                    if ( widget.next != null && widget.next!){
                      showModalBottomSheet(
                          barrierColor: Colors.black.withOpacity(0.8),
                          // useRootNavigator: true,
                          isDismissible: false,
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(
                                0.0,
                              ),
                            ), // Set border radius
                          ),
                          builder: (BuildContext context) {
                            return EnrollmentForm(
                              next: widget.next,
                              startDateController: _startDate,
                              endDateController: _endDate,
                              planTypeController: _planType,
                              dateFormatter: _dateFormatter,
                              dateValidator: birthDateValidator,
                              onCheckboxChanged: _handleCheckboxChanged,
                              onSubmit: () {
                                print(
                                    "Status: ${widget.varification.verification!.status}");
                                print(
                                    "Selected Room Category: ${widget.varification.verification!.property!.category}");
                                if (_startDate.text == "" ||
                                    _endDate.text == "") {
                                  SnackBarUtils.showErrorSnackBar(context,
                                      "Please fill the required fields");
                                } else if (widget.varification.verification!
                                            .status ==
                                        1 &&
                                    _selectedRoomCategoryType.text.isEmpty &&
                                    widget.varification.verification!.property!
                                            .category ==
                                        "PG") {
                                  print(
                                      "Showing SnackBar for empty room category");
                                  SnackBarUtils.showErrorSnackBar(
                                      context, "Please choose the Room type");
                                } else {
                                  postEnrollment(
                                      context,
                                      _startDate.text,
                                      _endDate.text,
                                      widget.varification.verification!.id!,
                                      1,
                                      _selectedRoomCategoryType.text,
                                      widget.varification.verification!
                                          .property!.category!);
                                }
                              },
                              isChecked: _isChecked,
                              verificationId:
                                  widget.varification.verificationId!,
                              profileImage: '',
                              profileName: '',
                              wowId: '',
                              ratings: 0.0,
                              userRated: '',
                              roomCategory: widget
                                      .varification.verification!.roomcategory
                                      ?.cast<String>() ??
                                  [],
                              selectedRoomCategory: _selectedRoomCategoryType,
                              propertyCategory: widget.varification
                                  .verification!.property!.category,
                              resubmitCount: 0,
                            );
                          });
                    }
                    else{

                    
                           final parentContext = Navigator.of(context, rootNavigator: true).context;
                                          showAccountConfirmationDialog(
                                              context: parentContext,
                                              title: 'Choose Enrollment Method',
                                              content:
                                                  "Please select how you'd like to proceed with enrollment",
                                              onQrCodeSetup: () async {
                                               // Navigator.pop(context);
                                                _showQrCodeBottomSheet(
                                                  parentContext,
                                                 widget. propertyDetail!.qrImageList
                                                          .isNotEmpty
                                                      ? "${widget.propertyDetail!.qrImageList.first.qrImage}"
                                                      : "",
                                                 widget. propertyDetail!.propertyName,
                                                );
                                              },
                                              onAccountSetup: () async {
                      showModalBottomSheet(
                          barrierColor: Colors.black.withOpacity(0.8),
                          // useRootNavigator: true,
                          isDismissible: false,
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(
                                0.0,
                              ),
                            ), // Set border radius
                          ),
                          builder: (BuildContext context) {
                            return EnrollmentForm(
                              next: widget.next,
                              startDateController: _startDate,
                              endDateController: _endDate,
                              planTypeController: _planType,
                              dateFormatter: _dateFormatter,
                              dateValidator: birthDateValidator,
                              onCheckboxChanged: _handleCheckboxChanged,
                              onSubmit: () {
                                print(
                                    "Status: ${widget.varification.verification!.status}");
                                print(
                                    "Selected Room Category: ${widget.varification.verification!.property!.category}");
                                if (_startDate.text == "" ||
                                    _endDate.text == "") {
                                  SnackBarUtils.showErrorSnackBar(context,
                                      "Please fill the required fields");
                                } else if (widget.varification.verification!
                                            .status ==
                                        1 &&
                                    _selectedRoomCategoryType.text.isEmpty &&
                                    widget.varification.verification!.property!
                                            .category ==
                                        "PG") {
                                  print(
                                      "Showing SnackBar for empty room category");
                                  SnackBarUtils.showErrorSnackBar(
                                      context, "Please choose the Room type");
                                } else {
                                  postEnrollment(
                                      context,
                                      _startDate.text,
                                      _endDate.text,
                                      widget.varification.verification!.id!,
                                      1,
                                      _selectedRoomCategoryType.text,
                                      widget.varification.verification!
                                          .property!.category!);
                                }
                              },
                              isChecked: _isChecked,
                              verificationId:
                                  widget.varification.verificationId!,
                              profileImage: '',
                              profileName: '',
                              wowId: '',
                              ratings: 0.0,
                              userRated: '',
                              roomCategory: widget
                                      .varification.verification!.roomcategory
                                      ?.cast<String>() ??
                                  [],
                              selectedRoomCategory: _selectedRoomCategoryType,
                              propertyCategory: widget.varification
                                  .verification!.property!.category,
                              resubmitCount: 0,
                            );
                          });
                                              });
                    }
                      },
                      child: Card(
                        elevation: 10.0,
                        child: Container(
                  height: 53,
                  width:  MediaQuery.of(context).size.width,
                  padding: EdgeInsets.all(10),
                 decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            color:  const Color(0XFFFF9E14),
            border: Border.all(color:  
             Color(0XFFFF9E14), width: 2.0),
             boxShadow:  [
            BoxShadow(
                color: Colors.black.withOpacity(0.3), blurRadius: 1)
             ]
                  ),
                  
                  child: Center(
                    child: Text(
                     widget.next != null && widget.next!
                        ? "Next"
                        : "Enroll Now",
                      style:GoogleFonts.nunito(
                  fontSize: 18,
                  color: 
             Colors.white,
                  fontWeight: FontWeight.w700,
            )
                    ),
                  ),
                ),
                      ),
                    ),
                   
            ],
          ),
        )
      ],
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
          title: Text("Enter query reason"),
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
          title: Text(title),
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
                        color: AppColors.primary_color,
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(
                        'QR Code',
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500, color: Colors.white),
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
                        color: AppColors.secondary_color,
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(
                        'Form Type',
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500, color: Colors.white),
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
              SizedBox(height: 16),
              Text(
                "${propertyName}",
                style: AppTextStyles.submissionMessage,
              ),
              CachedNetworkImage(
                imageUrl: qrCodeUrl,
                placeholder: (context, url) => CircularProgressIndicator(),
                errorWidget: (context, url, error) => Icon(Icons.error),
                width: 200,
                height: 200,
              ),
              SizedBox(height: 16),
              Text(
                "Scan QR to enroll",
                style: AppTextStyles.iconTextStyle,
              ),
              SizedBox(
                height: 10,
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Share.share(qrCodeUrl, subject: 'QR Code');
                },
                icon: Icon(Icons.share),
                label: Text('Share'),
              ),
              SizedBox(height: 16),
              SizedBox(height: 16),
              SizedBox(height: 16),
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
            Text(
                widget.type == 0
                    ? 'Verification request accepted.'
                    : 'Verification request rejected.',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500,
                    fontSize: 20.px,
                    color: Colors.black)),
            SizedBox(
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
            SizedBox(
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
            SizedBox(
              height: 15,
            ),
          ],
        ),
      ),
    );
  }
}
