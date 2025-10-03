import 'dart:convert' show jsonDecode;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart' show GoogleFonts;
import 'package:intl/intl.dart' show DateFormat;
import 'package:logger/logger.dart' show Logger;
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/addonModal.dart';
import 'package:who_we/modal/otpModal.dart' show UserData;
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/dialogUtils.dart' show modals;
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/utils/webviewUtils.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/subscription/paymentList.dart';
import 'package:who_we/viewmodal/property_view_modal.dart';
import 'package:who_we/widgets/customLoader.dart';

class AddOnScreen extends StatefulWidget {
  final int propertyId, pgCount, pgTotalCount;
  final bool isPgPaymentCheck;
  const AddOnScreen(
      {super.key,
      required this.propertyId,
      required this.pgCount,
      required this.isPgPaymentCheck,
      required this.pgTotalCount});

  @override
  State<AddOnScreen> createState() => _AddOnScreenState();
}

class _AddOnScreenState extends State<AddOnScreen> {
  late Razorpay _razorpay;
  bool _isLoading = false;

  UserCurrentActivePlan? userCurrentActivePlan;
  AddOnBox? addOnBox;
  List<AddOnHistory> addOnHistory = [];

  int _verificationLimit = 0;
  int _addPropertyLimit = 0;
  bool isOwner = false;
  int _totalPrice = 0;
  int _getpostpropertyTotalPrice = 0;
  int _getAddVerificationTotalPrice = 0;
  bool isPurchaseLoading = false;
  UserData? userDetails;
  final ScrollController _scrollController = ScrollController();
  int _verificationOwnerLimit = 0;
  bool isViewHistory = false;
  bool isViewAddon = false;
  String helpsupport = "https://hoveerent.com/help-and-support";

  bool isLoading = false;

  String propertyName = '';
  List<String> selectedRoomCategories = [];

  Map<String, int> _categoryCounts = {};

  int _totalCategoryCount = 0;
  int count = 0;
  @override
  void initState() {
    super.initState();
    fetchFAQCategories();

    _getAddons();

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    if (widget.propertyId != 0) {
      getResubmitProperty(widget.propertyId);
    }
  }

