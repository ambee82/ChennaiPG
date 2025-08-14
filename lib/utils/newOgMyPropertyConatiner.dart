import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/myPropertyModal.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/timeUtils.dart';
import 'package:who_we/view/subscription/addon_screen.dart';
import 'package:who_we/view/tenant_ratings_screen.dart';
import '../modal/propertyTenantModel.dart';
import '../service/webservice.dart';
import '../view/newAddProp/addPropHome.dart';
import 'updatedToastUtils.dart';

class NewMyPropConatiner extends StatefulWidget {
  final bool isHome;
  final int propertyId;
  final String propertyImage;
  final String propertyName;
  final bool isEnrolled, isPgPaymentCheck;
  final String area;
  final String city;
  final String sqft;
  final int propertyStatus;
  final int draftstep;
  final String propertyType;
  final VoidCallback onDeleteProperty;
  final VoidCallback? onActivateProperty;
  final VoidCallback? onDeactivatePropert;
  final List<ResubmitInfo>? reSubmitInfo;
  final VoidCallback? onResubmit;
  final VoidCallback? onReasonView;
  final String? propertycategory;
  final int selectedTab;
  final String rentAmount;
  final VoidCallback? onViewPropertyInfo;
  final int pgCount, totalPgCount;
  NewMyPropConatiner(
      {super.key,
      required this.isHome,
      required this.propertyId,
      required this.propertyImage,
      required this.propertyName,
      required this.area,
      required this.city,
      required this.sqft,
      required this.draftstep,
      required this.propertyStatus,
      required this.propertyType,
      required this.onDeleteProperty,
      this.onActivateProperty,
      this.onDeactivatePropert,
      this.reSubmitInfo,
      this.onResubmit,
      this.onReasonView,
      required this.isEnrolled,
      this.propertycategory,
      required this.selectedTab,
      required this.rentAmount,
      required this.onViewPropertyInfo,
      required this.pgCount,
      required this.totalPgCount,
      required this.isPgPaymentCheck});

  @override
  State<NewMyPropConatiner> createState() => _NewMyPropConatinerState();
}

class _NewMyPropConatinerState extends State<NewMyPropConatiner> {
  // bool onTap = false;
  // bool toShowBtn = true;
  // bool toShowHistory = true;
  String value = '';
  Color? colorsCode = Colors.white;

  String? buttonValue;

  bool isLoading = false;

  Map<String, dynamic> pGRoomCount = {};

  String planeName = '';

