import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:logger/web.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/timeUtils.dart';

class EnrollmentContainer extends StatefulWidget {
  final Enrolling enrollData;
  final VoidCallback? onResendEnrollment;
  final VoidCallback? onSubmitAcceptancecode;
  final VoidCallback? onReasonView;
  final int roleType;
  final VoidCallback? onReject;
  final VoidCallback? onGenarateCode;
  final VoidCallback? onResubmit;
  final VoidCallback? onResubmitReason;
  final VoidCallback? onPostRating;
  final bool? isResubmit;
  final VoidCallback? oncancelEnrollment;
  final List<ResubmitInfo>? reSubmitInfo;
  final VoidCallback? onDelete;
  final VoidCallback? onChat;
  final bool tenant;
  final int resubmitCount;
  final VoidCallback? onCallUser;
  // final int filterIndex;
   final VoidCallback? onRejectPermanently;
  EnrollmentContainer(
      {super.key,
      required this.enrollData,
      this.onResendEnrollment,
      this.onSubmitAcceptancecode,
      this.onReasonView,
      required this.roleType,
      this.onReject,
      this.onGenarateCode,
      this.onResubmit,
      this.onResubmitReason,
      this.onPostRating,
      this.isResubmit,
      this.oncancelEnrollment,
      this.reSubmitInfo,
      required this.onDelete,
      this.onChat, required this.tenant, required this.resubmitCount, this.onCallUser, this.onRejectPermanently
      // required this.filterIndex,
      });
  @override
  State<EnrollmentContainer> createState() => _EnrollmentContainerState();
}

