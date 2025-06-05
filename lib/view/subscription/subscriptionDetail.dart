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
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/modal/userPlanList.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/dialogUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/subscription/addon_screen.dart' show AddOnScreen;
import 'package:who_we/view/subscription/paymentList.dart';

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
                  style: AppTextStyles.subscriptionTitle,
                  children: [
                    TextSpan(
                      text: ' Plans',
                      style: AppTextStyles.subscriptionTitle1,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Text(
                  role == 2
                      ? 'Perfect for tenants looking for verified properties and additional rental benefits.'
                      : 'Choose a plan that fits your listing needs. Ideal for property owners and agents.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 14.px,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  )),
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
                height: MediaQuery.of(context).size.height * 0.7,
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
                    List<dynamic> featureList = planList[index].featuresImage!;

                    String buttonText;
                    Color buttonColor;
                    bool isClickable;

                    if (isActive) {
                      buttonText = "Current Plan";
                      buttonColor = AppColors.primary_color;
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
                    return
                        // Container(
                        //   padding:
                        //       EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                        //   decoration: BoxDecoration(
                        //     borderRadius: BorderRadius.circular(12),
                        //     border: Border.all(color: AppColors.secondary_color),
                        //   ),
                        //   child: Column(
                        //     crossAxisAlignment: CrossAxisAlignment.center,
                        //     children: [
                        //       Row(
                        //         mainAxisAlignment: MainAxisAlignment.center,
                        //         children: [
                        //           SvgPicture.network(
                        //             height: 30,
                        //             planList[index].image ?? '',
                        //             fit: BoxFit.cover,
                        //           ),
                        //           SizedBox(width: 10),
                        //           Text(
                        //             "${planList[index].name}",
                        //             style: AppTextStyles
                        //                               .planName,
                        //           ),
                        //         ],
                        //       ),
                        //       SizedBox(height: 5),
                        //       Text(
                        //         '${planList[index].description}',
                        //         textAlign: TextAlign.center,
                        //         style:AppTextStyles
                        //                               .subscriptionHeading,
                        //       ),
                        //       SizedBox(height: 5),
                        //       //SizedBox(height: 10),
                        //       Divider(),
                        //       SizedBox(height: 5),
                        //       Text(
                        //         "₹ ${planList[index].price}",
                        //         style: GoogleFonts.nunito(
                        //           color: AppColors.secondary_color,
                        //           fontSize: 30,
                        //         ),
                        //       ),
                        //       SizedBox(height: 5),
                        //       Divider(),
                        //       SizedBox(height: 5),
                        //       SizedBox(
                        //         height: MediaQuery.of(context).size.height * 0.35,
                        //         child: ListView(
                        //           shrinkWrap: true,
                        //           children: featureList
                        //               .map((feature) => Padding(
                        //                     padding: const EdgeInsets.symmetric(
                        //                         vertical: 10),
                        //                     child: Row(
                        //                       children: [
                        //                         // Image.asset(AppImages().checked),
                        //                         // SizedBox(width: 10),
                        //                         SizedBox(
                        //                           width: MediaQuery.of(context)
                        //                                   .size
                        //                                   .width *
                        //                               0.68,
                        //                           child: Text(
                        //                             feature,
                        //                             overflow: TextOverflow.clip,
                        //                             style: AppTextStyles.features
                        //                           ),
                        //                         ),
                        //                       ],
                        //                     ),
                        //                   ))
                        //               .toList(),
                        //         ),
                        //       ),
                        //       SizedBox(
                        //         height: 5,
                        //       ),
                        //       Row(
                        //         mainAxisAlignment:
                        //            isActive
                        //                 ? MainAxisAlignment.spaceBetween
                        //                 : MainAxisAlignment.center,
                        //         children: [
                        //           if(isActive  && isLogggedin)
                        //           Expanded(
                        //             child: InkWell(
                        //               onTap:()=>   Get.to(
                        //                     AddOnScreen(),
                        //                     transition: Transition
                        //                         .rightToLeft, // Choose from various transition options
                        //                     duration: Duration(milliseconds: 500),
                        //                   ) ,
                        //               child: Container(
                        //                   height: 50,
                        //                   width: 150,
                        //                   padding: EdgeInsets.symmetric(
                        //                       horizontal: 15, vertical: 12),
                        //                   decoration: BoxDecoration(
                        //                     color: AppColors.primary_color,
                        //                     borderRadius: BorderRadius.circular(12),
                        //                   ),
                        //                   child: Center(
                        //                       child:Text(
                        //                               'Add-ons',
                        //                               style: GoogleFonts.nunito(
                        //                                   color: Colors.white,
                        //                                   fontSize: 16),
                        //                             )),
                        //                 ),
                        //             ),
                        //           ),
                        //          SizedBox(width: 10,),
                        //           Expanded(
                        //             child: InkWell(
                        //               onTap: isClickable
                        //                   ? () {
                        //                       if (isLogggedin) {
                        //                         setState(() {
                        //                           isLoading = true;
                        //                         });
                        //                         var options = {
                        //                           'key':
                        //                               'rzp_test_ZkLOvWs7XmF5xN', // Replace with your Razorpay Key ID
                        //                           'amount': int.parse(
                        //                                   "${planList[index].price}") *
                        //                               100, // Convert to paisa
                        //                           'currency': 'INR',
                        //                           'name': userDetails!
                        //                                   .userDetails.firstName +
                        //                               " " +
                        //                               userDetails!
                        //                                   .userDetails.lastName,
                        //                           'description':
                        //                               'Subscription Payment for ${planList[index].name}',
                        //                           'prefill': {
                        //                             'contact': userDetails!
                        //                                 .userDetails.mobileNo,
                        //                             'email':
                        //                                 userDetails!.userDetails.email
                        //                           },
                        //                         };
                        //                         lastSelectedPlanName =
                        //                             planList[index].id;
                        //                         _razorpay.open(options);
                        //                       } else {
                        //                         Get.to(
                        //                           LoginSignup(),
                        //                           transition: Transition
                        //                               .rightToLeft, // Choose from various transition options
                        //                           duration:
                        //                               Duration(milliseconds: 500),
                        //                         );
                        //                       }
                        //                       // SnackBarUtils.showSuccessSnackBar(
                        //                       //     context, "New purchase has been done!");
                        //                     }
                        //                   : null,
                        //               child: Container(
                        //                 height: 50,
                        //                 width: 150,
                        //                 padding: EdgeInsets.symmetric(
                        //                     horizontal: 15, vertical: 12),
                        //                 decoration: BoxDecoration(
                        //                   color: buttonColor,
                        //                   borderRadius: BorderRadius.circular(12),
                        //                 ),
                        //                 child: Center(
                        //                     child: isLoading
                        //                         ? CircularProgressIndicator()
                        //                         : Text(
                        //                             buttonText,
                        //                             style: GoogleFonts.nunito(
                        //                                 color: Colors.white,
                        //                                 fontSize: 16),
                        //                           )),
                        //               ),
                        //             ),
                        //           ),
                        //         ],
                        //       )
                        //     ],
                        //   ),
                        // );

                        Container(
                      height: MediaQuery.of(context).size.height,
                      margin:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          // alignment: Alignment.bottomLeft,
                          colorFilter: ColorFilter.mode(
                            Colors.white.withOpacity(
                                0.3), // Adjust opacity to make it lighter
                            BlendMode.srcATop,
                          ),
                          image: AssetImage(
                            planList[index].name == 'Bronze'
                                ? "assets/SP_Basic_BG.png"
                                : planList[index].name == 'Silver'
                                    ? "assets/SP_Plus_BG.png"
                                    : "assets/SP_Premium_BG.png",
                          ),
                          fit: BoxFit.cover,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: planList[index].name == 'Bronze'
                                ? Color(0XFFEBAA77)
                                : planList[index].name == 'Silver'
                                    ? Color(0XFFD5D4D4)
                                    : Color(0XFFF0E37F),
                            width: 2),
                        gradient: planList[index].name == 'Bronze'
                            ? LinearGradient(
                                colors: [Color(0XFFFFFFFF), Color(0XFFFFE2CB)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter)
                            : planList[index].name == 'Silver'
                                ? LinearGradient(
                                    colors: [
                                        Color(0XFFFFFFFF),
                                        Color(0XFFE1E1E1)
                                      ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter)
                                : LinearGradient(
                                    colors: [
                                        Color(0XFFFFFFFF),
                                        Color(0XFFFFF7C3)
                                      ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orangeAccent.withOpacity(0.1),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          // Top Avatar + Title
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    //shape: BoxShape.circle,
                                    color: Color(0XFFE3E9FF),
                                    border: Border.all(
                                      color: AppColors.secondary_color,
                                    )),
                                child: SvgPicture.asset(
                                  role == 2
                                      ? 'assets/Subscription Plan - tenant icon.svg'
                                      : 'assets/plan.svg',
                                  height: 50,
                                  width: 30,
                                ),
                              ),
                              Text(
                                planList[index].name ?? '',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.secondary_color,
                                ),
                              ),
                              SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.1),
                            ],
                          ),
                          // SizedBox(height: 10),

                          // Center Illustration
                          Image.asset(
                            planList[index].name == 'Bronze'
                                ? 'assets/Subcription plan_Basic.png'
                                : planList[index].name == 'Silver'
                                    ? 'assets/Subcription plan_Plus.png'
                                    : 'assets/Subcription plan_Premium (1).png', // replace with actual image URL
                            height: 175,
                            width: planList[index].name == 'Gold' ? 220 : 175,
                            //fit: BoxFit.fill,
                          ),

                          //SizedBox(height: 12),

                          // Price Tag
                          Container(
                            padding:
                                EdgeInsets.all(2), // Thickness of the border
                            decoration: BoxDecoration(
                              gradient: SweepGradient(
                                colors: [
                                  Color(0XFF1821C4),
                                  Color(0XFF18A2C4),
                                  Color(0XFFFFE62C),
                                  Color(0XFFFFA96F),
                                  Color(0XFF1821C4)
                                ],
                                tileMode: TileMode.mirror,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white, // Inner background color
                                borderRadius: BorderRadius.circular(
                                    8), // Slightly smaller radius
                              ),
                              child: Text(
                                planList[index].price == '0'
                                    ? 'Free Plan'
                                    : '₹ ${planList[index].price}/Month',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.deepPurple,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          //SizedBox(height: 12),

                          // Feature List with Icons
                          Column(
                            children: featureList.map((feature) {
                              // bool isIncluded = !feature.toLowerCase().contains("not included");
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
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
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),

                          //SizedBox(height: 20),

                          // Start Plan Button
                          Row(
                            mainAxisAlignment: isActive
                                ? MainAxisAlignment.spaceBetween
                                : MainAxisAlignment.center,
                            children: [
                              if (isActive && isLogggedin)
                                Expanded(
                                  child: InkWell(
                                    onTap: () => Get.to(
                                      AddOnScreen(),
                                      transition: Transition
                                          .rightToLeft, // Choose from various transition options
                                      duration: Duration(milliseconds: 500),
                                    ),
                                    child: Container(
                                      height: 50,
                                      width: 150,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 15, vertical: 12),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondary_color,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                          child: Text(
                                        'Add-ons',
                                        style: GoogleFonts.nunito(
                                            color: Colors.white, fontSize: 16),
                                      )),
                                    ),
                                  ),
                                ),
                              SizedBox(
                                width: 10,
                              ),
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
                                                'email': userDetails!
                                                    .userDetails.email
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
        modals.showbottomModal(
        title: "Payment Successful!",
        imagePath: "assets/addonSuccess.png",
        message: "Your transaction was completed successfully",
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
      // Get.offAll(() => NewDashBoard(
      //     isRegistered: true,
      //     isTenant: role == 2 ? true : false,
      //     isOwner: role == 1 ? true : false));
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
      // modals.showCustomBottomSheet(
      //   title: "Payment Failed",
      //   message: result["message"],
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
