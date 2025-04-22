import 'dart:convert' show jsonDecode;

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/route_manager.dart' show Get;
import 'package:google_fonts/google_fonts.dart' show GoogleFonts;
import 'package:intl/intl.dart' show DateFormat;
import 'package:logger/logger.dart' show Logger;
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/addonModal.dart';
import 'package:who_we/modal/otpModal.dart' show UserData;
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/dialogUtils.dart' show modals;
import 'package:who_we/utils/responsiveUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/widgets/customLoader.dart';

class AddOnScreen extends StatefulWidget {
  const AddOnScreen({super.key});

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
  bool isPurchaseLoading = false;
  UserData? userDetails;
  final ScrollController _scrollController = ScrollController();
  int _verificationOwnerLimit = 0;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchFAQCategories();

    _getAddons();

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void fetchFAQCategories() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? user_details = prefs.getString('user_details') ?? '';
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
    // setState(() {
    _totalPrice = isOwner
        ? _addPropertyLimit * addOnBox!.add_on_post_price! +
            _verificationOwnerLimit *
                addOnBox!.add_on_owner_verification_limit_price!
        : _verificationLimit * addOnBox!.addOnVerificationLimitPrice!;
    // });

    return _totalPrice;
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
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _scrollRight(BuildContext context) {
    _scrollController.animateTo(
      _scrollController.offset +
          MediaQuery.of(context).size.width * 0.9, // Adjust the scroll distance
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  String formatDate(String inputDate) {
    DateTime parsedDate = DateTime.parse(inputDate);
    String formattedDate = DateFormat('dd-MM-yyyy').format(parsedDate);
    return formattedDate;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      appBar: CustomAppBarHeader(),
      body: _isLoading
          ? Center(
              child: CustomLoader(),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    _title('Current active plan'),
                    // Container(
                    //   decoration: BoxDecoration(
                    //     color: Colors.white,
                    //     borderRadius: BorderRadius.circular(10),
                    //     boxShadow: [
                    //       BoxShadow(
                    //         color: Colors.grey.withOpacity(0.5),
                    //         spreadRadius: 2,
                    //         blurRadius: 5,
                    //         offset: const Offset(0, 3),
                    //       ),
                    //     ],
                    //   ),
                    //   child: Column(
                    //     children: [
                    //       _activeitem(
                    //           'Plan Name', '${userCurrentActivePlan!.name}'),
                    // if (isOwner)
                    //   _activeitem('Property Post Limit',
                    //       '${userCurrentActivePlan!.property_post_limit ?? "0"}')
                    // else
                    //   _activeitem('Property Verification Limit',
                    //       '${userCurrentActivePlan!.propertyVerificationLimit ?? "0"}'),
                    //       _activeitem(
                    //           'Price', '₹${userCurrentActivePlan!.planPrice}'),
                    //       _activeitem('Expiry Date',
                    //           '${formatDate(userCurrentActivePlan!.expiryDate!)}'),
                    //     ],
                    //   ),
                    // ),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.5),
                            spreadRadius: 2,
                            blurRadius: 5,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _infoItem(
                              'Plan Name', '${userCurrentActivePlan!.name}'),
                          isOwner
                              ? _infoItem('Property Post Limit',
                                  '${userCurrentActivePlan!.property_post_limit ?? "0"}')
                              : _infoItem('Property Verification Limit',
                                  '${userCurrentActivePlan!.propertyVerificationLimit ?? "0"}'),
                                  isOwner
                              ? _infoItem('Verification Limit',
                                  '${userCurrentActivePlan!.property_owner_verification_limit ?? "0"}')
                                  :SizedBox.shrink(),
                          _infoItem(
                              'Price', '₹${userCurrentActivePlan!.planPrice}'),
                          _infoItem('Expiry Date',
                              '${formatDate(userCurrentActivePlan!.expiryDate!)}'),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),
                    _title('Add-on'),
                    Container(
                      height: isOwner?
                      MediaQuery.of(context).size.height * 0.33
                      :MediaQuery.of(context).size.height * 0.26,
                      // color: Colors.amber,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            height: isOwner?
                            MediaQuery.of(context).size.height * 0.29:
                            MediaQuery.of(context).size.height * 0.23,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: AppColors.secondary_color),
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
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    "${addOnBox!.planName}",
                                   style: GoogleFonts.nunito(
                                                  color: Colors.black
                                                      .withOpacity(0.5),
                                                      fontWeight: FontWeight.w700,
                                                  fontSize: 18)
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 10, right: 10),
                                  child: Divider(
                                    thickness: 1,
                                  ),
                                ),
                                if (isOwner)
                                  Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                          horizontal: 12,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Post Property Limit",
                                              textScaler:
                                                  TextScaler.linear(1.0),
                                              style: GoogleFonts.nunito(
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.w700),
                                            ),
                                            SizedBox(
                                              width: 60,
                                            ),
                                            Expanded(
                                              child: Container(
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
                                                    child: CircleAvatar(
                                                      radius: 15,
                                                      backgroundColor: AppColors
                                                          .primary_color,
                                                      child: Icon(
                                                        Icons.remove,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                  Text("$_addPropertyLimit"),
                                                  InkWell(
                                                    onTap: () {
                                                      setState(() {
                                                        _addPropertyLimit++;
                                                      });
                                                    },
                                                    child: CircleAvatar(
                                                      radius: 15,
                                                      backgroundColor: AppColors
                                                          .primary_color,
                                                      child: Icon(
                                                        Icons.add,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              )),
                                            )

                                            // Container(
                                            //   child: Text("Plan"),
                                            // )
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                          horizontal: 12,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Verification Limit",
                                              textScaler:
                                                  TextScaler.linear(1.0),
                                              style: GoogleFonts.nunito(
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.w700),
                                            ),
                                            SizedBox(
                                              width: 75,
                                            ),
                                            Expanded(
                                              child: Container(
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
                                                    child: CircleAvatar(
                                                      radius: 15,
                                                      backgroundColor: AppColors
                                                          .primary_color,
                                                      child: Icon(
                                                        Icons.remove,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                      "$_verificationOwnerLimit"),
                                                  InkWell(
                                                    onTap: () {
                                                      setState(() {
                                                        _verificationOwnerLimit++;
                                                      });
                                                    },
                                                    child: CircleAvatar(
                                                      radius: 15,
                                                      backgroundColor: AppColors
                                                          .primary_color,
                                                      child: Icon(
                                                        Icons.add,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              )),
                                            )

                                            // Container(
                                            //   child: Text("Plan"),
                                            // )
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 12,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Verification Limit",
                                          textScaler: TextScaler.linear(1.0),
                                          style: GoogleFonts.nunito(
                                              color: Colors.black,
                                              fontWeight: FontWeight.w700),
                                        ),
                                        SizedBox(
                                          width: 60,
                                        ),
                                        Expanded(
                                          child: Container(
                                              child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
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
                                                child: CircleAvatar(
                                                  radius: 15,
                                                  backgroundColor:
                                                      AppColors.primary_color,
                                                  child: Icon(
                                                    Icons.remove,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                              Text("$_verificationLimit"),
                                              InkWell(
                                                onTap: () {
                                                  setState(() {
                                                    _verificationLimit++;
                                                  });
                                                },
                                                child: CircleAvatar(
                                                  radius: 15,
                                                  backgroundColor:
                                                      AppColors.primary_color,
                                                  child: Icon(
                                                    Icons.add,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )),
                                        )

                                        // Container(
                                        //   child: Text("Plan"),
                                        // )
                                      ],
                                    ),
                                  ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Price",
                                        textScaler: TextScaler.linear(1.0),
                                        style: GoogleFonts.nunito(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w700),
                                      ),
                                      if (isOwner)
                                        Text(
                                          "₹${getTotalPrice()}",
                                          textScaler: TextScaler.linear(1.0),
                                          style: GoogleFonts.nunito(
                                              color: Colors.black,
                                              fontWeight: FontWeight.w700),
                                        )
                                      else
                                        Text(
                                          "₹${getTotalPrice()}",
                                          textScaler: TextScaler.linear(1.0),
                                          style: GoogleFonts.nunito(
                                              color: Colors.black,
                                              fontWeight: FontWeight.w700),
                                        ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: 20,
                                )
                              ],
                            ),
                          ),
                          Positioned(
                            right: 10,
                            bottom: 10,
                            child: Material(
                              color: Colors
                                  .transparent, // Ensures no unwanted background color
                              child: GestureDetector(
                                onTap: () {
                                  print("getting printed");
                                  if (_totalPrice == 0) {
                                    SnackBarUtils.showErrorSnackBar(
                                        context, 'Please add limit');
                                  } else {
                                    _handlePayment();
                                  }
                                },
                                // Ensures ripple effect is visible
                                child: Container(
                                  width: 120,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: AppColors.secondary_color,
                                  ),
                                  alignment: Alignment.center,
                                  child: isPurchaseLoading
                                      ? CircularProgressIndicator()
                                      : Text(
                                          'Buy now',
                                          style: GoogleFonts.nunito(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: Colors
                                                .white, // Ensure text visibility
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    SizedBox(height: 20),

                    Row(children: [
                      Expanded(child: _title('Add-on history')),
                      if (addOnHistory.isNotEmpty)
                        Row(
                          children: [
                            InkWell(
                              onTap: () {
                                _scrollLeft(context);
                              },
                              child: CircleAvatar(
                                radius: 15,
                                backgroundColor: AppColors.primary_color,
                                child: Icon(
                                  Icons.arrow_left,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 20,
                            ),
                            InkWell(
                              onTap: () {
                                _scrollRight(context);
                              },
                              child: CircleAvatar(
                                radius: 15,
                                backgroundColor: AppColors.primary_color,
                                child: Icon(
                                  Icons.arrow_right,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ]),
                    if (addOnHistory.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Text(
                          "No records found.",
                          style: GoogleFonts.nunito(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black),
                        ),
                      )
                    else
                      SizedBox(
                        height: isOwner?
                        MediaQuery.of(context).size.height * 0.37
                        :MediaQuery.of(context).size.height * 0.33,
                        child: ListView.separated(
                          shrinkWrap: true,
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
                              width: MediaQuery.of(context).size.width * 0.9,
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: AppColors.secondary_color,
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
                                   SizedBox.shrink(),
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
                          separatorBuilder: (BuildContext context, int index) {
                            return SizedBox(
                              width: 10,
                            );
                          },
                        ),
                      ),
                      SizedBox(
                        height: 20,)
                  ],
                ),
              ),
            ),
    ));
  }

  Widget _title(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 10,
        horizontal: 12,
      ),
      child: Text(
        title,
        textScaler: TextScaler.linear(1.4),
        style: GoogleFonts.nunito(
            color: Colors.black, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _activeitem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 8,
        horizontal: 10,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            textScaler: TextScaler.linear(1.0),
            style: GoogleFonts.nunito(
                color: Colors.black, fontWeight: FontWeight.w700),
          ),
          Text(
            value,
            textScaler: TextScaler.linear(1.0),
            style: GoogleFonts.nunito(
                color: Colors.black.withValues(alpha: 0.7),
                fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    Logger().d(response.data);
    int? role = await getUserRole();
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
        _verificationOwnerLimit=0;
      });
      modals.showCustomBottomSheet(
        title: "Payment Successful",
        message: '',
        imagePath: "assets/sampleUse/sucess_tick.png",
        onConfirm: () {
          // Get.back();
          _getAddons();
           Get.offAll(() => NewDashBoard(
              isRegistered: true,
              isTenant: role == 2 ? true : false,
              isOwner: role == 1 ? true : false));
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

  void _handlePaymentError(PaymentFailureResponse response) async {
    setState(() {
      isPurchaseLoading = false;
    });
    modals.showCustomBottomSheet(
      title: "Payment Failed",
      message: '',
      imagePath: "assets/sampleUse/failed_image.png",
      onConfirm: () {
        // Get.back();
      },
    );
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
          Icon(Icons.circle, size: 8, color: Colors.green), // Green dot
          SizedBox(width: 10), // Spacing
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.nunito(
                  color: Colors.black, fontWeight: FontWeight.w500),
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
