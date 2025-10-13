import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/view/UserRatings/model/pg_ratings_model.dart';
import 'package:who_we/view/UserRatings/pg_ratings_page.dart';
import 'package:who_we/view/UserRatings/state_management/pg_rating_state.dart';

class VerifyContainer extends ConsumerStatefulWidget {
  VerifyContainer({
    super.key,
    required this.title,
    required this.verification,
    this.onResendVerification,
    this.onViewRejectionMessage,
    this.onResubmitVerifiaction,
    required this.tenant,
    this.onAccept,
    this.onReject,
    this.onTap,
    this.reSubmitInfo,
    required this.onDelete,
    required this.resubmitCount,
    this.onRejectPermanently,
    this.onViewPropertyInfo,
    this.onCallUser,
  });

  final bool tenant;
  final String title;
  final Pending verification;
  final Function()? onResendVerification;
  final Function()? onViewRejectionMessage;
  final Function()? onResubmitVerifiaction;
  final Function()? onAccept;
  final Function()? onReject;
  final Function()? onTap;
  final Function()? onRejectPermanently;
  final Function()? onViewPropertyInfo;
  final List<ResubmitInfo>? reSubmitInfo;
  final VoidCallback? onDelete;
  final int resubmitCount;
  final VoidCallback? onCallUser;

  @override
  ConsumerState<VerifyContainer> createState() => _VerifyContainerState();
}

class _VerifyContainerState extends ConsumerState<VerifyContainer> {
  bool _isButtonDisabled = false;

  List<ResubmitInfo> get sortedList => widget.reSubmitInfo!;