  Future<void> updateValue() async {
    debugPrint("getting property status==>${widget.propertyStatus}");

    switch (widget.propertyStatus) {
      case 1:
        setState(() {
          value = "Draft";
          colorsCode = Colors.grey;
        });
        break;
      case 2:
        setState(() {
          value = "Pending";
          colorsCode = Colors.orange;
          buttonValue = "";
        });
        break;
      case 3:
        setState(() {
          value = "Accepted";
          colorsCode = Colors.green;
          buttonValue = "Go live";
        });
        break;
      case 4:
        setState(() {
          value = "Query";
          colorsCode = Color(0XFFFFD014);
          buttonValue = "Resubmit";
        });
        break;
      case 5:
        setState(() {
          value = "live";
          colorsCode = Colors.green;
          buttonValue = "Stop live";
        });
        break;
      case 6:
        setState(() {
          value = "Enrolled";
          colorsCode = Colors.green;
          //buttonValue = "Stop live";
        });
        break;
      case 7:
        setState(() {
          value = "Rejected";
          colorsCode = Colors.red;
          buttonValue = "Reason";
        });
        break;
      default:
        setState(() {
          value = ""; // Handle other cases if needed
        });
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getSource();
  }

  void getSource() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? pGRoomString = prefs.getString("pGRoomCount");
    planeName = prefs.getString("planName") ?? '';
    if (pGRoomString != null) {
      setState(() {
        pGRoomCount = jsonDecode(pGRoomString);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    updateValue();

    return Container(
      padding: EdgeInsets.only(bottom: 8, top: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Color(0XFFF4F6FF),
      ),
      child: Column(
        children: [
          Card(
            margin: EdgeInsets.zero,
            elevation: 10,
            shadowColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Color(0XFFF4F6FF),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Image Section
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 100,
                      height: 110,
                      decoration: BoxDecoration(),
                      child: CachedNetworkImage(
                        imageUrl: widget.propertyImage,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            CircularProgressIndicator(),
                        errorWidget: (context, url, error) => Image.asset(
                          "assets/bottommenu/noproperty_image.png",
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  // Right content section
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Title and status row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Property name and icon - takes available space
                            SizedBox(
                              width: MediaQuery.of(context).size.width *
                                  0.34, // Give more weight to this section
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      widget.propertyName,
                                      style: GoogleFonts.nunito(
                                        fontSize: 14,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      //maxLines: 1,
                                      overflow: TextOverflow
                                          .fade, // Gentle fade instead of ellipsis
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  // Category icon
                                  _buildCategoryIcon(widget.propertycategory),
                                ],
                              ),
                            ),

                            // Status chip (conditionally shown)
                            if (!widget.isEnrolled || widget.isEnrolled) ...[
                              Container(
                                constraints:
                                    const BoxConstraints(maxWidth: 120),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: AppColors.secondary_color),
                                  color: Colors.white,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircleAvatar(
                                      radius: 5,
                                      backgroundColor: widget.isEnrolled
                                          ? Colors.green
                                          : colorsCode,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      widget.isEnrolled ? 'Enrolled' : value,
                                      style: GoogleFonts.nunito(
                                        fontSize: 12,
                                        color: const Color(0XFF333333),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],

                            // Menu button - fixed size
                            SizedBox(
                              width: 30,
                              child: PopupMenuButton<String>(
                                position: PopupMenuPosition.under,
                                padding: EdgeInsets.zero,
                                surfaceTintColor: Colors.transparent,
                                onSelected: (value) async {
                                  if (value == 'delete') {
                                    widget.onDeleteProperty();
                                  } else if (value == 'edit') {
                                    final prefs =
                                        await SharedPreferences.getInstance();
                                    await prefs.setInt(
                                        'property_id', widget.propertyId);
                                    context
                                        .read<CategoryProvider>()
                                        .updateCategory(
                                            widget.propertycategory!);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => AddPropHome(
                                            draftStep: widget.draftstep + 1),
                                      ),
                                    );
                                  }
                                },
                                itemBuilder: (BuildContext context) => [
                                  PopupMenuItem<String>(
                                    value: 'edit',
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: Row(
                                        children: const [
                                          Icon(Icons.edit_document, size: 18),
                                          SizedBox(width: 5),
                                          Text('Edit')
                                        ],
                                      ),
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                  PopupMenuItem<String>(
                                    value: 'delete',
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: Row(
                                        children: const [
                                          Icon(Icons.delete, size: 18),
                                          SizedBox(width: 5),
                                          Text('Delete')
                                        ],
                                      ),
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                ],
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: Color(0XFF9291A3),
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Location
                        Text(
                          '${widget.area}, ${widget.city}',
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            color: Color(0XFF333333),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (widget.selectedTab == 2) SizedBox(height: 8),
                        if (widget.selectedTab == 2)
                          Row(
                            children: [
                              Text("Room limit : ${widget.totalPgCount}",
                                  style: GoogleFonts.nunito(
                                    fontSize: 14.px,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0XFF705210),
                                  )),
                              SizedBox(
                                width: 5,
                              ),
                              GestureDetector(
                                  onTap: () {
                                    showDeleteConfirmationDialog(
                                      context: context, // Use parent context
                                      title: 'Information',
                                      content:
                                          "Plan limit: ${widget.pgCount} (your current subscription allowance + purchased rooms) ",
                                      content1:
                                          "Total beds: ${widget.totalPgCount} (beds you've added to your property)",
                                      onDelete: () {},
                                    );
                                  },
                                  child: Icon(
                                    Icons.info,
                                    color: AppColors.secondary_color,
                                    size: 20,
                                  )),
                              GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => AddOnScreen(
                                          propertyId: widget.propertyId,
                                          pgCount: widget.pgCount,
                                          isPgPaymentCheck:
                                              widget.isPgPaymentCheck,
                                          pgTotalCount: widget.totalPgCount,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Icon(
                                    Icons.add_circle_outline_outlined,
                                    color: Color(0XFF705210),
                                    size: 20,
                                  ))
                            ],
                          ),
                        if (widget.propertyStatus == 5)
                          const SizedBox(height: 8),
                        if (widget.propertyStatus == 5)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.27,
                                  child: Divider(
                                    color: Color(0XFFD3DBFB),
                                    thickness: 1.5,
                                  )),
                              SizedBox(
                                height: 3,
                              ),
                              const Text(
                                "View Property Info",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.secondary_color,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        if (widget.propertyStatus != 1 &&
                            widget.propertyStatus != 5)
                          SizedBox(height: 6),
                        if (widget.propertyStatus != 1 &&
                            widget.propertyStatus != 5)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.27,
                                  child: Divider(
                                    color: Color(0XFFD3DBFB),
                                    thickness: 1.5,
                                  )),
                              GestureDetector(
                                onTap: () {
                                  widget.onViewPropertyInfo!();
                                },
                                child: Text(
                                  "View Property Info",
                                  style: GoogleFonts.nunito(
                                    fontSize: 12.0,
                                    color: AppColors.secondary_color,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (widget.propertyStatus == 4)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 8.0, top: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 40,
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Color(0XFFFFF6B1), // Light red background
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Icon with circular red background
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: Color(0XFFFFCF32), // Red background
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
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    'Query raised by hovee team',
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 10,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    showModalBottomSheet(
                                      context: context,
                                      backgroundColor: Colors.white,
                                      builder: (BuildContext context) {
                                        return Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: SizedBox(
                                            width: MediaQuery.of(context)
                                                .size
                                                .width,
                                            height: MediaQuery.of(context)
                                                    .size
                                                    .height *
                                                0.5,
                                            child: SingleChildScrollView(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            bottom: 10),
                                                    child: Text(
                                                      "Query log",
                                                      style: AppTextStyles
                                                          .userName(),
                                                    ),
                                                  ),
                                                  Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: widget
                                                        .reSubmitInfo!
                                                        .map((data) {
                                                      return Container(
                                                        width: MediaQuery.of(
                                                                context)
                                                            .size
                                                            .width,
                                                        child: Column(
                                                          children: [
                                                            Align(
                                                              alignment: Alignment
                                                                  .centerRight,
                                                              child: Container(
                                                                padding: EdgeInsets
                                                                    .symmetric(
                                                                        horizontal:
                                                                            12,
                                                                        vertical:
                                                                            10),
                                                                decoration: BoxDecoration(
                                                                    color: AppColors
                                                                        .primary_color
                                                                        .withOpacity(
                                                                            0.5),
                                                                    borderRadius: BorderRadius.only(
                                                                        topLeft:
                                                                            Radius.circular(
                                                                                15),
                                                                        bottomLeft:
                                                                            Radius.circular(
                                                                                15),
                                                                        topRight:
                                                                            Radius.circular(15))),
                                                                child: RichText(
                                                                  text:
                                                                      TextSpan(
                                                                    children: [
                                                                      TextSpan(
                                                                        text:
                                                                            "${data.senderName}: ",
                                                                        style: AppTextStyles
                                                                            .inputForm,
                                                                      ),
                                                                      TextSpan(
                                                                        text:
                                                                            "${data.rejectReason}",
                                                                        style: AppTextStyles
                                                                            .inputForm,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                            // Align(
                                                            //     alignment: Alignment
                                                            //         .centerRight,
                                                            //     child: Text(
                                                            //         "${formatDateTime(data.senderdate!)}",
                                                            //         style: AppTextStyles
                                                            //             .noteGrey14)),
                                                            if (data.answer!
                                                                .isNotEmpty)
                                                              SizedBox(
                                                                  height: 10),
                                                            if (data.answer!
                                                                .isNotEmpty)
                                                              Align(
                                                                alignment: Alignment
                                                                    .centerLeft,
                                                                child:
                                                                    Container(
                                                                  padding: EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          12,
                                                                      vertical:
                                                                          10),
                                                                  decoration: BoxDecoration(
                                                                      color: AppColors
                                                                          .secondary_color
                                                                          .withOpacity(
                                                                              0.5),
                                                                      borderRadius: BorderRadius.only(
                                                                          topLeft: Radius.circular(
                                                                              15),
                                                                          bottomRight: Radius.circular(
                                                                              15),
                                                                          topRight:
                                                                              Radius.circular(15))),
                                                                  child:
                                                                      RichText(
                                                                    text:
                                                                        TextSpan(
                                                                      children: [
                                                                        TextSpan(
                                                                            text:
                                                                                "${data.receiverName}: ",
                                                                            style:
                                                                                AppTextStyles.inputForm),
                                                                        TextSpan(
                                                                            text:
                                                                                "${data.answer}",
                                                                            style:
                                                                                AppTextStyles.inputForm),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            SizedBox(height: 10)
                                                            // if (data.answer!
                                                            //     .isNotEmpty)
                                                            //   Text(
                                                            //       "${formatDateTime(data.receiverdate!)}",
                                                            //       style: AppTextStyles
                                                            //           .noteGrey14),
                                                            // if (data.answer!
                                                            //     .isNotEmpty)
                                                            //   Divider(),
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
                                  },
                                  child: Text(
                                    "View query log",
                                    style: GoogleFonts.nunito(
                                      fontSize: 14.0,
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
                    ),
                  ),
                ],
              ),
            ),

          SizedBox(height: 10),
          widget.propertyStatus == 7
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Color(0XFFFFD7CC), // Light red background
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
                        SizedBox(width: 8),

                        // Main Text + Action Text
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  'Your listing didn’t meet our criteria',
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 10,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  widget.onReasonView!();
                                },
                                child: Text(
                                  "View Rejection info",
                                  style: GoogleFonts.nunito(
                                    fontSize: 12.0,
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
                  ),
                )
              : SizedBox.shrink(),
          widget.propertyStatus == 2
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Color(0XFFD9DADB), // Light red background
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
                            color: Color(0xFF6F6F6F), // Red background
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
                        SizedBox(width: 8),

                        // Main Text + Action Text
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  'Your property is being reviewed by our team. We’ll notify you once it’s approved.',
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 10,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : SizedBox.shrink(),

          //SizedBox(height: 10),
          // Buttons Row
          widget.propertyStatus == 4
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        //color: Colors.amber,
                        width: MediaQuery.of(context).size.width - 200,
                        child: Text(
                          maxLines: 2,
                          'Respond to our query to list your property on the platform.',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500,
                            fontSize: 10,
                            color: Colors.black,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 3),
                      InkWell(
                        onTap: () {
                          widget.onResubmit!();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Container(
                              height: 45,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 5),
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
              : SizedBox.shrink(),
          widget.propertyStatus == 3
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // SizedBox(width: 60),
                        // InkWell(
                        //   onTap: () {
                        //     getPropertyTenantsList(widget.propertyId);
                        //   },
                        //   child: Padding(
                        //     padding: const EdgeInsets.symmetric(horizontal: 4),
                        //     child: Container(
                        //         height: 45,
                        //         padding: EdgeInsets.symmetric(
                        //             horizontal: 16, vertical: 5),
                        //         decoration: BoxDecoration(
                        //             borderRadius: BorderRadius.circular(8),
                        //             border: Border.all(
                        //                 color: AppColors.secondary_color,
                        //                 width: 1.5),
                        //             color: Colors.white),
                        //         child: Center(
                        //           child: Text('Tenant info',
                        //               style: GoogleFonts.nunito(
                        //                 fontSize: 16,
                        //                 color: Color(0XFF0024A5),
                        //                 fontWeight: FontWeight.w700,
                        //               )),
                        //         )),
                        //   ),
                        // ),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Color(0XFFD9DADB), // Light red background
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
                                  color: Color(0xFF6F6F6F), // Red background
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
                              SizedBox(width: 8),

                              // Main Text + Action Text
                              SizedBox(
                                width: MediaQuery.of(context).size.width - 200,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Do you want to make this property visible to tenants?',
                                        style: GoogleFonts.nunito(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 10,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            widget.onActivateProperty!();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Container(
                                height: 45,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 5),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: AppColors.primary_color),
                                child: Center(
                                  child: Text('Go Live',
                                      style: AppTextStyles.buttonWhite16Bold),
                                )),
                          ),
                        ),
                      ]),
                )
              : SizedBox.shrink(),
          widget.propertyStatus == 5
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(width: 60),
                        InkWell(
                          onTap: () {
                            getPropertyTenantsList(widget.propertyId);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Container(
                                height: 45,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 5),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: AppColors.secondary_color,
                                        width: 1.5),
                                    color: Colors.white),
                                child: Center(
                                  child: Text('Tenant info',
                                      style: GoogleFonts.nunito(
                                        fontSize: 16,
                                        color: Color(0XFF0024A5),
                                        fontWeight: FontWeight.w700,
                                      )),
                                )),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            widget.onDeactivatePropert!();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Container(
                                height: 45,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 5),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: AppColors.secondary_color,
                                        width: 1.5),
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.white),
                                child: Center(
                                  child: Text('Stop live',
                                      style: GoogleFonts.nunito(
                                        fontSize: 16,
                                        color: Color(0XFF0024A5),
                                        fontWeight: FontWeight.w700,
                                      )),
                                )),
                          ),
                        ),
                      ]),
                )
              : SizedBox.shrink(),
          widget.propertyStatus == 6
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(width: 60),
                        InkWell(
                          onTap: () {
                            getPropertyTenantsList(widget.propertyId);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Container(
                                height: 45,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 5),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: AppColors.secondary_color,
                                        width: 1.5),
                                    color: Colors.white),
                                child: Center(
                                  child: Text('Tenant info',
                                      style: GoogleFonts.nunito(
                                        fontSize: 16,
                                        color: Color(0XFF0024A5),
                                        fontWeight: FontWeight.w700,
                                      )),
                                )),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            widget.onActivateProperty!();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Container(
                                height: 45,
                                padding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 5),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: AppColors.primary_color),
                                child: Center(
                                  child: Text('Go Live',
                                      style: AppTextStyles.buttonWhite16Bold),
                                )),
                          ),
                        ),
                      ]),
                )
              : SizedBox.shrink()
        ],
      ),
    );

    // Stack(children: [
    //   Card(
    //     elevation: 20,
    //     shadowColor: Colors.black,
    //     surfaceTintColor: Colors.white,
    //     child: Container(
    //       decoration: BoxDecoration(
    //         // border: Border.all(color: Colors.black.withOpacity(.4)),
    //         borderRadius: BorderRadius.circular(12),
    //       ),
    //       child: Column(
    //         children: [
    //           ClipRRect(
    //             borderRadius: BorderRadius.circular(8),
    //             child: Stack(children: [
    //               Container(
    //                 height: 150,
    //                 width: MediaQuery.of(context).size.width,
    //                 child: CachedNetworkImage(
    //                   imageUrl: widget.propertyImage,
    //                   fit: BoxFit.cover,
    //                   placeholder: (context, url) =>
    //                       CircularProgressIndicator(),
    //                   errorWidget: (context, url, error) => Image.asset(
    //                     "assets/bottommenu/noproperty_image.png",
    //                     fit: BoxFit.fill,
    //                   ),
    //                 ),
    //               ),
    //               //  if (!widget.isEnrolled)
    //               Positioned(
    //                 left: 10,
    //                 top: 10,
    //                 child: Container(
    //                   padding:
    //                       EdgeInsets.symmetric(horizontal: 15, vertical: 8),
    //                   decoration: BoxDecoration(
    //                     borderRadius: BorderRadius.circular(8),
    //                     color: widget.propertyStatus == 1
    //                         ? Colors.grey.withOpacity(0.2)
    //                         : Colors.white.withOpacity(0.7),
    //                   ),
    //                   child: InkWell(
    //                     onTap: () {},
    //                     child: Row(
    //                       children: [
    //                         CircleAvatar(
    //                           backgroundColor: colorsCode,
    //                           radius: 5,
    //                         ),
    //                         SizedBox(
    //                           width: 5,
    //                         ),
    //                         Text(
    //                           value,
    //                           style:AppTextStyles.inputForm,
    //                         )
    //                       ],
    //                     ),
    //                   ),
    //                 ),
    //               ),
    //               if (widget.isEnrolled)
    //                 Positioned(
    //                     left: 10,
    //                     top: 10,
    //                     child: Container(
    //                       padding:
    //                           EdgeInsets.symmetric(horizontal: 15, vertical: 8),
    //                       decoration: BoxDecoration(
    //                           borderRadius: BorderRadius.circular(8),
    //                           color: Colors.white.withOpacity(0.7)),
    //                       child: InkWell(
    //                         onTap: () {},
    //                         child: Row(
    //                           children: [
    //                             CircleAvatar(
    //                               backgroundColor: Colors.green,
    //                               radius: 5,
    //                             ),
    //                             SizedBox(
    //                               width: 5,
    //                             ),
    //                             Text(
    //                               "Enrolled",
    //                              style:AppTextStyles.inputForm,
    //                             ),
    //                           ],
    //                         ),
    //                       ),
    //                     )),
    //               // if (widget.propertyStatus == 0 ||
    //               //     widget.propertyStatus == 1 ||
    //               //     widget.propertyStatus == 3)
    //               Positioned(
    //                   right: 10,
    //                   top: 10,
    //                   child: PopupMenuButton<String>(
    //                     position: PopupMenuPosition.under,
    //                     padding: EdgeInsets.all(0),
    //                     surfaceTintColor: Colors.white,
    //                     onSelected: (value) async {
    //                       if (value == 'delete') {
    //                         // Implement the delete functionality here
    //                         widget.onDeleteProperty();
    //                       } else if (value == 'edit') {
    //                         // Implement the edit functionality here
    //                         SharedPreferences prefs =
    //                             await SharedPreferences.getInstance();
    //                         await prefs.setInt(
    //                             'property_id', widget.propertyId);
    //                         context
    //                             .read<CategoryProvider>()
    //                             .updateCategory(widget.propertycategory!);
    //                         Navigator.push(
    //                           context,
    //                           MaterialPageRoute(
    //                             builder: (context) => AddPropHome(
    //                               draftStep: widget.draftstep + 1,
    //                             ),
    //                           ),
    //                         );
    //                       } else if (value == 'tenants') {
    //                         getPropertyTenantsList(widget.propertyId);
    //                       } else if (value == 'query') {
    //                         showModalBottomSheet(
    //                           context: context,
    //                           backgroundColor: Colors.white,
    //                           builder: (BuildContext context) {
    //                             return Padding(
    //                               padding: const EdgeInsets.all(16.0),
    //                               child: SizedBox(
    //                                 width: MediaQuery.of(context).size.width,
    //                                 height: MediaQuery.of(context).size.height *
    //                                     0.5,
    //                                 child: SingleChildScrollView(
    //                                   child: Column(
    //                                     mainAxisSize: MainAxisSize.min,
    //                                     crossAxisAlignment:
    //                                         CrossAxisAlignment.start,
    //                                     children: [
    //                                       Padding(
    //                                         padding: const EdgeInsets.only(
    //                                             bottom: 10),
    //                                         child: Text(
    //                                           "Query log",
    //                                           style:AppTextStyles.userName(),
    //                                         ),
    //                                       ),
    //                                       Column(
    //                                         mainAxisSize: MainAxisSize.min,
    //                                         children: widget.reSubmitInfo!
    //                                             .map((data) {
    //                                           return Container(
    //                                             width: MediaQuery.of(context)
    //                                                 .size
    //                                                 .width,
    //                                             child: Column(
    //                                               children: [
    //                                                 Align(
    //                                                   alignment:
    //                                                       Alignment.centerRight,
    //                                                   child: Container(
    //                                                     padding: EdgeInsets
    //                                                         .symmetric(
    //                                                             horizontal: 12,
    //                                                             vertical: 10),
    //                                                     decoration: BoxDecoration(
    //                                                         color: AppColors
    //                                                             .primary_color
    //                                                             .withOpacity(
    //                                                                 0.5),
    //                                                         borderRadius: BorderRadius.only(
    //                                                             topLeft: Radius
    //                                                                 .circular(
    //                                                                     15),
    //                                                             bottomLeft: Radius
    //                                                                 .circular(
    //                                                                     15),
    //                                                             topRight: Radius
    //                                                                 .circular(
    //                                                                     15))),
    //                                                     child: RichText(
    //                                                       text: TextSpan(
    //                                                         children: [
    //                                                           TextSpan(
    //                                                             text:
    //                                                                 "${data.senderName}: ",
    //                                                              style:AppTextStyles.inputForm,
    //                                                           ),
    //                                                           TextSpan(
    //                                                             text:
    //                                                                 "${data.rejectReason}",
    //                                                              style:AppTextStyles.inputForm,
    //                                                           ),
    //                                                         ],
    //                                                       ),
    //                                                     ),
    //                                                   ),
    //                                                 ),
    //                                                 Align(
    //                                                     alignment: Alignment
    //                                                         .centerRight,
    //                                                     child: Text(
    //                                                         "${formatDateTime(data.senderdate!)}",
    //                                                         style: AppTextStyles.noteGrey14)),
    //                                                 if (data.answer!.isNotEmpty)
    //                                                   SizedBox(height: 10),
    //                                                 if (data.answer!.isNotEmpty)
    //                                                   Align(
    //                                                     alignment: Alignment
    //                                                         .centerLeft,
    //                                                     child: Container(
    //                                                       padding: EdgeInsets
    //                                                           .symmetric(
    //                                                               horizontal:
    //                                                                   12,
    //                                                               vertical: 10),
    //                                                       decoration: BoxDecoration(
    //                                                           color: AppColors
    //                                                               .secondary_color
    //                                                               .withOpacity(
    //                                                                   0.5),
    //                                                           borderRadius: BorderRadius.only(
    //                                                               topLeft: Radius
    //                                                                   .circular(
    //                                                                       15),
    //                                                               bottomRight: Radius
    //                                                                   .circular(
    //                                                                       15),
    //                                                               topRight: Radius
    //                                                                   .circular(
    //                                                                       15))),
    //                                                       child: RichText(
    //                                                         text: TextSpan(
    //                                                           children: [
    //                                                             TextSpan(
    //                                                               text:
    //                                                                   "${data.receiverName}: ",
    //                                                               style:
    //                                                                   AppTextStyles.inputForm
    //                                                             ),
    //                                                             TextSpan(
    //                                                               text:
    //                                                                   "${data.answer}",
    //                                                                style:
    //                                                                   AppTextStyles.inputForm
    //                                                             ),
    //                                                           ],
    //                                                         ),
    //                                                       ),
    //                                                     ),
    //                                                   ),
    //                                                 if (data.answer!.isNotEmpty)
    //                                                   Text(
    //                                                       "${formatDateTime(data.receiverdate!)}",
    //                                                        style:
    //                                                                   AppTextStyles.noteGrey14),
    //                                                 if (data.answer!.isNotEmpty)
    //                                                   Divider(),
    //                                               ],
    //                                             ),
    //                                           );
    //                                         }).toList(),
    //                                       ),
    //                                     ],
    //                                   ),
    //                                 ),
    //                               ),
    //                             );
    //                           },
    //                         );
    //                       }
    //                     },
    //                     itemBuilder: (BuildContext context) {
    //                       if (widget.propertyStatus == 1 &&
    //                           widget.draftstep < 5) {
    //                         return [
    //                           if (widget.propertyStatus > 2)
    //                             PopupMenuItem<String>(
    //                               value: 'tenants',
    //                               child: Container(
    //                                 padding: EdgeInsets.only(left: 8),
    //                                 child: Row(
    //                                   mainAxisAlignment:
    //                                       MainAxisAlignment.start,
    //                                   mainAxisSize: MainAxisSize.min,
    //                                   children: [
    //                                     Icon(Icons.remove_red_eye),
    //                                     SizedBox(
    //                                       width: 5,
    //                                     ),
    //                                     Text('View tenants')
    //                                   ],
    //                                 ),
    //                               ),
    //                               padding: EdgeInsets.all(0),
    //                             ),
    //                           PopupMenuItem<String>(
    //                             value: 'edit',
    //                             child: Container(
    //                               padding: EdgeInsets.only(left: 8),
    //                               child: Row(
    //                                 mainAxisAlignment: MainAxisAlignment.start,
    //                                 mainAxisSize: MainAxisSize.min,
    //                                 children: [
    //                                   Icon(Icons.edit_document),
    //                                   SizedBox(
    //                                     width: 5,
    //                                   ),
    //                                   Text('Edit')
    //                                 ],
    //                               ),
    //                             ),
    //                             padding: EdgeInsets.all(0),
    //                           ),
    //                           PopupMenuItem<String>(
    //                             value: 'delete',
    //                             child: Container(
    //                               padding: EdgeInsets.only(left: 8),
    //                               child: Row(
    //                                 mainAxisAlignment: MainAxisAlignment.start,
    //                                 mainAxisSize: MainAxisSize.min,
    //                                 children: [
    //                                   Icon(Icons.delete),
    //                                   SizedBox(
    //                                     width: 5,
    //                                   ),
    //                                   Text('Delete')
    //                                 ],
    //                               ),
    //                             ),
    //                             padding: EdgeInsets.all(0),
    //                           ),
    //                         ];
    //                       } else {
    //                         // Otherwise, show both delete and edit options
    //                         return [
    //                           if (widget.propertyStatus > 2)
    //                             PopupMenuItem<String>(
    //                               value: 'tenants',
    //                               child: Container(
    //                                 padding: EdgeInsets.only(left: 8),
    //                                 child: Row(
    //                                   mainAxisAlignment:
    //                                       MainAxisAlignment.start,
    //                                   mainAxisSize: MainAxisSize.min,
    //                                   children: [
    //                                     Icon(Icons.remove_red_eye),
    //                                     SizedBox(
    //                                       width: 5,
    //                                     ),
    //                                     Text('View tenants')
    //                                   ],
    //                                 ),
    //                               ),
    //                               padding: EdgeInsets.all(0),
    //                             ),
    //                           if (widget.reSubmitInfo != null &&
    //                               widget.reSubmitInfo!.isNotEmpty)
    //                             PopupMenuItem<String>(
    //                               value: 'query',
    //                               child: Container(
    //                                 padding: EdgeInsets.only(left: 8),
    //                                 child: Row(
    //                                   mainAxisAlignment:
    //                                       MainAxisAlignment.start,
    //                                   mainAxisSize: MainAxisSize.min,
    //                                   children: [
    //                                     Icon(Icons.delete),
    //                                     SizedBox(
    //                                       width: 5,
    //                                     ),
    //                                     Text('Query log')
    //                                   ],
    //                                 ),
    //                               ),
    //                               padding: EdgeInsets.all(0),
    //                             ),
    //                           PopupMenuItem<String>(
    //                             value: 'delete',
    //                             child: Container(
    //                               padding: EdgeInsets.only(left: 8),
    //                               child: Row(
    //                                 mainAxisAlignment: MainAxisAlignment.start,
    //                                 mainAxisSize: MainAxisSize.min,
    //                                 children: [
    //                                   Icon(Icons.delete),
    //                                   SizedBox(
    //                                     width: 5,
    //                                   ),
    //                                   Text('Delete')
    //                                 ],
    //                               ),
    //                             ),
    //                             padding: EdgeInsets.all(0),
    //                           ),
    //                         ];
    //                       }
    //                     },
    //                     child: Container(
    //                       padding:
    //                           EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    //                       decoration: BoxDecoration(
    //                         borderRadius: BorderRadius.circular(8),
    //                         color: Colors.white.withOpacity(0.7),
    //                       ),
    //                       child: Icon(Icons.more_vert, color: Colors.black),
    //                     ),
    //                   )),
    //             ]),
    //           ),
    //           Padding(
    //             padding: const EdgeInsets.symmetric(horizontal: 8),
    //             child: Row(
    //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //               crossAxisAlignment: CrossAxisAlignment.start,
    //               children: [
    //                 Column(
    //                   crossAxisAlignment: CrossAxisAlignment.start,
    //                   mainAxisAlignment: MainAxisAlignment.start,
    //                   children: [
    //                     SizedBox(
    //                       width: MediaQuery.of(context).size.width * 0.6,
    //                       child: Text(
    //                         '${widget.propertyName}',
    //                         overflow: TextOverflow.ellipsis,
    //                         style: AppTextStyles.properptyName,
    //                       ),
    //                     ),
    //                     SizedBox(
    //                       width: MediaQuery.of(context).size.width * 0.5,
    //                       child: RichText(
    //                         overflow: TextOverflow.ellipsis,
    //                         text: TextSpan(
    //                           style: AppTextStyles.heading14BlackMedium,
    //                           children: [
    //                             if (widget.selectedTab == 2) ...[
    //                               TextSpan(
    //                                 text: 'Room type: ',
    //                                 style: TextStyle(
    //                                     fontWeight: FontWeight.bold,
    //                                     color: Colors
    //                                         .black), // Make this part bold
    //                               ),
    //                             ],
    //                             TextSpan(
    //                               text: widget.propertyType,
    //                             ),
    //                           ],
    //                         ),
    //                       ),
    //                     ),
    //                   ],
    //                 ),
    //                 Expanded(
    //                   child: Column(
    //                     children: [
    //                       Text(
    //                         '${widget.sqft} ',
    //                         overflow: TextOverflow.ellipsis,
    //                         style: AppTextStyles.propertySize,
    //                       ),
    //                       Padding(
    //                         padding:
    //                             const EdgeInsets.symmetric(horizontal: 0.0),
    //                         child: widget.selectedTab == 2
    //                             ? SizedBox.shrink()
    //                             :
    //                              RichText(
    //                 text: TextSpan(
    //                   children: [
    //                       TextSpan(
    //                           text: "₹${widget.rentAmount}",
    //                           style: AppTextStyles.rentAmount),
    //                     TextSpan(
    //                         text: '/ month', style: AppTextStyles.perMonth),
    //                   ],
    //                 ),
    //               ),
    //                       )
    //                     ],
    //                   ),
    //                 )
    //               ],
    //             ),
    //           ),
    //           Row(
    //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //             children: [
    //               Column(
    //                 crossAxisAlignment: CrossAxisAlignment.start,
    //                 children: [
    //                   Padding(
    //                     padding: const EdgeInsets.symmetric(horizontal: 10.0),
    //                     child: Text(
    //                       '${widget.area}, ${widget.city}',
    //                       style: AppTextStyles.propertyAddress,
    //                     ),
    //                   ),
    //                   SizedBox(
    //                     height: 10,
    //                   )
    //                 ],
    //               ),
    //               if (widget.propertyStatus != 0)
    //                 InkWell(
    //                   onTap: () {
    //                     if (widget.propertyStatus == 3) {
    //                       widget.onActivateProperty!();
    //                     } else if (widget.propertyStatus == 5) {
    //                       widget.onDeactivatePropert!();
    //                     } else if (widget.propertyStatus == 4) {
    //                       widget.onResubmit!();
    //                     } else if (widget.propertyStatus == 7) {
    //                       widget.onReasonView!();
    //                     }
    //                   },
    //                   child: buttonValue != null && buttonValue!.isNotEmpty
    //                       ? Container(
    //                           margin: EdgeInsets.only(left: 30, top: 10),
    //                           padding: EdgeInsets.symmetric(
    //                               horizontal: 20, vertical: 5),
    //                           decoration: BoxDecoration(
    //                               borderRadius: BorderRadius.only(
    //                                   bottomRight: Radius.circular(12)),
    //                               color: AppColors.primary_color),
    //                           child: Text(
    //                             "${buttonValue}",
    //                             style: GoogleFonts.nunito(
    //                                 fontSize: 16,
    //                                 color: Colors.white,
    //                                 fontWeight: FontWeight.w700),
    //                           ),
    //                         )
    //                       : SizedBox(),
    //                 ),
    //             ],
    //           ),
    //         ],
    //       ),
    //     ),
    //   ),
    // ]);
  }

  Future<void> getPropertyTenantsList(int prop_id) async {
    //showListOfTenantsBottomSheet([]);

    setState(() {
      isLoading = true;
    });
    await WebService.getPropertyTenantsList(prop_id).then((value) {
      // print("getting valuedbihsbihb $navigatevalue");
      //setState(() {
      PropertyTenantsListModel propertyTenantsListModel = value;
      isLoading = false;

      // print("qqqqqqqqqqqq commercialFilterIndex ${commercialFilterIndex}");

      if (propertyTenantsListModel.details.length > 0)
        showListOfTenantsBottomSheet(propertyTenantsListModel.details);
      else
        SnackBarUtils.showErrorSnackBar(context, 'No tenants at this time');
      //});
    });
  }

  void showListOfTenantsBottomSheet(List<PropertyTenantModel> list) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          color: Colors.white,
          height: MediaQuery.of(context).size.height * 0.5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: 8,
              ),
              Container(
                height: 6,
                width: 30,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(
                height: 6,
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 10.0),
                child: Text(
                  'Tenants',
                  style: GoogleFonts.nunito(
                      fontSize: 18,
                      color: Colors.black.withOpacity(0.75),
                      fontWeight: FontWeight.w500),
                ),
              ),
              Expanded(
                child: ListView(
                  children: List.generate(
                    list.length,
                    (index) => GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TenantRatingsScreen(
                              isHome: widget.isHome,
                              tenant_id: list[index].tenantId!,
                              property_id: list[index].propertyId!,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        margin:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: double.infinity,
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CachedNetworkImage(
                                          fit: BoxFit.cover,
                                          width: 30,
                                          height: 30,
                                          imageUrl: list[index].profileImage!,
                                          errorWidget: (context, url, error) =>
                                              CircleAvatar(
                                                  radius: 25,
                                                  //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                                                  backgroundImage: AssetImage(
                                                          'assets/guest_profile.png')
                                                      as ImageProvider),
                                        ),
                                        // CircleAvatar(
                                        //   radius:
                                        //       15, // Adjust the radius as needed

                                        //   backgroundImage:
                                        //       CachedNetworkImageProvider(
                                        //     list[index].profileImage!,
                                        //     /*https://images.ctfassets.net/h6goo9gw1hh6/2sNZtFAWOdP1lmQ33VwRN3/24e953b920a9cd0ff2e1d587742a2472/1-intro-photo-final.jpg?w=1200&h=992&fl=progressive&q=70&fm=jpg"*/
                                        //   ),
                                        //   backgroundColor: AppColors
                                        //       .secondary_color
                                        //       .withOpacity(0.3),
                                        //   child: Icon(Icons.person),
                                        //   // child:
                                        //   //     Icon(Icons.error), // Optional: Background color if image fails to load
                                        // ),
                                        SizedBox(
                                          width: 12,
                                        ),
                                        Expanded(
                                            child: Container(
                                          child: Text(
                                            '${list[index].firstName} ${list[index].lastName}',

                                            //'aaaaaaaaaaaaaa',
                                            style: GoogleFonts.nunito(
                                                fontSize: 15,
                                                color: Colors.black
                                                    .withOpacity(0.85),
                                                fontWeight: FontWeight.w500),
                                          ),
                                        ))
                                      ],
                                    ),
                                    Text(
                                      'Rent Duration: ${DateFormat("dd MMM yyyy").format(DateTime.parse(list[index].startDate! /*"2024-07-25"*/))} - ${DateFormat("dd MMM yyyy").format(DateTime.parse(list[index].endDate! /*"2024-07-31"*/))}',
                                      style: GoogleFonts.nunito(
                                          fontSize: 12,
                                          color: Colors.black.withOpacity(0.85),
                                          fontWeight: FontWeight.w500),
                                    ),
                                    //      CircleAvatar(
                                    //   backgroundColor: Colors.grey[40],
                                    //   // foregroundColor:Colors.white ,

                                    //   radius: 50,
                                    //   backgroundImage: _ profileImage.isNotEmpty
                                    //           ? CachedNetworkImageProvider(profileImage)
                                    //           : null,
                                    //   child: (_image == null && profileImage.isEmpty)
                                    //       ? Icon(Icons.person)
                                    //       : null,
                                    // ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 8,
                            ),
                            Container(
                              height: double.infinity,
                              child: Center(
                                child: Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.black.withOpacity(0.7),
                                ),
                              ),
                            ),
                          ],
                          // child: Center(
                          //   child: Text(
                          //     // 'Item index ${list[index].firstName}',
                          //     'Item index',
                          //     style: TextStyle(color: Colors.white, fontSize: 18),
                          //   ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryIcon(String? category) {
    switch (category) {
      case 'Home':
        return SvgPicture.asset(
          'assets/home.svg',
          height: 20,
          width: 20,
        );
      case 'Commercial':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.secondary_color),
          ),
          child: SvgPicture.asset(
            'assets/Commercial_Icon_before_selection.svg',
            height: 20,
            width: 20,
          ),
        );
      default:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.secondary_color),
          ),
          child: SvgPicture.asset(
            'assets/PG_Icon_before_selection.svg',
            height: 20,
            width: 20,
          ),
        );
    }
  }

  static Future<void> showDeleteConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
    content1,
    required VoidCallback onDelete,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return 
        AlertDialog(
          title: Text(title),
          content: Column(
              mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                content,
                style: GoogleFonts.nunito(color: Colors.black),
              ),
              Text(
                content1,
                style: GoogleFonts.nunito(color: Colors.black),
              ),
            ],
          ),
          actionsPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // "Later" button
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    height: 50,
                    width: 90,
                    decoration: BoxDecoration(
                      color: AppColors.secondary_color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        'Okay',
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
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
}
