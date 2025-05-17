import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/timeUtils.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';

class VerifyContainer extends StatefulWidget {
  VerifyContainer(
      {super.key,
      required this.title,
      required this.verification,
      this.onResendVerification,
      this.onViewRejectionMessage,
      this.onResubmitVerifiaction,
      required this.tenant,
      this.onAccept,
      this.onReject,
      this.onTap,
      this.onViewReson,
      this.onEnroll,
      this.onTenantEnroll,
      this.isResubmit,
      this.reSubmitInfo,
      required this.onDelete,
      required this.viewIcon, required this.resubmitCount});

  final bool tenant;
  final String title;
  final Pending verification;
  // final int currentIdex;
  final Function()? onResendVerification;
  final Function()? onViewRejectionMessage;
  final Function()? onResubmitVerifiaction;
  final Function()? onAccept;
  final Function()? onReject;
  final Function()? onTap;
  final VoidCallback? onViewReson;
  final VoidCallback? onEnroll;
  final VoidCallback? onTenantEnroll;
  final bool? isResubmit;
  final List<ResubmitInfo>? reSubmitInfo;
  final VoidCallback? onDelete;
   final bool viewIcon;
   final int resubmitCount;

  @override
  State<VerifyContainer> createState() => _VerifyContainerState();
}

class _VerifyContainerState extends State<VerifyContainer> {
  bool _isButtonDisabled = false;

   final TapGestureRecognizer _tapRecognizer = TapGestureRecognizer();
  @override
  void initState() {
    super.initState();
  }

  String getStatus(int index) {
    switch (index) {
      case 0:
        return "Processing";
      case 1:
        return "Accepted";
      case 2:
        return "Query";
      case 3:
        return "Rejected";

      default:
        return "Processing";
    }
  }

