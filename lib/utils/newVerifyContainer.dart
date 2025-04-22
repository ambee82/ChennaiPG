import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/utils/timeUtils.dart';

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
      required this.viewIcon});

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

  @override
  State<VerifyContainer> createState() => _VerifyContainerState();
}

class _VerifyContainerState extends State<VerifyContainer> {
  bool _isButtonDisabled = false;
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
    return InkWell(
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          children: [
            Container(
              height: 230,
              width: MediaQuery.sizeOf(context).width,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: CachedNetworkImage(
                  imageUrl: widget
                          .verification.verification!.property!.media.isNotEmpty
                      ? widget.verification.verification!.property!.media[0]
                          .filePath!
                      : "",
                  fit: BoxFit.cover,
                  placeholder: (context, url) => CircularProgressIndicator(),
                  errorWidget: (context, url, error) => Icon(Icons.error),
                ),
              ),
            ),
            // if (widget.reSubmitInfo != null &&
            //     widget.reSubmitInfo!.isNotEmpty)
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

                  if (value == "Delete") {
                    ////////
                    // _showDeleteConfirmationDialog(context);
                    widget.onDelete!();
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
            ),
            Positioned(
              left: 10,
              top: 10,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.black.withOpacity(.6),
                ),
                child: Row(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 5,
                          backgroundColor: widget
                                      .verification.verification!.status ==
                                  0
                              ? Colors.orange
                              : widget.verification.verification!.status == 1
                                  ? Colors.green
                                  : widget.verification.verification!.status == 2
                                      ? const Color.fromARGB(255, 240, 109, 99)
                                      : widget.verification.verification!.status ==
                                              3
                                          ? const Color.fromARGB(255, 243, 36, 21)
                                          : null,
                        ),
                        SizedBox(
                          width: 5,
                        ),
                        Text(
                          '${getStatus(widget.verification.verification!.status!)}',
                          style: GoogleFonts.nunito(
                              fontSize: 16,
                              color: Colors.white,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                   widget. viewIcon==false?
                    SizedBox(
                      width: 10,):SizedBox.shrink(),
                   widget. viewIcon==false? Icon(Icons.visibility, color: Colors.white):SizedBox.shrink(),
                  ],
                ),
              ),
            ),
            // Positioned(
            //     right: 20,
            //     top: 10,
            //     child: Container(
            //         padding: EdgeInsets.symmetric(horizontal: 12, vertical: 0),
            //         decoration: BoxDecoration(
            //             borderRadius: BorderRadius.circular(8),
            //             color: Colors.black.withOpacity(.6)),
            //         child: IconButton(
            //             onPressed: () {},
            //             icon: Icon(
            //               Icons.favorite_outline,
            //               color: Colors.white,
            //               size: 30,
            //             )))),
            Positioned(
              bottom: 10,
              left: 15,
              right: 15,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.black.withOpacity(0.6)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${widget.verification.verification!.property!.propertyName}',
                          style: GoogleFonts.nunito(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.w700),
                        ),
                        if (widget.verification.verification!.property!.size!
                            .isNotEmpty)
                          Text(
                            '${widget.verification.verification!.property!.size}',
                            style: GoogleFonts.nunito(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w400),
                          ),
                        //    if(widget.verification.verification!.property!.pgbedrooms!.isNotEmpty)
                        // Text(
                        //   '${widget.verification.verification!.property!.pgbedrooms!}',
                        //   style: GoogleFonts.nunito(
                        //       fontSize: 14,
                        //       color: Colors.white,
                        //       fontWeight: FontWeight.w400),
                        // ),
                      ],
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    if (!widget.tenant)
                      Text(
                        'Tenant name: ${widget.verification.verification!.user!.firstName!} ${widget.verification.verification!.user!.lastName!}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    if (!widget.tenant)
                      SizedBox(
                        height: 10,
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: MediaQuery.of(context).size.width *0.5,
                          child: Text(
                            '${widget.verification.verification!.property!.location!.area},${widget.verification.verification!.property!.location!.city}',
                            softWrap: true,
                             overflow: TextOverflow.visible,
                             maxLines: 2,
                            style: GoogleFonts.nunito(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                        if (widget.verification.verification!.property!
                            .expectedRent!.isNotEmpty)
                          Text(
                            '₹${widget.verification.verification!.property!.expectedRent} /Month',
                            style: GoogleFonts.nunito(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w500),
                          ),
                        if (widget.verification.verification!.property!
                                .category ==
                            "PG")
                          Text(
                            '₹${widget.verification.verification!.property!.pgRent!.split(',').first.split('--').first} /Month',
                            style: GoogleFonts.nunito(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w500),
                          ),
                      ],
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    if (widget.tenant)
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
                                    style: GoogleFonts.nunito(
                                        fontSize: 16,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                            ),
                          // if (widget.isResubmit != null &&
                          //     widget.isResubmit! &&
                          //     widget.verification.verification!.status == 0&& widget.verification.verification!.status ==3)
                          //   InkWell(
                          //     onTap: () {
                          //       print("getting value===>");
                          //       widget.onViewRejectionMessage!();
                          //     },
                          //     child: Padding(
                          //       padding:
                          //           const EdgeInsets.symmetric(horizontal: 4),
                          //       child: Container(
                          //         padding: EdgeInsets.symmetric(
                          //             horizontal: 16, vertical: 5),
                          //         decoration: BoxDecoration(
                          //           borderRadius: BorderRadius.circular(8),
                          //           color: AppColors.secondary_color,
                          //         ),
                          //         child: Text(
                          //           'Reason',
                          //           style: GoogleFonts.nunito(
                          //               fontSize: 16,
                          //               color: Colors.white,
                          //               fontWeight: FontWeight.w700),
                          //         ),
                          //       ),
                          //     ),
                          //   ),
                          if (widget.verification.verification!.status == 3)
                            InkWell(
                              onTap: () {
                                widget.onViewRejectionMessage!();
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
                                    'Reason',
                                    style: GoogleFonts.nunito(
                                        fontSize: 16,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                            ),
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
                                      style: GoogleFonts.nunito(
                                          fontSize: 16,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700),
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
                                          horizontal:
                                              MediaQuery.sizeOf(context).width *
                                                  0.12,
                                          vertical: MediaQuery.sizeOf(context)
                                                  .height *
                                              0.012),
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          color: AppColors.primary_color),
                                      child: Center(
                                        child: Text(
                                          'Enroll now',
                                          style: GoogleFonts.nunito(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                          // InkWell(
                          //   onTap: () {
                          //     Navigator.push(
                          //         context,
                          //         MaterialPageRoute(
                          //             builder: (context) => PropertyDetails(
                          //                   propertyId: widget.verification
                          //                       .verification!.property!.id!,
                          //                   userType: 1,
                          //                   verificationId: widget
                          //                       .verification.verificationId,
                          //                 )));
                          //   },
                          //   child: Row(
                          //     mainAxisSize: MainAxisSize.min,
                          //     children: [
                          //       Text(
                          //         'View detail',
                          //         style: GoogleFonts.nunito(
                          //             fontSize: 14,
                          //             color: Colors.white,
                          //             fontWeight: FontWeight.w500),
                          //       ),
                          //       Icon(
                          //         Icons.arrow_forward_ios,
                          //         color: Colors.white,
                          //         size: 20,
                          //       )
                          //     ],
                          //   ),
                          // )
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
                                          style: GoogleFonts.nunito(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white),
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
                                            color: AppColors.primary_color,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            'Query',
                                            style: GoogleFonts.nunito(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.primary_color),
                                          ),
                                        ),
                                      ),
                                    )),
                                // if (widget.isResubmit != null &&
                                //     widget.isResubmit!)
                                // if(widget.verification.verification!.status == 3)
                                //   InkWell(
                                //     onTap: () {
                                //       widget.onViewReson!();
                                //     },
                                //     child: Padding(
                                //       padding: const EdgeInsets.symmetric(
                                //           horizontal: 4, vertical: 2),
                                //       child: Container(
                                //         padding: EdgeInsets.symmetric(
                                //             horizontal: 16, vertical: 6),
                                //         decoration: BoxDecoration(
                                //             borderRadius:
                                //                 BorderRadius.circular(8),
                                //             border: Border.all(
                                //                 color:
                                //                     AppColors.primary_color)),
                                //         child: Icon(Icons.view_agenda,
                                //             color: AppColors.primary_color),
                                //       ),
                                //     ),
                                //   )
                              ],
                            ),
                          // if (widget.verification.verification!.status! == 2 ||
                          //     widget.verification.verification!.status! == 3)
                          //   SizedBox(
                          //       height:
                          //           MediaQuery.sizeOf(context).height * 0.01),
                          if (widget.verification.verification!.status! == 3)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: () {
                                    widget.onViewReson!();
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
                                          'Reason',
                                          style: GoogleFonts.nunito(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 6),
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          color: AppColors.primary_color),
                                      child: Center(
                                        child: Text(
                                          'Enroll now',
                                          style: GoogleFonts.nunito(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white),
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
                ),
              ),
            ),
          ],
        ),
      ),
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
}