  Future<void> getResubmitProperty(int propId) async {
    setState(() {
      isLoading = true;
    });

    try {
      await Provider.of<PropertyProvider>(context, listen: false)
          .fetchPropertyDetails(widget.propertyId);
      var value =
          Provider.of<PropertyProvider>(context, listen: false).property;
      propertyName = value!.propertyName ?? '';
      selectedRoomCategories.clear();
      selectedRoomCategories.addAll(value.roomCategory!);
      // Initialize counts and calculate initial total
      _categoryCounts.clear();
      for (var category in selectedRoomCategories) {
        _categoryCounts[category] = 0;
      }
      _totalPrice = calculateTotalPrice();
      _totalCategoryCount = calculateTotalCount();
      Logger().d(_totalCategoryCount);
    } catch (e) {
      print("Error loading property: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  int calculateTotalCount() {
    int totalCount = 0;
    _categoryCounts.forEach((key, value) {
      totalCount += value; // First sums all counts
    });
    return totalCount; // Then multiplies the total by 80 once
  }

  int calculateTotalPrice() {
    int total = 0;
    _categoryCounts.forEach((key, value) {
      total += value * 80;
    });
    return total;
  }

  void fetchFAQCategories() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? user_details = prefs.getString('user_details') ?? '';
    setState(() {
      // helpsupport = prefs.getString('helpsupport') ?? '';
    });

    if (user_details.isNotEmpty) {
      try {
        userDetails = UserData.fromJson(jsonDecode(user_details));
      } catch (e) {
        print("Error decoding user_details: $e");
        userDetails = null; // Handle invalid data gracefully
      }
    }
  }

  Future _getAddons() async {
    setState(() {
      _isLoading = true;
    });

    var result = await WebService.getAddonPlanList();
    if (result.success!) {
      Logger().d(result.addOnBox!.planName);

      userCurrentActivePlan = result.userCurrentActivePlan;
      addOnBox = result.addOnBox;
      addOnHistory = result.addOnHistory;
      isOwner = result.user!.role == 1;
      setState(() {
        _isLoading = false;
      });
    } else {
      Logger().d("Error");
      setState(() {
        _isLoading = false;
      });
    }

    // await Future.delayed(const Duration(seconds: 2));
  }

  int getTotalPrice() {
    _totalPrice = isOwner
        ? _addPropertyLimit * addOnBox!.add_on_post_price! +
            _verificationOwnerLimit *
                addOnBox!.add_on_owner_verification_limit_price!
        : _verificationLimit * addOnBox!.addOnVerificationLimitPrice!;

    return _totalPrice;
  }

  int getpostpropertyTotalPrice() {
    _getpostpropertyTotalPrice =
        _addPropertyLimit * addOnBox!.add_on_post_price!;
    return _getpostpropertyTotalPrice;
  }

  int getAddVerificationTotalPrice() {
    _getAddVerificationTotalPrice = isOwner
        ? _verificationOwnerLimit *
            addOnBox!.add_on_owner_verification_limit_price!
        : _verificationLimit * addOnBox!.addOnVerificationLimitPrice!;
    return _getAddVerificationTotalPrice;
  }

  void _handlePayment() async {
    setState(() {
      isPurchaseLoading = true;
    });
    try {
      var options = {
        'key': 'rzp_test_ZkLOvWs7XmF5xN',
        'amount': _totalPrice * 100,
        'currency': 'INR',
        'name': userDetails!.userDetails.firstName +
            " " +
            userDetails!.userDetails.lastName,
        'description': 'Subscription Payment for add on plan',
        'prefill': {
          'contact': userDetails!.userDetails.mobileNo,
          'email': userDetails!.userDetails.email
        },
      };
      _razorpay.open(options);
    } catch (e) {
      Logger().e(e);
      setState(() {
        isPurchaseLoading = false;
      });
    }
  }

  void _scrollLeft(BuildContext context) {
    _scrollController.animateTo(
      _scrollController.offset -
          MediaQuery.of(context).size.width * 0.9, // Adjust the scroll distance
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _scrollRight(BuildContext context) {
    _scrollController.animateTo(
      _scrollController.offset +
          MediaQuery.of(context).size.width * 0.9, // Adjust the scroll distance
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  String formatDate(String inputDate) {
    DateTime parsedDate = DateTime.parse(inputDate);
    String formattedDate = DateFormat('MMMM dd, yyyy').format(parsedDate);
    return formattedDate;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: const CustomAppBarHeader(),
        body: _isLoading
            ? const Center(
                child: CustomLoader(),
              )
            : SingleChildScrollView(
                child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Manage Your Subscription",
                                  style: GoogleFonts.nunito(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black)),
                              Text(
                                  "Check your current plan details, compare features, and upgrade for more access and benefits.",
                                  style: GoogleFonts.nunito(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black54)),
                            ],
                          ),
                        ),
                        Image.asset("assets/addon_profile.png")
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text("Your Current Plan",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black)),
                    const SizedBox(height: 20),
                    Container(
                      color: isViewAddon
                          ? const Color(0xFFEDF1FF)
                          : Colors.transparent,
                      height: isViewAddon
                          ? widget.propertyId == 0
                              ? isOwner
                                  ? MediaQuery.of(context).size.height * 0.55
                                  : MediaQuery.of(context).size.height * 0.465
                              : selectedRoomCategories.length == 1
                                  ? MediaQuery.of(context).size.height * 0.54
                                  : selectedRoomCategories.length == 2
                                      ? MediaQuery.of(context).size.height *
                                          0.58
                                      : selectedRoomCategories.length == 3
                                          ? MediaQuery.of(context).size.height *
                                              0.64
                                          : MediaQuery.of(context).size.height *
                                              0.6
                          : MediaQuery.of(context).size.height * 0.32,
                      width: MediaQuery.of(context).size.width,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            bottom: 0,
                            right: 0,
                            left: 0,
                            child: Visibility(
                              visible: isViewAddon,
                              child: Container(
                                // height: 200,
                                padding:
                                    const EdgeInsets.fromLTRB(12, 20, 12, 10),
                                width: MediaQuery.of(context).size.width,
                                decoration: const BoxDecoration(
                                  // color: Colors.white,
                                  borderRadius: BorderRadius.only(
                                      bottomLeft: Radius.circular(10),
                                      bottomRight: Radius.circular(10)),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    widget.propertyId != 0
                                        ? Column(
                                            spacing: 20,
                                            children: [
                                              Text("Property: ${propertyName}",
                                                  style: GoogleFonts.nunito(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: AppColors
                                                          .app_primary_color)),
                                              Column(
                                                children: selectedRoomCategories
                                                    .map((category) {
                                                  return Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 8.0),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        // Category Name
                                                        Expanded(
                                                          child: Text(
                                                            category,
                                                            style: GoogleFonts
                                                                .nunito(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color: AppColors
                                                                  .app_primary_color,
                                                            ),
                                                          ),
                                                        ),

                                                        // Counter with - and +
                                                        Row(
                                                          children: [
                                                            InkWell(
                                                              onTap: () {
                                                                setState(() {
                                                                  if ((_categoryCounts[
                                                                              category] ??
                                                                          0) >
                                                                      0) {
                                                                    _categoryCounts[
                                                                            category] =
                                                                        _categoryCounts[category]! -
                                                                            1;
                                                                    _totalPrice =
                                                                        calculateTotalPrice(); // Update total
                                                                  }
                                                                });
                                                              },
                                                              child:
                                                                  const CircleAvatar(
                                                                radius: 14,
                                                                backgroundColor:
                                                                    Color(
                                                                        0xFFDBE3FF),
                                                                child: Icon(
                                                                    Icons
                                                                        .remove,
                                                                    color: AppColors
                                                                        .app_primary_color),
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                                width: 6),
                                                            Text(
                                                              '${_categoryCounts[category] ?? 0}',
                                                              style: GoogleFonts
                                                                  .nunito(
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: Colors
                                                                    .black,
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                                width: 6),
                                                            InkWell(
                                                              onTap: () {
                                                                setState(() {
                                                                  _categoryCounts[
                                                                          category] =
                                                                      (_categoryCounts[category] ??
                                                                              0) +
                                                                          1;
                                                                  _totalPrice =
                                                                      calculateTotalPrice(); // Update total
                                                                });
                                                              },
                                                              child:
                                                                  const CircleAvatar(
                                                                radius: 14,
                                                                backgroundColor:
                                                                    Color(
                                                                        0xFFDBE3FF),
                                                                child: Icon(
                                                                    Icons.add,
                                                                    color: AppColors
                                                                        .app_primary_color),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }).toList(),
                                              )
                                            ],
                                          )
                                        : isOwner
                                            ? Column(
                                                spacing: 20,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .start,
                                                              spacing: 4,
                                                              children: [
                                                                Text(
                                                                    "Post additional property",
                                                                    style: GoogleFonts.nunito(
                                                                        fontSize:
                                                                            12,
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w600,
                                                                        color: AppColors
                                                                            .app_primary_color)),
                                                                const Icon(
                                                                  Icons
                                                                      .info_outline_rounded,
                                                                  color: AppColors
                                                                      .app_primary_color,
                                                                  size: 18,
                                                                )
                                                              ],
                                                            ),
                                                            Text(
                                                                "Add extra property slots to your Plus Plan.",
                                                                style: GoogleFonts.nunito(
                                                                    fontSize: 9,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                    color: const Color(
                                                                        0xFF333333))),
                                                          ],
                                                        ),
                                                      ),
                                                      Row(
                                                        // spacing: 3,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          Container(
                                                              child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              InkWell(
                                                                onTap: () {
                                                                  setState(() {
                                                                    if (_addPropertyLimit >
                                                                        0) {
                                                                      _addPropertyLimit--;
                                                                    }
                                                                  });
                                                                },
                                                                child:
                                                                    const CircleAvatar(
                                                                  radius: 14,
                                                                  backgroundColor:
                                                                      Color(
                                                                          0xFFDBE3FF),
                                                                  child: Icon(
                                                                    Icons
                                                                        .remove,
                                                                    color: AppColors
                                                                        .app_primary_color,
                                                                  ),
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                  width: 3),
                                                              Text(
                                                                  "$_addPropertyLimit",
                                                                  style: GoogleFonts.nunito(
                                                                      fontSize:
                                                                          12,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                      color: Colors
                                                                          .black)),
                                                              const SizedBox(
                                                                  width: 3),
                                                              InkWell(
                                                                onTap: () {
                                                                  setState(() {
                                                                    _addPropertyLimit++;
                                                                  });
                                                                },
                                                                child:
                                                                    const CircleAvatar(
                                                                  radius: 14,
                                                                  backgroundColor:
                                                                      Color(
                                                                          0xFFDBE3FF),
                                                                  child: Icon(
                                                                    Icons.add,
                                                                    color: AppColors
                                                                        .app_primary_color,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          )),
                                                          Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .end,
                                                            children: [
                                                              Text(
                                                                  "₹ ${getpostpropertyTotalPrice()}",
                                                                  style: GoogleFonts.nunito(
                                                                      fontSize:
                                                                          12,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                      color: AppColors
                                                                          .app_primary_color)),
                                                              Text(
                                                                  "₹ ${addOnBox!.add_on_post_price!} / Slot",
                                                                  style: GoogleFonts.nunito(
                                                                      fontSize:
                                                                          8,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                      color: const Color(
                                                                          0xFF717171))),
                                                            ],
                                                          )
                                                        ],
                                                      )
                                                    ],
                                                  ),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .start,
                                                            spacing: 4,
                                                            children: [
                                                              Text(
                                                                  "Additional Verification",
                                                                  style: GoogleFonts.nunito(
                                                                      fontSize:
                                                                          12,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                      color: AppColors
                                                                          .app_primary_color)),
                                                              const Icon(
                                                                Icons
                                                                    .info_outline_rounded,
                                                                color: AppColors
                                                                    .app_primary_color,
                                                                size: 18,
                                                              )
                                                            ],
                                                          ),
                                                          Text(
                                                              "Verify potential tenants before renting.",
                                                              style: GoogleFonts.nunito(
                                                                  fontSize: 9,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  color: const Color(
                                                                      0xFF333333))),
                                                        ],
                                                      ),
                                                      Row(
                                                        spacing: 5,
                                                        children: [
                                                          Container(
                                                              child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              InkWell(
                                                                onTap: () {
                                                                  setState(() {
                                                                    if (_verificationOwnerLimit >
                                                                        0) {
                                                                      _verificationOwnerLimit--;
                                                                    }
                                                                  });
                                                                },
                                                                child:
                                                                    const CircleAvatar(
                                                                  radius: 14,
                                                                  backgroundColor:
                                                                      Color(
                                                                          0xFFDBE3FF),
                                                                  child: Icon(
                                                                    Icons
                                                                        .remove,
                                                                    color: AppColors
                                                                        .app_primary_color,
                                                                  ),
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                  width: 5),
                                                              Text(
                                                                  "$_verificationOwnerLimit",
                                                                  style: GoogleFonts.nunito(
                                                                      fontSize:
                                                                          12,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                      color: Colors
                                                                          .black)),
                                                              const SizedBox(
                                                                  width: 5),
                                                              InkWell(
                                                                onTap: () {
                                                                  setState(() {
                                                                    _verificationOwnerLimit++;
                                                                  });
                                                                },
                                                                child:
                                                                    const CircleAvatar(
                                                                  radius: 14,
                                                                  backgroundColor:
                                                                      Color(
                                                                          0xFFDBE3FF),
                                                                  child: Icon(
                                                                    Icons.add,
                                                                    color: AppColors
                                                                        .app_primary_color,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          )),
                                                          Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .end,
                                                            children: [
                                                              Text(
                                                                  "₹ ${getAddVerificationTotalPrice()}",
                                                                  style: GoogleFonts.nunito(
                                                                      fontSize:
                                                                          12,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                      color: AppColors
                                                                          .app_primary_color)),
                                                              Text(
                                                                  "₹ ${addOnBox!.add_on_owner_verification_limit_price!} / Slot",
                                                                  style: GoogleFonts.nunito(
                                                                      fontSize:
                                                                          8,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                      color: const Color(
                                                                          0xFF717171))),
                                                            ],
                                                          )
                                                        ],
                                                      ),
                                                    ],
                                                  )
                                                ],
                                              )
                                            : Column(
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .start,
                                                              spacing: 4,
                                                              children: [
                                                                Text(
                                                                    "Additional Verification",
                                                                    style: GoogleFonts.nunito(
                                                                        fontSize:
                                                                            12,
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .w600,
                                                                        color: AppColors
                                                                            .app_primary_color)),
                                                                const Icon(
                                                                  Icons
                                                                      .info_outline_rounded,
                                                                  color: AppColors
                                                                      .app_primary_color,
                                                                  size: 18,
                                                                )
                                                              ],
                                                            ),
                                                            Text(
                                                                "Verify potential tenants before renting.",
                                                                style: GoogleFonts.nunito(
                                                                    fontSize: 9,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                    color: const Color(
                                                                        0xFF333333))),
                                                          ],
                                                        ),
                                                      ),
                                                      Row(
                                                        children: [
                                                          Container(
                                                              child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              InkWell(
                                                                onTap: () {
                                                                  setState(() {
                                                                    if (_verificationLimit >
                                                                        0) {
                                                                      _verificationLimit--;
                                                                    }
                                                                  });
                                                                },
                                                                child:
                                                                    const CircleAvatar(
                                                                  radius: 14,
                                                                  backgroundColor:
                                                                      Color(
                                                                          0xFFDBE3FF),
                                                                  child: Icon(
                                                                    Icons
                                                                        .remove,
                                                                    color: AppColors
                                                                        .app_primary_color,
                                                                  ),
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                  width: 5),
                                                              Text(
                                                                  "$_verificationLimit",
                                                                  style: GoogleFonts.nunito(
                                                                      fontSize:
                                                                          12,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                      color: Colors
                                                                          .black)),
                                                              const SizedBox(
                                                                  width: 5),
                                                              InkWell(
                                                                onTap: () {
                                                                  setState(() {
                                                                    _verificationLimit++;
                                                                  });
                                                                },
                                                                child:
                                                                    const CircleAvatar(
                                                                  radius: 14,
                                                                  backgroundColor:
                                                                      Color(
                                                                          0xFFDBE3FF),
                                                                  child: Icon(
                                                                    Icons.add,
                                                                    color: AppColors
                                                                        .app_primary_color,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          )),
                                                          Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .end,
                                                            children: [
                                                              Text(
                                                                  "₹ ${getAddVerificationTotalPrice()}",
                                                                  style: GoogleFonts.nunito(
                                                                      fontSize:
                                                                          12,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                      color: AppColors
                                                                          .app_primary_color)),
                                                              Text(
                                                                  "₹ ${addOnBox!.addOnVerificationLimitPrice!} / Slot",
                                                                  style: GoogleFonts.nunito(
                                                                      fontSize:
                                                                          12,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                      color: AppColors
                                                                          .app_primary_color)),
                                                            ],
                                                          )
                                                        ],
                                                      ),
                                                    ],
                                                  )
                                                ],
                                              ),
                                    const Divider(
                                      color: Color(0xFFA3B4EF),
                                      // endIndent: 10,
                                      indent: 180,
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        RichText(
                                            text: TextSpan(
                                          text: 'Total:        ',
                                          style: GoogleFonts.nunito(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF333333),
                                          ),
                                          children: [
                                            TextSpan(
                                              text:
                                                  '₹ ${widget.propertyId != 0 ? _totalPrice : getTotalPrice()}',
                                              style: GoogleFonts.nunito(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color:
                                                    AppColors.app_primary_color,
                                              ),
                                            )
                                          ],
                                        )),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        InkWell(
                                          onTap: () {
                                            setState(() {
                                              _addPropertyLimit = 0;
                                              _verificationOwnerLimit = 0;
                                              _verificationLimit = 0;
                                              _totalPrice = 0;
                                              _getAddVerificationTotalPrice = 0;
                                              _getpostpropertyTotalPrice = 0;
                                              _categoryCounts
                                                  .forEach((key, value) {
                                                _categoryCounts[key] = 0;
                                              });
                                            });
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              border: Border.all(
                                                color: const Color(0xFF070059),
                                                width: 1.0,
                                              ),
                                            ),
                                            child: Text('Clear all',
                                                style: GoogleFonts.nunito(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: const Color(
                                                        0xFF070059))),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        InkWell(
                                          onTap: () {
                                            print("getting printed");
                                            _totalCategoryCount =
                                                calculateTotalCount();
                                            count = _totalCategoryCount +
                                                widget.pgCount;
                                            if (_totalPrice == 0) {
                                              SnackBarUtils.showErrorSnackBar(
                                                  context, 'Please add limit');
                                            } else if (widget.propertyId != 0 &&
                                                !widget.isPgPaymentCheck) {
                                              if (count !=
                                                  widget.pgTotalCount) {
                                                showDialog(
                                                  context: context,
                                                  builder: (BuildContext ctx) {
                                                    return AlertDialog(
                                                      title: const Text(
                                                          'Room Count Mismatch'),
                                                      content: Text(
                                                        'Selected rooms (${_totalCategoryCount}) + Available rooms (${widget.pgCount}) must equal Existing rooms (${widget.pgTotalCount})',
                                                      ),
                                                      actions: [
                                                        TextButton(
                                                          onPressed: () =>
                                                              Navigator.of(ctx)
                                                                  .pop(),
                                                          child:
                                                              const Text('OK'),
                                                        ),
                                                      ],
                                                    );
                                                  },
                                                );
                                              } else {
                                                _handlePayment();
                                              }
                                            } else {
                                              _handlePayment();
                                            }
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: AppColors.app_primary_color,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              border: Border.all(
                                                color: const Color(0xFF070059),
                                                width: 1.0,
                                              ),
                                            ),
                                            child: Text('Checkout',
                                                style: GoogleFonts.nunito(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white)),
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Conatiner
                          Positioned(
                            // width: MediaQuery.of(context).size.width,
                            top: 0, left: 0, right: 0,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: MediaQuery.of(context).size.height *
                                    (isOwner ? 0.30 : 0.29), // Adjusted height
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                    padding: const EdgeInsets.all(12),
                                    width: MediaQuery.of(context).size.width,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      // borderRadius: BorderRadius.circular(10),
                                      border: Border(
                                        bottom: BorderSide(
                                          color: Colors.black,
                                          width: 1,
                                        ),
                                        top: BorderSide(
                                          color: Color(0xFFD2D1D1),
                                          width: 1,
                                        ),
                                        left: BorderSide(
                                          color: Color(0xFF5B5B5B),
                                          width: 1,
                                        ),
                                        right: BorderSide(
                                          color: Color(0xFF5B5B5B),
                                          width: 1,
                                        ),
                                      ),
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFFD2D1D1),
                                          Colors.white
                                        ],
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                      ),
                                    ),
                                    child: Stack(
                                      children: [
                                        Positioned(
                                          bottom: 0,
                                          child: Image.asset(
                                            "assets/addon_inline_design.png",
                                            fit: BoxFit.fitWidth,
                                          ),
                                        ),
                                        Column(
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(
                                                        '${userCurrentActivePlan!.name}',
                                                        style: GoogleFonts.nunito(
                                                            fontSize: 20,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: AppColors
                                                                .app_primary_color)),
                                                    const SizedBox(width: 10),
                                                    SvgPicture.network(
                                                      userCurrentActivePlan!
                                                          .image!,
                                                      height: 30,
                                                      width: 30,
                                                      fit: BoxFit.cover,
                                                    ),
                                                    // CachedNetworkImage(imageUrl: userCurrentActivePlan!.image!,
                                                    //   height: 30,
                                                    //   width: 30,
                                                    //   fit: BoxFit.cover,
                                                    // ),
                                                    // Image.asset(
                                                    //   "assets/plan_batch.png",
                                                    // )
                                                  ],
                                                ),
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8),
                                                      decoration: BoxDecoration(
                                                        // color: AppColors.app_primary_color,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5),
                                                        color: Colors.white,
                                                        border: Border.all(
                                                          color: AppColors
                                                              .app_primary_color,
                                                          width: 1.0,
                                                        ),
                                                      ),
                                                      child: Row(
                                                        children: [
                                                          const CircleAvatar(
                                                            radius: 5,
                                                            backgroundColor:
                                                                Colors.green,
                                                          ),
                                                          const SizedBox(
                                                              width: 5),
                                                          Text(
                                                            'Active',
                                                            style: GoogleFonts
                                                                .nunito(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color:
                                                                  Colors.black,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    // SizedBox(width: 10),
                                                  ],
                                                )
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Container(
                                                  padding:
                                                      const EdgeInsets.all(8),
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: Colors.white,
                                                    border: Border(
                                                        top: BorderSide(
                                                            color: Color(
                                                                0xFFD2D1D1),
                                                            width: 1),
                                                        right: BorderSide(
                                                            color: Color(
                                                                0xFFD2D1D1),
                                                            width: 1),
                                                        left: BorderSide(
                                                            color: Color(
                                                                0xFFD2D1D1),
                                                            width: 1),
                                                        bottom: BorderSide(
                                                            color: Color(
                                                                0xFF5B5B5B),
                                                            width: 1)),
                                                  ),
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'Price',
                                                        style:
                                                            GoogleFonts.nunito(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: const Color(
                                                              0xFF333333),
                                                        ),
                                                      ),
                                                      // SizedBox(height: 5),
                                                      RichText(
                                                          text: TextSpan(
                                                        text:
                                                            '₹${userCurrentActivePlan!.planPrice}',
                                                        children: [
                                                          TextSpan(
                                                            text: '/Month',
                                                            style: GoogleFonts.nunito(
                                                                fontSize: 13,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                color: AppColors
                                                                    .app_primary_color),
                                                          )
                                                        ],
                                                        style: GoogleFonts.nunito(
                                                            fontSize: 13,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: AppColors
                                                                .app_primary_color),
                                                      )),
                                                    ],
                                                  ),
                                                ),
                                                // Container(
                                                //   height: 53,
                                                //   padding:
                                                //       const EdgeInsets.all(8),
                                                //   decoration:
                                                //       const BoxDecoration(
                                                //     color: Colors.white,
                                                //     border: Border(
                                                //         top: BorderSide(
                                                //             color: Color(
                                                //                 0xFFD2D1D1),
                                                //             width: 1),
                                                //         right: BorderSide(
                                                //             color: Color(
                                                //                 0xFFD2D1D1),
                                                //             width: 1),
                                                //         left: BorderSide(
                                                //             color: Color(
                                                //                 0xFFD2D1D1),
                                                //             width: 1),
                                                //         bottom: BorderSide(
                                                //             color: Color(
                                                //                 0xFF5B5B5B),
                                                //             width: 1)),
                                                //   ),
                                                //   child: Row(
                                                //     crossAxisAlignment:
                                                //         CrossAxisAlignment
                                                //             .start,
                                                //     children: [
                                                //       SvgPicture.asset(
                                                //           'assets/verification_addon.svg'),
                                                //       const SizedBox(width: 5),
                                                //       Text(
                                                //         'Verification\nLimit : ${isOwner ? userCurrentActivePlan!.limits!.verification!.remaining! : userCurrentActivePlan!.limits!.verification!.remaining}/${isOwner ? userCurrentActivePlan!.limits!.verification!.totalAllowed : userCurrentActivePlan!.limits!.verification!.totalAllowed}',
                                                //         style:
                                                //             GoogleFonts.nunito(
                                                //           fontSize: 12,
                                                //           fontWeight:
                                                //               FontWeight.w600,
                                                //           color: const Color(
                                                //               0xFF333333),
                                                //         ),
                                                //       ),
                                                //       // RichText(
                                                //       //     text: TextSpan(
                                                //       //   text:
                                                //       //       'Verification\nLimit',
                                                //       //   style:
                                                //       //       GoogleFonts.nunito(
                                                //       //           fontSize: 12,
                                                //       //           fontWeight:
                                                //       //               FontWeight
                                                //       //                   .w500,
                                                //       //           color: Color(
                                                //       //               0xFF333333)),
                                                //       //   children: [
                                                //       //     TextSpan(
                                                //       //       text:
                                                //       //           ' ${isOwner ? userCurrentActivePlan!.limits!.verification!.remaining! : userCurrentActivePlan!.limits!.verification!.remaining}/${isOwner ? userCurrentActivePlan!.limits!.verification!.totalAllowed : userCurrentActivePlan!.limits!.verification!.totalAllowed}',
                                                //       //       style: GoogleFonts.nunito(
                                                //       //           fontSize: 12,
                                                //       //           fontWeight:
                                                //       //               FontWeight
                                                //       //                   .w500,
                                                //       //           color: AppColors
                                                //       //               .app_primary_color),
                                                //       //     )
                                                //       //   ],
                                                //       // )),
                                                //     ],
                                                //   ),
                                                // ),
                                                if (isOwner)
                                                  Expanded(
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8),
                                                      decoration:
                                                          const BoxDecoration(
                                                        color: Colors.white,
                                                        border: Border(
                                                            top: BorderSide(
                                                                color: Color(
                                                                    0xFFD2D1D1),
                                                                width: 1),
                                                            right: BorderSide(
                                                                color: Color(
                                                                    0xFFD2D1D1),
                                                                width: 1),
                                                            left: BorderSide(
                                                                color: Color(
                                                                    0xFFD2D1D1),
                                                                width: 1),
                                                            bottom: BorderSide(
                                                                color: Color(
                                                                    0xFF5B5B5B),
                                                                width: 1)),
                                                      ),
                                                      child: Row(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          SvgPicture.asset(
                                                              'assets/addProperty_addon.svg'),
                                                          const SizedBox(
                                                              width: 5),
                                                          RichText(
                                                              text: TextSpan(
                                                            text:
                                                                'Post Property',
                                                            style: GoogleFonts.nunito(
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                color: const Color(
                                                                    0xFF333333)),
                                                            children: [
                                                              TextSpan(
                                                                text:
                                                                    ' ${userCurrentActivePlan!.limits!.post!.remaining}/${userCurrentActivePlan!.property_post_limit}',
                                                                style: GoogleFonts.nunito(
                                                                    fontSize:
                                                                        12,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                    color: AppColors
                                                                        .app_primary_color),
                                                              )
                                                            ],
                                                          )),
                                                        ],
                                                      ),
                                                    ),
                                                  )
                                              ],
                                            ),
                                            const SizedBox(
                                              height: 17,
                                            ),
                                            Container(
                                              width: MediaQuery.of(context)
                                                  .size
                                                  .width,
                                              padding: const EdgeInsets.all(5),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(2),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  RichText(
                                                    text: TextSpan(
                                                      text: 'Expires On: ',
                                                      style: GoogleFonts.nunito(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: const Color(
                                                              0xFF333333)),
                                                      children: [
                                                        TextSpan(
                                                          text:
                                                              '${formatDate(userCurrentActivePlan!.expiryDate!)}',
                                                          style: GoogleFonts.nunito(
                                                              fontSize: 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color: AppColors
                                                                  .app_primary_color),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                  InkWell(
                                                    onTap: () {
                                                      Get.to(
                                                        const PaymentList(
                                                          isBottomMenu: false,
                                                        ),
                                                        transition: Transition
                                                            .rightToLeft,
                                                        duration:
                                                            const Duration(
                                                                milliseconds:
                                                                    500),
                                                      );
                                                    },
                                                    child: Text("Manage plan",
                                                        style: GoogleFonts.nunito(
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            color: AppColors
                                                                .app_primary_color,
                                                            decoration:
                                                                TextDecoration
                                                                    .underline)),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 20),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      isViewHistory =
                                                          !isViewHistory;
                                                    });
                                                    // Get.to(
                                                    //   MyPayments(),
                                                    //   transition: Transition
                                                    //       .rightToLeft, // Choose from various transition options
                                                    //   duration: Duration(
                                                    //       milliseconds: 500),
                                                    // );
                                                  },
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(9),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
                                                      border: Border.all(
                                                        color: const Color(
                                                            0xFF070059),
                                                        width: 1.0,
                                                      ),
                                                    ),
                                                    child: Text('View History',
                                                        style: GoogleFonts.nunito(
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: const Color(
                                                                0xFF070059))),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      isViewAddon =
                                                          !isViewAddon;
                                                    });
                                                  },
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(8),
                                                    decoration: BoxDecoration(
                                                      color: AppColors
                                                          .app_primary_color,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
                                                      border: Border.all(
                                                        color: const Color(
                                                            0xFF070059),
                                                        width: 1.0,
                                                      ),
                                                    ),
                                                    child: Row(
                                                      spacing: 5,
                                                      children: [
                                                        Text('View Add-ons',
                                                            style: GoogleFonts.nunito(
                                                                fontSize: 12,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                color: Colors
                                                                    .white)),
                                                        Icon(
                                                          !isViewAddon
                                                              ? Icons
                                                                  .keyboard_arrow_down_sharp
                                                              : Icons
                                                                  .keyboard_arrow_up_sharp,
                                                          color: Colors.white,
                                                          size: 18,
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            )
                                          ],
                                        ),
                                      ],
                                    )),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Visibility(
                      visible: isViewHistory,
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text("Add-on history",
                                  style: GoogleFonts.nunito(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black)),
                            ),
                            if (isViewHistory && addOnHistory.isNotEmpty)
                              Row(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      _scrollLeft(context);
                                    },
                                    child: const CircleAvatar(
                                      radius: 15,
                                      backgroundColor:
                                          AppColors.app_primary_color,
                                      child: Icon(
                                        Icons.arrow_left,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 20,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      _scrollRight(context);
                                    },
                                    child: const CircleAvatar(
                                      radius: 15,
                                      backgroundColor:
                                          AppColors.app_primary_color,
                                      child: Icon(
                                        Icons.arrow_right,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ]),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    if (addOnHistory.isEmpty)
                      Visibility(
                        visible: isViewHistory,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Text(
                            "No records found.",
                            style: GoogleFonts.nunito(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black),
                          ),
                        ),
                      )
                    else
                      Visibility(
                        visible: isViewHistory,
                        child: SizedBox(
                          height: isOwner
                              ? MediaQuery.of(context).size.height * 0.38
                              : MediaQuery.of(context).size.height * 0.34,
                          child: ListView.separated(
                            //shrinkWrap: true,
                            scrollDirection: Axis.horizontal,
                            controller: _scrollController,
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemBuilder: (context, index) {
                              if (addOnHistory.isEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 20),
                                  child: Text(
                                    "No records found.",
                                    style: GoogleFonts.nunito(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black),
                                  ),
                                );
                              }
                              return Container(
                                width: MediaQuery.of(context).size.width * 0.88,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEDF1FF),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: AppColors.app_primary_color,
                                      width: 1.5),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.5),
                                      spreadRadius: 2,
                                      blurRadius: 5,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _infoItem('Plan Name',
                                        "${addOnHistory[index].name!}"),
                                    _infoItem('Invoice',
                                        "${addOnHistory[index].invoice!}"),
                                    _infoItem('Status',
                                        "${addOnHistory[index].status!}"),
                                    if (isOwner)
                                      _infoItem('Property post limit	',
                                          "${addOnHistory[index].property_post_limit!}")
                                    else
                                      _infoItem('Verification limit	',
                                          "${addOnHistory[index].propertyVerificationLimit!}"),
                                    if (isOwner)
                                      _infoItem('Verification limit	',
                                          "${addOnHistory[index].property_owner_verification_limit!}")
                                    else
                                      const SizedBox.shrink(),
                                    _infoItem('Price',
                                        "₹ ${addOnHistory[index].addOnPrice!}"),
                                    _infoItem('Purchase date',
                                        "${formatDate(addOnHistory[index].createdAt!)}"),
                                    _infoItem('Expiry date',
                                        "${formatDate(addOnHistory[index].expiryDate!)}"),
                                  ],
                                ),
                              );
                            },
                            itemCount: addOnHistory.length,
                            separatorBuilder:
                                (BuildContext context, int index) {
                              return const SizedBox(
                                width: 10,
                              );
                            },
                          ),
                        ),
                      ),
                    const SizedBox(
                      height: 20,
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      color: const Color(0xFFD9E1FF),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            spacing: 5,
                            children: [
                              Image.asset(
                                "assets/contctus_addon.png",
                              ),
                              Text(
                                "Let us help you decide?",
                                style: GoogleFonts.nunito(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black),
                              )
                            ],
                          ),
                          InkWell(
                            onTap: () async {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => WebViewLoader(
                                    loadUrl: helpsupport,
                                    isBottomMenu: false,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.app_primary_color,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: const Color(0xFF070059),
                                  width: 1.0,
                                ),
                              ),
                              child: Row(
                                spacing: 5,
                                children: [
                                  Text('Contact us',
                                      style: GoogleFonts.nunito(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              )),
      ),
    );
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    Logger().d(response.data);
    int? role = await getUserRole();
    if (widget.propertyId != 0) {
      // Extract room counts from _categoryCounts
      int singleRoomCount = _categoryCounts['Single'] ?? 0;
      int doubleRoomCount = _categoryCounts['Double Sharing'] ?? 0;
      int tripleRoomCount = _categoryCounts['Triple Sharing'] ?? 0;

      var result = await WebService.postAddonForRoomCount(
        razorpay_payment_id: response.paymentId!,
        property_id: widget.propertyId.toString(),
        total_price: _totalPrice.toString(),
        status: "Paid",
        addon_single_room_limit: singleRoomCount,
        addon_double_room_limit: doubleRoomCount,
        addon_triple_room_limit: tripleRoomCount,
      );

      if (result != null && result == true) {
        setState(() {
          _addPropertyLimit = 0;
          _verificationLimit = 0;
          _totalPrice = 0;
          isPurchaseLoading = false;
          _verificationOwnerLimit = 0;
          // Clear all room counts
          _categoryCounts.forEach((key, value) {
            _categoryCounts[key] = 0;
          });
        });
        modals.showbottomModal(
          title: "Payment Successful!",
          imagePath: "assets/addonSuccess.png",
          message: "Your transaction is completed successfully",
          buttonText: "View My Plan",
          role: role,
          onButtonPressed: () {
            _getAddons();
            Get.to(
              PaymentList(
                isBottomMenu: true,
                onDashBoardBack: () => Get.offAll(() => NewDashBoard(
                    isRegistered: true,
                    isTenant: role == 2 ? true : false,
                    isOwner: role == 1 ? true : false)),
              ),
              transition: Transition.rightToLeft,
              duration: const Duration(milliseconds: 500),
            );
          },
        );
      } else {
        setState(() {
          isPurchaseLoading = false;
        });
        Get.snackbar(result,
            colorText: Colors.white, backgroundColor: AppColors.primary_color);
      }
    } else {
      var result = await WebService.postAddon(
          razorpay_payment_id: response.paymentId!,
          plan_id: userCurrentActivePlan!.planId.toString(),
          add_on_price: _totalPrice.toString(),
          property_post_limit: _addPropertyLimit.toString(),
          property_verification_limit: _verificationLimit.toString(),
          verification_owner_limit: _verificationOwnerLimit.toString());

      if (result != null && result == true) {
        setState(() {
          _addPropertyLimit = 0;
          _verificationLimit = 0;
          _totalPrice = 0;
          isPurchaseLoading = false;
          _verificationOwnerLimit = 0;
        });
        modals.showbottomModal(
          title: "Payment Successful!",
          imagePath: "assets/addonSuccess.png",
          message: "Your transaction is completed successfully",
          buttonText: "View My Plan",
          role: role,
          onButtonPressed: () {
            _getAddons();
            Get.to(
              PaymentList(
                isBottomMenu: true,
                onDashBoardBack: () => Get.offAll(() => NewDashBoard(
                    isRegistered: true,
                    isTenant: role == 2 ? true : false,
                    isOwner: role == 1 ? true : false)),
              ),
              transition: Transition.rightToLeft,
              duration: const Duration(milliseconds: 500),
            );
          },
        );
      } else {
        setState(() {
          isPurchaseLoading = false;
        });
        Get.snackbar(result,
            colorText: Colors.white, backgroundColor: AppColors.primary_color);
      }
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) async {
    int? role = await getUserRole();
    if (widget.propertyId != 0) {
      var result = await WebService.postAddonForRoomCount(
        razorpay_payment_id: '',
        property_id: widget.propertyId.toString(),
        total_price: _totalPrice.toString(),
        status: "Failed",
        addon_single_room_limit: 0,
        addon_double_room_limit: 0,
        addon_triple_room_limit: 0,
      );

      if (result != null && result == true) {
        setState(() {
          isPurchaseLoading = false;
        });
        modals.showbottomModal(
          title: "Payment Failed",
          imagePath: "assets/addon_paymentfailed.png",
          message:
              "The payment could not be completed\nThis may be due to a bank decline or an issue with the selected payment method.",
          buttonText: "Retry",
          role: role,
          onButtonPressed: () {
            _getAddons();
          },
        );
      } else {
        setState(() {
          isPurchaseLoading = false;
        });
      }
    } else {
      var result = await WebService.postFailedAddonPayment(
        add_on_price: _totalPrice.toString(),
      );
      if (result["status"] == "success") {
        setState(() {
          isPurchaseLoading = false;
        });
        modals.showbottomModal(
          title: "Payment Failed",
          imagePath: "assets/addon_paymentfailed.png",
          message:
              "The payment could not be completed\nThis may be due to a bank decline or an issue with the selected payment method.",
          buttonText: "Retry",
          role: role,
          onButtonPressed: () {
            _getAddons();
          },
        );
      } else {
        setState(() {
          isPurchaseLoading = false;
        });
      }
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // Do something when an external wallet was selected
    Logger().d(response.walletName);
  }

  Widget _infoItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 8, color: Colors.green), // Green dot
          const SizedBox(width: 10), // Spacing
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.nunito(
                  color: const Color(0xFF0F2A8B), fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.nunito(
                color: Colors.black54, fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }

  Future<int?> getUserRole() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_role'); // Returns 1 for Owner, 2 for Tenant
  }
}
