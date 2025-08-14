// ignore_for_file: deprecated_member_use

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/modal/userPlanList.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/dialogUtils.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/subscription/addon_screen.dart' show AddOnScreen;
import 'package:who_we/view/subscription/subscriptionDetail.dart';

class PaymentList extends StatefulWidget {
  final bool isBottomMenu;
  final VoidCallback? onDashBoardBack;
  const PaymentList(
      {super.key, required this.isBottomMenu, this.onDashBoardBack});

  @override
  State<PaymentList> createState() => _PaymentListState();
}

class _PaymentListState extends State<PaymentList> {
  bool isMonth = true;
  late Razorpay _razorpay;
  UserData? userDetails;
  bool isLogggedin = false;
  Map<int, bool> loadingStates = {};

  bool isLoading = false;
  int subscribedId = 0;
  List<Plan> userplanlist = [];

  // void _switchMonth() {
  //   setState(() {
  //     isMonth = !isMonth;
  //   });
  // }

  List<SubscriptionPlan> planListData = [];
  int lastSelectedPlanName = 0;
  Map<String, dynamic> verificationCount = {};
  Map<String, dynamic> postPropertyCount = {};
  int? role;
  // List<Map<String, dynamic>> faqList = [];

  // void fetchFAQCategories() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   String? jsonPlan = await prefs.getString('plans');
  //   String? user_details = await prefs.getString('user_details') ?? '';

  //   if (jsonPlan != null || user_details != null) {
  //     List<dynamic> plandata = jsonDecode(jsonPlan!);

  //     setState(() {
  //       planListData = plandata
  //           .map((map) => SubscriptionPlan.fromJson(map))
  //           // .toSet()
  //           .toList();
  //       isLogggedin = prefs.getBool('isLoggedIn') ?? false;
  //       //userDetails = UserData.fromJson(jsonDecode(user_details));
  //       subscribedId = prefs.getInt("subcription_id") ?? 0;
  //     });
  //     if (user_details != null && user_details.isNotEmpty) {
  //   try {
  //     userDetails = UserData.fromJson(jsonDecode(user_details));
  //   } catch (e) {
  //     print("Error decoding user_details: $e");
  //     userDetails = null; // Handle invalid data gracefully
  //   }
  // }
  //   }
  //   // Safely decode user_details

  // }

  void fetchFAQCategories() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonPlan = prefs.getString('plans');
    String? user_details = prefs.getString('user_details') ?? '';
    String? subscribedPlansJson = prefs.getString('subscribed_plans');

    if (jsonPlan != null) {
      List<dynamic> plandata = jsonDecode(jsonPlan);

      setState(() {
        planListData =
            plandata.map((map) => SubscriptionPlan.fromJson(map)).toList();
        isLogggedin = prefs.getBool('isLoggedIn') ?? false;
        if (isLogggedin) {
          _getAuthPlanlist();
        }
      });
    }

    // Safely decode user_details
    if (user_details.isNotEmpty) {
      try {
        userDetails = UserData.fromJson(jsonDecode(user_details));
      } catch (e) {
        print("Error decoding user_details: $e");
        userDetails = null; // Handle invalid data gracefully
      }
    }

    // Fetch subscribedId from subscribed_plans
    if (subscribedPlansJson != null && subscribedPlansJson.isNotEmpty) {
      try {
        Map<String, dynamic> subscribedPlans = jsonDecode(subscribedPlansJson);
        subscribedId = subscribedPlans['id'] ?? 0; // Extract id safely
        print("Subscribed ID: $subscribedId");
      } catch (e) {
        print("Error decoding subscribed_plans: $e");
        subscribedId = 0; // Default to 0 if decoding fails
      }
    } else {
      subscribedId = 0; // Default if no data
    }

