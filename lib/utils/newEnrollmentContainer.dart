import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:logger/web.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';
import 'package:who_we/modal/verificationModal.dart';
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
  // final int filterIndex;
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
      this.onChat
      // required this.filterIndex,
      });
  @override
  State<EnrollmentContainer> createState() => _EnrollmentContainerState();
}

class _EnrollmentContainerState extends State<EnrollmentContainer> {
  @override
  Widget build(BuildContext context) {
    Logger().i(widget.enrollData.status);
    return Card(
      elevation: 20,
      shadowColor: Colors.black,
      surfaceTintColor: Colors.white,
      child: Container(
        width: MediaQuery.of(context).size.width,
        height: 205,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.center,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: "${widget.enrollData.property!.media[0].filePath}",
                  // height: 286.0,
                  width: MediaQuery.of(context).size.width,
                  fit: BoxFit.fill,
                  placeholder: (context, url) => CircularProgressIndicator(),
                  errorWidget: (context, url, error) => Icon(Icons.error),
                ),
              ),
            ),
            // if (widget.filterIndex < 4)
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 10, left: 10),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.black.withOpacity(0.57),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 5,
                        backgroundColor: widget.enrollData.status == 1
                            //    widget.filterIndex == 0
                            ? Colors.orange
                            : widget.enrollData.status == 2
                                //widget.filterIndex == 1
                                ? Colors.green
                                : widget.enrollData.status == 3
                                    //widget.filterIndex == 2
                                    ? Colors.red
                                    : widget.enrollData.status == 4
                                        //widget.filterIndex == 3
                                        ? Colors.red
                                        : widget.enrollData.status == 5
                                            //widget.filterIndex == 3
                                            ? Colors.red
                                            : null,
                      ),
                      SizedBox(
                        width: 5,
                      ),
                      Text(
                        //_getStatusText(widget.enrollData.status!),
                        _getStatusText(widget.enrollData.status!),
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          
            Positioned(
              bottom: 10,
              left: 15,
              right: 15,
              child: Container(
                // height: 130,
                // width: MediaQuery.of(context).size.width * 0.85,
                padding: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.black.withOpacity(0.57)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.4,
                          child: Text(
                            widget.enrollData.property!.category == "Home"
                                ? '${widget.enrollData.property!.propertyName}'
                                : '${widget.enrollData.property!.propertyName} ${widget.enrollData.property!.propertyType!.type}',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.nunito(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (widget.enrollData.property!.category != "PG")
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.2,
                            child: Text(
                              '${widget.enrollData.property!.size} ',
                              textAlign: TextAlign.right,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.nunito(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w400),
                            ),
                          ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.4,
                            child: Text(
                              '${widget.enrollData.property!.location!.area},${widget.enrollData.property!.location!.city} ',
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (widget.enrollData.property!.category != "PG")
                            Container(
                              // width: MediaQuery.of(context).size.width * 0.78,
                              child: Text(
                                '${widget.enrollData.property!.propertyType!.type}',
                                 textAlign: TextAlign.right,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.nunito(
                                  fontSize: 14,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (widget.enrollData.property!.category == "PG")
                      Container(
                        // width: MediaQuery.of(context).size.width * 0.2,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${getFormattedCategory(widget.enrollData.room_category!)} ',
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.nunito(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.w400),
                          ),
                        ),
                      ),

                    // SizedBox(
                    //   height: 10,
                    // ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildVisibility(
                            visible: widget.enrollData.initiate_role == 2 &&
                                widget.enrollData.status == 1 &&
                                widget.roleType == 0,
                            onTap: widget.onGenarateCode != null
                                ? widget.onGenarateCode!
                                : () {},
                            width: 130,
                            text: widget.enrollData.isCodeGenerated == 0
                                ? 'Accept'
                                : 'Re-request',
                          ),
                          _buildVisibility(
                            visible: widget.enrollData.initiate_role == 2 &&
                                widget.enrollData.status == 1 &&
                                widget.enrollData.isCodeGenerated == 0 &&
                                widget.roleType == 0,
                            onTap: widget.onReject!,
                            text: 'Query',
                            width: 100,
                            isPrimary: false,
                          ),
                          _buildVisibility(
                            visible: widget.enrollData.status == 1 &&
                                widget.roleType == 1 &&
                                widget.enrollData.isCodeGenerated == 1,
                            onTap: widget.onSubmitAcceptancecode != null
                                ? widget.onSubmitAcceptancecode!
                                : () {},
                            text: 'Submit',
                          ),
                          _buildVisibility(
                            visible: widget.enrollData.initiate_role == 2 &&
                                widget.enrollData.status == 1 &&
                                widget.roleType == 1,
                            onTap: widget.onResendEnrollment!,
                            width: 130,
                            text: 'Re-request',
                          ),
                          _buildVisibility(
                            visible: widget.enrollData.status == 2,
                            onTap: () {
                              if (widget.onPostRating != null) {
                                widget.onPostRating!();
                              }
                            },
                            width: 170,
                            text: 'Share your rating',
                            isPrimary: false,
                          ),
                          _buildVisibility(
                            visible: widget.enrollData.status == 2,
                            onTap: () {
                              if (widget.oncancelEnrollment != null) {
                                widget.oncancelEnrollment!();
                              }
                            },
                            text: 'Close',
                          ),
                          _buildVisibility(
                            visible: widget.enrollData.status == 3 &&
                                widget.enrollData.initiate_role == 2 &&
                                widget.roleType == 1,
                            onTap: widget.onResubmit!,
                            width: 120,
                            text: 'Resubmit',
                            isPrimary: false,
                          ),
                          _buildVisibility(
                            visible: widget.enrollData.status == 4 ||
                                widget.enrollData.status == 5,
                            width: 130,
                            onTap: widget.onReasonView != null
                                ? widget.onReasonView!
                                : () {},
                            text: 'Reason',
                          ),
                          _buildVisibility(
                            visible: widget.enrollData.initiate_role == 1 &&
                                widget.enrollData.status == 1 &&
                                widget.roleType == 0,
                            width: 130,
                            onTap: widget.onGenarateCode != null
                                ? widget.onGenarateCode!
                                : () {},
                            text: 'Re-request',
                          ),
                          _buildVisibility(
                            visible: widget.enrollData.status == 3 &&
                                widget.enrollData.initiate_role == 1 &&
                                widget.roleType == 0,
                            onTap: widget.onResubmit!,
                            text: 'Resubmit',
                            width: 120,
                            isPrimary: false,
                          ),
                          _buildVisibility(
                            visible: widget.enrollData.initiate_role == 1 &&
                                widget.enrollData.status == 1 &&
                                widget.roleType == 1,
                            onTap: widget.onReject!,
                            text: 'Query',
                            width: 100,
                            isPrimary: false,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // if (widget.reSubmitInfo != null && widget.reSubmitInfo!.isNotEmpty)
              if (widget.enrollData.status! == 2)
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, right: 10),
                  child: InkWell(
                      onTap: () {
                  if (widget.onChat != null) {
                    widget.onChat!();
                  }
                },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.black.withOpacity(0.57),
                      ),
                      child: Icon(AntDesign.wechat_fill,color: Colors.white,)
                    ),
                  ),
                ),
              )
            else
            Positioned(
              right: 10,
              top: 10,
              child: PopupMenuButton<String>(
                position: PopupMenuPosition.under,
                padding: EdgeInsets.all(0),
                surfaceTintColor: Colors.white,
                onSelected: (value) async {
                  if (widget.reSubmitInfo != null &&
                      widget.reSubmitInfo!
                          .isNotEmpty) if (value == "ResubmitInfo") {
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
                                      style: GoogleFonts.nunito(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color:
                                            Colors.black, // Sender label color
                                      ),
                                    ),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: widget.reSubmitInfo!.map((data) {
                                      return Container(
                                        width:
                                            MediaQuery.of(context).size.width,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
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
                                                            GoogleFonts.nunito(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: Colors
                                                              .black, // Sender label color
                                                        ),
                                                      ),
                                                      TextSpan(
                                                        text:
                                                            "${data.rejectReason}",
                                                        style:
                                                            GoogleFonts.nunito(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: Colors.black
                                                              .withOpacity(
                                                                  0.5), // Sender value color
                                                        ),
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
                                                    style: GoogleFonts.nunito(
                                                        color: Colors.grey,
                                                        fontSize: 12))),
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
                                                          style: GoogleFonts
                                                              .nunito(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: Colors
                                                                .black, // Receiver label color
                                                          ),
                                                        ),
                                                        TextSpan(
                                                          text:
                                                              "${data.answer}",
                                                          style: GoogleFonts
                                                              .nunito(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: Colors.black
                                                                .withOpacity(
                                                                    0.5), // Receiver value color
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            if (data.answer!.isNotEmpty)
                                              Text(
                                                  "${formatDateTime(data.receiverdate!)}",
                                                  style: GoogleFonts.nunito(
                                                      color: Colors.grey,
                                                      fontSize: 12)),
                                            if (data.answer!.isNotEmpty)
                                              Divider(),
                                            SizedBox(
                                              height: 10,
                                            )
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

                  // Chat
                  // if (widget.enrollData.status == 2) {
                  //   if (value == "Chat") {
                  //     // widget.onDelete!();
                  //     if (widget.onChat != null) {
                  //       widget.onChat!();
                  //     }
                  //     Logger().i("Chat");
                  //   }
                  // }

                  if (widget.enrollData.status != 2) {
                    if (value == "Delete") {
                      widget.onDelete!();
                    }
                  }
                },
                icon: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.black.withOpacity(.6),
                    ),
                    child: Icon(
                      Icons.more_vert,
                      color: Colors.white,
                    )),
                itemBuilder: (context) {
                  return [
                    if (widget.reSubmitInfo != null &&
                        widget.reSubmitInfo!.isNotEmpty)
                      PopupMenuItem<String>(
                        value: 'ResubmitInfo',
                        child: Container(
                          padding: EdgeInsets.only(left: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.remove_red_eye),
                              SizedBox(
                                width: 5,
                              ),
                              Text('Query log')
                            ],
                          ),
                        ),
                        padding: EdgeInsets.all(0),
                      ),
                    if (widget.enrollData.status != 2)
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
                    // if (widget.enrollData.status == 2)
                    //   PopupMenuItem<String>(
                    //     value: 'Chat',
                    //     child: Container(
                    //       padding: EdgeInsets.only(left: 8),
                    //       child: Row(
                    //         mainAxisAlignment: MainAxisAlignment.start,
                    //         mainAxisSize: MainAxisSize.min,
                    //         children: [
                    //           Icon(Icons.chat),
                    //           SizedBox(
                    //             width: 5,
                    //           ),
                    //           Text('Chat')
                    //         ],
                    //       ),
                    //     ),
                    //     padding: EdgeInsets.all(0),
                    //   ),
                  ];
                },
              ),
            ),
          ],
        ),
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
    double width = 100,
  }) {
    return Visibility(
      visible: visible,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 0,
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