class _EnrollmentContainerState extends State<EnrollmentContainer> {
  @override
  Widget build(BuildContext context) {
    Logger().i(widget.enrollData.status);
    return Container(
      
      padding: EdgeInsets.only(bottom: 15,top: 8),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(15),color: Color(0XFFF4F6FF),),
      //color: Colors.amber,
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
              color: Color(0XFFF4F6FF),
            margin: EdgeInsets.zero,
            elevation: 10,
            shadowColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              width: MediaQuery.of(context).size.width,
              //height: 205,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
              child: Column(
                children: [
                  Row(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   // Image Section
                   ClipRRect(
                     borderRadius: BorderRadius.circular(5),
                     child: Container(
                       width: 100,
                       height: 110,
                       decoration: BoxDecoration(
                        //  border: Border(
                        //     top: BorderSide(color: AppColors.secondary_color,width: 1.5),
                        // left: BorderSide(color: AppColors.secondary_color,width: 1.5),
                        // right: BorderSide(
                        //     color: AppColors.secondary_color,width: 1.5)
                        //  ),
                       ),
                       child: CachedNetworkImage(
                         imageUrl: "${widget.enrollData.property!.media[0].filePath}",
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
                               child: Row(
                                 children: [
                                   Flexible(
                                     child: Text(
                                                        widget.enrollData.property!.category == "Home"
                                      ? '${widget.enrollData.property!.propertyName}'
                                      : '${widget.enrollData.property!.propertyName} ${widget.enrollData.property!.propertyType!.type}',
                                       style: GoogleFonts.nunito(
                                       fontSize: 14,
                                       color: Colors.black,
                                       fontWeight: FontWeight.w600,
                                     ),
                                       overflow: TextOverflow.ellipsis,
                                     ),
                                   ),
                                   SizedBox(width: 2),
                                   SvgPicture.asset(
                                                      'assets/home.svg',
                                                      height: 20,
                                                      width: 20,
                                                    )
                                 ],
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
                                                     backgroundColor: widget.enrollData.status == 1
                                  //    widget.filterIndex == 0
                                  ? Colors.grey
                                  : widget.enrollData.status == 2
                                      //widget.filterIndex == 1
                                      ? Colors.green
                                      : widget.enrollData.status == 3
                                          //widget.filterIndex == 2
                                          ? const Color(0XFFFFD014)
                                          : widget.enrollData.status == 4
                                              //widget.filterIndex == 3
                                              ? Colors.red
                                              : widget.enrollData.status == 5
                                                  //widget.filterIndex == 3
                                                  ? Colors.blue
                                                  : null,
                                   ),
                                   const SizedBox(width: 5),
                                   Text(
                                     _getStatusText(widget.enrollData.status!),
                                     style: GoogleFonts.nunito(
                                       fontSize: 10,
                                        color: Color(0XFF333333),
                                       fontWeight: FontWeight.w500,
                                     ),
                                   ),
                                 ],
                               ),
                             ),
                                //SizedBox(width: MediaQuery.sizeOf(context).width * 0.05,),
                                  // if (widget.reSubmitInfo != null &&
                                  //              widget.reSubmitInfo!.isNotEmpty)
                                  PopupMenuButton<String>(
                                              position: PopupMenuPosition.under,
                                              padding: EdgeInsets.all(0),
                                              surfaceTintColor: Colors.white,
                                              onSelected: (value) async {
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
                         Text(
                           '${widget.enrollData.property!.location!.area}, ${widget.enrollData.property!.location!.city} ',
                           style: 
                           GoogleFonts.nunito(
                                       fontSize: 12,
                                        color: Color(0XFF333333),
                                       fontWeight: FontWeight.w500,
                                     ),
                         ),
                         SizedBox(height: 8,),
                         Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             // Owner info and link
                             Column(
                               crossAxisAlignment: CrossAxisAlignment.start,
                               children: [
                                 RichText(
                                   text:  TextSpan(
                                     style: TextStyle(fontSize: 12, color: Colors.black),
                                     children: [
                                       TextSpan(text: !widget.tenant ?  "Tenant : " : "Owner : "),
                                       TextSpan(
                                         text: !widget.tenant ? '${widget.enrollData.OwnerFirstName} ${widget.enrollData.OwnerLastrName}' : '${widget.enrollData.OwnerFirstName} ${widget.enrollData.OwnerLastrName}',
                                         style: TextStyle(
                                           color: Colors.orange,
                                           fontWeight: FontWeight.w500,
                                         ),
                                       ),
                                     ],
                                   ),
                                 ),
                                 SizedBox(height: 3,),
                                 const Text(
                                   "View preview info",
                                   style: TextStyle(
                                     fontSize: 12,
                                     color: AppColors.secondary_color,
                                     decoration: TextDecoration.underline,
                                   ),
                                 ),
                               ],
                             ),
                             // Owner Button
                             if(widget.enrollData.status == 2)
                             GestureDetector(
                              onTap: () => widget.onChat!(),
                               child: Container(
                                 decoration: BoxDecoration(
                                   color: AppColors.secondary_color, // Deep blue
                                   borderRadius: BorderRadius.circular(8),
                                   boxShadow: [
                                     BoxShadow(
                                       color: AppColors.secondary_color,
                                       offset: const Offset(0, 2),
                                       blurRadius: 1,
                                     ),
                                   ],
                                 ),
                                 padding: const EdgeInsets.all(8),
                                 child: Row(
                                   children:  [
                                     Icon(Icons.message_outlined, color: Colors.white,size: 14,),
                                     SizedBox(width: 4),
                                     Text(
                                      !widget.tenant ? "Tenant" : "Owner",
                                       style: TextStyle(color: Colors.white, fontSize: 12),
                                     ),
                                   ],
                                 ),
                               ),
                             )
                             else
                              _buildVisibilityButton(
                                  visible: widget.enrollData.status ==1,
                                  onTap: () {
                        widget.onCallUser!();
                                  },
                                  text: widget.tenant ? 'Call Owner' : 'Call Tenant',
                                   isPrimary: false,
                                ),
                           ],
                         )
                     
                        
                        
                               
                       ],
                     ),
                   ),
                 ],
               ),
             
                                
                  // Align(
                  //   alignment: Alignment.center,
                  //   child: ClipRRect(
                  //     borderRadius: BorderRadius.circular(8),
                  //     child: CachedNetworkImage(
                  //       imageUrl: "${widget.enrollData.property!.media[0].filePath}",
                  //       // height: 286.0,
                  //       width: MediaQuery.of(context).size.width,
                  //       fit: BoxFit.fill,
                  //       placeholder: (context, url) => CircularProgressIndicator(),
                  //       errorWidget: (context, url, error) => Icon(Icons.error),
                  //     ),
                  //   ),
                  // ),
                  // // if (widget.filterIndex < 4)
                  // Align(
                  //   alignment: Alignment.topLeft,
                  //   child: Padding(
                  //     padding: const EdgeInsets.only(top: 10, left: 10),
                  //     child: Container(
                  //       padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  //       decoration: BoxDecoration(
                  //         borderRadius: BorderRadius.circular(8),
                  //         color: Colors.black.withOpacity(0.57),
                  //       ),
                  //       child: Row(
                  //         mainAxisSize: MainAxisSize.min,
                  //         children: [
                  //           CircleAvatar(
                  //             radius: 5,
                              // backgroundColor: widget.enrollData.status == 1
                              //     //    widget.filterIndex == 0
                              //     ? Colors.orange
                              //     : widget.enrollData.status == 2
                              //         //widget.filterIndex == 1
                              //         ? Colors.green
                              //         : widget.enrollData.status == 3
                              //             //widget.filterIndex == 2
                              //             ? Colors.red
                              //             : widget.enrollData.status == 4
                              //                 //widget.filterIndex == 3
                              //                 ? Colors.red
                              //                 : widget.enrollData.status == 5
                              //                     //widget.filterIndex == 3
                              //                     ? Colors.red
                              //                     : null,
                  //           ),
                  //           SizedBox(
                  //             width: 5,
                  //           ),
                  //           Text(
                  //             //_getStatusText(widget.enrollData.status!),
                  //             _getStatusText(widget.enrollData.status!),
                  //             style: AppTextStyles.buttonWhite16Bold
                  //           ),
                  //         ],
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  // Positioned(
                  //   bottom: 10,
                  //   left: 15,
                  //   right: 15,
                  //   child: Container(
                  //     // height: 130,
                  //     // width: MediaQuery.of(context).size.width * 0.85,
                  //     padding: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                  //     decoration: BoxDecoration(
                  //         borderRadius: BorderRadius.circular(8),
                  //         color: Colors.black.withOpacity(0.57)),
                  //     child: Column(
                  //       mainAxisAlignment: MainAxisAlignment.start,
                  //       children: [
                  //         Row(
                  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //           children: [
                  //             SizedBox(
                  //               width: MediaQuery.of(context).size.width * 0.4,
                  //               child: Text(
                                  // widget.enrollData.property!.category == "Home"
                                  //     ? '${widget.enrollData.property!.propertyName}'
                                  //     : '${widget.enrollData.property!.propertyName} ${widget.enrollData.property!.propertyType!.type}',
                  //                 overflow: TextOverflow.ellipsis,
                  //                 style: AppTextStyles.quoteMark,
                  //               ),
                  //             ),
                  //             if (widget.enrollData.property!.category != "PG")
                  //               SizedBox(
                  //                 width: MediaQuery.of(context).size.width * 0.2,
                  //                 child: Text(
                  //                   '${widget.enrollData.property!.size} ',
                  //                   textAlign: TextAlign.right,
                  //                   overflow: TextOverflow.ellipsis,
                  //                   style: AppTextStyles.white16Regular,
                  //                 ),
                  //               ),
                  //           ],
                  //         ),
                  //         Align(
                  //           alignment: Alignment.centerLeft,
                  //           child: Row(
                  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //             children: [
                  //               SizedBox(
                  //                 width: MediaQuery.of(context).size.width * 0.4,
                  //                 child: Text(
                  //                   '${widget.enrollData.property!.location!.area}, ${widget.enrollData.property!.location!.city} ',
                  //                   overflow: TextOverflow.ellipsis,
                  //                   maxLines: 2,
                  //                   style: AppTextStyles.buttonText
                  //                 ),
                  //               ),
                  //               if (widget.enrollData.property!.category != "PG")
                  //                 Container(
                  //                   // width: MediaQuery.of(context).size.width * 0.78,
                  //                   child: Text(
                  //                     '${widget.enrollData.property!.propertyType!.type}',
                  //                      textAlign: TextAlign.right,
                  //                     overflow: TextOverflow.ellipsis,
                  //                     style: AppTextStyles.buttonText
                  //                   ),
                  //                 ),
                  //             ],
                  //           ),
                  //         ),
                  //         if (widget.enrollData.property!.category == "PG")
                  //           Container(
                  //             // width: MediaQuery.of(context).size.width * 0.2,
                  //             child: Align(
                  //               alignment: Alignment.centerLeft,
                  //               child: Text(
                  //                 '${getFormattedCategory(widget.enrollData.room_category!)} ',
                  //                 overflow: TextOverflow.ellipsis,
                  //                 style: AppTextStyles.white16Regular
                  //               ),
                  //             ),
                  //           ),
                  //         // SizedBox(
                  //         //   height: 10,
                  //         // ),
                  //         Padding(
                  //           padding: const EdgeInsets.only(top: 10),
                  //           child: Row(
                  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //             children: [
                          //       _buildVisibility(
                          //         visible: widget.enrollData.initiate_role == 2 &&
                          //             widget.enrollData.status == 1 &&
                          //             widget.roleType == 0,
                          //         onTap: widget.onGenarateCode != null
                          //             ? widget.onGenarateCode!
                          //             : () {},
                          //         width: 130,
                          //         text: widget.enrollData.isCodeGenerated == 0
                          //             ? 'Accept'
                          //             : 'Re-request',
                          //       ),
                          //       _buildVisibility(
                          //         visible: widget.enrollData.initiate_role == 2 &&
                          //             widget.enrollData.status == 1 &&
                          //             widget.enrollData.isCodeGenerated == 0 &&
                          //             widget.roleType == 0,
                          //         onTap: widget.onReject!,
                          //         text: 'Query',
                          //         width: 100,
                          //         isPrimary: false,
                          //       ),
                          //       _buildVisibility(
                          //         visible: widget.enrollData.status == 1 &&
                          //             widget.roleType == 1 &&
                          //             widget.enrollData.isCodeGenerated == 1,
                          //         onTap: widget.onSubmitAcceptancecode != null
                          //             ? widget.onSubmitAcceptancecode!
                          //             : () {},
                          //         text: 'Submit',
                          //       ),
                          //       _buildVisibility(
                          //         visible: widget.enrollData.initiate_role == 2 &&
                          //             widget.enrollData.status == 1 &&
                          //             widget.roleType == 1,
                          //         onTap: widget.onResendEnrollment!,
                          //         width: 130,
                          //         text: 'Re-request',
                          //       ),
                          //       _buildVisibility(
                          //         visible: widget.enrollData.status == 2,
                          //         onTap: () {
                          //           if (widget.onPostRating != null) {
                          //             widget.onPostRating!();
                          //           }
                          //         },
                          //         width: 170,
                          //         text: 'Share your rating',
                          //         isPrimary: false,
                          //       ),
                          //       _buildVisibility(
                          //         visible: widget.enrollData.status == 2,
                          //         onTap: () {
                          //           if (widget.oncancelEnrollment != null) {
                          //             widget.oncancelEnrollment!();
                          //           }
                          //         },
                          //         text: 'Close',
                          //       ),
                          //       _buildVisibility(
                          //         visible: widget.enrollData.status == 3 &&
                          //             widget.enrollData.initiate_role == 2 &&
                          //             widget.roleType == 1,
                          //         onTap: widget.onResubmit!,
                          //         width: 120,
                          //         text: 'Resubmit',
                          //         isPrimary: false,
                          //       ),
                          //       _buildVisibility(
                          //         visible: widget.enrollData.status == 4 ||
                          //             widget.enrollData.status == 5,
                          //         width: 130,
                          //         onTap: widget.onReasonView != null
                          //             ? widget.onReasonView!
                          //             : () {},
                          //         text: 'Reason',
                          //       ),
                          //       _buildVisibility(
                          //         visible: widget.enrollData.initiate_role == 1 &&
                          //             widget.enrollData.status == 1 &&
                          //             widget.roleType == 0,
                          //         width: 130,
                          //         onTap: widget.onGenarateCode != null
                          //             ? widget.onGenarateCode!
                          //             : () {},
                          //         text: 'Re-request',
                          //       ),
                          //       _buildVisibility(
                          //         visible: widget.enrollData.status == 3 &&
                          //             widget.enrollData.initiate_role == 1 &&
                          //             widget.roleType == 0,
                          //         onTap: widget.onResubmit!,
                          //         text: 'Resubmit',
                          //         width: 120,
                          //         isPrimary: false,
                          //       ),
                          //       _buildVisibility(
                          //         visible: widget.enrollData.initiate_role == 1 &&
                          //             widget.enrollData.status == 1 &&
                          //             widget.roleType == 1,
                          //         onTap: widget.onReject!,
                          //         text: 'Query',
                          //         width: 100,
                          //         isPrimary: false,
                          //       ),
                          //     ],
                          //   ),
                          // ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                  // // if (widget.reSubmitInfo != null && widget.reSubmitInfo!.isNotEmpty)
                  //   if (widget.enrollData.status! == 2)
                  //   Align(
                  //     alignment: Alignment.topRight,
                  //     child: Padding(
                  //       padding: const EdgeInsets.only(top: 10, right: 10),
                  //       child: InkWell(
                  //           onTap: () {
                  //       if (widget.onChat != null) {
                  //         widget.onChat!();
                  //       }
                  //     },
                  //         child: Container(
                  //           padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  //           decoration: BoxDecoration(
                  //             borderRadius: BorderRadius.circular(8),
                  //             color: Colors.black.withOpacity(0.57),
                  //           ),
                  //           child: Icon(AntDesign.wechat_fill,color: Colors.white,)
                  //         ),
                  //       ),
                  //     ),
                  //   )
                  // else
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
                  //                           style: AppTextStyles.queryText(),
                  //                         ),
                  //                       ),
                  //                       Column(
                  //                         mainAxisSize: MainAxisSize.min,
                  //                         children: widget.reSubmitInfo!.map((data) {
                  //                           return Container(
                  //                             width:
                  //                                 MediaQuery.of(context).size.width,
                  //                             child: Column(
                  //                               crossAxisAlignment:
                  //                                   CrossAxisAlignment.start,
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
                  //                                                 AppTextStyles.heading16
                  //                                           ),
                  //                                           TextSpan(
                  //                                             text:
                  //                                                 "${data.rejectReason}",
                  //                                             style:
                  //                                                 AppTextStyles.rejectReasonText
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
                  //                                       style: AppTextStyles.senderdateText),
                  //                                 if (data.answer!.isNotEmpty)
                  //                                   Divider(),
                  //                                 SizedBox(
                  //                                   height: 10,
                  //                                 )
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
                  //       // Chat
                  //       // if (widget.enrollData.status == 2) {
                  //       //   if (value == "Chat") {
                  //       //     // widget.onDelete!();
                  //       //     if (widget.onChat != null) {
                  //       //       widget.onChat!();
                  //       //     }
                  //       //     Logger().i("Chat");
                  //       //   }
                  //       // }
                  //       if (widget.enrollData.status != 2) {
                  //         if (value == "Delete") {
                  //           widget.onDelete!();
                  //         }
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
                  //         if (widget.enrollData.status != 2)
                  //           PopupMenuItem<String>(
                  //             value: 'Delete',
                  //             child: Container(
                  //               padding: EdgeInsets.only(left: 8),
                  //               child: Row(
                  //                 mainAxisAlignment: MainAxisAlignment.start,
                  //                 mainAxisSize: MainAxisSize.min,
                  //                 children: [
                  //                   Icon(Icons.delete),
                  //                   SizedBox(
                  //                     width: 5,
                  //                   ),
                  //                   Text('Delete')
                  //                 ],
                  //               ),
                  //             ),
                  //             padding: EdgeInsets.all(0),
                  //           ),
                  //         // if (widget.enrollData.status == 2)
                  //         //   PopupMenuItem<String>(
                  //         //     value: 'Chat',
                  //         //     child: Container(
                  //         //       padding: EdgeInsets.only(left: 8),
                  //         //       child: Row(
                  //         //         mainAxisAlignment: MainAxisAlignment.start,
                  //         //         mainAxisSize: MainAxisSize.min,
                  //         //         children: [
                  //         //           Icon(Icons.chat),
                  //         //           SizedBox(
                  //         //             width: 5,
                  //         //           ),
                  //         //           Text('Chat')
                  //         //         ],
                  //         //       ),
                  //         //     ),
                  //         //     padding: EdgeInsets.all(0),
                  //         //   ),
                  //       ];
                  //     },
                  //   ),
                  // ),
               
               
                ],
              ),
            ),
          ),
          SizedBox(height: 10),
           if (widget.reSubmitInfo != null && widget.reSubmitInfo!.isNotEmpty &&
                                              widget.enrollData.status!= 2 && widget.enrollData.status!= 4 && widget.enrollData.status!= 5) 
         Padding(
           padding: const EdgeInsets.only(left: 8.0, right: 8.0, top: 8.0),
           child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: MainAxisSize.min,
                  children: [
           Container(
            height: 40,
            padding: EdgeInsets.all(5),
             decoration: BoxDecoration(
                                 color:  
                               Color(0XFFAD8C20)
                             , // Light red background
               borderRadius: BorderRadius.circular(8),
             ),
             child: Center(
               child: Text(
                'Query Limit: ${widget.resubmitCount}',
                textAlign: TextAlign.center,
                 style: GoogleFonts.nunito(
                   fontSize: 10,
                   fontWeight: FontWeight.w500,
                   color: Colors.white,
                 ),  
               ),
             ),
           ),
           SizedBox(width: 5),
           Flexible(
             child: GestureDetector(
              onTap: () =>  {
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
                                                )
           
              },
               child: Container(
                 padding: EdgeInsets.all(8),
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
                  height: 24,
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
                      fontSize: 10,
                      color: Colors.black,
                             ),
                             children: [
                    //    TextSpan(text:  
                    //  'Query responded by ${!widget.tenant? 'Tenant' : 'Ownwer'}  '
                    // ,),
                      TextSpan(
                        text:  'View query log',
                        style:  TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 10,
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
           ),
                  ],
                ),
         ),

SizedBox(height: 10),
       Padding(
         padding: const EdgeInsets.symmetric(horizontal: 8),
         child: Row(
         // mainAxisSize: MainAxisSize.max,
           mainAxisAlignment: MainAxisAlignment.spaceBetween ,
           children: [
           widget.enrollData.initiate_role == 2 &&
                                        widget.enrollData.status == 1 &&
                                        widget.roleType == 0 &&  widget.enrollData.isCodeGenerated!= 0?
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Container(
                  padding: EdgeInsets.all(5),
                  
                   width: MediaQuery.of(context).size.width - 200,
                   decoration: BoxDecoration(borderRadius: BorderRadius.circular(5), color: Color(0XFFD9DADB),),
                   child: Row(
                     children: [
                      Container(
                width: 26,
                height: 24,
                decoration: BoxDecoration(
                  
                   color: Color(0XFF6F6F6F)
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
                       Flexible(
                         child: Text(
                           maxLines: 2,
                           'No response yet? You can re-request enrollment.',
                           overflow: TextOverflow.ellipsis,style: TextStyle(color: Colors.black,fontSize: 11,fontWeight: FontWeight.bold),),
                       ),
                     ],
                   ),
                 ),
                 SizedBox(width: 15,),
                _buildVisibility(
                                    visible: widget.enrollData.initiate_role == 2 &&
                                        widget.enrollData.status == 1 &&
                                        widget.roleType == 0,
                                    onTap: widget.onGenarateCode != null
                                        ? widget.onGenarateCode!
                                        : () {},
                                   // width: 130,
                                    text: 'Re-request',
                                         isPrimary: false,
                                  ),
               ],
             ):  widget.enrollData.initiate_role == 2 &&
                                        widget.enrollData.status == 1 &&
                                        widget.roleType == 0 ?
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                 widget.enrollData.initiate_role == 2 &&
                                        widget.enrollData.status == 1 &&
                                        widget.roleType == 0 ?
                                            _buildVisibility(
                                    visible: widget.enrollData.initiate_role == 2 &&
                                        widget.enrollData.status == 1 &&
                                        widget.roleType == 0,
                                    onTap: widget.onGenarateCode != null
                                        ? widget.onGenarateCode!
                                        : () {},
                                   width: 100,
                                    text:  'Accept',
                                         isPrimary: false,
                                  ): SizedBox.shrink(),
                                  SizedBox(width: 10,),
                 _buildVisibility(
                                    visible: widget.enrollData.initiate_role == 2 &&
                                        widget.enrollData.status == 1 &&
                                        widget.enrollData.isCodeGenerated == 0 &&
                                        widget.roleType == 0,
                                    onTap: widget.onReject!,
                                    text: 'Query',
                                    isPrimary: true,
                                    width: 100,
                                  ) ,
                                    SizedBox(width: 10,),
                                   _buildVisibility(
                                    visible: widget.enrollData.initiate_role == 2 &&
                                        widget.enrollData.status == 1 &&
                                        widget.enrollData.isCodeGenerated == 0 &&
                                        widget.roleType == 0,
                                    onTap: widget.onRejectPermanently!,
                                    text: 'Reject',
                                    isPrimary: true,
                                    width: 100,
                                  ) ,
              ],
            ):SizedBox.shrink(),
           
                                     widget.enrollData.status == 1 &&
                                        widget.roleType == 1 &&
                                        widget.enrollData.isCodeGenerated == 1 ?
                                  Container(
                                    //color: Colors.amber,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.start ,
                                      children: [
                                        Container(
                                                                //color: Colors.amber,
                                                                width: MediaQuery.of(context).size.width - 265,
                                                                child: Text(
                                                                  maxLines: 2,
                                                                  'Enter code to enroll',
                                                                  style: TextStyle(
                                                                    fontWeight: FontWeight.bold,
                                                                    fontSize: 11,
                                                                  ),
                                                                  overflow: TextOverflow.ellipsis,
                                                                ),
                                                              ),
                                        _buildVisibility(
                                          visible: widget.enrollData.status == 1 &&
                                              widget.roleType == 1 &&
                                              widget.enrollData.isCodeGenerated == 1,
                                          onTap: widget.onSubmitAcceptancecode != null
                                              ? widget.onSubmitAcceptancecode!
                                              : () {},
                                          text: 'Enter Code',
                                           isPrimary: false,
                                           width: 110
                                        ),
                                        widget.enrollData.initiate_role == 1 &&
                                          widget.enrollData.status == 1 &&
                                          widget.roleType == 1?
                                         _buildVisibility(
                                      visible: widget.enrollData.initiate_role == 1 &&
                                          widget.enrollData.status == 1 &&
                                          widget.roleType == 1,
                                      onTap: widget.onReject!,
                                      text: 'Query',
                                      isPrimary: true,
                                    ):SizedBox.shrink(),
                                      ],
                                    ),
                                  ) :SizedBox.shrink(),
                                  //SizedBox(width: 10,),
                            
                                  widget.enrollData.initiate_role == 2 &&
                                            widget.enrollData.status == 1 &&
                                            widget.roleType == 1 && widget.enrollData.isCodeGenerated!= 1  ?
         
                                  Row(
                                    children: [
                                                     Container(
                  padding: EdgeInsets.all(5),
                   
                   width: MediaQuery.of(context).size.width - 200,
                   decoration: BoxDecoration(borderRadius: BorderRadius.circular(5),color: Color(0XFFD9DADB),),
                   child: Row(
                     children: [
                      Container(
                width: 26,
                height: 24,
                decoration: BoxDecoration(
                  
                   color: Color.fromARGB(242, 111, 111, 111)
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
                       Flexible(
                         child: Text(
                           maxLines: 2,
                           'No response yet? You can re-request enrollment.',overflow: TextOverflow.ellipsis,style: TextStyle(color: Colors.black,fontSize: 11,fontWeight: FontWeight.bold),),
                       ),
                     ],
                   ),
                 ),
                 SizedBox(width: 15,),
                                      _buildVisibility(
                                        visible: widget.enrollData.initiate_role == 2 &&
                                            widget.enrollData.status == 1 &&
                                            widget.roleType == 1,
                                        onTap: widget.onResendEnrollment!,
                                       // width: 130,
                                        text: 'Re-request',
                                         isPrimary: false,
                                      ),
                                      
                                    ],
                                  )
                                  
                                   :  widget.enrollData.initiate_role == 2 &&
                                            widget.enrollData.status == 1 &&
                                            widget.roleType == 1 ?
                                  _buildVisibility(
                                        visible: widget.enrollData.initiate_role == 2 &&
                                            widget.enrollData.status == 1 &&
                                            widget.roleType == 1,
                                        onTap: widget.onResendEnrollment!,
                                      // width: 100,
                                        text: 'Re-request',
                                         isPrimary: true,
                                      ) : SizedBox.shrink(),
                                      widget.enrollData.status == 2 ?
                                  _buildVisibility(
                                    visible: widget.enrollData.status == 2,
                                    onTap: () {
                                      if (widget.onPostRating != null) {
                                        widget.onPostRating!();
                                      }
                                    },
                                    //width: 170,
                                    text: 'Give Rating',
                                    isPrimary: false,
                                  ) : SizedBox.shrink(),
                                 // SizedBox(width: 10,),
                                  widget.enrollData.status == 2 ?
                                  _buildVisibility(
                                    visible: widget.enrollData.status == 2,
                                    onTap: () {
                                      if (widget.oncancelEnrollment != null) {
                                        widget.oncancelEnrollment!();
                                      }
                                    },
                                    text: 'End Enrollment',
                                     isPrimary: true,
                                  ) :SizedBox.shrink(),
                                  widget.enrollData.status == 3 &&
                                        widget.enrollData.initiate_role == 2 &&
                                        widget.roleType == 1 ?
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                                      width: 26,
                                                      height: 24,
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
                                      Container(
                                                     //color: Colors.amber,
                                                     width: MediaQuery.of(context).size.width - 245,
                                                     child: Text(
                                                       maxLines: 2,
                                                       'Respond to the query to continue enrollment'
                                                      ,overflow: TextOverflow.ellipsis,
                                                      style: TextStyle(color: Colors.black,fontSize: 12,fontWeight: FontWeight.bold),),
                                                   ),
                                                   SizedBox(width: 15,),
                                      _buildVisibility(
                                        visible: widget.enrollData.status == 3 &&
                                            widget.enrollData.initiate_role == 2 &&
                                            widget.roleType == 1,
                                        onTap: widget.onResubmit!,
                                       // width: 120,
                                        text: 'Send response',
                                        isPrimary: false,
                                      ),
                                      SizedBox(width: 20,),
                                    ],
                                  ) : SizedBox.shrink(),
                                   if(widget.enrollData.initiate_role == 1 &&
                       widget.enrollData.status == 1 &&
                       widget.roleType == 0)
             Row(
               mainAxisAlignment: MainAxisAlignment.start,
               children: [
                 Container(
                  padding: EdgeInsets.all(5),
                  decoration: BoxDecoration(
                     color: Color(0XFFD9DADB),
                     borderRadius: BorderRadius.circular(7)
                  ),
                   width: MediaQuery.of(context).size.width - 200,
                   child: Row(
                     children: [
                      Container(
                width: 26,
                height: 24,
                decoration: BoxDecoration(
                  
                   color: Color(0XFF6F6F6F)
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
                       Flexible(
                         child: Text(
                           maxLines: 2,
                           'No response yet? You can re-request enrollment.',overflow: TextOverflow.ellipsis,style: TextStyle(color: Colors.black,fontSize: 11,fontWeight: FontWeight.bold),),
                       ),
                     ],
                   ),
                 ),
                SizedBox(width: 15,),
                 _buildVisibility(
                   visible: widget.enrollData.initiate_role == 1 &&
                       widget.enrollData.status == 1 &&
                       widget.roleType == 0,
                  
                   onTap: widget.onGenarateCode != null
                       ? widget.onGenarateCode!
                       : () {},
                   text: 'Re-request ',
                   isPrimary: false
                 ),
               ],
             ),
             if(widget.enrollData.status == 3 &&
                                        widget.enrollData.initiate_role == 1 &&
                                        widget.roleType == 0)
                  Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Container(
                                                      width: 26,
                                                      height: 24,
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
                 Container(
                   //color: Colors.amber,
                   width: MediaQuery.of(context).size.width - 220,
                   child: Text(
                     maxLines: 2,
                     'Respond to the query to get ${widget.tenant? 'owner’s' : 'Tenant'} contact info.'
                    ,overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.black,fontSize: 11,fontWeight: FontWeight.bold),),
                 ),
                 SizedBox(width: 8,),
                 _buildVisibility(
                                    visible: widget.enrollData.status == 3 &&
                                        widget.enrollData.initiate_role == 1 &&
                                        widget.roleType == 0,
                                    onTap: widget.onResubmit!,
                                    text: 'Send response',
                                   // width: 120,
                                    isPrimary: false,
                                  ),
               ],
             ),
                                 
                                 
           ],
         ),
       ),
                        
          if( widget.enrollData.status == 4)
     GestureDetector(
      onTap: (){
         widget.onReasonView!();
      },
       child: Container(
         padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
         decoration: BoxDecoration(
                             color:  
                           Color(0XFFFFD7CC)
                         , // Light red background
           borderRadius: BorderRadius.circular(8),
         ),
         child: Row(
           crossAxisAlignment: CrossAxisAlignment.center,
           mainAxisAlignment: MainAxisAlignment.spaceBetween,
           children: [
        // Icon with circular red background
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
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
                    height: 13,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Flexible(
               child: 
             Text(
              widget.enrollData.initiate_role ==  1 && !widget.tenant 
                                            ?'Your enrollment was rejected'     
                                    :widget.enrollData.initiate_role ==  1 && widget.tenant 
                                    ?
                                    'You rejected this enrollment' 
                                    : widget.enrollData.initiate_role ==  2 && !widget.tenant 
                                    ? 'You rejected this enrollment' 
                                   : 'Your enrollment was rejected',
                                    style: GoogleFonts.nunito(
                                      fontSize: 11.0,
                                      color: Color(0XFF000000),
                                      fontWeight: FontWeight.bold,
                                      //decoration: TextDecoration.underline,
                                    ),
                                  ),
             ),
            ],
          ),
        ),
        
       
        // Main Text + Action Text
           
            GestureDetector(
                                  onTap: () {
                                  widget.onReasonView!();
                                  },
                                  child: Text(
                                    "View rejection info",
                                    style: GoogleFonts.nunito(
                                      fontSize: 10.0,
                                      color: Color(0XFFB24224),
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
           ],
         ),
       ),
     ),
          if( widget.enrollData.status == 5)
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
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      // Icon with circular red background
      Row(
         crossAxisAlignment: CrossAxisAlignment.center,
    mainAxisAlignment: MainAxisAlignment.start,
        children: [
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
                height: 13,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 8),
                 SizedBox(
          width: MediaQuery.of(context).size.width - 200,
           child: Text(
                                   'Enrollment is closed',
                                  style: GoogleFonts.nunito(
                                    fontSize: 11.0,
                                    color: Color(0XFF000000),
                                    fontWeight: FontWeight.bold,
                                    //decoration: TextDecoration.underline,
                                  ),
                                ),
        ),
        ],
      ),
      SizedBox(width: 8),

      // Main Text + Action Text
  
        GestureDetector(
                                onTap: () {
                                widget.onReasonView!();
                                },
                                child: Text(
                                  "View Closed info",
                                  style: GoogleFonts.nunito(
                                    fontSize: 10.0,
                                    color: Color(0XFFB24224),
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
    ],
  ),
),
        ],
      ),
    );
  }

  String getFormattedCategory(String category) {
    // Map the category from the API to the required format
    String formattedCategory = category;

    if (category == 'Double') {
      formattedCategory = 'Double sharing';
    } else if (category == "Single") {
      formattedCategory = "Single room";
    } else if (category == 'Triple') {
      formattedCategory = 'Triple sharing';
    } else if (category == "Others") {
      formattedCategory = "Others";
    }

    // Return the formatted text with the property name
    return "$formattedCategory";
  }

  String _getStatusText(int status) {
    switch (status) {
      case 1:
        return 'Processing';
      case 2:
        return 'Enrolled';
      case 3:
        return 'Query';
      case 4:
        return 'Rejected';
      case 5:
        return 'Closed';
      default:
        return 'Processing';
    }
  }

  Widget _buildVisibility({
    required bool visible,
    required VoidCallback? onTap,
    required String text,
    bool isPrimary = true,
    double? width,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Visibility(
        visible: visible,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 0,
            ),
            child: Container(
              height: 43,
              width: width,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
             decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        color: isPrimary ? Colors.white : const Color(0XFFFF9E14),
        border: Border.all(color:  isPrimary
        ? AppColors.secondary_color
        :
         Color(0XFFFF9E14), width: 2.0),
         boxShadow:  [
        BoxShadow(
            color: Colors.black.withOpacity(0.3), blurRadius: 1)
         ]
      ),
      
              child: Center(
                child: Text(
                  text,
                  style:GoogleFonts.nunito(
      fontSize: 13.5,
      color: isPrimary
        ? AppColors.secondary_color
        :
         Colors.white,
      fontWeight: FontWeight.w700,
        )
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVisibilityButton({
    required bool visible,
    required VoidCallback? onTap,
    required String text,
    bool isPrimary = true,
    double? width,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Visibility(
        visible: visible,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 0,
            ),
            child: Container(
              //height: 40,
              width: width,
              padding: EdgeInsets.symmetric(horizontal: 7, vertical: 6),
             decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        color: isPrimary ? Colors.white : const Color(0XFFFF9E14),
        border: Border.all(color:  isPrimary
        ? AppColors.secondary_color
        :
         Color(0XFFFF9E14), width: 2.0),
         boxShadow:  [
        BoxShadow(
            color: Colors.black.withOpacity(0.3), blurRadius: 1)
         ]
      ),
      
              child: Center(
                child: Text(
                  text,
                  style:GoogleFonts.nunito(
      fontSize: 14,
      color: isPrimary
        ? AppColors.secondary_color
        :
         Colors.white,
      fontWeight: FontWeight.w700,
        )
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