    role = await getUserRole();
  }

  Future<int?> getUserRole() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_role'); // Returns 1 for Owner, 2 for Tenant
  }

  void loadLimits() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? verificationString = prefs.getString("verificationCount");
    String? postPropertyString = prefs.getString("postPropertyCount");

    if (verificationString != null) {
      verificationCount = jsonDecode(verificationString);
    }

    if (postPropertyString != null) {
      postPropertyCount = jsonDecode(postPropertyString);
    }

    setState(() {}); // Refresh UI
  }

  Future<void> _getAuthPlanlist() async {
    setState(() {
      isLoading = true;
    });
    var response = await WebService.getUserPlanList();
    userplanlist = response.plans;
    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchFAQCategories();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    loadLimits();
  }

  @override
  Widget build(BuildContext context) {
    // List<SubscriptionPlan> planList = planListData.where((plan) {
    //   print(
    //       "Checking plan: ${plan.name}, durationType: '${plan.durationType}'"); // Debug print
    //   return isMonth
    //       ? plan.durationType.trim().toLowerCase() == "monthly"
    //       : plan.durationType.trim().toLowerCase() == "yearly";
    // }).toList();
    List<dynamic> planList = !isLogggedin ? planListData : userplanlist;
    // List<dynamic> planList = list.where((plan) {
    //   print(
    //       "Checking plan: ${plan.name}, durationType: '${plan.durationType}'"); // Debug print
    //   return
    //   isMonth
    //       ? plan.durationType!.trim().toLowerCase() == "monthly"
    //       :
    //        plan.durationType!.trim().toLowerCase() == "yearly";
    // }).toList();

    print("Filtered Plan List: ${planList.length}");
    return Scaffold(
      appBar: CustomAppBarHeader(
        isBottomMenu: widget.isBottomMenu,
        onDashBoardBack: widget.onDashBoardBack,
      ),
      body: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Column(
          children: [
            RichText(
                text: TextSpan(
                    text: 'Subscription',
                    style: AppTextStyles.subscriptionTitle,
                    children: [
                  TextSpan(
                      text: ' Plans',
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w600,
                        fontSize: 20.px,
                        color: AppColors.secondary_color,
                      ))
                ])),
            SizedBox(
              height: 10,
            ),
            //
            //
            Text(
                role == 2
                    ? 'Perfect for tenants looking for verified properties and additional rental benefits.'
                    : role == 1
                        ? 'Choose a right plan to showcase and manage your listings effectively.'
                        : 'Find your next home faster. Get a plan that gives you full access and direct connections.',
                textAlign: TextAlign.center,
                style: AppTextStyles.subscriptionHeading),
            SizedBox(
              height: 10,
            ),
            // Column(
            //   crossAxisAlignment: CrossAxisAlignment.start,
            //   children: [
            //     Text(
            //       "Verification limit: ${verificationCount['verificationRemainingCount']} / ${ verificationCount['verificationTotalCount'] ?? '0'}",
            //       style: AppTextStyles.subscriptionHeading
            //     ),
            //     role == 1 ?
            //     Text(
            //       "Post property limit: ${postPropertyCount['postPropertyRemainingCount']} / ${postPropertyCount['postPropertyTotalCount'] ?? '0'}",
            //       style: AppTextStyles.subscriptionHeading
            //     ):SizedBox.shrink(),
            //   ],
            // ),

            // _tabMonthYear(!isMonth),
            //
            //
            SizedBox(
              height: 10,
            ),
            Expanded(
                child: ListView.separated(
                    itemBuilder: (context, index) {
                      Logger().d("planlistid====>${planList[index].id}");
                      Logger().d("subscritpid====>${subscribedId}");
                      bool isActive = subscribedId == planList[index].id;
                      List<dynamic> featureList =
                          planList[index].featuresImage!;
                      // bool isNextLevel =
                      //     index > 0 && subscribedId == planList[index - 1].id;
                      // bool isPreviousPurchased = index <
                      //     planList
                      //         .indexWhere((plan) => plan.id == subscribedId);

                      String buttonText;
                      Color buttonColor;
                      bool isClickable;

                      // if (isActive) {
                      //   buttonText = "Active";
                      //   buttonColor = Colors.green;
                      //   isClickable = false;
                      // } else if (isNextLevel) {
                      //   buttonText = "Upgrade";
                      //   buttonColor = AppColors.secondary_color;
                      //   isClickable = true;
                      // } else if (isPreviousPurchased) {
                      //   buttonText = "Buy now";
                      //   buttonColor = Colors.grey;
                      //   isClickable = false;
                      // } else {
                      //   buttonText = "Buy now";
                      //   buttonColor = AppColors.secondary_color;
                      //   isClickable = true;
                      // }
                      if (isActive) {
                        buttonText = "Current Plan";
                        buttonColor = Colors.green;
                        isClickable = false;
                      } else if (planList[index].disabled != null &&
                          planList[index].disabled) {
                        buttonText = "Upgrade Plan";
                        buttonColor = Colors.grey;
                        isClickable = false;
                      } else {
                        buttonText =
                            isLogggedin ? "Upgrade Plan" : "Upgrade Plan";
                        buttonColor = AppColors.secondary_color;
                        isClickable = true;
                      }
                      return InkWell(
                        onTap: () {
                          Logger().d(planList[index].durationType);
                          Get.to(
                            SubscriptionDetail(
                              selectedIndex: index,
                              selectedType: planList[index].durationType,
                              subdata: planList,
                            ),
                            transition: Transition
                                .rightToLeft, // Choose from various transition options
                            duration: Duration(milliseconds: 500),
                          );
                        },
                        child: Container(
                          height: 200,
                          child: Stack(
                            children: [
                              Container(
                                  // color: Colors.amber,
                                  decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: AppColors.secondary_color)),
                                  height: 180,
                                  width: MediaQuery.of(context).size.width,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 25),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(children: [
                                            SvgPicture.network(
                                              height: 30,
                                              planList[index].image ?? '',
                                              fit: BoxFit.cover,
                                            ),
                                            SizedBox(
                                              width: 10,
                                            ),
                                            Text(
                                              "${planList[index].name}",
                                              style: AppTextStyles.planName,
                                            )
                                          ]),
                                          Text(
                                            planList[index].price == '0'
                                                ? 'Free Plan'
                                                : '₹ ${planList[index].price}/Month',
                                            style: AppTextStyles.planPrice,
                                          )
                                        ],
                                      ),
                                      Divider(),
                                      Container(
                                        // color: Colors.amber,
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.9,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Column(
                                              children: featureList
                                                  .take(2)
                                                  .map((feature) {
                                                // bool isIncluded = !feature.toLowerCase().contains("not included");
                                                return Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 6),
                                                  child: Row(
                                                    children: [
                                                      Image.network(
                                                        feature.image!,
                                                        height: 23,
                                                        width: 23,
                                                      ),
                                                      SizedBox(width: 8),
                                                      Expanded(
                                                        child: Text(
                                                          feature.text!,
                                                          style: TextStyle(
                                                              fontSize: 14,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  )),
                              Positioned(
                                bottom: 0,
                                right: 20,
                                child: InkWell(
                                  onTap: isClickable
                                      ? () {
                                          _handlePayment(
                                              index, planList[index]);
                                        }
                                      : null,
                                  child: Container(
                                    height: 50,
                                    width: 160,
                                    decoration: BoxDecoration(
                                      color: buttonColor,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: loadingStates[index] == true
                                          ? CircularProgressIndicator(
                                              color: Colors.white,
                                            )
                                          : Text(
                                              buttonText,
                                              style: GoogleFonts.nunito(
                                                  color: Colors.white,
                                                  fontSize: 16),
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                              if (subscribedId == planList[index].id &&
                                  isLogggedin)
                                Positioned(
                                  bottom: 0,
                                  left: 20,
                                  child: InkWell(
                                    onTap: () {
                                      Get.to(
                                        AddOnScreen(propertyId: 0,pgCount: 0,isPgPaymentCheck: true,pgTotalCount:0),
                                        transition: Transition
                                            .rightToLeft, // Choose from various transition options
                                        duration: Duration(milliseconds: 500),
                                      );
                                    },
                                    child: Container(
                                      height: 50,
                                      width: 100,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary_color,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: Text(
                                          "Add-ons",
                                          style: GoogleFonts.nunito(
                                              color: Colors.white,
                                              fontSize: 16),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                            ],
                          ),
                        ),
                      );
                    },
                    separatorBuilder: (context, index) => Container(
                          height: 10,
                        ),
                    itemCount: planList.length))
          ],
        ),
      ),
    );
  }

  // Widget _tabMonthYear(bool isMonth) {
  //   return Container(
  //     padding: EdgeInsets.symmetric(horizontal: 10.0),
  //     height: 46,
  //     width: 272,
  //     decoration: BoxDecoration(
  //         borderRadius: BorderRadius.circular(8.0),
  //         color: Colors.black.withOpacity(0.05)),
  //     child: Row(
  //       children: [
  //         InkWell(
  //           onTap: () {
  //             _switchMonth();
  //           },
  //           child: Container(
  //             height: 36,
  //             width: 126,
  //             decoration: isMonth
  //                 ? BoxDecoration(
  //                     color: Colors.white,
  //                     borderRadius: BorderRadius.circular(8.0))
  //                 : null,
  //             child: Center(
  //               child: Text('Monthly',
  //                   style: isMonth
  //                       ? GoogleFonts.nunito(
  //                           fontWeight: FontWeight.w600,
  //                           fontSize: 18.px,
  //                           color: AppColors.secondary_color)
  //                       : GoogleFonts.nunito(
  //                           fontWeight: FontWeight.w400,
  //                           fontSize: 18.px,
  //                           color: Colors.black)),
  //             ),
  //           ),
  //         ),
  //         InkWell(
  //           onTap: () {
  //             _switchMonth();
  //           },
  //           child: Container(
  //             height: 36,
  //             width: 126,
  //             decoration: !isMonth
  //                 ? BoxDecoration(
  //                     color: Colors.white,
  //                     borderRadius: BorderRadius.circular(8.0))
  //                 : null,
  //             child: Center(
  //               child: Text('Annual',
  //                   style: !isMonth
  //                       ? GoogleFonts.nunito(
  //                           fontWeight: FontWeight.w600,
  //                           fontSize: 18.px,
  //                           color: AppColors.secondary_color)
  //                       : GoogleFonts.nunito(
  //                           fontWeight: FontWeight.w400,
  //                           fontSize: 18.px,
  //                           color: Colors.black)),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  ///
  /// Handle payment for a given plan.
  ///
  /// Called when user clicks on a plan's "Pay Now" button.
  ///
  void _handlePayment(int index, dynamic plan) {
    Logger().d(plan);
    if (isLogggedin) {
      setState(() {
        loadingStates[index] = true; // Set loading for this item
      });

      var options = {
        'key': 'rzp_test_ZkLOvWs7XmF5xN',
        'amount': int.parse("${plan.price}") * 100,
        'currency': 'INR',
        'name': userDetails!.userDetails.firstName +
            " " +
            userDetails!.userDetails.lastName,
        'description': 'Subscription Payment for ${plan.name}',
        'prefill': {
          'contact': userDetails!.userDetails.mobileNo,
          'email': userDetails!.userDetails.email
        },
      };
      lastSelectedPlanName = plan.id;
      _razorpay.open(options);
    } else {
      Get.to(LoginSignup(),
          transition: Transition.rightToLeft,
          duration: Duration(milliseconds: 500));
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    // Do something when payment succeeds
    Logger().d(response.data);
    String paymentId = response.paymentId ?? "";
    SubscriptionPlan selectedPlan = planListData.firstWhere(
      (plan) => plan.id == lastSelectedPlanName,
      orElse: () => planListData.first, // Default in case of failure
    );
    String durationType = selectedPlan.durationType.trim().toLowerCase();
    String duration = selectedPlan.duration.toString().trim();
    String planName = selectedPlan.name;

    Logger().d(
      "Payment successful: $paymentId, Plan: $planName, Duration: $duration, Duration Type: $durationType",
    );

    var result = await WebService.postPayment(
        paymentId, durationType, duration, planName, context);
    Logger().d(result);
    if (result["status"] == "success") {
      Logger().d(userDetails!.roleDetails.role);
      setState(() {
        // isLoading = false;
        loadingStates.clear();
      });
      modals.showbottomModal(
        title: "Payment Successful!",
        imagePath: "assets/addonSuccess.png",
        message: "Your transaction is completed successfully",
        buttonText: "View My Plan",
        role: role,
        onButtonPressed: () {
          // _getAddons();
          Get.to(
            PaymentList(
              isBottomMenu: true,
              onDashBoardBack: () {
                Get.offAll(() => NewDashBoard(
                    isRegistered: true,
                    isTenant: role == 2 ? true : false,
                    isOwner: role == 1 ? true : false));
              },
            ),
            transition: Transition.rightToLeft,
            duration: Duration(milliseconds: 500),
          );
        },
      );
      // modals.showCustomBottomSheet(
      //   title: "Payment Successful",
      //   message: '',
      //   imagePath: "assets/sampleUse/sucess_tick.png",
      //   onConfirm: () {
      //     Get.offAll(() => NewDashBoard(
      //         isRegistered: true,
      //         isTenant: role == 2 ? true : false,
      //         isOwner: role == 1 ? true : false));
      //   },
      // );

      // Get.offAll(() => NewDashBoard(
      //     isRegistered: true,
      //     isTenant: userDetails!.roleDetails.role == 2 ? true : false,
      //     isOwner: userDetails!.roleDetails.role == 1 ? true : false));
    } else {
      setState(() {
        // isLoading = false;
        loadingStates.clear();
      });
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) async {
    // Do something when payment fails
    Logger().d(response.error);

    SubscriptionPlan selectedPlan = planListData.firstWhere(
      (plan) => plan.id == lastSelectedPlanName,
      orElse: () => planListData.first, // Default in case of failure
    );

    String durationType = selectedPlan.durationType.trim().toLowerCase();
    String duration = selectedPlan.duration.toString().trim();
    String planName = selectedPlan.name;
    String price = selectedPlan.price.toString();

    var result = await WebService.postFailedPayment(
        durationType, duration, planName, price);

    if (result["status"] == "success") {
      // modals.showCustomBottomSheet(
      //   title: "Payment Failed",
      //   message: '',
      //   imagePath: "assets/sampleUse/failed_image.png",
      //   onConfirm: () {
      //     Get.back();
      //   },
      // );
      modals.showbottomModal(
        title: "Payment Failed",
        imagePath: "assets/addon_paymentfailed.png",
        message:
            "The payment could not be completed\nThis may be due to a bank decline or an issue with the selected payment method.",
        buttonText: "Retry",
        role: role,
        onButtonPressed: () {
          Get.back();
        },
      );

      setState(() {
        loadingStates.clear();
      });
    } else {
      setState(() {
        loadingStates.clear();
      });
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // Do something when an external wallet was selected
    Logger().d(response.walletName);
  }
}