  @override
  Widget build(BuildContext context) {
    return 
    // InkWell(
    //   onTap: () {
    //     if (_isButtonDisabled) return;
    //     setState(() {
    //       _isButtonDisabled = true;
    //     });
    //     widget.onTap!();
    //     Future.delayed(Duration(seconds: 2), () {
    //       setState(() {
    //         _isButtonDisabled = false;
    //       });
    //     });
    //   },
    //   child: ClipRRect(
    //     borderRadius: BorderRadius.circular(8),
    //     child: Stack(
    //       children: [
    //         Container(
    //           height: 230,
    //           width: MediaQuery.sizeOf(context).width,
    //           child: ClipRRect(
    //             borderRadius: BorderRadius.circular(8.0),
    //             child: CachedNetworkImage(
    //               imageUrl: widget
    //                       .verification.verification!.property!.media.isNotEmpty
    //                   ? widget.verification.verification!.property!.media[0]
    //                       .filePath!
    //                   : "",
    //               fit: BoxFit.cover,
    //               placeholder: (context, url) => CircularProgressIndicator(),
    //               errorWidget: (context, url, error) => Icon(Icons.error),
    //             ),
    //           ),
    //         ),
            // if (widget.reSubmitInfo != null &&
            //     widget.reSubmitInfo!.isNotEmpty)
            // Positioned(
            //   right: 10,
            //   top: 10,
            //   child: PopupMenuButton<String>(
            //     position: PopupMenuPosition.under,
            //     padding: EdgeInsets.all(0),
            //     surfaceTintColor: Colors.white,
            //     onSelected: (value) async {
            //       if (widget.reSubmitInfo != null &&
            //           widget.reSubmitInfo!
            //               .isNotEmpty) if (value == "ResubmitInfo") {
            //         showModalBottomSheet(
            //           context: context,
            //           backgroundColor: Colors.white,
            //           builder: (BuildContext context) {
            //             return Padding(
            //               padding: const EdgeInsets.all(16.0),
            //               child: SizedBox(
            //                 width: MediaQuery.of(context).size.width,
            //                 height: MediaQuery.of(context).size.height * 0.5,
            //                 child: SingleChildScrollView(
            //                   child: Column(
            //                     mainAxisSize: MainAxisSize.min,
            //                     crossAxisAlignment: CrossAxisAlignment.start,
            //                     children: [
            //                       Padding(
            //                         padding: const EdgeInsets.only(bottom: 10),
            //                         child: Text(
            //                           "Query log",
            //                           style:AppTextStyles.userName()
            //                         ),
            //                       ),
            //                       Column(
            //                         mainAxisSize: MainAxisSize.min,
            //                         children: widget.reSubmitInfo!.map((data) {
            //                           return Container(
            //                             width:
            //                                 MediaQuery.of(context).size.width,
            //                             child: Column(
            //                               children: [
            //                                 Align(
            //                                   alignment: Alignment.centerRight,
            //                                   child: Container(
            //                                     padding: EdgeInsets.symmetric(
            //                                         horizontal: 12,
            //                                         vertical: 10),
            //                                     decoration: BoxDecoration(
            //                                         color: AppColors
            //                                             .primary_color
            //                                             .withOpacity(0.5),
            //                                         borderRadius:
            //                                             BorderRadius.only(
            //                                                 topLeft:
            //                                                     Radius.circular(
            //                                                         15),
            //                                                 bottomLeft:
            //                                                     Radius.circular(
            //                                                         15),
            //                                                 topRight:
            //                                                     Radius.circular(
            //                                                         15))),
            //                                     child: RichText(
            //                                       text: TextSpan(
            //                                         children: [
            //                                           TextSpan(
            //                                             text:
            //                                                 "${data.senderName}: ",
            //                                             style:
            //                                                AppTextStyles.heading16
            //                                           ),
            //                                           TextSpan(
            //                                             text:
            //                                                 "${data.rejectReason}",
            //                                             style:
            //                                                  AppTextStyles.rejectReasonText
            //                                           ),
            //                                         ],
            //                                       ),
            //                                     ),
            //                                   ),
            //                                 ),
            //                                 Align(
            //                                     alignment:
            //                                         Alignment.centerRight,
            //                                     child: Text(
            //                                         "${formatDateTime(data.senderdate!)}",
            //                                         style: AppTextStyles.senderdateText)),
            //                                 if (data.answer!.isNotEmpty)
            //                                   SizedBox(height: 10),
            //                                 if (data.answer!.isNotEmpty)
            //                                   Align(
            //                                     alignment: Alignment.centerLeft,
            //                                     child: Container(
            //                                       padding: EdgeInsets.symmetric(
            //                                           horizontal: 12,
            //                                           vertical: 10),
            //                                       decoration: BoxDecoration(
            //                                           color: AppColors
            //                                               .secondary_color
            //                                               .withOpacity(0.5),
            //                                           borderRadius:
            //                                               BorderRadius.only(
            //                                                   topLeft: Radius
            //                                                       .circular(15),
            //                                                   bottomRight:
            //                                                       Radius
            //                                                           .circular(
            //                                                               15),
            //                                                   topRight: Radius
            //                                                       .circular(
            //                                                           15))),
            //                                       child: RichText(
            //                                         text: TextSpan(
            //                                           children: [
            //                                             TextSpan(
            //                                               text:
            //                                                   "${data.receiverName}: ",
            //                                               style: AppTextStyles.heading16
            //                                             ),
            //                                             TextSpan(
            //                                               text:
            //                                                   "${data.answer}",
            //                                               style: AppTextStyles.rejectReasonText
            //                                             ),
            //                                           ],
            //                                         ),
            //                                       ),
            //                                     ),
            //                                   ),
            //                                 if (data.answer!.isNotEmpty)
            //                                   Text(
            //                                       "${formatDateTime(data.receiverdate!)}",
            //                                       style:  AppTextStyles.senderdateText),
            //                                 if (data.answer!.isNotEmpty)
            //                                   Divider(),
            //                               ],
            //                             ),
            //                           );
            //                         }).toList(),
            //                       ),
            //                     ],
            //                   ),
            //                 ),
            //               ),
            //             );
            //           },
            //         );
            //       }
            //       if (value == "Delete") {
            //         ////////
            //         // _showDeleteConfirmationDialog(context);
            //         widget.onDelete!();
            //       }
            //     },
            //     icon: Container(
            //         padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            //         decoration: BoxDecoration(
            //           borderRadius: BorderRadius.circular(8),
            //           color: Colors.black.withOpacity(.6),
            //         ),
            //         child: Icon(
            //           Icons.more_vert,
            //           color: Colors.white,
            //         )),
            //     itemBuilder: (context) {
            //       return [
            //         if (widget.reSubmitInfo != null &&
            //             widget.reSubmitInfo!.isNotEmpty)
            //           PopupMenuItem<String>(
            //             value: 'ResubmitInfo',
            //             child: Container(
            //               padding: EdgeInsets.only(left: 8),
            //               child: Row(
            //                 mainAxisAlignment: MainAxisAlignment.start,
            //                 mainAxisSize: MainAxisSize.min,
            //                 children: [
            //                   Icon(Icons.remove_red_eye),
            //                   SizedBox(
            //                     width: 5,
            //                   ),
            //                   Text('Query log')
            //                 ],
            //               ),
            //             ),
            //             padding: EdgeInsets.all(0),
            //           ),
            //         PopupMenuItem<String>(
            //           value: 'Delete',
            //           child: Container(
            //             padding: EdgeInsets.only(left: 8),
            //             child: Row(
            //               mainAxisAlignment: MainAxisAlignment.start,
            //               mainAxisSize: MainAxisSize.min,
            //               children: [
            //                 Icon(Icons.delete),
            //                 SizedBox(
            //                   width: 5,
            //                 ),
            //                 Text('Delete')
            //               ],
            //             ),
            //           ),
            //           padding: EdgeInsets.all(0),
            //         ),
            //       ];
            //     },
            //   ),
            // ),
    //         Positioned(
    //           left: 10,
    //           top: 10,
    //           child: Container(
    //             padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    //             decoration: BoxDecoration(
    //               borderRadius: BorderRadius.circular(8),
    //               color: Colors.black.withOpacity(.6),
    //             ),
    //             child: Row(
    //               children: [
    //                 Row(
    //                   mainAxisSize: MainAxisSize.min,
    //                   children: [
    //                     CircleAvatar(
    //                       radius: 5,
    //                       backgroundColor: widget
    //                                   .verification.verification!.status ==
    //                               0
    //                           ? Colors.orange
    //                           : widget.verification.verification!.status == 1
    //                               ? Colors.green
    //                               : widget.verification.verification!.status == 2
    //                                   ? const Color.fromARGB(255, 240, 109, 99)
    //                                   : widget.verification.verification!.status ==
    //                                           3
    //                                       ? const Color.fromARGB(255, 243, 36, 21)
    //                                       : null,
    //                     ),
    //                     SizedBox(
    //                       width: 5,
    //                     ),
    //                     Text(
    //                       '${getStatus(widget.verification.verification!.status!)}',
    //                       style: AppTextStyles.buttonWhite16Bold,
    //                     ),
    //                   ],
    //                 ),
    //                widget. viewIcon==false?
    //                 SizedBox(
    //                   width: 10,):SizedBox.shrink(),
    //                widget. viewIcon==false? Icon(Icons.visibility, color: Colors.white):SizedBox.shrink(),
    //               ],
    //             ),
    //           ),
    //         ),
    //         Positioned(
    //           bottom: 10,
    //           left: 15,
    //           right: 15,
    //           child: Container(
    //             padding: EdgeInsets.symmetric(horizontal: 10, vertical: 14),
    //             decoration: BoxDecoration(
    //                 borderRadius: BorderRadius.circular(12),
    //                 color: Colors.black.withOpacity(0.6)),
    //             child: Column(
    //               crossAxisAlignment: CrossAxisAlignment.start,
    //               children: [
    //                 Row(
    //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                   children: [
    //                     Text(
    //                       '${widget.verification.verification!.property!.propertyName}',
    //                       style: AppTextStyles.quoteMark,
    //                     ),
    //                     if (widget.verification.verification!.property!.size!
    //                         .isNotEmpty)
    //                       Text(
    //                         '${widget.verification.verification!.property!.size}',
    //                         style: AppTextStyles.noteWhite14
    //                       ),
    //                   ],
    //                 ),
    //                 SizedBox(
    //                   height: 10,
    //                 ),
    //                 if (!widget.tenant)
    //                   Text(
    //                     'Tenant name: ${widget.verification.verification!.user!.firstName!} ${widget.verification.verification!.user!.lastName!}',
    //                     maxLines: 1,
    //                     overflow: TextOverflow.ellipsis,
    //                     style: AppTextStyles.tenate
    //                    ),
    //                 if (!widget.tenant)
    //                   SizedBox(
    //                     height: 10,
    //                   ),
    //                 Row(
    //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                   children: [
    //                     SizedBox(
    //                       width: MediaQuery.of(context).size.width *0.5,
    //                       child: Text(
    //                         '${widget.verification.verification!.property!.location!.area}, ${widget.verification.verification!.property!.location!.city}',
    //                         softWrap: true,
    //                          overflow: TextOverflow.visible,
    //                          maxLines: 2,
    //                         style:AppTextStyles.buttonText,
    //                       ),
    //                     ),
    //                     if (widget.verification.verification!.property!
    //                         .expectedRent!.isNotEmpty)
    //                       Text(
    //                         '₹${widget.verification.verification!.property!.expectedRent} /Month',
    //                         style: AppTextStyles.buttonText,
    //                       ),
    //                     if (widget.verification.verification!.property!
    //                             .category ==
    //                         "PG")
    //                       Text(
    //                         '₹${widget.verification.verification!.property!.pgRent!.split(',').first.split('--').first} /Month',
    //                         style: AppTextStyles.buttonText,
    //                       ),
    //                   ],
    //                 ),
    //                 SizedBox(
    //                   height: 10,
    //                 ),
    //                 if (widget.tenant)
    //                   Row(
    //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                     children: [
    //                       if (widget.verification.verification!.status == 0)
    //                         InkWell(
    //                           onTap: () {
    //                             widget.onResendVerification!();
    //                           },
    //                           child: Padding(
    //                             padding:
    //                                 const EdgeInsets.symmetric(horizontal: 4),
    //                             child: Container(
    //                               padding: EdgeInsets.symmetric(
    //                                   horizontal: 16, vertical: 5),
    //                               decoration: BoxDecoration(
    //                                 borderRadius: BorderRadius.circular(8),
    //                                 color: AppColors.secondary_color,
    //                               ),
    //                               child: Text(
    //                                 'Re-request',
    //                                 style: AppTextStyles.buttonWhite16Bold
    //                               ),
    //                             ),
    //                           ),
    //                         ),
    //                       if (widget.verification.verification!.status == 3)
    //                         InkWell(
    //                           onTap: () {
    //                             widget.onViewRejectionMessage!();
    //                           },
    //                           child: Padding(
    //                             padding:
    //                                 const EdgeInsets.symmetric(horizontal: 4),
    //                             child: Container(
    //                               padding: EdgeInsets.symmetric(
    //                                   horizontal: 16, vertical: 5),
    //                               decoration: BoxDecoration(
    //                                   borderRadius: BorderRadius.circular(8),
    //                                   color: AppColors.secondary_color),
    //                               child: Text(
    //                                 'Reason',
    //                                 style: AppTextStyles.buttonWhite16Bold
    //                               ),
    //                             ),
    //                           ),
    //                         ),
    //                       //  if(widget.currentIdex == 2)
    //                       // SizedBox(width: 8,),
    //                       if (widget.verification.verification!.status == 2)
    //                         InkWell(
    //                           onTap: () {
    //                             widget.onResubmitVerifiaction!();
    //                           },
    //                           child: Padding(
    //                             padding:
    //                                 const EdgeInsets.symmetric(horizontal: 4),
    //                             child: Container(
    //                                 padding: EdgeInsets.symmetric(
    //                                     horizontal: 16, vertical: 5),
    //                                 decoration: BoxDecoration(
    //                                     borderRadius: BorderRadius.circular(8),
    //                                     color: AppColors.secondary_color),
    //                                 child: Text(
    //                                   'Resubmit',
    //                                   style: AppTextStyles.buttonWhite16Bold
    //                                 )),
    //                           ),
    //                         ),

    //                       // SizedBox(
    //                       //   width: 90,
    //                       // ),
    //                       if (!checkEnrolled(
    //                               widget.verification.verification!
    //                                   .enrollmentList,
    //                               widget.verification.verification!.id) &&
    //                           widget.verification.verification!.status! == 1)
    //                         Row(
    //                           mainAxisAlignment: MainAxisAlignment.center,
    //                           children: [
    //                             InkWell(
    //                               onTap: () {
    //                                 // widget.onViewReson!();
    //                                 if (widget.onEnroll != null) {
    //                                   widget.onEnroll!();
    //                                 }
    //                               },
    //                               child: Padding(
    //                                 padding: const EdgeInsets.symmetric(
    //                                     horizontal: 4, vertical: 2),
    //                                 child: Container(
    //                                   padding: EdgeInsets.symmetric(
    //                                       horizontal:
    //                                           MediaQuery.sizeOf(context).width *
    //                                               0.12,
    //                                       vertical: MediaQuery.sizeOf(context)
    //                                               .height *
    //                                           0.012),
    //                                   decoration: BoxDecoration(
    //                                       borderRadius:
    //                                           BorderRadius.circular(8),
    //                                       color: AppColors.primary_color),
    //                                   child: Center(
    //                                     child: Text(
    //                                       'Enroll now',
    //                                       style: AppTextStyles.buttonWhite16Bold
    //                                     ),
    //                                   ),
    //                                 ),
    //                               ),
    //                             ),
    //                           ],
    //                         ),
    //                     ],
    //                   )
    //                 else
    //                   Row(
    //                     // mainAxisAlignment: MainAxisAlignment.spaceAround,
    //                     children: [
    //                       // if (widget.verification.verification!.status! == 0)
    //                       //   SizedBox(
    //                       //       height:
    //                       //           MediaQuery.sizeOf(context).height * 0.01),
    //                       if (widget.verification.verification!.status! == 0)
    //                         Row(
    //                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                           children: [
    //                             InkWell(
    //                               onTap: () {
    //                                 widget.onAccept!();
    //                               },
    //                               child: Padding(
    //                                 padding: const EdgeInsets.symmetric(
    //                                     horizontal: 4, vertical: 2),
    //                                 child: Container(
    //                                   padding: EdgeInsets.symmetric(
    //                                       horizontal: 16, vertical: 6),
    //                                   decoration: BoxDecoration(
    //                                       borderRadius:
    //                                           BorderRadius.circular(8),
    //                                       color: AppColors.primary_color),
    //                                   child: Center(
    //                                     child: Text(
    //                                       'Accept',
    //                                       style: AppTextStyles.buttonWhite16Bold
    //                                     ),
    //                                   ),
    //                                 ),
    //                               ),
    //                             ),
    //                             InkWell(
    //                                 onTap: () {
    //                                   widget.onReject!();
    //                                 },
    //                                 child: Padding(
    //                                   padding: const EdgeInsets.symmetric(
    //                                       horizontal: 4, vertical: 2),
    //                                   child: Container(
    //                                     padding: EdgeInsets.symmetric(
    //                                         horizontal: 16, vertical: 6),
    //                                     decoration: BoxDecoration(
    //                                       borderRadius:
    //                                           BorderRadius.circular(8),
    //                                       border: Border.all(
    //                                         color: AppColors.primary_color,
    //                                       ),
    //                                     ),
    //                                     child: Center(
    //                                       child: Text(
    //                                         'Query',
    //                                         style: GoogleFonts.nunito(
    //                                             fontSize: 16,
    //                                             fontWeight: FontWeight.w700,
    //                                             color: AppColors.primary_color),
    //                                       ),
    //                                     ),
    //                                   ),
    //                                 )),
    //                           ],
    //                         ),
    //                       if (widget.verification.verification!.status! == 3)
    //                         Row(
    //                           mainAxisAlignment: MainAxisAlignment.center,
    //                           children: [
    //                             InkWell(
    //                               onTap: () {
    //                                 widget.onViewReson!();
    //                               },
    //                               child: Padding(
    //                                 padding: const EdgeInsets.symmetric(
    //                                     horizontal: 4, vertical: 2),
    //                                 child: Container(
    //                                   padding: EdgeInsets.symmetric(
    //                                       horizontal: 16, vertical: 6),
    //                                   decoration: BoxDecoration(
    //                                       borderRadius:
    //                                           BorderRadius.circular(8),
    //                                       color: AppColors.primary_color),
    //                                   child: Center(
    //                                     child: Text(
    //                                       'Reason',
    //                                       style: AppTextStyles.buttonWhite16Bold
    //                                     ),
    //                                   ),
    //                                 ),
    //                               ),
    //                             ),
    //                           ],
    //                         ),
    //                       if (!checkEnrolled(
    //                               widget.verification.verification!
    //                                   .enrollmentList,
    //                               widget.verification.verification!.id) &&
    //                           widget.verification.verification!.status! == 1)
    //                         SizedBox(
    //                             height:
    //                                 MediaQuery.sizeOf(context).height * 0.01),
    //                       if (!checkEnrolled(
    //                             widget
    //                                 .verification.verification!.enrollmentList,
    //                             widget.verification.verification!.id,
    //                           ) &&
    //                           widget.verification.verification!.status! == 1)
    //                         Row(
    //                           mainAxisAlignment: MainAxisAlignment.center,
    //                           children: [
    //                             InkWell(
    //                               onTap: () {
    //                                 // widget.onViewReson!();
    //                                 if (widget.onEnroll != null) {
    //                                   widget.onEnroll!();
    //                                 }
    //                               },
    //                               child: Padding(
    //                                 padding: const EdgeInsets.symmetric(
    //                                   horizontal: 4,
    //                                   vertical: 2,
    //                                 ),
    //                                 child: Container(
    //                                   padding: EdgeInsets.symmetric(
    //                                       horizontal: 16, vertical: 6),
    //                                   decoration: BoxDecoration(
    //                                       borderRadius:
    //                                           BorderRadius.circular(8),
    //                                       color: AppColors.primary_color),
    //                                   child: Center(
    //                                     child: Text(
    //                                       'Enroll now',
    //                                       style: AppTextStyles.buttonWhite16Bold
    //                                     ),
    //                                   ),
    //                                 ),
    //                               ),
    //                             ),
    //                           ],
    //                         ),
    //                     ],
    //                   )
    //               ],
    //             ),
    //           ),
    //         ),
    //       ],
    //     ),
    //   ),
    // );


    
 Column(
   children: [
     InkWell(
       onTap: () {
          if (_isButtonDisabled) return;

    setState(() {
      _isButtonDisabled = true;
    });

    widget.onTap!();
    Future.delayed(Duration(seconds: 2), () {
      setState(() {
        _isButtonDisabled = false;
      });
    });
       },
       child: Container(
         padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
         decoration: BoxDecoration(
           borderRadius: BorderRadius.circular(8),
           color: Color(0XFFF4F6FF),
           boxShadow: [
             BoxShadow(
               color: Color(0XFFE7EAF5).withOpacity(0.2),
               spreadRadius: 0,
               blurRadius: 4,
               offset: Offset(2, 4),
             ),
           ],
         ),
         child: Row(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             // Image Section
             ClipRRect(
               borderRadius: BorderRadius.circular(5),
               child: Container(
                 width: 100,
                 height: 105,
                 decoration: BoxDecoration(
                   border: Border(
                      top: BorderSide(color: AppColors.secondary_color,width: 1.5),
                  left: BorderSide(color: AppColors.secondary_color,width: 1.5),
                  right: BorderSide(
                      color: AppColors.secondary_color,width: 1.5)
                   ),
                 ),
                 child: CachedNetworkImage(
                   imageUrl: widget.verification.verification!.property!.media.isNotEmpty
                       ? widget.verification.verification!.property!.media[0].filePath!
                       : "",
                   fit: BoxFit.cover,
                   placeholder: (context, url) => const CircularProgressIndicator(),
                   errorWidget: (context, url, error) => const Icon(Icons.error),
                 ),
               ),
             ),
             const SizedBox(width: 7),
       
             // Right content section
             Expanded(
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 mainAxisAlignment: MainAxisAlignment.spaceBetween  ,
                 children: [
                   // Title and status row
                   Row(
                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                     children: [
                       Flexible(
                         child: Text(
                           '${widget.verification.verification!.property!.propertyName}',
                           style: GoogleFonts.nunito(
                           fontSize: 16,
                           color: Colors.black,
                           fontWeight: FontWeight.w600,
                         ),
                           overflow: TextOverflow.ellipsis,
                         ),
                       ),
                       //const SizedBox(width: 4),
                     
                      //const SizedBox(width: 10),
                       // Status Chip
                       Container(
                         padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                         decoration: BoxDecoration(
                           borderRadius: BorderRadius.circular(8),
                           border: Border.all(color: AppColors.secondary_color),
                           color: Colors.white,
                         ),
                         child: Row(
                           mainAxisSize: MainAxisSize.min,
                           children: [
                             CircleAvatar(
                               radius: 5,
                               backgroundColor: getStatusColor(widget.verification.verification!.status!),
                             ),
                             const SizedBox(width: 5),
                             Text(
                               '${getStatus(widget.verification.verification!.status!)}',
                               style: GoogleFonts.nunito(
                                 fontSize: 12,
                                  color: Color(0XFF333333),
                                 fontWeight: FontWeight.w500,
                               ),
                             ),
                           ],
                         ),
                       ),
                          //SizedBox(width: MediaQuery.sizeOf(context).width * 0.05,),
                            if (widget.reSubmitInfo != null &&
                widget.reSubmitInfo!.isNotEmpty)
                            PopupMenuButton<String>(
                                        position: PopupMenuPosition.under,
                                        padding: EdgeInsets.all(0),
                                        surfaceTintColor: Colors.white,
                                        onSelected: (value) async {
                                          // if (widget.reSubmitInfo != null &&
                                          //     widget.reSubmitInfo!
                                          //         .isNotEmpty) if (value == "ResubmitInfo") {
                                          //   showModalBottomSheet(
                                          //     context: context,
                                          //     backgroundColor: Colors.white,
                                          //     builder: (BuildContext context) {
                                          //       return Padding(
                                          //         padding: const EdgeInsets.all(16.0),
                                          //         child: SizedBox(
                                          //           width: MediaQuery.of(context).size.width,
                                          //           height: MediaQuery.of(context).size.height * 0.5,
                                          //           child: SingleChildScrollView(
                                          //             child: Column(
                                          //               mainAxisSize: MainAxisSize.min,
                                          //               crossAxisAlignment: CrossAxisAlignment.start,
                                          //               children: [
                                          //                 Padding(
                                          //                   padding: const EdgeInsets.only(bottom: 10),
                                          //                   child: Text(
                                          //                     "Query log",
                                          //                     style:AppTextStyles.userName()
                                          //                   ),
                                          //                 ),
                                          //                 Column(
                                          //                   mainAxisSize: MainAxisSize.min,
                                          //                   children: widget.reSubmitInfo!.map((data) {
                                          //                     return Container(
                                          //                       width:
                                          //                           MediaQuery.of(context).size.width,
                                          //                       child: Column(
                                          //                         children: [
                                          //                           Align(
                                          //                             alignment: Alignment.centerRight,
                                          //                             child: Container(
                                          //                               padding: EdgeInsets.symmetric(
                                          //                                   horizontal: 12,
                                          //                                   vertical: 10),
                                          //                               decoration: BoxDecoration(
                                          //                                   color: AppColors
                                          //                                       .primary_color
                                          //                                       .withOpacity(0.5),
                                          //                                   borderRadius:
                                          //                                       BorderRadius.only(
                                          //                                           topLeft:
                                          //                                               Radius.circular(
                                          //                                                   15),
                                          //                                           bottomLeft:
                                          //                                               Radius.circular(
                                          //                                                   15),
                                          //                                           topRight:
                                          //                                               Radius.circular(
                                          //                                                   15))),
                                          //                               child: RichText(
                                          //                                 text: TextSpan(
                                          //                                   children: [
                                          //                                     TextSpan(
                                          //                                       text:
                                          //                                           "${data.senderName}: ",
                                          //                                       style:
                                          //                                          AppTextStyles.heading16
                                          //                                     ),
                                          //                                     TextSpan(
                                          //                                       text:
                                          //                                           "${data.rejectReason}",
                                          //                                       style:
                                          //                                            AppTextStyles.rejectReasonText
                                          //                                     ),
                                          //                                   ],
                                          //                                 ),
                                          //                               ),
                                          //                             ),
                                          //                           ),
                                          //                           Align(
                                          //                               alignment:
                                          //                                   Alignment.centerRight,
                                          //                               child: Text(
                                          //                                   "${formatDateTime(data.senderdate!)}",
                                          //                                   style: AppTextStyles.senderdateText)),
                                          //                           if (data.answer!.isNotEmpty)
                                          //                             SizedBox(height: 10),
                                          //                           if (data.answer!.isNotEmpty)
                                          //                             Align(
                                          //                               alignment: Alignment.centerLeft,
                                          //                               child: Container(
                                          //                                 padding: EdgeInsets.symmetric(
                                          //                                     horizontal: 12,
                                          //                                     vertical: 10),
                                          //                                 decoration: BoxDecoration(
                                          //                                     color: AppColors
                                          //                                         .secondary_color
                                          //                                         .withOpacity(0.5),
                                          //                                     borderRadius:
                                          //                                         BorderRadius.only(
                                          //                                             topLeft: Radius
                                          //                                                 .circular(15),
                                          //                                             bottomRight:
                                          //                                                 Radius
                                          //                                                     .circular(
                                          //                                                         15),
                                          //                                             topRight: Radius
                                          //                                                 .circular(
                                          //                                                     15))),
                                          //                                 child: RichText(
                                          //                                   text: TextSpan(
                                          //                                     children: [
                                          //                                       TextSpan(
                                          //                                         text:
                                          //                                             "${data.receiverName}: ",
                                          //                                         style: AppTextStyles.heading16
                                          //                                       ),
                                          //                                       TextSpan(
                                          //                                         text:
                                          //                                             "${data.answer}",
                                          //                                         style: AppTextStyles.rejectReasonText
                                          //                                       ),
                                          //                                     ],
                                          //                                   ),
                                          //                                 ),
                                          //                               ),
                                          //                             ),
                                          //                           if (data.answer!.isNotEmpty)
                                          //                             Text(
                                          //                                 "${formatDateTime(data.receiverdate!)}",
                                          //                                 style:  AppTextStyles.senderdateText),
                                          //                           if (data.answer!.isNotEmpty)
                                          //                             Divider(),
                                          //                         ],
                                          //                       ),
                                          //                     );
                                          //                   }).toList(),
                                          //                 ),
                                          //               ],
                                          //             ),
                                          //           ),
                                          //         ),
                                          //       );
                                          //     },
                                          //   );
                                          // }
                                          if (value == "Delete") {
                                            ////////
                                            // _showDeleteConfirmationDialog(context);
                                            widget.onDelete!();
                                          }
                                        },
                                        icon: Icon(
                                          Icons.more_vert,
                                          color: Color(0XFF9291A3),
                                        ),
                                        itemBuilder: (context) {
                                          return [
                                            // if (widget.reSubmitInfo != null &&
                                            //     widget.reSubmitInfo!.isNotEmpty)
                                            //   PopupMenuItem<String>(
                                            //     value: 'ResubmitInfo',
                                            //     child: Container(
                                            //       padding: EdgeInsets.only(left: 8),
                                            //       child: Row(
                                            //         mainAxisAlignment: MainAxisAlignment.start,
                                            //         mainAxisSize: MainAxisSize.min,
                                            //         children: [
                                            //           Icon(Icons.remove_red_eye),
                                            //           SizedBox(
                                            //             width: 5,
                                            //           ),
                                            //           Text('Query log')
                                            //         ],
                                            //       ),
                                            //     ),
                                            //     padding: EdgeInsets.all(0),
                                            //   ),
                                            PopupMenuItem<String>(
                                              value: 'Delete',
                                              child: Container(
                                                padding: EdgeInsets.only(left: 8),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(Icons.delete),
                                                    SizedBox(
                                                      width: 5,
                                                    ),
                                                    Text('Delete')
                                                  ],
                                                ),
                                              ),
                                              padding: EdgeInsets.all(0),
                                            ),
                                          ];
                                        },
                                      ),          
                         ],
                   ),
                   //const SizedBox(height: 4),
       
                   // Location
                   Text(
                     '${widget.verification.verification!.property!.location!.area}, ${widget.verification.verification!.property!.location!.city}',
                     style: 
                     GoogleFonts.nunito(
                                 fontSize: 12,
                                  color: Color(0XFF333333),
                                 fontWeight: FontWeight.w500,
                               ),
                   ),
                   const SizedBox(height: 6),
       
                   // Tenant Info + Button
                   Row(
                     crossAxisAlignment: CrossAxisAlignment.end,
                     children: [
                       // Tenant info card
                        if (!widget.tenant)
                       Container(
                         padding: const EdgeInsets.all(10),
                         decoration: BoxDecoration(
                           color: const Color(0xFFFEF3EC),
                           borderRadius: BorderRadius.circular(8),
                         ),
                         child: Row(
                           children: [
                             Column(
                               crossAxisAlignment: CrossAxisAlignment.start,
                               children: [
                                 const Text(
                                   'Tenant info',
                                   style: TextStyle(
                                     fontSize: 12,
                                     color: Colors.black87,
                                     fontWeight: FontWeight.w500,
                                   ),
                                 ),
                                 const SizedBox(height: 4),
                                 Text(
                                   '${widget.verification.verification!.user!.firstName!} ${widget.verification.verification!.user!.lastName!}',
                                   style: const TextStyle(
                                     fontSize: 12,
                                     fontWeight: FontWeight.bold,
                                     color: Color(0xFFF57C00),
                                   ),
                                 ),
                               ],
                             ),
                             const SizedBox(width: 16),
                             Container(
                               decoration: BoxDecoration(
                                 shape: BoxShape.circle,
                                 color: const Color(0xFFFFF3E0),
                                 border: Border.all(
                                   color: Color(0xFFFF9E14),
                                   width: 2.5,
                                 ),
                               ),
                               padding: const EdgeInsets.all(8),
                               child: const Icon(
                                 Icons.arrow_forward_ios_outlined,
                                 color: Color(0xFFFF9E14),
                                 size: 20,
                               ),
                             ),
                           ],
                         ),
                       ),
                       if ( widget.tenant && 
                               widget.verification.verification!.status! == 1)
                        Container(
                         padding: const EdgeInsets.all(10),
                         decoration: BoxDecoration(
                           color: const Color(0xFFFEF3EC),
                           borderRadius: BorderRadius.circular(8),
                         ),
                         child: Row(
                           children: [
                             Column(
                               crossAxisAlignment: CrossAxisAlignment.start,
                               children: [
                                 const Text(
                                   'Owner info',
                                   style: TextStyle(
                                     fontSize: 12,
                                     color: Colors.black87,
                                     fontWeight: FontWeight.w500,
                                   ),
                                 ),
                                 const SizedBox(height: 4),
                                 Text(
                                   '${widget.verification.verification!.user!.firstName!} ${widget.verification.verification!.user!.lastName!}',
                                   style: const TextStyle(
                                     fontSize: 12,
                                     fontWeight: FontWeight.bold,
                                     color: Color(0xFFF57C00),
                                   ),
                                 ),
                               ],
                             ),
                             const SizedBox(width: 16),
                             Container(
                               decoration: BoxDecoration(
                                 shape: BoxShape.circle,
                                 color: const Color(0xFFFFF3E0),
                                 border: Border.all(
                                   color: Color(0xFFFF9E14),
                                   width: 2.5,
                                 ),
                               ),
                               padding: const EdgeInsets.all(8),
                               child: const Icon(
                                 Icons.arrow_forward_ios_outlined,
                                 color: Color(0xFFFF9E14),
                                 size: 20,
                               ),
                             ),
                           ],
                         ),
                       ),
                       //const SizedBox(width: ),
                      //  TextButton(
                      //    onPressed: () {
                      //      // View property action
                      //    },
                      //    child: const Text(
                      //      'View property info',
                      //      style: TextStyle(
                      //        decorationThickness: 2.0,
                      //        decorationColor: AppColors.secondary_color,
                      //        decoration: TextDecoration.underline,
                      //        fontSize: 12,
                      //        fontWeight: FontWeight.bold,
                      //        color: AppColors.secondary_color,
                      //      ),
                      //    ),
                      //  ),
                     
                     ],
                   ),
                   if (widget.tenant && widget.verification.verification!.status!= 1)
                   Container(
  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  decoration: BoxDecoration(
                           color:  widget.verification.verification!.status! == 0?
                         Color(0xFFEAEEFF)
                         : widget.verification.verification!.status! == 3?
                         Color(0XFFFFD7CC)
                        : widget.verification.verification!.status! == 2?
                         Color(0XFFFFF6B1)
                        :Colors.transparent, // Light red background
    borderRadius: BorderRadius.circular(8),
  ),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      // Icon with circular red background
      Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: widget.verification.verification!.status! == 0?
          AppColors.secondary_color
          : widget.verification.verification!.status! == 3?
           Color(0xFFCE4922)
           :widget.verification.verification!.status! == 2? Color(0xFFFFCF32):Colors.transparent, // Red background
          shape: BoxShape.circle,
        ),
        child: Center(
          child: SvgPicture.asset(
            'assets/Vector.svg',
            height: 16,
            color: Colors.white,
          ),
        ),
      ),
      SizedBox(width: 8),

      // Main Text + Action Text
         Flexible(
           child: RichText(
                 text: TextSpan(
                   style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
            color: Colors.black,
                   ),
                   children: [
             TextSpan(text:   widget.verification.verification!.status == 0
      ? 'Your profile is currently being reviewed by the owner \n '
      : widget.verification.verification!.status == 3
          ? 'Your profile is rejected by owner \n'
          : widget.verification.verification!.status == 2
              ? 'Query raised by owner \n'
              : '',),
            TextSpan(
              text:  widget.verification.verification!.status == 0
      ? ''
      : widget.verification.verification!.status == 3
          ? 'View Rejection info'
          : widget.verification.verification!.status == 2
              ? 'View query log'
              : '',
              style:  TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
                color:  widget.verification.verification!.status! == 0?
                         Color(0xFFEAEEFF)
                         : widget.verification.verification!.status! == 3?
                         Color(0XFFB24224)
                        : widget.verification.verification!.status! == 2?
                         Color(0XFFAD8C20)
                        :Colors.transparent,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  if (widget.verification.verification!.status == 3)
                widget.onViewRejectionMessage!();
              else if (widget.verification.verification!.status == 2)
                if (widget.reSubmitInfo != null &&
                                              widget.reSubmitInfo!
                                                  .isNotEmpty) 
                                            showModalBottomSheet(
                                              context: context,
                                              backgroundColor: Colors.white,
                                              builder: (BuildContext context) {
                                                return Padding(
                                                  padding: const EdgeInsets.all(16.0),
                                                  child: SizedBox(
                                                    width: MediaQuery.of(context).size.width,
                                                    height: MediaQuery.of(context).size.height * 0.5,
                                                    child: SingleChildScrollView(
                                                      child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Padding(
                                                            padding: const EdgeInsets.only(bottom: 10),
                                                            child: Text(
                                                              "Query log",
                                                              style:AppTextStyles.userName()
                                                            ),
                                                          ),
                                                          Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: widget.reSubmitInfo!.map((data) {
                                                              return Container(
                                                                width:
                                                                    MediaQuery.of(context).size.width,
                                                                child: Column(
                                                                  children: [
                                                                    Align(
                                                                      alignment: Alignment.centerRight,
                                                                      child: Container(
                                                                        padding: EdgeInsets.symmetric(
                                                                            horizontal: 12,
                                                                            vertical: 10),
                                                                        decoration: BoxDecoration(
                                                                            color: AppColors
                                                                                .primary_color
                                                                                .withOpacity(0.5),
                                                                            borderRadius:
                                                                                BorderRadius.only(
                                                                                    topLeft:
                                                                                        Radius.circular(
                                                                                            15),
                                                                                    bottomLeft:
                                                                                        Radius.circular(
                                                                                            15),
                                                                                    topRight:
                                                                                        Radius.circular(
                                                                                            15))),
                                                                        child: RichText(
                                                                          text: TextSpan(
                                                                            children: [
                                                                              TextSpan(
                                                                                text:
                                                                                    "${data.senderName}: ",
                                                                                style:
                                                                                   AppTextStyles.heading16
                                                                              ),
                                                                              TextSpan(
                                                                                text:
                                                                                    "${data.rejectReason}",
                                                                                style:
                                                                                     AppTextStyles.rejectReasonText
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Align(
                                                                        alignment:
                                                                            Alignment.centerRight,
                                                                        child: Text(
                                                                            "${formatDateTime(data.senderdate!)}",
                                                                            style: AppTextStyles.senderdateText)),
                                                                    if (data.answer!.isNotEmpty)
                                                                      SizedBox(height: 10),
                                                                    if (data.answer!.isNotEmpty)
                                                                      Align(
                                                                        alignment: Alignment.centerLeft,
                                                                        child: Container(
                                                                          padding: EdgeInsets.symmetric(
                                                                              horizontal: 12,
                                                                              vertical: 10),
                                                                          decoration: BoxDecoration(
                                                                              color: AppColors
                                                                                  .secondary_color
                                                                                  .withOpacity(0.5),
                                                                              borderRadius:
                                                                                  BorderRadius.only(
                                                                                      topLeft: Radius
                                                                                          .circular(15),
                                                                                      bottomRight:
                                                                                          Radius
                                                                                              .circular(
                                                                                                  15),
                                                                                      topRight: Radius
                                                                                          .circular(
                                                                                              15))),
                                                                          child: RichText(
                                                                            text: TextSpan(
                                                                              children: [
                                                                                TextSpan(
                                                                                  text:
                                                                                      "${data.receiverName}: ",
                                                                                  style: AppTextStyles.heading16
                                                                                ),
                                                                                TextSpan(
                                                                                  text:
                                                                                      "${data.answer}",
                                                                                  style: AppTextStyles.rejectReasonText
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    if (data.answer!.isNotEmpty)
                                                                      Text(
                                                                          "${formatDateTime(data.receiverdate!)}",
                                                                          style:  AppTextStyles.senderdateText),
                                                                    if (data.answer!.isNotEmpty)
                                                                      Divider(),
                                                                  ],
                                                                ),
                                                              );
                                                            }).toList(),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          
              }
            ),
                   ],
                 ),
               ),
         ),
    ],
  ),
)
                  
                  

                 ],
               ),
             ),
           ],
         ),
       ),
     ),
     SizedBox(height: 10),
     !widget.tenant && widget.resubmitCount!=1 && widget.verification.verification!.status == 0?
     Row(
       children: [
         Container(
          height: 45,
           padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
           decoration: BoxDecoration(
                               color:  
                             Color(0XFFAD8C20)
                           , // Light red background
             borderRadius: BorderRadius.circular(8),
           ),
           child: Text(
             'Query Limit: ${widget.resubmitCount}/4',
             style: GoogleFonts.nunito(
               fontSize: 14,
               fontWeight: FontWeight.w500,
               color: Colors.white,
             ),  
           ),
         ),
         SizedBox(width: 8),
         Expanded(
           child: Container(
             padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
             decoration: BoxDecoration(
                                 color:  
                               Color(0XFFFFF6B1)
                             , // Light red background
               borderRadius: BorderRadius.circular(8),
             ),
             child: Row(
               crossAxisAlignment: CrossAxisAlignment.center,
               children: [
            // Icon with circular red background
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: 
                 Color(0XFFFFCF32)
                , // Red background
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(
                  'assets/Vector.svg',
                  height: 16,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: 8),
           
            // Main Text + Action Text
               Flexible(
                 child: RichText(
                       text: TextSpan(
                         style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  color: Colors.black,
                         ),
                         children: [
                   TextSpan(text:  
                 'Query responded by tenant  '
                ,),
                  TextSpan(
                    text:  'View query log',
                    style:  TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                      color:  
                               Color(0XFFAD8C20)
                             ,
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                         if (widget.reSubmitInfo != null &&
                                              widget.reSubmitInfo!
                                                  .isNotEmpty) 
                                            showModalBottomSheet(
                                              context: context,
                                              backgroundColor: Colors.white,
                                              builder: (BuildContext context) {
                                                return Padding(
                                                  padding: const EdgeInsets.all(16.0),
                                                  child: SizedBox(
                                                    width: MediaQuery.of(context).size.width,
                                                    height: MediaQuery.of(context).size.height * 0.5,
                                                    child: SingleChildScrollView(
                                                      child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Padding(
                                                            padding: const EdgeInsets.only(bottom: 10),
                                                            child: Text(
                                                              "Query log",
                                                              style:AppTextStyles.userName()
                                                            ),
                                                          ),
                                                          Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: widget.reSubmitInfo!.map((data) {
                                                              return Container(
                                                                width:
                                                                    MediaQuery.of(context).size.width,
                                                                child: Column(
                                                                  children: [
                                                                    Align(
                                                                      alignment: Alignment.centerRight,
                                                                      child: Container(
                                                                        padding: EdgeInsets.symmetric(
                                                                            horizontal: 12,
                                                                            vertical: 10),
                                                                        decoration: BoxDecoration(
                                                                            color: AppColors
                                                                                .primary_color
                                                                                .withOpacity(0.5),
                                                                            borderRadius:
                                                                                BorderRadius.only(
                                                                                    topLeft:
                                                                                        Radius.circular(
                                                                                            15),
                                                                                    bottomLeft:
                                                                                        Radius.circular(
                                                                                            15),
                                                                                    topRight:
                                                                                        Radius.circular(
                                                                                            15))),
                                                                        child: RichText(
                                                                          text: TextSpan(
                                                                            children: [
                                                                              TextSpan(
                                                                                text:
                                                                                    "${data.senderName}: ",
                                                                                style:
                                                                                   AppTextStyles.heading16
                                                                              ),
                                                                              TextSpan(
                                                                                text:
                                                                                    "${data.rejectReason}",
                                                                                style:
                                                                                     AppTextStyles.rejectReasonText
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Align(
                                                                        alignment:
                                                                            Alignment.centerRight,
                                                                        child: Text(
                                                                            "${formatDateTime(data.senderdate!)}",
                                                                            style: AppTextStyles.senderdateText)),
                                                                    if (data.answer!.isNotEmpty)
                                                                      SizedBox(height: 10),
                                                                    if (data.answer!.isNotEmpty)
                                                                      Align(
                                                                        alignment: Alignment.centerLeft,
                                                                        child: Container(
                                                                          padding: EdgeInsets.symmetric(
                                                                              horizontal: 12,
                                                                              vertical: 10),
                                                                          decoration: BoxDecoration(
                                                                              color: AppColors
                                                                                  .secondary_color
                                                                                  .withOpacity(0.5),
                                                                              borderRadius:
                                                                                  BorderRadius.only(
                                                                                      topLeft: Radius
                                                                                          .circular(15),
                                                                                      bottomRight:
                                                                                          Radius
                                                                                              .circular(
                                                                                                  15),
                                                                                      topRight: Radius
                                                                                          .circular(
                                                                                              15))),
                                                                          child: RichText(
                                                                            text: TextSpan(
                                                                              children: [
                                                                                TextSpan(
                                                                                  text:
                                                                                      "${data.receiverName}: ",
                                                                                  style: AppTextStyles.heading16
                                                                                ),
                                                                                TextSpan(
                                                                                  text:
                                                                                      "${data.answer}",
                                                                                  style: AppTextStyles.rejectReasonText
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    if (data.answer!.isNotEmpty)
                                                                      Text(
                                                                          "${formatDateTime(data.receiverdate!)}",
                                                                          style:  AppTextStyles.senderdateText),
                                                                    if (data.answer!.isNotEmpty)
                                                                      Divider(),
                                                                  ],
                                                                ),
                                                              );
                                                            }).toList(),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            );
                                          
              
                        
                    }
                  ),
                         ],
                       ),
                     ),
               ),
               ],
             ),
           ),
         ),
       ],
     ):SizedBox.shrink(),
SizedBox(height: 10),
     !widget.tenant && widget.verification.verification!.status == 3?
     Container(
  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  decoration: BoxDecoration(
                           color:  
                         Color(0XFFFFD7CC)
                       , // Light red background
    borderRadius: BorderRadius.circular(8),
  ),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      // Icon with circular red background
      Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: 
           Color(0xFFCE4922)
          , // Red background
          shape: BoxShape.circle,
        ),
        child: Center(
          child: SvgPicture.asset(
            'assets/Vector.svg',
            height: 16,
            color: Colors.white,
          ),
        ),
      ),
      SizedBox(width: 8),

      // Main Text + Action Text
         Flexible(
           child: RichText(
                 text: TextSpan(
                   style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
            color: Colors.black,
                   ),
                   children: [
             TextSpan(text:  
           'You’ve rejected this tenant. No further action is required.     '
          ,),
            TextSpan(
              text:  'View Rejection info'
         ,
              style:  TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
                color:  
                         Color(0XFFB24224)
                       ,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  widget.onViewReson!();
                  
              }
            ),
                   ],
                 ),
               ),
         ),
    ],
  ),
):SizedBox.shrink(),


                
 // SizedBox(height: 10),
     // Buttons Row
     if (widget.tenant )
                     Row(
                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                       children: [
                         if (widget.verification.verification!.status == 0)
                           InkWell(
                             onTap: () {
                               widget.onResendVerification!();
                             },
                             child: Padding(
                               padding:
                                   const EdgeInsets.symmetric(horizontal: 4),
                               child: Container(
                                 padding: EdgeInsets.symmetric(
                                     horizontal: 16, vertical: 5),
                                 decoration: BoxDecoration(
                                   borderRadius: BorderRadius.circular(8),
                                   color: AppColors.secondary_color,
                                 ),
                                 child: Text(
                                   'Re-request',
                                   style: AppTextStyles.buttonWhite16Bold
                                 ),
                               ),
                             ),
                           ),
                        //  if (widget.verification.verification!.status == 3)
                        //    InkWell(
                        //      onTap: () {
                        //        widget.onViewRejectionMessage!();
                        //      },
                        //      child: Padding(
                        //        padding:
                        //            const EdgeInsets.symmetric(horizontal: 4),
                        //        child: Container(
                        //          padding: EdgeInsets.symmetric(
                        //              horizontal: 16, vertical: 5),
                        //          decoration: BoxDecoration(
                        //              borderRadius: BorderRadius.circular(8),
                        //              color: AppColors.secondary_color),
                        //          child: Text(
                        //            'Reason',
                        //            style: AppTextStyles.buttonWhite16Bold
                        //          ),
                        //        ),
                        //      ),
                        //    ),
                         //  if(widget.currentIdex == 2)
                         // SizedBox(width: 8,),
                         if (widget.verification.verification!.status == 2)
                           InkWell(
                             onTap: () {
                               widget.onResubmitVerifiaction!();
                             },
                             child: Padding(
                               padding:
                                   const EdgeInsets.symmetric(horizontal: 4),
                               child: Container(
                                   padding: EdgeInsets.symmetric(
                                       horizontal: 16, vertical: 5),
                                   decoration: BoxDecoration(
                                       borderRadius: BorderRadius.circular(8),
                                       color: AppColors.secondary_color),
                                   child: Text(
                                     'Resubmit',
                                     style: AppTextStyles.buttonWhite16Bold
                                   )),
                             ),
                           ),
 
                         // SizedBox(
                         //   width: 90,
                         // ),
                         if (!checkEnrolled(
                                 widget.verification.verification!
                                     .enrollmentList,
                                 widget.verification.verification!.id) &&
                             widget.verification.verification!.status! == 1)
                           Row(
                             mainAxisAlignment: MainAxisAlignment.center,
                             children: [
                              
                               InkWell(
                                 onTap: () {
                                   // widget.onViewReson!();
                                   if (widget.onEnroll != null) {
                                     widget.onEnroll!();
                                   }
                                 },
                                 child: Padding(
                                   padding: const EdgeInsets.symmetric(
                                       horizontal: 4, vertical: 2),
                                   child: Container(
                                     padding: EdgeInsets.symmetric(
                                     horizontal: 16, vertical: 5),
                                    //  padding: EdgeInsets.symmetric(
                                    //      horizontal:
                                    //          MediaQuery.sizeOf(context).width *
                                    //              0.1,
                                    //      vertical: MediaQuery.sizeOf(context)
                                    //              .height *
                                    //          0.012),
                                     decoration: BoxDecoration(
                                         borderRadius:
                                             BorderRadius.circular(8),
                                         color: AppColors.primary_color),
                                     child: Center(
                                       child: Text(
                                         'Enroll now',
                                         style: AppTextStyles.buttonWhite16Bold
                                       ),
                                     ),
                                   ),
                                 ),
                               ),
                             ],
                           ),
                       ],
                     )
                   else
                     Row(
                       // mainAxisAlignment: MainAxisAlignment.spaceAround,
                       children: [
                         // if (widget.verification.verification!.status! == 0)
                         //   SizedBox(
                         //       height:
                         //           MediaQuery.sizeOf(context).height * 0.01),
                         if (widget.verification.verification!.status! == 0)
                           Row(
                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                             children: [
                               InkWell(
                                 onTap: () {
                                   widget.onAccept!();
                                 },
                                 child: Padding(
                                   padding: const EdgeInsets.symmetric(
                                       horizontal: 4, vertical: 2),
                                   child: Container(
                                     padding: EdgeInsets.symmetric(
                                         horizontal: 16, vertical: 6),
                                     decoration: BoxDecoration(
                                         borderRadius:
                                             BorderRadius.circular(8),
                                         color: AppColors.primary_color),
                                     child: Center(
                                       child: Text(
                                         'Accept',
                                         style: AppTextStyles.buttonWhite16Bold
                                       ),
                                     ),
                                   ),
                                 ),
                               ),
                               InkWell(
                                   onTap: () {
                                     widget.onReject!();
                                   },
                                   child: Padding(
                                     padding: const EdgeInsets.symmetric(
                                         horizontal: 4, vertical: 2),
                                     child: Container(
                                       padding: EdgeInsets.symmetric(
                                           horizontal: 16, vertical: 6),
                                       decoration: BoxDecoration(
                                         borderRadius:
                                             BorderRadius.circular(8),
                                         border: Border.all(
                                           color: AppColors.secondary_color,
                                         ),
                                       ),
                                       child: Center(
                                         child: Text(
                                           'Query',
                                           style: GoogleFonts.nunito(
                                               fontSize: 16,
                                               fontWeight: FontWeight.w700,
                                               color: AppColors.secondary_color),
                                         ),
                                       ),
                                     ),
                                   )),
                             ],
                           ),
                        //  if (widget.verification.verification!.status! == 3)
                        //    Row(
                        //      mainAxisAlignment: MainAxisAlignment.center,
                        //      children: [
                        //        InkWell(
                        //          onTap: () {
                        //            widget.onViewReson!();
                        //          },
                        //          child: Padding(
                        //            padding: const EdgeInsets.symmetric(
                        //                horizontal: 4, vertical: 2),
                        //            child: Container(
                        //              padding: EdgeInsets.symmetric(
                        //                  horizontal: 16, vertical: 6),
                        //              decoration: BoxDecoration(
                        //                  borderRadius:
                        //                      BorderRadius.circular(8),
                        //                  color: AppColors.primary_color),
                        //              child: Center(
                        //                child: Text(
                        //                  'Reason',
                        //                  style: AppTextStyles.buttonWhite16Bold
                        //                ),
                        //              ),
                        //            ),
                        //          ),
                        //        ),
                        //      ],
                        //    ),
                         if (!checkEnrolled(
                                 widget.verification.verification!
                                     .enrollmentList,
                                 widget.verification.verification!.id) &&
                             widget.verification.verification!.status! == 1)
                           SizedBox(
                               height:
                                   MediaQuery.sizeOf(context).height * 0.01),
                         if (!checkEnrolled(
                               widget
                                   .verification.verification!.enrollmentList,
                               widget.verification.verification!.id,
                             ) &&
                             widget.verification.verification!.status! == 1)
                           Row(
                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                             children: [
                               Padding(
                                 padding: const EdgeInsets.symmetric(
                                   horizontal: 4,
                                   vertical: 2,
                                 ),
                                 child: Container(
                                   padding: EdgeInsets.symmetric(
                                       horizontal: 6, vertical: 6),
                                   decoration: BoxDecoration(
                                       borderRadius:
                                           BorderRadius.circular(8),
                                       color: Color(0XFFB5E8A3)),
                                   child: Row(
                                     children: [
                                      Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: 
                 Color(0XFF50A930)
                , // Red background
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(
                  'assets/Vector.svg',
                  height: 16,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: 4),
                                       Center(
                                         child: SizedBox(
                                          width: MediaQuery.sizeOf(context).width * 0.4,
                                           child: Text(
                                             maxLines: 2,
                                             'Enroll your property with a verified tenant.',
                                             style: GoogleFonts.nunito(
                                                 fontSize: 12,
                                                 fontWeight: FontWeight.w500, 
                                                 color: Colors.black
                                             )
                                            
                                           ),
                                         ),
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                               InkWell(
                                 onTap: () {
                                   // widget.onViewReson!();
                                   if (widget.onEnroll != null) {
                                     widget.onEnroll!();
                                   }
                                 },
                                 child: Padding(
                                   padding: const EdgeInsets.symmetric(
                                     horizontal: 4,
                                     vertical: 2,
                                   ),
                                   child: Container(
                                    height: 39,
                                     padding: EdgeInsets.symmetric(
                                         horizontal: 16, vertical: 6),
                                     decoration: BoxDecoration(
                                         borderRadius:
                                             BorderRadius.circular(8),
                                         color: AppColors.primary_color),
                                     child: Center(
                                       child: Text(
                                         'Enroll now',
                                         style: AppTextStyles.buttonWhite16Bold
                                       ),
                                     ),
                                   ),
                                 ),
                               ),
                             ],
                           ),
                       ],
                     )
                 
   ],
 );

  
  }

  checkEnrolled(List<Enrolling> enrollmentList, int? verification_id) {
    if (enrollmentList.length == 0) return false;

    for (int i = 0; i < enrollmentList.length; i++) {
      if (enrollmentList[i].verificationId == verification_id &&
          enrollmentList[i].status! > 0) return true;
    }
    return false;
  }

  Color getStatusColor(int status) {
  switch (status) {
    case 0:
      return Colors.orange;
    case 1:
      return Colors.green;
    case 2:
      return const Color(0XffFFD014);
    case 3:
      return const Color.fromARGB(255, 243, 36, 21);
    default:
      return Colors.grey;
  }
}

}