  @override
  void initState() {
    super.initState();
    sortedList.sort((b, a) {
      final dateA = DateTime.parse(a.senderdate ?? DateTime.now().toString());
      final dateB = DateTime.parse(b.senderdate ?? DateTime.now().toString());
      return dateA.compareTo(dateB);
    });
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
    final tenantRatings = ref.watch(pgRatingProvider).tenantRatings;
    final verificationId = widget.verification.verification?.id ?? 0;

    PGRatingModel? rating;
    try {
      rating = tenantRatings.firstWhere(
        (element) =>
            element.propertyId == widget.verification.verification?.propertyId,
      );
    } catch (e) {
      rating = null;
    }

    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.app_primary_color)),
      child: Column(
        children: [
          Card(
            margin: EdgeInsets.zero,
            shadowColor: Colors.white,
            elevation: 0,
            color: Colors.white,
            surfaceTintColor: AppColors.app_primary_color,
            child: InkWell(
              onTap: () {
                if (_isButtonDisabled) return;
                if (mounted)
                  setState(() {
                    _isButtonDisabled = true;
                  });

                widget.onTap!();
                Future.delayed(const Duration(seconds: 2), () {
                  if (mounted)
                    setState(() {
                      _isButtonDisabled = false;
                    });
                });
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () => widget.onViewPropertyInfo!(),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 100,
                          height: 110,
                          child: CachedNetworkImage(
                              imageUrl: widget.verification.verification!
                                      .property!.media.isNotEmpty
                                  ? widget.verification.verification!.property!
                                      .media[0].filePath!
                                  : "",
                              fit: BoxFit.cover,
                              cacheKey: widget.verification.verification!
                                      .property!.media.isNotEmpty
                                  ? widget.verification.verification!.property!
                                      .media[0].filePath!
                                  : "",
                              placeholder: (context, url) => const Center(
                                  child: SizedBox(
                                      height: 28,
                                      width: 28,
                                      child: CircularProgressIndicator())),
                              errorWidget: (context, url, error) {
                                CachedNetworkImage.evictFromCache(url);
                                return const Icon(Icons.error);
                              }),
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${widget.verification.verification!.property!.propertyName}',
                                        style: GoogleFonts.nunito(
                                          fontSize: 14,
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 4),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            color: AppColors.app_primary_color),
                                        color: Colors.white,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          CircleAvatar(
                                            radius: 5,
                                            backgroundColor: getStatusColor(
                                              widget.verification.verification!
                                                  .status!,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${getStatus(widget.verification.verification!.status!)}',
                                            style: GoogleFonts.nunito(
                                              fontSize: 12,
                                              color: const Color(0XFF333333),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                position: PopupMenuPosition.under,
                                padding: EdgeInsets.zero,
                                color: Colors.white,
                                surfaceTintColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                onSelected: (value) async {
                                  if (value == "Delete") {
                                    widget.onDelete?.call();
                                  }
                                },
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: Color(0XFF9291A3),
                                  size: 20,
                                ),
                                itemBuilder: (context) => [
                                  const PopupMenuItem<String>(
                                    value: 'Delete',
                                    height: 32,
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete,
                                            size: 16, color: Colors.black),
                                        SizedBox(width: 6),
                                        Text(
                                          'Delete',
                                          style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.black),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Text(
                            '${widget.verification.verification!.property!.location!.area}, ${widget.verification.verification!.property!.location!.city}',
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              color: const Color(0XFF333333),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (!widget.tenant)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF3EC),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Text(
                                        'Tenant : ',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '${widget.verification.verification!.firstName!}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFF57C00),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                widget.reSubmitInfo != null &&
                                        !widget.tenant &&
                                        widget.reSubmitInfo!.isNotEmpty &&
                                        widget.verification.verification!
                                                .status !=
                                            3 &&
                                        widget.verification.verification!
                                                .status !=
                                            1
                                    ? Expanded(
                                        child: GestureDetector(
                                          onTap: () {
                                            if (widget.reSubmitInfo != null &&
                                                widget.reSubmitInfo!.isNotEmpty)
                                              showModalBottomSheet(
                                                context: context,
                                                backgroundColor: Colors.white,
                                                builder:
                                                    (BuildContext context) {
                                                  return Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 16,
                                                            right: 16,
                                                            top: 16,
                                                            bottom: 25),
                                                    child: SizedBox(
                                                      width:
                                                          MediaQuery.of(context)
                                                              .size
                                                              .width,
                                                      height:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .height *
                                                              0.5,
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .only(
                                                                    bottom: 10),
                                                            child: Text(
                                                              "Query log",
                                                              style: AppTextStyles
                                                                  .userName(),
                                                            ),
                                                          ),
                                                          Expanded(
                                                            child: ListView(
                                                              reverse: true,
                                                              children:
                                                                  sortedList.map(
                                                                      (data) {
                                                                return Column(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .stretch,
                                                                  children: [
                                                                    Align(
                                                                      alignment: widget.tenant
                                                                          ? Alignment
                                                                              .centerLeft
                                                                          : Alignment
                                                                              .centerRight,
                                                                      child:
                                                                          Container(
                                                                        padding: const EdgeInsets
                                                                            .symmetric(
                                                                            horizontal:
                                                                                12,
                                                                            vertical:
                                                                                10),
                                                                        decoration:
                                                                            const BoxDecoration(
                                                                          color:
                                                                              Color(0XFFF8F8F8),
                                                                          borderRadius:
                                                                              BorderRadius.only(
                                                                            topLeft:
                                                                                Radius.circular(15),
                                                                            bottomLeft:
                                                                                Radius.circular(15),
                                                                            topRight:
                                                                                Radius.circular(15),
                                                                          ),
                                                                        ),
                                                                        child:
                                                                            RichText(
                                                                          text:
                                                                              TextSpan(
                                                                            children: [
                                                                              TextSpan(
                                                                                text: "${data.senderName}: ",
                                                                                style: AppTextStyles.heading16,
                                                                              ),
                                                                              TextSpan(
                                                                                text: "${data.rejectReason}",
                                                                                style: AppTextStyles.rejectReasonText,
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    if (data
                                                                        .answer!
                                                                        .isNotEmpty)
                                                                      const SizedBox(
                                                                          height:
                                                                              10),
                                                                    if (data
                                                                        .answer!
                                                                        .isNotEmpty)
                                                                      Align(
                                                                        alignment: widget.tenant
                                                                            ? Alignment.centerRight
                                                                            : Alignment.centerLeft,
                                                                        child:
                                                                            Container(
                                                                          padding: const EdgeInsets
                                                                              .symmetric(
                                                                              horizontal: 12,
                                                                              vertical: 10),
                                                                          decoration:
                                                                              const BoxDecoration(
                                                                            color:
                                                                                Color(0XFFF4FAFF),
                                                                            borderRadius:
                                                                                BorderRadius.only(
                                                                              topLeft: Radius.circular(15),
                                                                              bottomRight: Radius.circular(15),
                                                                              topRight: Radius.circular(15),
                                                                            ),
                                                                          ),
                                                                          child:
                                                                              RichText(
                                                                            text:
                                                                                TextSpan(
                                                                              children: [
                                                                                TextSpan(
                                                                                  text: "${data.receiverName}: ",
                                                                                  style: AppTextStyles.heading16,
                                                                                ),
                                                                                TextSpan(
                                                                                  text: "${data.answer}",
                                                                                  style: AppTextStyles.rejectReasonText,
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    const SizedBox(
                                                                        height:
                                                                            10),
                                                                  ],
                                                                );
                                                              }).toList(),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                },
                                              );
                                          },
                                          child: Container(
                                            margin: const EdgeInsets.only(
                                              left: 4,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 4, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: const Color(0XFFFFF6B1),
                                              // Light red background
                                              borderRadius:
                                                  BorderRadius.circular(5),
                                            ),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Center(
                                                  child: SvgPicture.asset(
                                                    'assets/Vector.svg',
                                                    height: 16,
                                                    color: AppColors
                                                        .app_primary_color,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: 4,
                                                ),
                                                RichText(
                                                  text: const TextSpan(
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      fontSize: 12,
                                                      color: Colors.black,
                                                    ),
                                                    children: [
                                                      TextSpan(
                                                        text: 'View queries',
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          fontSize: 14,
                                                          color:
                                                              Color(0XFFAD8C20),
                                                          decoration:
                                                              TextDecoration
                                                                  .underline,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                                Column(
                                  children: [
                                    _buildVisibilityButton(
                                      visible: widget.verification.verification!
                                              .status ==
                                          1,
                                      onTap: () {
                                        widget.onCallUser!();
                                      },
                                      text: widget.tenant ? 'Call' : 'Call',
                                    ),
                                    const SizedBox(height: 5),
                                  ],
                                ),
                              ],
                            ),
                          if (widget.tenant &&
                              widget.verification.verification!.status! == 1)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Text(
                                      'Owner : ',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${widget.verification.verification!.firstName}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFF57C00),
                                      ),
                                    ),
                                  ],
                                ),
                                _buildVisibilityButton(
                                  visible: widget.tenant &&
                                      widget.verification.verification!
                                              .status ==
                                          1,
                                  onTap: () {
                                    widget.onCallUser!();
                                  },
                                  text: 'Call',
                                ),
                              ],
                            ),
                          if (widget.tenant &&
                              widget.verification.verification!.status == 0 &&
                              (widget.reSubmitInfo == null ||
                                  widget.reSubmitInfo!.isEmpty)) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                InkWell(
                                  onTap: () {
                                    widget.onResendVerification!();
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 6),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      color: AppColors.app_primary_color,
                                    ),
                                    child: Text('Request again',
                                        style: AppTextStyles.buttonWhite16Bold),
                                  ),
                                )
                              ],
                            ),
                          ],
                          if (widget.tenant &&
                              widget.verification.verification!.status == 3)
                            GestureDetector(
                              onTap: () {
                                widget.onViewRejectionMessage!();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 6),
                                decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(10)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "View Rejection",
                                      style: GoogleFonts.nunito(
                                        fontSize: 12.0,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    const Icon(
                                      Icons.info_outline,
                                      color: Colors.white,
                                      size: 15,
                                    )
                                  ],
                                ),
                              ),
                            ),
                          if (widget.reSubmitInfo != null &&
                              widget.tenant &&
                              widget.reSubmitInfo!.isNotEmpty &&
                              widget.verification.verification!.status != 3 &&
                              widget.verification.verification!.status !=
                                  1) ...[
                            GestureDetector(
                              onTap: () {
                                if (widget.reSubmitInfo != null &&
                                    widget.reSubmitInfo!.isNotEmpty)
                                  showModalBottomSheet(
                                    context: context,
                                    backgroundColor: Colors.white,
                                    builder: (BuildContext context) {
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                            left: 16,
                                            right: 16,
                                            top: 16,
                                            bottom: 25),
                                        child: SizedBox(
                                          width:
                                              MediaQuery.of(context).size.width,
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              0.5,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    bottom: 10),
                                                child: Text(
                                                  "Query log",
                                                  style:
                                                      AppTextStyles.userName(),
                                                ),
                                              ),
                                              Expanded(
                                                child: ListView(
                                                  reverse: true,
                                                  children:
                                                      sortedList.map((data) {
                                                    return Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .stretch,
                                                      children: [
                                                        Align(
                                                          alignment: widget
                                                                  .tenant
                                                              ? Alignment
                                                                  .centerLeft
                                                              : Alignment
                                                                  .centerRight,
                                                          child: Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        12,
                                                                    vertical:
                                                                        10),
                                                            decoration:
                                                                const BoxDecoration(
                                                              color: Color(
                                                                  0XFFF8F8F8),
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .only(
                                                                topLeft: Radius
                                                                    .circular(
                                                                        15),
                                                                bottomLeft: Radius
                                                                    .circular(
                                                                        15),
                                                                topRight: Radius
                                                                    .circular(
                                                                        15),
                                                              ),
                                                            ),
                                                            child: RichText(
                                                              text: TextSpan(
                                                                children: [
                                                                  TextSpan(
                                                                    text:
                                                                        "${data.senderName}: ",
                                                                    style: AppTextStyles
                                                                        .heading16,
                                                                  ),
                                                                  TextSpan(
                                                                    text:
                                                                        "${data.rejectReason}",
                                                                    style: AppTextStyles
                                                                        .rejectReasonText,
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        if (data
                                                            .answer!.isNotEmpty)
                                                          const SizedBox(
                                                              height: 10),
                                                        if (data
                                                            .answer!.isNotEmpty)
                                                          Align(
                                                            alignment: widget
                                                                    .tenant
                                                                ? Alignment
                                                                    .centerRight
                                                                : Alignment
                                                                    .centerLeft,
                                                            child: Container(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          12,
                                                                      vertical:
                                                                          10),
                                                              decoration:
                                                                  const BoxDecoration(
                                                                color: Color(
                                                                    0XFFF4FAFF),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .only(
                                                                  topLeft: Radius
                                                                      .circular(
                                                                          15),
                                                                  bottomRight: Radius
                                                                      .circular(
                                                                          15),
                                                                  topRight: Radius
                                                                      .circular(
                                                                          15),
                                                                ),
                                                              ),
                                                              child: RichText(
                                                                text: TextSpan(
                                                                  children: [
                                                                    TextSpan(
                                                                      text:
                                                                          "${data.receiverName}: ",
                                                                      style: AppTextStyles
                                                                          .heading16,
                                                                    ),
                                                                    TextSpan(
                                                                      text:
                                                                          "${data.answer}",
                                                                      style: AppTextStyles
                                                                          .rejectReasonText,
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        const SizedBox(
                                                            height: 10),
                                                      ],
                                                    );
                                                  }).toList(),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0XFFFFF6B1),
                                  // Light red background
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SvgPicture.asset(
                                      'assets/Vector.svg',
                                      height: 16,
                                      color: AppColors.app_primary_color,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: RichText(
                                        text: const TextSpan(
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 12,
                                            color: Colors.black,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: 'View queries',
                                              style: TextStyle(
                                                overflow: TextOverflow.ellipsis,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 14,
                                                color: Color(0XFFAD8C20),
                                                decoration:
                                                    TextDecoration.underline,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ]
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if ((widget.tenant &&
                  widget.verification.verification?.status == 1) ||
              (widget.reSubmitInfo != null &&
                  widget.tenant &&
                  widget.reSubmitInfo!.isNotEmpty &&
                  widget.verification.verification!.status != 3 &&
                  widget.verification.verification!.status != 0))
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Divider(
                color: Colors.grey,
              ),
            ),
          if (widget.tenant && widget.verification.verification?.status == 1)
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12, bottom: 8),
              child: GestureDetector(
                onTap: () {
                  if (rating == null) {
                    Get.to(
                      PgRatingsPage(
                        pgName: widget.verification.verification?.property
                                ?.propertyName ??
                            '',
                        pgAddress:
                            '${widget.verification.verification?.property?.location?.area ?? ''}'
                            '${(widget.verification.verification?.property?.location?.city?.isNotEmpty ?? false) ? ", ${widget.verification.verification?.property?.location?.city}" : ""}',
                        pgImage: widget.verification.verification?.property
                                ?.media.firstOrNull?.filePath ??
                            '',
                        verificationId: verificationId,
                      ),
                      transition: Transition.rightToLeft,
                      duration: const Duration(milliseconds: 500),
                    );
                  }
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(5, (index) {
                        final stars = (rating?.rating ?? 0).toDouble();
                        final fullStars = stars.floor();
                        final hasHalfStar = (stars - fullStars) >= 0.5;

                        if (index < fullStars) {
                          return const Icon(Icons.star,
                              size: 26, color: AppColors.app_primary_color);
                        } else if (index == fullStars && hasHalfStar) {
                          return const Icon(Icons.star_half,
                              size: 26, color: AppColors.app_primary_color);
                        } else {
                          return const Icon(Icons.star_border_outlined,
                              size: 26, color: AppColors.app_primary_color);
                        }
                      }),
                    ),
                    rating == null
                        ? _buildVisibilityButton(
                            visible: true,
                            onTap: () {
                              Get.to(
                                PgRatingsPage(
                                  pgName: widget.verification.verification
                                          ?.property?.propertyName ??
                                      '',
                                  pgAddress:
                                      '${widget.verification.verification?.property?.location?.area ?? ''}'
                                      '${(widget.verification.verification?.property?.location?.city?.isNotEmpty ?? false) ? ", ${widget.verification.verification?.property?.location?.city}" : ""}',
                                  pgImage: widget
                                          .verification
                                          .verification
                                          ?.property
                                          ?.media
                                          .firstOrNull
                                          ?.filePath ??
                                      '',
                                  verificationId: verificationId,
                                ),
                                transition: Transition.rightToLeft,
                                duration: const Duration(milliseconds: 500),
                              );
                            },
                            text: 'Rate this PG ★',
                          )
                        : const Text(
                            "Thanks for rating!",
                            style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                                fontSize: 16),
                          ),
                  ],
                ),
              ),
            ),
          widget.verification.verification!.status == 3
              ? Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Divider(
                        color: Colors.grey,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color:
                              const Color(0XFFFFD7CC), // Light red background
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: Color(0xFFCE4922), // Red background
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: SvgPicture.asset(
                                  'assets/Vector.svg',
                                  height: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      !widget.tenant
                                          ? "You’ve rejected this tenant."
                                          : 'Your profile is rejected by owner',
                                      style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 12,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      if (widget.verification.verification!
                                              .status ==
                                          3) widget.onViewRejectionMessage!();
                                    },
                                    child: Text(
                                      "View Rejection info",
                                      style: GoogleFonts.nunito(
                                        fontSize: 12.0,
                                        color: const Color(0XFFB24224),
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : const SizedBox.shrink(),
          if (widget.tenant && widget.verification.verification?.status == 0)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Divider(
                color: Colors.grey,
              ),
            ),
          if (widget.tenant && widget.verification.verification?.status == 0)
            Padding(
              padding:
                  const EdgeInsets.only(top: 0, left: 8, right: 8, bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: const Color(
                                  0XFFD9DADB), // Light red background
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Icon with circular red background
                                Container(
                                  width: 26,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: Color(0XFF6F6F6F), // Red background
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
                                const SizedBox(width: 8),
                                Flexible(
                                  child: RichText(
                                    text: TextSpan(
                                      style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 10,
                                        color: Colors.black,
                                      ),
                                      children: const [
                                        TextSpan(
                                          text:
                                              'Your profile is currently being reviewed by the owner',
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
                    ),
                  ),
                ],
              ),
            )
          else if (widget.tenant &&
              widget.verification.verification?.status == 2)
            Padding(
              padding:
                  const EdgeInsets.only(top: 5, bottom: 8, right: 8, left: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: MediaQuery.of(context).size.width - 200,
                    child: Text(
                      maxLines: 2,
                      'Respond to the query to get owner’s contact info.',
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                        color: Colors.black,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 3),
                  InkWell(
                    onTap: () {
                      widget.onResubmitVerifiaction!();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: AppColors.primary_color),
                          child: Center(
                            child: Text('Send response',
                                style: AppTextStyles.buttonWhite16Bold),
                          )),
                    ),
                  ),
                ],
              ),
            )
          else if (widget.verification.verification!.status! == 0)
            Padding(
              padding: const EdgeInsets.only(left: 10, right: 10, bottom: 8),
              child: Column(
                children: [
                  const Divider(
                    color: Colors.grey,
                  ),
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
                            width: 100,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                color: AppColors.app_primary_color),
                            child: Center(
                              child: Text('Accept',
                                  style: AppTextStyles.buttonWhite16Bold),
                            ),
                          ),
                        ),
                      ),
                      //SizedBox(width: 8),
                      InkWell(
                          onTap: () {
                            widget.onReject!();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 2),
                            child: Container(
                              width: 100,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: AppColors.app_primary_color,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'Query',
                                  style: GoogleFonts.nunito(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.app_primary_color),
                                ),
                              ),
                            ),
                          )),
                      InkWell(
                          onTap: () {
                            widget.onRejectPermanently!();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 2),
                            child: Container(
                              width: 100,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: AppColors.app_primary_color,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'Reject',
                                  style: GoogleFonts.nunito(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.app_primary_color),
                                ),
                              ),
                            ),
                          )),
                    ],
                  ),
                ],
              ),
            )
        ],
      ),
    );
  }

  Color getStatusColor(int status) {
    switch (status) {
      case 0:
        return Colors.grey;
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

  Widget _buildVisibilityButton({
    required bool visible,
    required VoidCallback? onTap,
    required String text,
    double? width,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Visibility(
        visible: visible,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 0,
            ),
            child: Container(
              width: width,
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                  color: AppColors.app_primary_color,
                  border: Border.all(
                      color: AppColors.app_primary_color, width: 2.0),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.3), blurRadius: 1)
                  ]),
              child: Center(
                child: Row(
                  children: [
                    if (text.contains('Call')) ...[
                      const Icon(
                        Icons.call,
                        color: Colors.white,
                        size: 15,
                      ),
                      const SizedBox(width: 5),
                    ],
                    Text(text,
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        )),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
