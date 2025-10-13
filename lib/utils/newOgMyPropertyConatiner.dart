import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/myPropertyModal.dart';
import 'package:who_we/utils/app_theme.dart';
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
          colorsCode = const Color(0XFFFFD014);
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
      padding: const EdgeInsets.only(bottom: 8, top: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.app_primary_color),
      ),
      child: Column(
        children: [
          Card(
            margin: EdgeInsets.zero,
            shadowColor: Colors.white,
            elevation: 0,
            color: Colors.white,
            surfaceTintColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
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
                      decoration: const BoxDecoration(),
                      child: CachedNetworkImage(
                        imageUrl: widget.propertyImage,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const Center(
                            child: SizedBox(
                                height: 25,
                                width: 25,
                                child: CircularProgressIndicator(
                                  color: AppColors.app_primary_color,
                                  strokeWidth: 3,
                                ))),
                        errorWidget: (context, url, error) => Image.asset(
                          "assets/bottommenu/noproperty_image.png",
                          fit: BoxFit.fill,
                        ),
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
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.34,
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      widget.propertyName,
                                      style: GoogleFonts.nunito(
                                        fontSize: 16,
                                        color: Colors.black,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      //maxLines: 1,
                                      overflow: TextOverflow
                                          .fade, // Gentle fade instead of ellipsis
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              position: PopupMenuPosition.under,
                              padding: EdgeInsets.zero,
                              color: Colors.white,
                              surfaceTintColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    8), // optional rounded look
                              ),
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
                                      .updateCategory(widget.propertycategory!);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AddPropHome(
                                        draftStep: widget.draftstep + 1,
                                        isresubmit: true,
                                        propertyId: widget.propertyId,
                                      ),
                                    ),
                                  );
                                }
                              },
                              itemBuilder: (BuildContext context) => [
                                if (widget.propertyStatus != 5)
                                  const PopupMenuItem<String>(
                                    value: 'edit',
                                    height: 40,
                                    child: Padding(
                                      padding: EdgeInsets.only(left: 8),
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit_document,
                                              size: 18, color: Colors.black),
                                          SizedBox(width: 5),
                                          Text(
                                            'Edit',
                                            style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.black),
                                          )
                                        ],
                                      ),
                                    ),
                                    padding: EdgeInsets.zero,
                                  ),
                                const PopupMenuItem<String>(
                                  value: 'delete',
                                  height: 40,
                                  child: Padding(
                                    padding: EdgeInsets.only(left: 8),
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete,
                                            size: 18, color: Colors.black),
                                        SizedBox(width: 5),
                                        Text(
                                          'Delete',
                                          style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.black),
                                        )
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
                          ],
                        ),
                        Text(
                          '${widget.area}, ${widget.city}',
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            color: const Color(0XFF333333),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Status : ',
                                  style: TextStyle(fontSize: 14),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  value == 'Accepted' ? 'In active' : 'Live',
                                  style: GoogleFonts.nunito(
                                    fontSize: 16,
                                    color: value == 'Accepted'
                                        ? Colors.red
                                        : Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            if (widget.propertyStatus == 5)
                              InkWell(
                                onTap: () {
                                  widget.onDeactivatePropert!();
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 5),
                                      decoration: BoxDecoration(
                                          border: Border.all(
                                              color:
                                                  AppColors.app_primary_color,
                                              width: 1.5),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          color: Colors.white),
                                      child: Center(
                                        child: Text('Stop live',
                                            style: GoogleFonts.nunito(
                                              fontSize: 16,
                                              color:
                                                  AppColors.app_primary_color,
                                              fontWeight: FontWeight.w700,
                                            )),
                                      )),
                                ),
                              )
                            else
                              InkWell(
                                onTap: () {
                                  widget.onActivateProperty!();
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 5),
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          color: AppColors.app_primary_color),
                                      child: Center(
                                        child: Text('Go Live',
                                            style: AppTextStyles
                                                .buttonWhite16Bold),
                                      )),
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
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0XFFFFF6B1), // Light red background
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Icon with circular red background
                          Container(
                            width: 26,
                            height: 26,
                            decoration: const BoxDecoration(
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
                          const SizedBox(width: 8),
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
                                                                padding: const EdgeInsets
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
                                                                    borderRadius: const BorderRadius
                                                                        .only(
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
                                                              const SizedBox(
                                                                  height: 10),
                                                            if (data.answer!
                                                                .isNotEmpty)
                                                              Align(
                                                                alignment: Alignment
                                                                    .centerLeft,
                                                                child:
                                                                    Container(
                                                                  padding: const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          12,
                                                                      vertical:
                                                                          10),
                                                                  decoration: BoxDecoration(
                                                                      color: AppColors
                                                                          .secondary_color
                                                                          .withOpacity(
                                                                              0.5),
                                                                      borderRadius: const BorderRadius
                                                                          .only(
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
                                                            const SizedBox(
                                                                height: 10)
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
              ),
            ),
          widget.propertyStatus == 7
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0XFFFFD7CC), // Light red background
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Icon with circular red background
                        Container(
                          width: 26,
                          height: 26,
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
                )
              : const SizedBox.shrink(),
          widget.propertyStatus == 2
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0XFFD9DADB), // Light red background
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Icon with circular red background
                        Container(
                          width: 26,
                          height: 26,
                          decoration: const BoxDecoration(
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
                        const SizedBox(width: 8),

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
              : const SizedBox.shrink(),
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
                      const SizedBox(width: 3),
                      InkWell(
                        onTap: () {
                          widget.onResubmit!();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Container(
                              height: 45,
                              padding: const EdgeInsets.symmetric(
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
              : const SizedBox.shrink(),
          widget.propertyStatus == 6
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(width: 60),
                        InkWell(
                          onTap: () {
                            getPropertyTenantsList(widget.propertyId);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Container(
                                height: 45,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 5),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: AppColors.app_primary_color,
                                        width: 1.5),
                                    color: Colors.white),
                                child: Center(
                                  child: Text('Tenant info',
                                      style: GoogleFonts.nunito(
                                        fontSize: 16,
                                        color: AppColors.app_primary_color,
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
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 5),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: AppColors.app_primary_color),
                                child: Center(
                                  child: Text('Go Live',
                                      style: AppTextStyles.buttonWhite16Bold),
                                )),
                          ),
                        ),
                      ]),
                )
              : const SizedBox.shrink()
        ],
      ),
    );
  }

  Future<void> getPropertyTenantsList(int prop_id) async {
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
              const SizedBox(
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
              const SizedBox(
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
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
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
                                              const CircleAvatar(
                                                  radius: 25,
                                                  //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                                                  backgroundImage: AssetImage(
                                                          'assets/no_profile.jpg')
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
                                        const SizedBox(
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
                            const SizedBox(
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
        return AlertDialog(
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
