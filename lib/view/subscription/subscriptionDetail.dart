import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/imageconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/modal/userPlanList.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/dialogUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/subscription/addon_screen.dart' show AddOnScreen;

class SubscriptionDetail extends StatefulWidget {
  final int selectedIndex;
  final String selectedType;
  final dynamic subdata;
  const SubscriptionDetail(
      {super.key,
      required this.selectedIndex,
      required this.selectedType,
      this.subdata});

  @override
  State<SubscriptionDetail> createState() => _SubscriptionDetailState();
}

class _SubscriptionDetailState extends State<SubscriptionDetail> {
  PageController _pageController = PageController();
  int _currentPage = 0;
  late Razorpay _razorpay;
  UserData? userDetails;
  bool isMonth = true;
  int lastSelectedPlanName = 0;
  bool isLogggedin = false;

  bool isLoading = false;
  int subscribedId = 0;
  Map<int, bool> loadingStates = {};
  late int currentIndex;
  List<Plan> userplanlist = [];
  int? role;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    fetchFAQCategories();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    isMonth = widget.selectedType == "yearly";
  }

  List<dynamic> planListData = [];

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
        // Filter data based on selected tab (Monthly or Annual)
        if (isLogggedin) {
          setState(() {
            userplanlist = widget.subdata;
          });
          // _getAuthPlanlist();
        }
        List<dynamic> list = !isLogggedin ? planListData : userplanlist;

        planListData = list
            .where((plan) => plan.durationType == widget.selectedType)
            .toList();

        // Set the correct index for the selected tab's list
        _currentPage =
            widget.selectedIndex >= list.length ? 0 : widget.selectedIndex;

        _pageController = PageController(initialPage: _currentPage);

        // Ensure the page controller starts on the correct index
        Future.delayed(Duration(milliseconds: 100), () {
          _pageController.jumpToPage(_currentPage);
        });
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

  Widget _buildDotIndicator(int length) {
    return SmoothPageIndicator(
      controller: _pageController,
      count: length,
      effect: WormEffect(
        dotHeight: 8,
        dotWidth: 8,
        activeDotColor: AppColors.secondary_color,
        dotColor: Colors.grey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<dynamic> planList = !isLogggedin ? planListData : userplanlist;

    // List<dynamic> planList = list.where((plan) {
    //   print(
    //       "Checking plan: ${plan.name}, durationType: '${plan.durationType}'"); // Debug print
    //   return isMonth
    //       ? plan.durationType.trim().toLowerCase() == "monthly"
    //       : plan.durationType.trim().toLowerCase() == "yearly";
    // }).toList();

    return Scaffold(
      appBar: CustomAppBarHeader(),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              RichText(
                text: TextSpan(
                  text: 'Subscription',
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w600,
                    fontSize: 20.px,
                    color: AppColors.secondary_color,
                  ),
                  children: [
                    TextSpan(
                      text: ' Plans',
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w600,
                        fontSize: 20.px,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Text(
                role == 2 ?
                'Perfect for tenants looking for verified properties and additional rental benefits.'
                :'Choose a plan that fits your listing needs. Ideal for property owners and agents.',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w500,
                  fontSize: 14.px,
                  color: Colors.black.withOpacity(.50),
                ),
              ),
              // SizedBox(
              //   height: 10,
              // ),

              // _tabMonthYear(isMonth),
              //
              //
              //    SizedBox(
              //   height: 10,
              // ),
              SizedBox(height: 15),

              SizedBox(
                height: MediaQuery.of(context).size.height * 0.73,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: planList.length,
                  onPageChanged: (int index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    bool isActive =
                        subscribedId == planList[index].id && isLogggedin;
                    List<String> featureList = planList[index].features!;

                    String buttonText;
                    Color buttonColor;
                    bool isClickable;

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
                      buttonText = isLogggedin ? "Upgrade Plan" : "Upgrade Plan";
                      buttonColor = AppColors.secondary_color;
                      isClickable = true;
                    }
                    return Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.secondary_color),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.network(
                                height: 30,
                                planList[index].image ?? '',
                                fit: BoxFit.cover,
                              ),
                              SizedBox(width: 10),
                              Text(
                                "${planList[index].name}",
                                style: GoogleFonts.nunito(
                                  color: Colors.black,
                                  fontSize: 20,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 5),
                          Text(
                            '${planList[index].description}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w500,
                              fontSize: 14.px,
                              color: Colors.black.withOpacity(.50),
                            ),
                          ),
                          SizedBox(height: 5),
                          //SizedBox(height: 10),
                          Divider(),
                          SizedBox(height: 5),
                          Text(
                            "₹ ${planList[index].price}",
                            style: GoogleFonts.nunito(
                              color: AppColors.secondary_color,
                              fontSize: 30,
                            ),
                          ),
                          SizedBox(height: 5),
                          Divider(),
                          SizedBox(height: 5),
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.35,
                            child: ListView(
                              shrinkWrap: true,
                              children: featureList
                                  .map((feature) => Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                        child: Row(
                                          children: [
                                            // Image.asset(AppImages().checked),
                                            // SizedBox(width: 10),
                                            SizedBox(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.68,
                                              child: Text(
                                                feature,
                                                overflow: TextOverflow.clip,
                                                style: GoogleFonts.nunito(
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.black
                                                      .withOpacity(0.8),
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ))
                                  .toList(),
                            ),
                          ),
                          SizedBox(
                            height: 5,
                          ),
                          Row(
                            mainAxisAlignment:
                               isActive 
                                    ? MainAxisAlignment.spaceBetween
                                    : MainAxisAlignment.center,
                            children: [
                              if(isActive  && isLogggedin)
                              Expanded(
                                child: InkWell(
                                  onTap:()=>   Get.to(
                                        AddOnScreen(),
                                        transition: Transition
                                            .rightToLeft, // Choose from various transition options
                                        duration: Duration(milliseconds: 500),
                                      ) ,
                                  child: Container(
                                      height: 50,
                                      width: 150,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 15, vertical: 12),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary_color,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                          child:Text(
                                                  'Add-ons',
                                                  style: GoogleFonts.nunito(
                                                      color: Colors.white,
                                                      fontSize: 16),
                                                )),
                                    ),
                                ),
                              ),
                             SizedBox(width: 10,),
                              Expanded(
                                child: InkWell(
                                  onTap: isClickable
                                      ? () {
                                          if (isLogggedin) {
                                            setState(() {
                                              isLoading = true;
                                            });
                                            var options = {
                                              'key':
                                                  'rzp_test_ZkLOvWs7XmF5xN', // Replace with your Razorpay Key ID
                                              'amount': int.parse(
                                                      "${planList[index].price}") *
                                                  100, // Convert to paisa
                                              'currency': 'INR',
                                              'name': userDetails!
                                                      .userDetails.firstName +
                                                  " " +
                                                  userDetails!
                                                      .userDetails.lastName,
                                              'description':
                                                  'Subscription Payment for ${planList[index].name}',
                                              'prefill': {
                                                'contact': userDetails!
                                                    .userDetails.mobileNo,
                                                'email':
                                                    userDetails!.userDetails.email
                                              },
                                            };
                                            lastSelectedPlanName =
                                                planList[index].id;
                                            _razorpay.open(options);
                                          } else {
                                            Get.to(
                                              LoginSignup(),
                                              transition: Transition
                                                  .rightToLeft, // Choose from various transition options
                                              duration:
                                                  Duration(milliseconds: 500),
                                            );
                                          }
                                          // SnackBarUtils.showSuccessSnackBar(
                                          //     context, "New purchase has been done!");
                                        }
                                      : null,
                                  child: Container(
                                    height: 50,
                                    width: 150,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 15, vertical: 12),
                                    decoration: BoxDecoration(
                                      color: buttonColor,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                        child: isLoading
                                            ? CircularProgressIndicator()
                                            : Text(
                                                buttonText,
                                                style: GoogleFonts.nunito(
                                                    color: Colors.white,
                                                    fontSize: 16),
                                              )),
                                  ),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 10),
              // Add the dot indicator here
              _buildDotIndicator(planList.length),
              SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  void _handlePayment(int index, SubscriptionPlan plan) {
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

  void _switchMonth() {
    setState(() {
      isMonth = !isMonth;
    });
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

  Widget _tabMonthYear(bool isMonth) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      height: 46,
      width: 272,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.0),
          color: Colors.black.withOpacity(0.05)),
      child: Row(
        children: [
          Container(
            height: 36,
            width: 126,
            decoration: widget.selectedType == "monthly"
                ? BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.0))
                : null,
            child: Center(
              child: Text('Monthly',
                  style: widget.selectedType == "monthly"
                      ? GoogleFonts.nunito(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: AppColors.secondary_color)
                      : GoogleFonts.nunito(
                          fontWeight: FontWeight.w400,
                          fontSize: 18,
                          color: Colors.black)),
            ),
          ),
          Container(
            height: 36,
            width: 126,
            decoration: widget.selectedType == "yearly"
                ? BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.0))
                : null,
            child: Center(
              child: Text('Annual',
                  style: widget.selectedType == "yearly"
                      ? GoogleFonts.nunito(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: AppColors.secondary_color)
                      : GoogleFonts.nunito(
                          fontWeight: FontWeight.w400,
                          fontSize: 18,
                          color: Colors.black)),
            ),
          ),
        ],
      ),
    );
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    // Do something when payment succeeds
    Logger().d(response.data);
    String paymentId = response.paymentId ?? "";
    List<Plan> list = userplanlist;
    Plan selectedPlan = list.firstWhere(
      (plan) => plan.id == lastSelectedPlanName,
      orElse: () => list.first, // Default in case of failure
    );
    String durationType = selectedPlan.durationType!.trim().toLowerCase();
    String duration = selectedPlan.duration.toString().trim();
    String planName = selectedPlan.name!;

    Logger().d(
      "Payment successful: $paymentId, Plan: $planName, Duration: $duration, Duration Type: $durationType",
    );
     role = await getUserRole();
    var result = await WebService.postPayment(
        paymentId, durationType, duration, planName, context);
    Logger().d(result);
    if (result["status"] == "success") {
      SnackBarUtils.showSuccessSnackBar(context, result["message"]);
      Logger().d(userDetails!.roleDetails.role);
      setState(() {
        isLoading = false;
      });
      Get.offAll(() => NewDashBoard(
          isRegistered: true,
          isTenant: role == 2 ? true : false,
          isOwner: role == 1 ? true : false));
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) async {
    // Do something when payment fails
    Logger().d(response.error);
    List<Plan> list = userplanlist;

    Plan selectedPlan = list.firstWhere(
      (plan) => plan.id == lastSelectedPlanName,
      orElse: () => list.first, // Default in case of failure
    );

    String durationType = selectedPlan.durationType!.trim().toLowerCase();
    String duration = selectedPlan.duration.toString().trim();
    String planName = selectedPlan.name!;
    String price = selectedPlan.price.toString();

    var result = await WebService.postFailedPayment(
        durationType, duration, planName, price);

    if (result["status"] == "success") {
      modals.showCustomBottomSheet(
        title: "Payment Failed",
        message: result["message"],
        imagePath: "assets/sampleUse/failed_image.png",
        onConfirm: () {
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
