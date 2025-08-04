import 'dart:async';
import 'dart:convert';
import 'package:ai_barcode_scanner/ai_barcode_scanner.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/modal/propertyDetailModal.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart' show Enrolling;
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/custom_dialog_box.dart';
import 'package:who_we/utils/dialogUtils.dart';
import 'package:who_we/utils/enrollmentForm.dart';
import 'package:who_we/utils/newVerifyContainer.dart';
import 'package:who_we/utils/responsiveUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/new_enrollment_preview.dart';
import 'package:who_we/view/new_verify_formpreview.dart';
import 'package:who_we/view/propertydetails.dart';
import 'package:who_we/view/subscription/mypaymentsList.dart';
import 'package:who_we/view/subscription/paymentList.dart';
import 'package:who_we/widgets/customLoader.dart';

class OwnerVerficationList extends StatefulWidget {
  final int homeFilterIndex;
  final int tabIndex;
  final bool isBottomMenu;
  final VoidCallback? onDashBoardBack;
  const OwnerVerficationList(
      {super.key,
      required this.homeFilterIndex,
      required this.tabIndex,
      required this.isBottomMenu,
      this.onDashBoardBack});

  @override
  State<OwnerVerficationList> createState() => _OwnerVerficationListState();
}

class _OwnerVerficationListState extends State<OwnerVerficationList>
    with TickerProviderStateMixin {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // int currentindex = 1;

  // int previewIndex = 1;
  int tabIndex = 1;
  late int homeFilterIndex;
  late int commercialFilterIndex;
  int selectedIndex = 4;

  late Commercial homeVerificationList;
  late Commercial commercialVerificationList;
  Commercial? pgVerificationList;
  late int pgFilterIndex;
  bool isLoading = false;
  late TabController _tabController;
  // TextEditingController controller = TextEditingController();
  // Completer<String?> completer = Completer();
  late TextEditingController _startDate;
  late TextEditingController _endDate;
  late TextEditingController _planType;
  late TextEditingController _selectedRoomCategoryType;
  bool _isChecked = false;
  late List<bool> selectedStatuses;
  late Razorpay _razorpay;

  void _handleCheckboxChanged(bool value) {
    setState(() {
      _isChecked = value;
    });
  }

  bool _isLoading = true;

  List<Map<String, dynamic>> options = [
    {
      'icon': 'assets/updatedIcons/hovee_rent_app_pending.svg',
      'title': 'Processing'
    },
    {
      'icon': 'assets/updatedIcons/hovee_rent_app_accepted.svg',
      'title': 'Accepted'
    },
    {
      'icon': 'assets/updatedIcons/hovee_rent_app_query.svg',
      'title': 'Queried'
    },
    {
      'icon': 'assets/updatedIcons/hovee_rent_app_rejected.svg',
      'title': 'Rejected'
    },
    {'icon': '', 'title': 'All'}
  ];
  Future<Verificationlist>? _verificationFuture;
  Map<String, dynamic> verificationCount = {};
  Map<String, dynamic> postPropertyCount = {};
  bool? ratingPaymentStatus;
  // index of "All"
  // for single selection if needed

// last one is "Select all"

  // Pending? verificationItem;

  late TextEditingController _selectedRoommCategoryType;

  static PropertyDetail? propertyDetail;

  bool loadingStates = false;

  bool isLogggedin = false;

  int paymentPrice = 0;

  UserData? userDetails;

  late Verification tenantRatingPaymentData;

  String? planName;

  int? role;
  @override
  void initState() {
    super.initState();
    print("gettimg indec value==>${widget.tabIndex}");
    print("gettimg hokjefileter value==>${widget.homeFilterIndex}");
    selectedStatuses =
        List.filled(options.length, true); // All selected by default
    // All selected by default
    tabIndex = widget.tabIndex;
    homeFilterIndex = widget.homeFilterIndex;
    commercialFilterIndex = widget.homeFilterIndex;
    pgFilterIndex = widget.homeFilterIndex;
    _startDate = TextEditingController();
    _endDate = TextEditingController();
    _planType = TextEditingController();
    _selectedRoomCategoryType = TextEditingController();
    // getVerificationLists(homeFilterIndex, widget.tabIndex);
    // setState(() {
    //   homeFilterIndex = widget.homeFilterIndex;
    // });
    _tabController = TabController(length: 3, vsync: this);
    _verificationFuture = getVerificationLists(homeFilterIndex, tabIndex);
    _isLoading = false;
    loadLimits();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  final _dateFormatter = MaskTextInputFormatter(
    mask: '## | ## | ####',
    type: MaskAutoCompletionType.eager,
    filter: {"#": RegExp(r'[0-9]')},
  );

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    String paymentId = response.paymentId ?? "";
    int price = paymentPrice ?? 0;
    var result = await WebService.postPaymentRatings(paymentId, price, context);
    Logger().d(result);
    if (result["success"] == true) {
      Logger().d(userDetails!.roleDetails.role);
      setState(() {
        // isLoading = false;
        loadingStates = false;
      });
      modals.showbottomModalRatings(
        title: "Payment Successful!",
        imagePath: "assets/addonSuccess.png",
        message: "Your transaction is completed successfully",
        buttonText: "View My Payment",
        role: role,
        onButtonPressed: () {
          Get.to(
            MyPayments(
              isBottomMenu: true,
              onDashBoardBack: () => Get.offAll(() => NewDashBoard(
                  isRegistered: true,
                  isTenant: role == 2 ? true : false,
                  isOwner: role == 1 ? true : false)),
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: Duration(milliseconds: 500),
          );
          //  showModalBottomSheet(
          //                                         isDismissible: false,
          //                                         context: context,
          //                                         isScrollControlled: true,
          //                                         backgroundColor:
          //                                             Colors.transparent,
          //                                         builder: (context) {
          //                                            return TenantRatingsFeedbackScreen(
          //                                             tenantRatingData:
          //                                                 tenantRatingPaymentData,
          //                                                 onRefrence: () {
          //                                                      _verificationFuture =
          //                                                     getVerificationLists(
          //                                                         homeFilterIndex,
          //                                                         tabIndex);
          //                                                 },
          //                                           );
          //                                            },
          //                                       );
        },
      );
    } else {
      setState(() {
        // isLoading = false;
        loadingStates = false;
      });
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) async {
    int price = paymentPrice ?? 0;

    var result = await WebService.postFailedRatingsPayment(price.toString());

    if (result["success"] == true) {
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
        loadingStates = false;
      });
    } else {
      setState(() {
        loadingStates = false;
      });
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // Do something when an external wallet was selected
    Logger().d(response.walletName);
  }

  @override
  void dispose() {
    // controller.dispose();
    _startDate.dispose();
    _endDate.dispose();
    _planType.dispose();

    super.dispose();
  }

  static String? birthDateValidator(String? value) {
    print("value getting====>${value}");
    if (value == null || value.isEmpty) {
      return 'Date is required';
    }

    final DateTime now = DateTime.now();
    final DateFormat formatter = DateFormat('yyyy');
    final String formatted = formatter.format(now);
    String str1 = value;
    List<String> str2 = str1.split('|');
    if (str2.length != 3) {
      return 'Invalid Date format';
    }
    String month = str2[1].trim();
    String day = str2[0].trim();
    String year = str2[2].trim();
    if (int.tryParse(month) == null ||
        int.tryParse(day) == null ||
        int.tryParse(year) == null) {
      return 'Invalid Date format';
    }
    print("year===>${int.parse(year)} > ${int.parse(formatted)})");

    if (int.parse(month) > 12) {
      return 'Month is invalid';
    } else if (int.parse(day) > 31) {
      return 'Day is invalid';
    } else if ((int.parse(formatted) > int.parse(year))) {
      return 'Year is invalid';
    }
    return null;
  }

  _getProfileData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? latitute = prefs.getString("Lat");
    String? longitute = prefs.getString("Long");
    // setState(() {
    //   latitudeL = double.parse(latitute!);
    //   longitudeL = double.parse(longitute!);
    // });

    await WebService.viewProfile(context).then((value) async {
      // Map<String, dynamic> userDetails =
      print(
          "usercounrt===>${value.data!.userdetails!.userCount}====>${value.data!.userdetails!.profileImages!}");
      setState(() {
        // viewprofile = value;
        // profileImage = value.data!.userdetails!.profileImages!;
        // name = value.data!.userdetails!.firstName! +
        //     " " +
        //     value.data!.userdetails!.lastName!;
        // wowId = value.data!.userdetails!.whoweId!;
        // firstName = value.data!.userdetails!.firstName!;
        // lastname = value.data!.userdetails!.lastName!;
        // userCount = value.data!.userdetails!.userCount;
        // overallRatings = value.data!.userdetails!.overallRating;
        verificationCount = {
          "verificationTotalCount":
              value.data!.limits!.verification!.totalAllowed,
          "verificationUsedCount": value.data!.limits!.verification!.used,
          "verificationRemainingCount":
              value.data!.limits!.verification!.remaining
        };
        postPropertyCount = {
          "postPropertyTotalCount": value.data!.limits!.post!.totalAllowed,
          "postPropertyUsedCount": value.data!.limits!.post!.used,
          "postPropertyRemainingCount": value.data!.limits!.post!.remaining
        };
        prefs.setInt(
            "subcription_id", value.data!.userdetails!.subscriptionPlanId ?? 0);
        prefs.setString("userId", value.data!.userdetails!.id.toString());
      });
      String jsonData = jsonEncode(value.data!.toJson());
      //  var userDetails = value.data!;
      await prefs.setString('userdetails', jsonData);
      //await prefs.setString('user_details', jsonEncode(userDetails.toJson()));
      //   Subname = value.data!.subscribedPlans!.name;
      //   image = value.data!.subscribedPlans!.image;
      //   colorCode = value.data!.subscribedPlans!.colorCode;
      //      await FirebaseFirestore.instance.collection('appuser').doc(value.data!.userdetails!.id.toString()).set({
      //   'wowId': value.data!.userdetails!.id.toString(),
      //   'firstName': value.data!.userdetails!.firstName,
      //   'lastName': value.data!.userdetails!.lastName,
      //   'profilePhotoUrl': value.data!.userdetails!.profileImages,
      //   'role' : "tenant"

      // });
    });
    await prefs.setString("verificationCount", jsonEncode(verificationCount));
    await prefs.setString("postPropertyCount", jsonEncode(postPropertyCount));
  }
  // Future<void> getVerificationLists(int navigatevalue, int tabvalue) async {
  //   setState(() {
  //     isLoading = true;
  //   });
  //   await WebService.getVerificationListOwner().then((value) {
  //     print("getting valuedbihsbihb $navigatevalue");
  //     setState(() {
  //       tabIndex = tabvalue;
  //       homeFilterIndex = navigatevalue;
  //       commercialFilterIndex = navigatevalue;
  //       pgFilterIndex =navigatevalue;

  //       homeVerificationList = value.home!;
  //       commercialVerificationList = value.commercial!;
  //          pgVerificationList = value.pg!;
  //       isLoading = false;

  //       print("qqqqqqqqqqqq homeFilterIndex ${homeVerificationList.pending.length}");
  //        print("qqqqqqqqqqqq homeFilterIndex ${commercialVerificationList.pending.length}");
  //         print("qqqqqqqqqqqq homeFilterIndex ${pgVerificationList!.pending.length}");

  //     });
  //   });
  //   // if (navigatevalue == 1) {
  //   //   await showBottomSheet(
  //   //       context: context,
  //   //       builder: (context) => SubmittedModel(
  //   //             type: 0,
  //   //           ));
  //   // }
  //   setState(() {}); // Refresh UI after fetching data
  // }

  Future<Verificationlist> getVerificationLists(
      int navigatevalue, int tabvalue) async {
    var result = await getEnrollmentList();

    // Update state once the result is available
    setState(() {
      tabIndex = tabvalue;
      homeFilterIndex = navigatevalue;
      commercialFilterIndex = navigatevalue;
      pgFilterIndex = navigatevalue;
      ratingPaymentStatus = result.ratingsPaymentStatus;
      paymentPrice = result.ratingsPaymentPrice!;
    });
    await _getProfileData();
    return result;
  }

//   Future<Verificationlist> getEnrollmentListWithRetry(
//       {int retryCount = 3,
//       Duration retryDelay = const Duration(seconds: 2)}) async {
// for (int attempt = 0; attempt < retryCount; attempt++) {
//   try {
//     print("Attempt ${attempt + 1}");
//     return await WebService.getVerificationListOwner();
//   } catch (e) {
//     print("Error on attempt ${attempt + 1}: $e");
//     if (attempt == retryCount - 1) {
//       throw Exception("Max retry attempts reached");
//     }
//     await Future.delayed(retryDelay);
//   }
// }

//     throw Exception("Failed after retrying");
//   }

  Future<Verificationlist> getEnrollmentList() async {
    try {
      return await WebService.getVerificationListOwner();
    } catch (e) {
      print("❌ Error fetching verification list: $e");
      throw Exception("Failed to fetch verification list");
    }
  }

  List<Pending> getFilteredVerificationList(
      Commercial verificationList, int filterIndex) {
    switch (filterIndex) {
      case 0: // Pending
        print("pending count==>${verificationList.pending.length}");
        return verificationList.pending;
      case 1: // Accepted
        print("Accepted count==>${verificationList.accepted.length}");
        return verificationList.accepted;
      case 2: // Rejected
        print("Rejected count==>${verificationList.rejected.length}");
        return verificationList.rejected;

      case 3: // No-Action
        print("Action count==>${verificationList.noaction.length}");
        return verificationList.noaction;
      case 4: // All
        print("alll count==>${verificationList.all.length}");
        return verificationList.all;
      default:
        return [];
    }
  }

  bool checkEnrolled(List<Enrolling> enrollmentList, int? verification_id) {
    if (enrollmentList.isEmpty) return false;

    for (int i = 0; i < enrollmentList.length; i++) {
      bool conditionMatched =
          enrollmentList[i].verificationId == verification_id &&
              enrollmentList[i].status! > 0;

      print(
        "Checking index $i => "
        "verificationId: ${enrollmentList[i].verificationId}, "
        "status: ${enrollmentList[i].status}, "
        "result: $conditionMatched",
      );

      if (conditionMatched) return true;
    }

    return false;
  }

  // void filterDialog(BuildContext context) {
  //   showModalBottomSheet(
  //     isDismissible: false,
  //     enableDrag: false,
  //     context: context,
  //     backgroundColor: Colors.transparent,
  //     builder: (context) {
  //       return Container(
  //         padding: EdgeInsets.only(top: 30),
  //         width: MediaQuery.of(context).size.width,
  //         child: Dialog(
  //           backgroundColor: Colors.transparent,
  //           surfaceTintColor: Colors.transparent,
  //           shape: RoundedRectangleBorder(
  //             borderRadius: BorderRadius.circular(20),
  //           ),
  //           child: Stack(
  //             clipBehavior: Clip.none,
  //             alignment: Alignment.topCenter,
  //             children: [
  //               Container(
  //                 padding: EdgeInsets.only(top: 60),
  //                 color: Colors.transparent,
  //                 child: Container(
  //                   padding: EdgeInsets.all(15),
  //                   decoration: BoxDecoration(
  //                     color: Colors.white,
  //                     borderRadius: BorderRadius.circular(8),
  //                   ),
  //                   child: Column(
  //                     mainAxisSize: MainAxisSize.min,
  //                     children: [
  //                       Container(
  //                         height: 260,
  //                         child: Stack(
  //                           alignment: Alignment.bottomCenter,
  //                           children: [
  //                             Padding(
  //                               padding: const EdgeInsets.only(top: 36),
  //                               child: _buildGridOptions(),
  //                             ),
  //                             GestureDetector(
  //                               onTap: () {
  //                                 onFilterTapped(4);
  //                               },
  //                               child: Container(
  //                                 width: double.infinity,
  //                                 height: 50,
  //                                 margin: EdgeInsets.symmetric(horizontal: 9),
  //                                 decoration: BoxDecoration(
  //                                   borderRadius: BorderRadius.circular(8),
  //                                   color: selectedIndex == 4
  //                                       ? AppColors.primary_color
  //                                           .withOpacity(0.3)
  //                                       : AppColors.secondary_color
  //                                           .withOpacity(0.25),
  //                                 ),
  //                                 child:
  //                                     Center(child: Text(options[4]['title'])),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //               Positioned(
  //                 top: 15,
  //                 child: GestureDetector(
  //                   onTap: () {
  //                     Navigator.pop(context);
  //                   },
  //                   child: Material(
  //                     color: Colors.transparent,
  //                     child: Card(
  //                       shape: StadiumBorder(),
  //                       elevation: 10.0,
  //                       child: CircleAvatar(
  //                         radius: 40,
  //                         backgroundColor: Colors.white,
  //                         child: CircleAvatar(
  //                           radius: 30,
  //                           backgroundColor:
  //                               AppColors.secondary_color.withOpacity(0.5),
  //                           child: Icon(
  //                             Icons.close,
  //                             color: Colors.white,
  //                           ),
  //                         ),
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  void showTopRightFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.only(
                top: 170, right: 10), // Position near top-right
            child: Material(
              borderRadius: BorderRadius.circular(7),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.53,
                height: 225,
                decoration: BoxDecoration(
                  color: Color(0XFFEEF1FF),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: StatefulBuilder(
                  builder: (BuildContext context, StateSetter setModalState) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(options.length, (index) {
                        return Container(
                          height: 40,
                          child: Transform.scale(
                            scale: 1.0,
                            child: CheckboxListTile(
                              activeColor:
                                  AppColors.secondary_color.withOpacity(0.5),
                              value: index == selectedIndex,
                              onChanged: (value) {
                                onFilterTapped(index);
                                //Navigator.pop(context); // Close after selection
                              },
                              title: Row(
                                children: [
                                  if (options[index]['icon'] != '')
                                    SvgPicture.asset(
                                      options[index]['icon'],
                                      height: 24,
                                      width: 24,
                                    ),
                                  if (options[index]['icon'] != '')
                                    SizedBox(width: 10),
                                  Text(options[index]['title'],
                                      style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14,
                                        color: Colors.black,
                                      )),
                                ],
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGridOptions() {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: 10),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 15,
        crossAxisSpacing: 10,
        childAspectRatio: 1.8, // Adjust the aspect ratio as needed
      ),
      itemCount: options.length - 1,
      itemBuilder: (context, index) {
        return InkWell(
          onTap: () {
            //onFilterTapped(index);
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: 8,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: index == selectedIndex
                  ? AppColors.primary_color.withOpacity(0.3)
                  : AppColors.secondary_color.withOpacity(0.25),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(options[index]['icon']),
                // Image.asset(options[index]['icon'], color: Colors.black),
                Text(options[index]['title']),
              ],
            ),
          ),
        );
      },
    );
  }

  void loadLimits() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? verificationString = prefs.getString("verificationCount");
    String? postPropertyString = prefs.getString("postPropertyCount");
    isLogggedin = prefs.getBool('isLoggedIn') ?? false;
    String? user_details = prefs.getString('user_details') ?? '';
    role = await getUserRole();
    planName = prefs.getString("planName") ?? "";
    if (verificationString != null) {
      verificationCount = jsonDecode(verificationString);
    }

    if (postPropertyString != null) {
      postPropertyCount = jsonDecode(postPropertyString);
    }

    if (user_details.isNotEmpty) {
      try {
        userDetails = UserData.fromJson(jsonDecode(user_details));
      } catch (e) {
        print("Error decoding user_details: $e");
        userDetails = null; // Handle invalid data gracefully
      }
    }

    setState(() {}); // Refresh UI
  }

  Future<int?> getUserRole() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_role'); // Returns 1 for Owner, 2 for Tenant
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarHeader(
        isBottomMenu: widget.isBottomMenu,
        onDashBoardBack: widget.onDashBoardBack,
      ),
      body: _isLoading // Show loader if data is still being fetched
          ? CustomLoader()
          : SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: MediaQuery.sizeOf(context).height * 0.01),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'My Verifications',
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w600,
                              fontSize: 20.px,
                              color: Colors.black,
                            ),
                          ),
                          if (verificationCount != null)
                            Container(
                              // width: 95,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                color: planName == 'Basic'
                                    ? Color(0XFFFFE1C9)
                                    : planName == 'Plus'
                                        ? Color(0XFFF4F4F4)
                                        : Color(0XFFFFF3CF),
                                border: Border.all(
                                  color: planName == 'Basic'
                                      ? Color(0XFF4C2C17)
                                      : planName == 'Plus'
                                          ? Color(0XFF5B5B5B)
                                          : Color(0XFFE8B33E),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        height: 20,
                                        'assets/Verification_icon_before_hover_V2.svg',
                                        fit: BoxFit.cover,
                                        color: planName == 'Basic'
                                            ? Color(0XFFAC612D)
                                            : planName == 'Plus'
                                                ? Color(0XFF5F5F5F)
                                                : Color(0XFFD6A333),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                          "Verification limit : ${verificationCount['verificationRemainingCount'] ?? '0'} / ${verificationCount['verificationTotalCount'] ?? '0'}",
                                          style: GoogleFonts.nunito(
                                            fontSize: 14.px,
                                            fontWeight: FontWeight.w500,
                                            color: planName == 'Basic'
                                                ? Color(0XFF472813)
                                                : planName == 'Plus'
                                                    ? Color(0XFF333333)
                                                    : Color(0XFF705210),
                                          ))
                                    ],
                                  ), // Replace with your icon
                                  //  SizedBox(height: 4),
                                  // Text("Verification",style: TextStyle(color: Color(0XFF4C2C17),fontWeight: FontWeight.bold,fontSize: 10),),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        TabBarUtils(
                          onTabSelected: (int index) {
                            setState(() {
                              tabIndex = index;
                            });
                          },
                          title_01: "Home",
                          title_02: "Commercial",
                          title_03: "PG",
                          currentIndex: tabIndex,
                        ),
                        GestureDetector(
                          onTap: () {
                            showTopRightFilterDialog(context);
                          },
                          child: Container(
                            padding: EdgeInsets.all(5),
                            //width: 50,
                            height: ScreenUtils.calculateHeightPercentage(
                                context, 338),
                            decoration: BoxDecoration(
                              //color:  AppColors.secondary_color,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color:
                                    AppColors.secondary_color.withOpacity(.5),
                                width: 1,
                              ),
                            ),
                            child:
                                //Icon(Icons.tune, color: AppColors.secondary_color,size: 30,),
                                SvgPicture.asset(
                              'assets/filter.svg',
                              // height: 30,
                              width: 30,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: MediaQuery.sizeOf(context).height * 0.01,
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    FutureBuilder<Verificationlist>(
                        future: _verificationFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Container(
                              margin: EdgeInsets.symmetric(vertical: 120),
                              child: Center(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12.0),
                                  child: Image.asset(
                                    'assets/hovee app logo.png',
                                    height: 70,
                                  ),
                                ),
                                // child: SizedBox(
                                //     height: 120,
                                //     width: 120,
                                //     child: LogoGifSs())
                              ),
                            );
                          } else if (snapshot.hasError) {
                            return Center(
                                child: Text('Error: ${snapshot.error}'));
                          } else if (!snapshot.hasData ||
                              snapshot.data == null) {
                            return Center(child: Text(''));
                          }

                          final homeVerificationList = snapshot.data!.home!;
                          final commercialVerificationList =
                              snapshot.data!.commercial!;
                          final pgVerificationList = snapshot.data!.pg!;
                          // print("pgverificationList==>?${pgVerificationList.pending.length}");

                          List<Pending> currentList;
                          switch (tabIndex) {
                            case 1:
                              currentList = getFilteredVerificationList(
                                  homeVerificationList, homeFilterIndex);
                              ;
                              break;
                            case 2:
                              currentList = getFilteredVerificationList(
                                  commercialVerificationList,
                                  commercialFilterIndex);
                              break;
                            case 3:
                              currentList = getFilteredVerificationList(
                                  pgVerificationList, pgFilterIndex);
                              break;
                            default:
                              currentList = [];
                          }

                          if (currentList.isEmpty) {
                            return buildNoListingFoundView();
                          }

                          return Column(
                            children: [
                              ListView.separated(
                                  padding: EdgeInsets.zero,
                                  physics:
                                      NeverScrollableScrollPhysics(), // Prevent inner scrolling
                                  shrinkWrap: true,
                                  itemBuilder: (context, index) {
                                    final verificationItem = currentList[index];

                                    return VerifyContainer(
                                      onViewTenantRatings: () {
                                        tenantRatingPaymentData =
                                            verificationItem.verification!;
                                        _showTeantRatingsBottomSheet(context,
                                            verificationItem.verification!);
                                      },
                                      onCallUser: () async {
                                        _makePhoneCall(verificationItem
                                            .verification!.user!.mobileNo!);
                                        // showDialog(
                                        //     barrierDismissible: false,
                                        //     context: context,
                                        //     builder: (context) {
                                        //       return CustomDialogBox(
                                        //           isRegister: true,
                                        //           title1: 'Call Notice',
                                        //           title2: "",
                                        //           subtitle:
                                        //               "Note: Charges may apply for this call.",
                                        //           btnName: "Cancel",
                                        //           onTap: () async {
                                        //             print("qqqqqqqqqqqqqqqq3");
                                        //             Navigator.pop(context);
                                        //           },
                                        //           icon: const Icon(
                                        //             Icons.info,
                                        //             color: Colors.white,
                                        //           ),
                                        //           btnName2: 'Continue',
                                        //           onTap2: () async {
                                        //             Navigator.pop(context);

                                        //             _makePhoneCall(
                                        //                 verificationItem!
                                        //                     .verification!
                                        //                     .user!
                                        //                     .mobileNo!);
                                        //           },
                                        //           color:
                                        //               AppColors.secondary_color,
                                        //           singleBtn: false);
                                        //     });
                                      },
                                      onViewPropertyInfo: () async {
                                        Get.to(
                                          PropertyDetails(
                                            next: true,
                                            propertyId: verificationItem!
                                                .verification!.propertyId!,
                                            userType: 0,
                                            rating: 0.toString(),
                                            isLogggedin: isLogggedin,
                                          ),
                                          transition: Transition
                                              .rightToLeft, // Choose from various transition options
                                          duration: Duration(milliseconds: 500),
                                        );
                                        // if (verificationItem.verification!
                                        //         .property!.view_status ==
                                        //     true) {
                                        //   SnackBarUtils.showErrorSnackBar(
                                        //       context,
                                        //       verificationItem.verification!
                                        //               .property!.message ??
                                        //           '');
                                        //   return; // Exit early
                                        // } else {
                                        //   final value = await onMarkedView(
                                        //       verificationItem
                                        //           .verification!.id!,
                                        //       verificationItem
                                        //           .verification!.propertyId,
                                        //       context);
                                        //   if (value == 200) {
                                        //     showModalBottomSheet(
                                        //       isDismissible: false,
                                        //       context: context,
                                        //       isScrollControlled: true,
                                        //       backgroundColor:
                                        //           Colors.transparent,
                                        //       builder: (context) {
                                        //         return PreViewSheet(
                                        //           varification:
                                        //               verificationItem,
                                        //           onAccept: () async {
                                        //             showDialog(
                                        //                 barrierDismissible:
                                        //                     false,
                                        //                 context: context,
                                        //                 builder: (context) {
                                        //                   return CustomDialogBox(
                                        //                      isRegister: false,
                                        //                       title1:
                                        //                           'Do you want to accept this request?',
                                        //                       title2: "",
                                        //                       subtitle:
                                        //                           "Note: Manual punching can be available only for tutor",
                                        //                       btnName: "Yes",
                                        //                       onTap: () async {
                                        //                         Navigator.pop(
                                        //                             context);

                                        //                         final value =
                                        //                             await onAcceptVerification(
                                        //                           verificationItem
                                        //                               .verification!
                                        //                               .id!,
                                        //                           context,
                                        //                           tabIndex,
                                        //                         );

                                        //                         if (value ==
                                        //                             200) {
                                        //                           _showBottomSheet(
                                        //                               tabIndex);

                                        //                           _verificationFuture =
                                        //                               getVerificationLists(
                                        //                                   1,
                                        //                                   tabIndex);
                                        //                         }
                                        //                       },
                                        //                       icon: const Icon(
                                        //                         Icons.info,
                                        //                         color: Colors
                                        //                             .white,
                                        //                       ),
                                        //                       btnName2: 'No',
                                        //                       onTap2: () {
                                        //                         print(
                                        //                             "qqqqqqqqqqqqqqqq3");
                                        //                         Navigator.pop(
                                        //                             context);
                                        //                       },
                                        //                       color: AppColors
                                        //                           .secondary_color,
                                        //                       singleBtn: false);
                                        //                 });
                                        //           },
                                        //           onReject: () {
                                        //             showModalBottomSheet(
                                        //                 // useRootNavigator: true,
                                        //                 barrierColor: Colors
                                        //                     .black
                                        //                     .withOpacity(0.8),
                                        //                 context: context,
                                        //                 isScrollControlled:
                                        //                     true,
                                        //                 shape:
                                        //                     const RoundedRectangleBorder(
                                        //                   borderRadius:
                                        //                       BorderRadius
                                        //                           .vertical(
                                        //                     top:
                                        //                         Radius.circular(
                                        //                             0.0),
                                        //                   ), // Set border radius
                                        //                 ),
                                        //                 builder: (BuildContext
                                        //                     context) {
                                        //                   return RejectConfirmationModal(
                                        //                     onReject: () async {
                                        //                       var status;
                                        //                       String? reason =
                                        //                           await _showRejectionReasonDialog(
                                        //                               context,
                                        //                               1);
                                        //                       if (reason !=
                                        //                               null &&
                                        //                           reason
                                        //                               .isNotEmpty) {
                                        //                         status =
                                        //                             await onRejectVerification(
                                        //                           verificationItem
                                        //                               .verification!
                                        //                               .id!,
                                        //                           context,
                                        //                           reason,
                                        //                           tabIndex,
                                        //                         );
                                        //                         if (status ==
                                        //                             200) {
                                        //                           showModalBottomSheet(
                                        //                             enableDrag:
                                        //                                 false,
                                        //                             context:
                                        //                                 context,
                                        //                             builder:
                                        //                                 (context) =>
                                        //                                     SubmittedModel(
                                        //                               type: 1,
                                        //                               tabIndex:
                                        //                                   tabIndex,
                                        //                             ),
                                        //                           );
                                        //                         }
                                        //                       }
                                        //                     },
                                        //                     onRejectPermanently:
                                        //                         () async {
                                        //                       var status;
                                        //                       String? reason =
                                        //                           await _showRejectionReasonDialog(
                                        //                               context,
                                        //                               2);
                                        //                       if (reason !=
                                        //                               null &&
                                        //                           reason
                                        //                               .isNotEmpty) {
                                        //                         status =
                                        //                             await onRejectPermanentVerification(
                                        //                           verificationItem
                                        //                               .verification!
                                        //                               .id!,
                                        //                           context,
                                        //                           reason,
                                        //                           tabIndex,
                                        //                         );
                                        //                         if (status ==
                                        //                             200) {
                                        //                           showModalBottomSheet(
                                        //                             enableDrag:
                                        //                                 false,
                                        //                             context:
                                        //                                 context,
                                        //                             builder:
                                        //                                 (context) =>
                                        //                                     SubmittedModel(
                                        //                               type: 1,
                                        //                               tabIndex:
                                        //                                   tabIndex,
                                        //                             ),
                                        //                           );
                                        //                         }
                                        //                       }
                                        //                     },
                                        //                   );
                                        //                 });
                                        //           },
                                        //           tabIndex: tabIndex,
                                        //           getVerificationLists:
                                        //               getVerificationLists,
                                        //           onRefrence: () {
                                        //             _verificationFuture =
                                        //                 getVerificationLists(
                                        //                     homeFilterIndex,
                                        //                     tabIndex);
                                        //           },
                                        //         );
                                        //       },
                                        //     );
                                        //   }
                                        // }
                                      },
                                      title: "",
                                      verification: verificationItem!,
                                      tenant: false,
                                      isResubmit: verificationItem!
                                          .verification!
                                          .rejectReason
                                          .isNotEmpty,
                                      onAccept: () {
                                        if (verificationItem!.verification!
                                                .property!.view_status ==
                                            true) {
                                          SnackBarUtils.showErrorSnackBar(
                                              context,
                                              verificationItem!.verification!
                                                      .property!.message ??
                                                  '');
                                          return; // Exit early
                                        } else {
                                          showDialog(
                                              barrierDismissible: false,
                                              context: context,
                                              builder: (context) {
                                                return CustomDialogBox(
                                                    isRegister: false,
                                                    title1:
                                                        'Do you want to accept this request?',
                                                    title2: "",
                                                    subtitle:
                                                        "Note: Manual punching can be available only for tutor",
                                                    btnName: "No",
                                                    onTap: () async {
                                                      print(
                                                          "qqqqqqqqqqqqqqqq3");
                                                      Navigator.pop(context);
                                                    },
                                                    icon: const Icon(
                                                      Icons.info,
                                                      color: Colors.white,
                                                    ),
                                                    btnName2: 'Yes',
                                                    onTap2: () async {
                                                      Navigator.pop(context);

                                                      final value =
                                                          await onAcceptVerification(
                                                        verificationItem
                                                            .verification!.id!,
                                                        context,
                                                        tabIndex,
                                                      );

                                                      if (value == 200) {
                                                        _showBottomSheet(
                                                            tabIndex);

                                                        _verificationFuture =
                                                            getVerificationLists(
                                                                1, tabIndex);
                                                      }
                                                    },
                                                    color: AppColors
                                                        .secondary_color,
                                                    singleBtn: false);
                                              });
                                        }
                                      },
                                      onReject: () async {
                                        if (verificationItem.verification!
                                                .property!.view_status ==
                                            true) {
                                          SnackBarUtils.showErrorSnackBar(
                                              context,
                                              verificationItem!.verification!
                                                      .property!.message ??
                                                  '');
                                          return; // Exit early
                                        } else {
                                          if (verificationItem.verification!
                                                  .resubmitcount !=
                                              4) {
                                            var status;
                                            String? reason =
                                                await _showRejectionReasonDialog(
                                                    context, 1);
                                            if (reason != null &&
                                                reason.isNotEmpty) {
                                              status =
                                                  await onRejectVerification(
                                                verificationItem
                                                    .verification!.id!,
                                                context,
                                                reason,
                                                tabIndex,
                                              );
                                              if (status == 200) {}
                                            }
                                          } else {
                                            // Show max limit dialog first
                                            await showDialog(
                                              context: context,
                                              barrierDismissible: false,
                                              builder: (context) {
                                                Future.delayed(
                                                    Duration(seconds: 3), () {
                                                  if (Navigator.canPop(
                                                      context)) {
                                                    Navigator.of(context).pop();
                                                  }
                                                });

                                                return Dialog(
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  child: Stack(
                                                    alignment:
                                                        Alignment.topCenter,
                                                    children: [
                                                      // Main Dialog Body
                                                      Container(
                                                        margin: EdgeInsets.only(
                                                            top: 30),
                                                        padding:
                                                            EdgeInsets.only(
                                                                top: 40,
                                                                left: 20,
                                                                right: 20,
                                                                bottom: 20),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(20),
                                                        ),
                                                        child: Text(
                                                          "You’ve reached the maximum limit of 4 resubmissions. This query will be automatically rejected.",
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                      ),
                                                      // Top Circular Success Icon
                                                      CircleAvatar(
                                                        backgroundColor:
                                                            Colors.white,
                                                        radius: 30,
                                                        child: CircleAvatar(
                                                          backgroundColor:
                                                              AppColors
                                                                  .secondary_color,
                                                          radius: 25,
                                                          child: Icon(
                                                              Icons.info,
                                                              color:
                                                                  Colors.white,
                                                              size: 30),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                // AlertDialog(
                                                //   contentPadding:
                                                //       EdgeInsets.only(
                                                //           top: 10,
                                                //           right: 10,
                                                //           left: 20,
                                                //           bottom: 20),
                                                //   shape: RoundedRectangleBorder(
                                                //       borderRadius:
                                                //           BorderRadius.circular(
                                                //               12)),
                                                //   titlePadding: EdgeInsets.zero,
                                                //   title: Row(
                                                //     mainAxisAlignment:
                                                //         MainAxisAlignment
                                                //             .spaceBetween,
                                                //     children: [
                                                //       SizedBox(width: 1),
                                                //       IconButton(
                                                //         icon: Icon(Icons.close),
                                                //         onPressed: () {
                                                //           Navigator.of(context)
                                                //               .pop();
                                                //         },
                                                //       ),
                                                //     ],
                                                //   ),
                                                //   content: Text(
                                                //     "You've reached the maximum limit of 4 resubmissions. This query has been automatically rejected.",
                                                //     style:
                                                //         TextStyle(fontSize: 16),
                                                //   ),
                                                // );
                                              },
                                            );

                                            // Then proceed with rejection flow
                                            var status;
                                            String? reason =
                                                await _showRejectionReasonDialog(
                                                    context, 1);
                                            if (reason != null &&
                                                reason.isNotEmpty) {
                                              status =
                                                  await onRejectVerification(
                                                verificationItem
                                                    .verification!.id!,
                                                context,
                                                reason,
                                                tabIndex,
                                              );
                                              if (status == 200) {
                                                // Handle success if needed
                                              }
                                            }
                                          }
                                        }
                                      },
                                      onRejectPermanently: () async {
                                        if (verificationItem!.verification!
                                                .property!.view_status ==
                                            true) {
                                          SnackBarUtils.showErrorSnackBar(
                                              context,
                                              verificationItem!.verification!
                                                      .property!.message ??
                                                  '');
                                          return; // Exit early
                                        } else {
                                          var status;
                                          String? reason =
                                              await _showRejectionReasonDialog(
                                                  context, 2);
                                          if (reason != null &&
                                              reason.isNotEmpty) {
                                            status =
                                                await onRejectPermanentVerification(
                                              verificationItem!
                                                  .verification!.id!,
                                              context,
                                              reason,
                                              tabIndex,
                                            );
                                            if (status == 200) {
                                              showModalBottomSheet(
                                                enableDrag: false,
                                                context: context,
                                                builder: (context) =>
                                                    SubmittedModel(
                                                  type: 1,
                                                  tabIndex: tabIndex,
                                                ),
                                              );
                                            }
                                          }
                                        }
                                      },
                                      onEnroll: () {
                                        getPropertyDetail(verificationItem!
                                            .verification!.property!.id!);
                                        if (verificationItem!.verification!
                                                .property!.view_status ==
                                            true) {
                                          SnackBarUtils.showErrorSnackBar(
                                              context,
                                              verificationItem!.verification!
                                                      .property!.message ??
                                                  '');
                                          return; // Exit early
                                        } else {
                                          final parentContext = Navigator.of(
                                                  context,
                                                  rootNavigator: true)
                                              .context;
                                          showAccountConfirmationDialog(
                                              context: parentContext,
                                              title: 'Choose Enrollment Method',
                                              content: "",
                                              onQrCodeSetup: () async {
                                                // Navigator.pop(context);
                                                _showQrCodeBottomSheet(
                                                  parentContext,
                                                  propertyDetail!.qrImageList
                                                          .isNotEmpty
                                                      ? "${propertyDetail!.qrImageList.first.qrImage}"
                                                      : "",
                                                  propertyDetail!.propertyName,
                                                );
                                              },
                                              onAccountSetup: () async {
                                                showModalBottomSheet(
                                                  isDismissible: false,
                                                  context: parentContext,
                                                  isScrollControlled: true,
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  builder: (context) {
                                                    return PreViewSheet(
                                                      propertyDetail:
                                                          propertyDetail,
                                                      next: true,
                                                      varification:
                                                          verificationItem!,
                                                      onAccept: () async {
                                                        showDialog(
                                                            barrierDismissible:
                                                                false,
                                                            context:
                                                                parentContext,
                                                            builder: (context) {
                                                              return CustomDialogBox(
                                                                  isRegister:
                                                                      false,
                                                                  title1:
                                                                      ' Are you sure you want to ',
                                                                  title2:
                                                                      "accept ?",
                                                                  subtitle:
                                                                      "Note: Manual punching can be available only for tutor",
                                                                  btnName:
                                                                      "Yes",
                                                                  onTap:
                                                                      () async {
                                                                    Navigator.pop(
                                                                        context);

                                                                    final value =
                                                                        await onAcceptVerification(
                                                                      verificationItem!
                                                                          .verification!
                                                                          .id!,
                                                                      context,
                                                                      tabIndex,
                                                                    );

                                                                    if (value ==
                                                                        200) {
                                                                      _showBottomSheet(
                                                                          tabIndex);

                                                                      _verificationFuture =
                                                                          getVerificationLists(
                                                                              1,
                                                                              tabIndex);
                                                                    }
                                                                  },
                                                                  icon:
                                                                      const Icon(
                                                                    Icons.info,
                                                                    color: Colors
                                                                        .white,
                                                                  ),
                                                                  btnName2:
                                                                      'No',
                                                                  onTap2: () {
                                                                    print(
                                                                        "qqqqqqqqqqqqqqqq3");
                                                                    Navigator.pop(
                                                                        context);
                                                                  },
                                                                  color: AppColors
                                                                      .secondary_color,
                                                                  singleBtn:
                                                                      false);
                                                            });
                                                      },
                                                      onReject: () {
                                                        showModalBottomSheet(
                                                            // useRootNavigator: true,
                                                            barrierColor: Colors
                                                                .black
                                                                .withOpacity(
                                                                    0.8),
                                                            context:
                                                                parentContext,
                                                            isScrollControlled:
                                                                true,
                                                            shape:
                                                                const RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .vertical(
                                                                top: Radius
                                                                    .circular(
                                                                        0.0),
                                                              ), // Set border radius
                                                            ),
                                                            builder:
                                                                (BuildContext
                                                                    context) {
                                                              return RejectConfirmationModal(
                                                                onReject:
                                                                    () async {
                                                                  var status;
                                                                  String?
                                                                      reason =
                                                                      await _showRejectionReasonDialog(
                                                                          context,
                                                                          1);
                                                                  if (reason !=
                                                                          null &&
                                                                      reason
                                                                          .isNotEmpty) {
                                                                    status =
                                                                        await onRejectVerification(
                                                                      verificationItem!
                                                                          .verification!
                                                                          .id!,
                                                                      context,
                                                                      reason,
                                                                      tabIndex,
                                                                    );
                                                                    if (status ==
                                                                        200) {
                                                                      showModalBottomSheet(
                                                                        enableDrag:
                                                                            false,
                                                                        context:
                                                                            context,
                                                                        builder:
                                                                            (context) =>
                                                                                SubmittedModel(
                                                                          type:
                                                                              1,
                                                                          tabIndex:
                                                                              tabIndex,
                                                                        ),
                                                                      );
                                                                    }
                                                                  }
                                                                },
                                                                onRejectPermanently:
                                                                    () async {
                                                                  var status;
                                                                  String?
                                                                      reason =
                                                                      await _showRejectionReasonDialog(
                                                                          context,
                                                                          2);
                                                                  if (reason !=
                                                                          null &&
                                                                      reason
                                                                          .isNotEmpty) {
                                                                    status =
                                                                        await onRejectPermanentVerification(
                                                                      verificationItem!
                                                                          .verification!
                                                                          .id!,
                                                                      context,
                                                                      reason,
                                                                      tabIndex,
                                                                    );
                                                                    if (status ==
                                                                        200) {
                                                                      showModalBottomSheet(
                                                                        enableDrag:
                                                                            false,
                                                                        context:
                                                                            context,
                                                                        builder:
                                                                            (context) =>
                                                                                SubmittedModel(
                                                                          type:
                                                                              1,
                                                                          tabIndex:
                                                                              tabIndex,
                                                                        ),
                                                                      );
                                                                    }
                                                                  }
                                                                },
                                                              );
                                                            });
                                                      },
                                                      tabIndex: tabIndex,
                                                      getVerificationLists:
                                                          getVerificationLists,
                                                      onRefrence: () {
                                                        // _verificationFuture =
                                                        //     getVerificationLists(
                                                        //         homeFilterIndex,
                                                        //         tabIndex);
                                                      },
                                                    );
                                                  },
                                                );
                                              });
                                        }
                                        ;
                                      },
                                      onTap: () async {
                                        if (verificationItem!.verification!
                                                .property!.view_status ==
                                            true) {
                                          SnackBarUtils.showErrorSnackBar(
                                              context,
                                              verificationItem!.verification!
                                                      .property!.message ??
                                                  '');
                                          return; // Exit early
                                        } else {
                                          final value = await onMarkedView(
                                              verificationItem!
                                                  .verification!.id!,
                                              verificationItem!
                                                  .verification!.propertyId,
                                              context);
                                          if (value == 200) {
                                            showModalBottomSheet(
                                              isDismissible: false,
                                              context: context,
                                              isScrollControlled: true,
                                              backgroundColor:
                                                  Colors.transparent,
                                              builder: (context) {
                                                return PreViewSheet(
                                                  propertyDetail:
                                                      propertyDetail,
                                                  varification:
                                                      verificationItem!,
                                                  onAccept: () async {
                                                    showDialog(
                                                        barrierDismissible:
                                                            false,
                                                        context: context,
                                                        builder: (context) {
                                                          return CustomDialogBox(
                                                              isRegister: false,
                                                              title1:
                                                                  'Do you want to accept this request?',
                                                              title2: "",
                                                              subtitle:
                                                                  "Note: Manual punching can be available only for tutor",
                                                              btnName: "No",
                                                              onTap: () async {
                                                                print(
                                                                    "qqqqqqqqqqqqqqqq3");
                                                                Navigator.pop(
                                                                    context);
                                                              },
                                                              icon: const Icon(
                                                                Icons.info,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                              btnName2: 'Yes',
                                                              onTap2: () async {
                                                                Navigator.pop(
                                                                    context);

                                                                final value =
                                                                    await onAcceptVerification(
                                                                  verificationItem!
                                                                      .verification!
                                                                      .id!,
                                                                  context,
                                                                  tabIndex,
                                                                );

                                                                if (value ==
                                                                    200) {
                                                                  _showBottomSheet(
                                                                      tabIndex);

                                                                  _verificationFuture =
                                                                      getVerificationLists(
                                                                          1,
                                                                          tabIndex);
                                                                }
                                                              },
                                                              color: AppColors
                                                                  .secondary_color,
                                                              singleBtn: false);
                                                        });
                                                  },
                                                  onReject: () {
                                                    showModalBottomSheet(
                                                        // useRootNavigator: true,
                                                        barrierColor: Colors
                                                            .black
                                                            .withOpacity(0.8),
                                                        context: context,
                                                        isScrollControlled:
                                                            true,
                                                        shape:
                                                            const RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .vertical(
                                                            top:
                                                                Radius.circular(
                                                                    0.0),
                                                          ), // Set border radius
                                                        ),
                                                        builder: (BuildContext
                                                            context) {
                                                          return RejectConfirmationModal(
                                                            onReject: () async {
                                                              var status;
                                                              String? reason =
                                                                  await _showRejectionReasonDialog(
                                                                      context,
                                                                      1);
                                                              if (reason !=
                                                                      null &&
                                                                  reason
                                                                      .isNotEmpty) {
                                                                status =
                                                                    await onRejectVerification(
                                                                  verificationItem!
                                                                      .verification!
                                                                      .id!,
                                                                  context,
                                                                  reason,
                                                                  tabIndex,
                                                                );
                                                                if (status ==
                                                                    200) {
                                                                  showModalBottomSheet(
                                                                    enableDrag:
                                                                        false,
                                                                    context:
                                                                        context,
                                                                    builder:
                                                                        (context) =>
                                                                            SubmittedModel(
                                                                      type: 1,
                                                                      tabIndex:
                                                                          tabIndex,
                                                                    ),
                                                                  );
                                                                }
                                                              }
                                                            },
                                                            onRejectPermanently:
                                                                () async {
                                                              var status;
                                                              String? reason =
                                                                  await _showRejectionReasonDialog(
                                                                      context,
                                                                      2);
                                                              if (reason !=
                                                                      null &&
                                                                  reason
                                                                      .isNotEmpty) {
                                                                status =
                                                                    await onRejectPermanentVerification(
                                                                  verificationItem!
                                                                      .verification!
                                                                      .id!,
                                                                  context,
                                                                  reason,
                                                                  tabIndex,
                                                                );
                                                                if (status ==
                                                                    200) {
                                                                  showModalBottomSheet(
                                                                    enableDrag:
                                                                        false,
                                                                    context:
                                                                        context,
                                                                    builder:
                                                                        (context) =>
                                                                            SubmittedModel(
                                                                      type: 1,
                                                                      tabIndex:
                                                                          tabIndex,
                                                                    ),
                                                                  );
                                                                }
                                                              }
                                                            },
                                                          );
                                                        });
                                                  },
                                                  tabIndex: tabIndex,
                                                  getVerificationLists:
                                                      getVerificationLists,
                                                  onRefrence: () {
                                                    // _verificationFuture =
                                                    //     getVerificationLists(
                                                    //         homeFilterIndex,
                                                    //         tabIndex);
                                                  },
                                                );
                                              },
                                            );
                                          }
                                          ;
                                        }
                                      },
                                      onViewReson: () => _showMessage(
                                          verificationItem!.verification!
                                                          .status ==
                                                      2 ||
                                                  verificationItem!
                                                          .verification!
                                                          .status ==
                                                      0
                                              ? "Detail query"
                                              : "Rejected reason",
                                          verificationItem!
                                              .verification!.rejectReason),
                                      reSubmitInfo: verificationItem!
                                          .verification!.resubmitInfoList,
                                      onDelete: () {
                                        modals.showDeleteConfirmationDialog(
                                          context: context,
                                          title: 'Confirm Delete',
                                          content:
                                              'Are you sure you want to delete this tenancy request?',
                                          onDelete: () async {
                                            // Your delete logic here
                                            deleteVerification(
                                                verificationItem!
                                                    .verificationId!,
                                                tabIndex,
                                                homeFilterIndex);
                                            // ScaffoldMessenger.of(context)
                                            //     .showSnackBar(
                                            //   SnackBar(
                                            //       content: Text('Item deleted')),
                                            // );
                                          },
                                        );
                                      },
                                      onViewRejectionMessage: () =>
                                          _showMessage(
                                              verificationItem!.verification!
                                                              .status ==
                                                          2 ||
                                                      verificationItem!
                                                              .verification!
                                                              .status ==
                                                          0
                                                  ? "Detail query"
                                                  : "Rejected reason",
                                              verificationItem!
                                                  .verification!.rejectReason),
                                      viewIcon: verificationItem!.verification!
                                              .property!.view_status ??
                                          false,
                                      resubmitCount: verificationItem!
                                              .verification!.resubmitcount ??
                                          0,
                                    );
                                  },
                                  separatorBuilder: (context, index) =>
                                      SizedBox(height: 10),
                                  itemCount: currentList.length),
                            ],
                          );
                        })
                  ],
                ),
              ),
            ),
    );
  }

  void deleteVerification(
      int verificationId, int tabValue, int filterIndex) async {
    try {
      setState(() {
        isLoading = true;
      });

      await WebService.deleteVerification(verificationId, context)
          .then((value) {
        if (value == 200) {
          _verificationFuture = getVerificationLists(filterIndex, tabValue);

          setState(() {
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
          });
        }
      });
    } catch (e) {
      print(e);
    }
  }

  void onEnroll(int verificationId, String tenantImg, String category,
      List<String> selectedRoomCategory) async {
    _planType.clear();
    _startDate.clear();
    _endDate.clear();

    showModalBottomSheet(
        barrierColor: Colors.black.withOpacity(0.8),
        // useRootNavigator: true,
        isDismissible: false,
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,

        // backgroundColor: Colors.white,
        // context: context,
        // showDragHandle: true,
        // isScrollControlled: true,
        // useSafeArea: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(0.0)), // Set border radius
        ),
        builder: (BuildContext context) {
          return EnrollmentForm(
            startDateController: _startDate,
            endDateController: _endDate,
            planTypeController: _planType,
            dateFormatter: _dateFormatter,
            dateValidator: birthDateValidator,
            onCheckboxChanged: _handleCheckboxChanged,
            onSubmit: () {
              if (_startDate.text == "" || _endDate.text == "") {
                SnackBarUtils.showErrorSnackBar(
                    context, "Please fill the required fields");
              } else {
                postEnrollment(
                    context,
                    _startDate.text,
                    _endDate.text,
                    verificationId,
                    1,
                    tenantImg,
                    category,
                    _selectedRoomCategoryType.text);
              }
            },
            isChecked: _isChecked,
            verificationId: verificationId,
            profileImage: '',
            profileName: '',
            wowId: '',
            ratings: 0.0,
            userRated: '',
            roomCategory: selectedRoomCategory,
            selectedRoomCategory: _selectedRoomCategoryType,
            propertyCategory: category,
            resubmitCount: 0,
          );
        });
  }

  static String convertDateString(String inputDate) {
    DateFormat inputFormat = DateFormat('dd | MM | yyyy');
    DateFormat outputFormat = DateFormat('yyyy-MM-dd');

    DateTime dateTime = inputFormat.parse(inputDate);

    String outputDate = outputFormat.format(dateTime);

    return outputDate;
  }

  void postEnrollment(
      BuildContext context,
      String startDate,
      endDate,
      int verificationId,
      int accepted,
      String img,
      String category,
      String selectedRoomCaqtegoryType) async {
    await WebService.addEnrollmentOwner(
            context,
            convertDateString(startDate),
            convertDateString(endDate),
            verificationId,
            accepted,
            "",
            category,
            selectedRoomCaqtegoryType)
        .then((value) {
      try {
        if (value.statuscode == 200) {
          // Navigator.pop(context);
          print("getting===tab endex ==${widget.tabIndex}");
          showModalBottomSheet(
            isDismissible: false,
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) {
              return NewEnrollmentPreview(
                  previewDetails: value,
                  userType: 0,
                  isHome: tabIndex == 1 ? true : false,
                  tenantProfile: img.isNotEmpty ? img : "",
                  category: category

                  // isResubmit: true,
                  );
            },
          );
          //  Navigator.push(
          //   context,
          //   MaterialPageRoute(
          //       builder: (context) => Enrollments(
          //             previewDetails: value,
          //             userType: 0,
          //             isHome:
          //                widget.tabIndex == 1 ? true : false,
          //           )));
          // Navigator.pushReplacement(
          //     context,
          //     MaterialPageRoute(
          //         builder: (context) => NewDashBoard(isRegistered: true, isTenant: false, isOwner: true)));
        } else {
          print("unexpectedError");
        }
      } catch (e) {
        print(e);
      }
    });
  }

  Future<int> onAcceptVerification(int verificationId, BuildContext context,
      /*int navigateValue,*/ int tabValue) async {
    setState(() {
      isLoading = true;
    });

    try {
      print("wwwwwwwwwwwwwwwwwwww1 $verificationId");
      int finalValue = await WebService.acceptVerification(verificationId);
      print("wwwwwwwwwwwwwwwwwwww2 ${finalValue.toString()}");
      setState(() {
        isLoading = false;
      });

      // Future.delayed(Duration.zero, () {
      //   showDialog(
      //     context: context,
      //     builder: (BuildContext context) {
      //       return AlertDialog(
      //         surfaceTintColor: Colors.white,
      //         backgroundColor: Colors.white,
      //         title: Text("Your action have been"),
      //         content:
      //             Text("You have rejected the tenants verification request"),
      //         actions: <Widget>[
      //           CustomButtons(
      //               title: "Done",
      //               buttonTypeOutline: false,
      //               borderPriColor: false,
      //               onPress: () {
      //                 Navigator.of(context).pop();
      //                 Navigator.pushReplacement(
      //                     context,
      //                     MaterialPageRoute(
      //                         builder: (context) => OwnerVerficationList(
      //                               homeFilterIndex: 2,
      //                             )));
      //               },
      //               buttonfullwidth: false),
      //         ],
      //       );
      //     },
      //   );
      // });

      return finalValue;
    } catch (error) {
      setState(() {
        isLoading = false;
      });

      // Handle error if necessary
      print("Error occurred: $error");
      return 0; // Or any default value
    }
  }

  Future<int> onMarkedView(
    int verificationId,
    propertyId,
    BuildContext context,
  ) async {
    setState(() {
      isLoading = true;
    });

    try {
      print("wwwwwwwwwwwwwwwwwwww1 $verificationId");
      print("wwwwwwwwwwwwwwwwwwww1 $propertyId");
      int finalValue =
          await WebService.onMarkedView(verificationId, propertyId, context);
      print("wwwwwwwwwwwwwwwwwwww2 ${finalValue.toString()}");
      setState(() {
        isLoading = false;
      });
      return finalValue;
    } catch (error) {
      setState(() {
        isLoading = false;
      });

      // Handle error if necessary
      print("Error occurred: $error");
      return 0; // Or any default value
    }
  }

  Future<int> onRejectPermanentVerification(
      int verificationId,
      BuildContext scaffoldContext,
      String reasonValue,
      // int navigateValue,
      int tabValue) async {
    int finalvalue = 0;

    print("value===getting as payload===>$verificationId====>  $reasonValue");

    try {
      setState(() {
        isLoading = true;
      });
      await WebService.rejectPermanentVerification(verificationId, reasonValue)
          .then((value) {
        setState(() {
          isLoading = false;
        });
        if (value == 200) {
          _verificationFuture = getVerificationLists(3, tabValue);
          setState(() {
            finalvalue = 200;
          });
          return value;
        } else {
          setState(() {
            finalvalue = 0;
          });
          return 0;
        }

        // getVerificationLists();
      });
    } catch (e) {
      // Handle any exceptions that might occur during navigation
      print("Error during navigation: $e");
      throw Exception("$e");
    }
    return finalvalue;
  }

  Future<int> onRejectVerification(int verificationId,
      BuildContext scaffoldContext, String reasonValue, int tabValue) async {
    int finalValue = 0;

    print("Payload received ===> $verificationId | Reason: $reasonValue");

    try {
      setState(() {
        isLoading = true;
      });

      // Await the result from WebService.rejectVerification directly
      int response =
          await WebService.rejectVerification(verificationId, reasonValue);

      setState(() {
        isLoading = false;
      });

      if (response == 200) {
        _verificationFuture = getVerificationLists(
            2, tabValue); // Ensure you await this call if it's async
        finalValue = 200;
      } else {
        finalValue = 0;
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print("Error during API call: $e");
      finalValue = 0;
    }

    return finalValue;
  }

  // Future<int> onRejectVerification(int verificationId,
  //     BuildContext scaffoldContext, String reasonValue, int tabValue) async {
  //   int finalvalue = 0;

  //   print("value===getting as payload===>$verificationId====>  $reasonValue");

  //   try {
  //     setState(() {
  //       isLoading = true;
  //     });
  //     await WebService.rejectVerification(verificationId, reasonValue)
  //         .then((value) {
  //       setState(() {
  //         isLoading = false;
  //       });
  //       if (value == 200) {
  //         getVerificationLists(2, tabValue);
  //         setState(() {
  //           finalvalue = 200;
  //         });
  //         return value;
  //       } else {
  //         setState(() {
  //           finalvalue = 0;
  //         });
  //         return 0;
  //       }

  //       // getVerificationLists();
  //     });
  //   } catch (e) {
  //     // Handle any exceptions that might occur during navigation
  //     print("Error during navigation: $e");
  //     throw Exception("$e");
  //   }
  //   return finalvalue;
  // }

  Future<String?> _showRejectionReasonDialog(BuildContext context, int type) {
    String? errorMessage;
    TextEditingController dialogController = TextEditingController();
    Completer<String?> completer = Completer<String?>();
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (a, d) {
          return AlertDialog(
            surfaceTintColor: Colors.white,
            backgroundColor: Colors.white,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: type == 1
                      ? Text("What would you like to know?",
                          style: AppTextStyles.heading16)
                      : Text("Please provide a reason for rejection",
                          style: AppTextStyles.heading16),
                ),
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () {
                    //  if(controller.text.isEmpty){
                    //   SnackBarUtils.showErrorSnackBar(context, "Please fill the reason");
                    // }else
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // TextField(
                //   controller: dialogController,
                //   decoration: InputDecoration(
                //       errorText: errorMessage,
                // hintText: type != 1
                //     ? "Enter your reason here..."
                //     : "Describe your query"),
                // ),
                TextFormField(
                  controller: dialogController,
                  textInputAction: TextInputAction.done,
                  maxLines: 3,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r"[a-zA-Z0-9\s@&_.,'!?():;\/\-+*=<>#%^$|\\[\]{}]"),
                    ),
                  ],
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    filled: true,
                    hintText: type != 1
                        ? "Enter your reason here..."
                        : "Describe your query",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                if (type != 1)
                  Text(
                    'Note : Once rejected, the tenant will not be able to resubmit their verification.',
                    style: AppTextStyles.resubmitText,
                  )
              ],
            ),
            actions: <Widget>[
              CustomButtons(
                title: type == 1 ? "Send query" : "Submit",
                buttonTypeOutline: false,
                borderPriColor: false,
                onPress: () {
                  FocusScope.of(context).unfocus();
                  if (dialogController.text.trim().length <= 3) {
                    setState(() {
                      errorMessage = 'Please enter some text';
                    });
                  } else {
                    Navigator.of(context).pop();
                    completer.complete(dialogController.text);
                  }
                },
                buttonfullwidth: false,
              ),
            ],
          );
        });
      },
    );

    return completer.future;
  }

  _showMessage(String title, String msg) {
    showDialog(
      context: context,
      builder: (context) {
        // return AlertDialog(
        //   surfaceTintColor: Colors.white,
        //   backgroundColor: Colors.white,
        //   title: Center(
        //     child: Text("${title}"),
        //   ),
        //   actions: <Widget>[
        //     TextButton(
        //       onPressed: () {
        //         Navigator.of(context).pop();
        //         // completer.complete(controller.text);
        //       },
        //       child: Text('Ok'),
        //     ),
        //   ],
        // )

        return AlertDialog(
          surfaceTintColor: Colors.white,
          backgroundColor: Colors.white,
          actionsAlignment: MainAxisAlignment.center,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text("$title", style: AppTextStyles.heading16),
              ),
              // IconButton(
              //   icon: Icon(Icons.close),
              //   onPressed: () {
              //     //  if(controller.text.isEmpty){
              //     //   SnackBarUtils.showErrorSnackBar(context, "Please fill the reason");
              //     // }else
              //     Navigator.of(context).pop();
              //   },
              // ),
            ],
          ),
          content: Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4.0),
              color: Colors.grey.withOpacity(0.2),
            ),
            child: SingleChildScrollView(
              child: Text("$msg", style: AppTextStyles.heading16),
            ),
          ),
          actions: <Widget>[
            Container(
              width: 120,
              height: 48,
              child: CustomButtons(
                title: "Close",
                buttonTypeOutline: false,
                borderPriColor: false,
                onPress: () {
                  Navigator.pop(context);
                },
                buttonfullwidth: true,
              ),
            ),
          ],
        );
      },
    );
  }

  void onFilterTapped(int index) {
    setState(() {
      selectedIndex = index;
      homeFilterIndex = index;
      commercialFilterIndex = index;
      pgFilterIndex = index;
    });
    Navigator.pop(context);
  }

  void _showBottomSheet(tabIndex) {
    showModalBottomSheet(
      enableDrag: false,
      context: context,
      builder: (context) {
        return SubmittedModel(
          type: 0,
          tabIndex: tabIndex,
        );
      },
    );
  }

  //no list
  Widget buildNoListingFoundView() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          SizedBox(height: 30),
          Image.asset(
            'assets/logo/No_Verification_Found_Image_app.png',
            height: 200,
          ),
          SizedBox(height: 30),
          Center(
            child: Text("No verifications submitted yet.",
                style: AppTextStyles.heading16),
          ),
        ],
      ),
    );
  }

//
  Future<void> _showDeleteConfirmationDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirm Delete'),
          content: Text('Are you sure you want to delete this item?'),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, // Red color for the delete button
              ),
              child: Text('Delete'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                // Perform the delete action
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Item deleted')),
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _makePhoneCall(String number) async {
    String phoneNumber = 'tel:+91$number'; // Replace with your phone number
    // ignore: deprecated_member_use
    if (await canLaunch(phoneNumber)) {
      // ignore: deprecated_member_use
      await launch(phoneNumber);
    } else {
      throw 'Could not launch $phoneNumber';
    }
  }

  static Future<void> showAccountConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onAccountSetup,
    required VoidCallback onQrCodeSetup,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: GoogleFonts.nunito(
                color: Colors.black, fontSize: 20, fontWeight: FontWeight.w400),
          ),
          content: Text(
            content,
            style: GoogleFonts.nunito(color: Colors.black),
          ), // Text(content,),
          actions: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop(); // Close the dialog
                    onQrCodeSetup(); // Call the onDelete callback
                  },
                  child: Container(
                    height: 50,
                    width: 100,
                    decoration: BoxDecoration(
                        //color: Colors.white,
                        border:
                            Border.all(color: Color(0XFF0024A5), width: 1.5),
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(
                        'QR Code',
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500,
                            color: Color(0XFF0024A5),
                            fontSize: 16),
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop(); // Close the dialog
                    onAccountSetup(); // Call the onDelete callback
                  },
                  child: Container(
                    height: 50,
                    width: 100,
                    decoration: BoxDecoration(
                        // color: AppColors.secondary_color,
                        border:
                            Border.all(color: Color(0XFF0024A5), width: 1.5),
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(
                        'Form',
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500,
                            color: Color(0XFF0024A5),
                            fontSize: 16),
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

  Future<void> getPropertyDetail(int id) async {
    setState(() {
      _isLoading = true;
    });
    await WebService.propertyDetail(id).then((value) {
      print("getting values==>getting values");
      setState(() {
        propertyDetail = value;
        _isLoading = false;
      });
      Logger().d("propertyDetail==>${propertyDetail}");
    });
  }

  void _showQrCodeBottomSheet(
      BuildContext context, String qrCodeUrl, String propertyName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (context) {
        return SizedBox(
          width: MediaQuery.of(context).size.width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 16),
              Text(
                "${propertyName}",
                style: AppTextStyles.submissionMessage,
              ),
              CachedNetworkImage(
                imageUrl: qrCodeUrl,
                placeholder: (context, url) => CircularProgressIndicator(),
                errorWidget: (context, url, error) => Icon(Icons.error),
                width: 200,
                height: 200,
              ),
              SizedBox(height: 16),
              Text(
                "Scan QR to enroll",
                style: AppTextStyles.iconTextStyle,
              ),
              SizedBox(
                height: 10,
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Share.share(qrCodeUrl, subject: 'QR Code');
                },
                icon: Icon(Icons.share),
                label: Text('Share'),
              ),
              SizedBox(height: 16),
              SizedBox(height: 16),
              SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showTeantRatingsBottomSheet(
      BuildContext context, Verification ratingData) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (context) {
        return SizedBox(
          //height: MediaQuery.of(context).size.height  ,
          width: MediaQuery.of(context).size.width,
          child:
              //SizedBox()
              _buildAutoCategory(context, ratingData),
        );
      },
    );
  }

  String formatDateString(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "N/A";
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMMM yyyy').format(date);
    } catch (e) {
      return "N/A";
    }
  }

  Widget _buildAutoCategory(
    BuildContext context,
    Verification tenantRatingData,
  ) {
    return IntrinsicHeight(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: (tenantRatingData.tenantRatingDetails != null &&
                tenantRatingData.tenantRatingDetails!.isNotEmpty)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  (tenantRatingData.tenantRatingDetails!.length > 1)
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Tenant Latest Review",
                                style: AppTextStyles.submissionMessage),
                            GestureDetector(
                              onTap: () {
                                Navigator.pop(context);
                                if (ratingPaymentStatus == false) {
                                  showPaymentConfirmationDialog(
                                    context: context,
                                    title: 'Access Tenant Reviews',
                                    content:
                                        'To view this tenant\'s past rental reviews, please purchase rating access for ₹49.',
                                    onAccountSetup: () async {
                                      loadingStates = true;
                                      _handlePayment(tenantRatingData);
                                    },
                                  );
                                } else {
                                  showModalBottomSheet(
                                    isDismissible: false,
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) {
                                      return TenantRatingsFeedbackScreen(
                                        tenantRatingData: tenantRatingData,
                                        onRefrence: () {
                                          _verificationFuture =
                                              getVerificationLists(
                                                  homeFilterIndex, tabIndex);
                                        },
                                      );
                                    },
                                  );
                                }
                              },
                              child: Text("See all",
                                  style: AppTextStyles.rentText),
                            ),
                          ],
                        )
                      : Center(
                          child: Text(
                            "Tenant Latest Review",
                            style: AppTextStyles.submissionMessage,
                          ),
                        ),
                  const SizedBox(height: 10),

                  // ✅ Show ONLY the first ratingDetail
                  Builder(builder: (context) {
                    final ratingDetail =
                        tenantRatingData.tenantRatingDetails!.first;
                    final formattedDateStr =
                        formatDateString(ratingDetail.createdAt ?? "");

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.grey.withOpacity(0.75),
                              radius: 30,
                              child: CircleAvatar(
                                backgroundColor:
                                    AppColors.secondary_color.withOpacity(0.8),
                                child: tenantRatingData.user!.profileImages ==
                                            null ||
                                        tenantRatingData
                                            .user!.profileImages!.isEmpty
                                    ? const Center(
                                        child: Icon(Icons.person,
                                            color: Colors.white))
                                    : null,
                                backgroundImage: tenantRatingData
                                                .user!.profileImages !=
                                            null &&
                                        tenantRatingData
                                            .user!.profileImages!.isNotEmpty
                                    ? CachedNetworkImageProvider(
                                        "${tenantRatingData.user!.profileImages!}")
                                    : null,
                                radius: 30,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child:
                                  Text("${tenantRatingData.user!.firstName!}",
                                      style: GoogleFonts.nunito(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black,
                                      )),
                            ),
                            Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    children: [
                                      Text("${ratingDetail.rating}",
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14)),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.star,
                                          color: Colors.white, size: 16),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            RatingBarIndicator(
                              rating: (ratingDetail.rating ?? 0).toDouble(),
                              itemBuilder: (context, index) =>
                                  const Icon(Icons.star, color: Colors.amber),
                              itemCount: 5,
                              itemSize: 30.0,
                              direction: Axis.horizontal,
                            ),
                            Text(
                              "Posted on $formattedDateStr",
                              style: GoogleFonts.nunito(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Colors.black.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0XFFADADAD)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            ratingDetail.heading ?? "",
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0XFFF4F6FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: _buildSubcategoryList(
                                ratingDetail.subcategories ?? []),
                          ),
                        ),
                        const SizedBox(height: 15),
                        if (ratingDetail.reviews != null &&
                            ratingDetail.reviews!.isNotEmpty) ...[
                          Text('Comments',
                              style: GoogleFonts.nunito(
                                fontSize: 18,
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                              )),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal:
                                    MediaQuery.of(context).size.width * 0.04,
                                vertical:
                                    MediaQuery.of(context).size.height * 0.02),
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: Text(
                              ratingDetail.reviews!,
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    );
                  }),
                ],
              )
            : Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/no-data.png', height: 55),
                    const SizedBox(width: 8),
                    Text(
                      'No reviews found',
                      style: GoogleFonts.nunito(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  List<Widget> _buildSubcategoryList(List<Subcategories> subcategories) {
    return List.generate(
      subcategories.length,
      (index) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: SvgPicture.asset(
                'assets/comments.svg',
                color: const Color(0XFFD9D9D9),
                height: 18,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                subcategories[index].subcategory!,
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w500,
                  color: const Color(0XFF2E2E2E),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> showPaymentConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onAccountSetup,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: GoogleFonts.nunito(
                color: Colors.black, fontSize: 20, fontWeight: FontWeight.w600),
          ),
          content: Text(
            content,
            style: GoogleFonts.nunito(color: Colors.black, fontSize: 15),
          ), // Text(content,),
          actions: <Widget>[
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop(); // Close the dialog
                      //onAccountSetup(); // Call the onDelete callback
                    },
                    child: Container(
                      height: 50,
                      // width: 150,
                      decoration: BoxDecoration(
                          // color: AppColors.secondary_color,
                          border: Border.all(color: AppColors.secondary_color),
                          borderRadius: BorderRadius.circular(8)),
                      child: Center(
                        child: Text(
                          'Later',
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w500,
                              color: AppColors.secondary_color),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 8,
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop(); // Close the dialog
                      onAccountSetup(); // Call the onDelete callback
                    },
                    child: Container(
                      height: 50,
                      // width: 150,
                      decoration: BoxDecoration(
                          color: AppColors.secondary_color,
                          borderRadius: BorderRadius.circular(8)),
                      child: Center(
                        child: Text(
                          'Buy Now',
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w500, color: Colors.white),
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

  void _handlePayment(
    Verification tenantRatingData,
  ) {
    if (isLogggedin) {
      setState(() {
        loadingStates = true; // Set loading for this item
      });

      var options = {
        'key': 'rzp_test_ZkLOvWs7XmF5xN',
        'amount': int.parse("${paymentPrice}") * 100,
        'currency': 'INR',
        'name': userDetails!.userDetails.firstName +
            " " +
            userDetails!.userDetails.lastName,
        'description': '',
        'prefill': {
          'contact': userDetails!.userDetails.mobileNo,
          'email': userDetails!.userDetails.email
        },
      };
      //lastSelectedPlanName = plan.id;
      _razorpay.open(options);
    } else {
      Get.to(LoginSignup(),
          transition: Transition.rightToLeft,
          duration: Duration(milliseconds: 500));
    }
  }
}

class VerificationContainer extends StatefulWidget {
  final Pending verification;
  // final int currentIdex;
  final Function() onAccept;
  final Function() onReject;
  final Function() onTap;
  final VoidCallback onViewReson;
  VerificationContainer({
    super.key,
    required this.verification,
    // required this.currentIdex,
    required this.onAccept,
    required this.onReject,
    required this.onTap,
    required this.onViewReson,
  });

  @override
  State<VerificationContainer> createState() => _VerificationContainerState();
}

class _VerificationContainerState extends State<VerificationContainer> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Card(
          elevation: 3.0,
          // height: 243,
          // width: MediaQuery.of(context).size.width,
          // color: Colors.amber,
          surfaceTintColor: Colors.white,
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 133.px,
                      height: MediaQuery.sizeOf(context).width * 0.32,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: CachedNetworkImage(
                          imageUrl: widget.verification.verification!.property!
                              .media[0].filePath!,
                          // height: 286.0,
                          // width: 365.0,
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              CircularProgressIndicator(),
                          errorWidget: (context, url, error) =>
                              Icon(Icons.error),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.sizeOf(context).width * 0.02,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.verification.verification!.property!.propertyName}',
                          style: AppTextStyles.perMonth,
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Text(
                            '${widget.verification.verification!.property!.location!.city}.',
                            textAlign: TextAlign.left,
                            style: AppTextStyles.perMonth),
                        SizedBox(
                          height: 5,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              vertical:
                                  MediaQuery.sizeOf(context).height * 0.01),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 5,
                                backgroundColor: widget.verification
                                            .verification!.status ==
                                        0
                                    ? Colors.orange
                                    : widget.verification.verification!
                                                .status ==
                                            1
                                        ? Colors.green
                                        : widget.verification.verification!
                                                    .status ==
                                                2
                                            ? Color.fromARGB(255, 241, 95, 85)
                                            : widget.verification.verification!
                                                        .status ==
                                                    3
                                                ? Color.fromARGB(
                                                    255, 241, 51, 37)
                                                : null,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                '${getStatus(widget.verification.verification!.status!)}',
                                style: AppTextStyles.status,
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (widget.verification.verification!.status! == 0)
                  SizedBox(height: MediaQuery.sizeOf(context).height * 0.01),
                if (widget.verification.verification!.status! == 0)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      InkWell(
                          onTap: () {
                            widget.onAccept();
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal:
                                    MediaQuery.sizeOf(context).width * 0.12,
                                vertical:
                                    MediaQuery.sizeOf(context).height * 0.015),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: AppColors.primary_color),
                            child: Center(
                              child: Text(
                                'Accept',
                                style: AppTextStyles.buttonWhite16Bold,
                              ),
                            ),
                          )),
                      InkWell(
                          onTap: () {
                            widget.onReject();
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal:
                                    MediaQuery.sizeOf(context).width * 0.12,
                                vertical:
                                    MediaQuery.sizeOf(context).height * 0.015),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border:
                                    Border.all(color: AppColors.primary_color)),
                            child: Center(
                              child: Text(
                                'Query',
                                style: GoogleFonts.nunito(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary_color),
                              ),
                            ),
                          )),
                    ],
                  ),
                if (widget.verification.verification!.status! == 2)
                  SizedBox(height: MediaQuery.sizeOf(context).height * 0.01),
                if (widget.verification.verification!.status! == 2)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                          onTap: () {
                            widget.onViewReson();
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal:
                                    MediaQuery.sizeOf(context).width * 0.12,
                                vertical:
                                    MediaQuery.sizeOf(context).height * 0.015),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: AppColors.primary_color),
                            child: Center(
                              child: Text(
                                'Reason',
                                style: AppTextStyles.buttonWhite16Bold,
                              ),
                            ),
                          )),
                    ],
                  ),
                SizedBox(height: MediaQuery.sizeOf(context).height * 0.01),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String getStatus(int index) {
    switch (index) {
      case 0:
        return "Pending";
      case 1:
        return "Accepted";
      case 2:
        return "Query";
      case 3:
        return "Rejected";

      default:
        return "Pending";
    }
  }
}

class SubmittedModel extends StatefulWidget {
  final int type;
  final int tabIndex;

  const SubmittedModel({
    super.key,
    required this.type,
    required this.tabIndex,
  });

  @override
  State<SubmittedModel> createState() => _SubmittedModelState();
}

class _SubmittedModelState extends State<SubmittedModel> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    print('typessssssss=>${widget.type}');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 5.59,
            ),
            Container(
              width: 54,
              height: 10,
              decoration: BoxDecoration(
                  color: AppColors.textfield_color,
                  border: Border(),
                  borderRadius: BorderRadius.circular(25)),
            ),
            SizedBox(
              height: 30,
            ),
            Image.asset(
              'assets/sampleUse/submit.png',
              height: 200,
              width: 200,
            ),
            SizedBox(
              height: 20,
            ),
            Text(
                widget.type == 0
                    ? 'Tenancy Request Accepted'
                    : 'Tenancy Request Rejected.',
                style: AppTextStyles.submissionMessage),
            SizedBox(
              height: 10,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Text('Note :',
                //     style: GoogleFonts.nunito(
                //         fontWeight: FontWeight.w400,
                //         fontSize: 14.px,
                //         color: Colors.red)),
                Container(
                  width: MediaQuery.of(context).size.width * 0.75,
                  child: Text(
                      widget.type == 0
                          ? "You’ve successfully accepted the tenant’s request. Their phone number is now visible to you, and your contact details have been shared with them as well."
                          : "Check 'My Verifications' to manage pending verifications.",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.paragraph14Black),
                ),
              ],
            ),
            SizedBox(
              height: 15,
            ),
            CustomButtons(
                title: "Got it",
                buttonTypeOutline: false,
                borderPriColor: false,
                onPress: () {
                  Navigator.pop(context);
                },
                buttonfullwidth: false),
            SizedBox(
              height: 25,
            ),
          ],
        ),
      ),
    );
  }
}

class RejectConfirmationModal extends StatelessWidget {
  final VoidCallback onReject;
  final VoidCallback onRejectPermanently;
  const RejectConfirmationModal(
      {super.key, required this.onReject, required this.onRejectPermanently});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: 12,
            width: 60,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          SizedBox(
            height: 15,
          ),
          // Text(
          //   'Verification Query confirmation',
          //   style: GoogleFonts.nunito(
          //       fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
          // ),
          // SizedBox(
          //   height: 10,
          // ),
          Text(
            'Do you want to send a query or reject this tenancy request? You can send up to 3 queries per request.',
            textAlign: TextAlign.center,
            style: AppTextStyles.heading18,
          ),
          SizedBox(
            height: 15,
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      // onAccept();

                      onRejectPermanently();
                    },
                    child: Container(
                      // height: 70,
                      // width: ,
                      padding:
                          EdgeInsets.symmetric(horizontal: 5, vertical: 15),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.secondary_color)),
                      child: Center(
                        child: Text(
                          "Reject Request",
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            color: AppColors.secondary_color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 5,
                ),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      onReject();
                    },
                    child: Container(
                      // width: ,
                      padding:
                          EdgeInsets.symmetric(horizontal: 5, vertical: 15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: AppColors.secondary_color,
                      ),
                      //border: Border.all(color: AppColors.primary_color)),
                      child: Center(
                        child: Text(
                          "Send Query",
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
          )
        ],
      ),
    );
  }
}

class TenantRatingsFeedbackScreen extends StatefulWidget {
  final Verification tenantRatingData;
  final VoidCallback onRefrence;
  const TenantRatingsFeedbackScreen(
      {super.key, required this.tenantRatingData, required this.onRefrence});

  @override
  State<TenantRatingsFeedbackScreen> createState() =>
      _TenantRatingsFeedbackScreenState();
}

class _TenantRatingsFeedbackScreenState
    extends State<TenantRatingsFeedbackScreen> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
          child: Stack(
            children: [
              Container(
                height: MediaQuery.sizeOf(context).height * 0.8,
                margin: EdgeInsets.only(
                    top: MediaQuery.sizeOf(context).height * 0.05),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [Colors.white, Color(0XFFE9EEFF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                  borderRadius: BorderRadius.all(
                    Radius.circular(8),
                  ),
                ),
                child: ListView(
                  // controller: scrollController,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: CloseButton(
                        onPressed: () {
                          Navigator.pop(context);
                          widget.onRefrence();
                        },
                      ),
                    ),
                    Center(
                      child: Text(
                        "Tenant Latest Review",
                        style: GoogleFonts.nunito(
                            fontSize: 20.px,
                            fontWeight: FontWeight.w600,
                            color: Color(0XFF070059)),
                      ),
                    ),
                    SizedBox(height: 10),

                    // SvgPicture.asset('assets/login_bg1.svg'),
                    // SizedBox(height: 10),
                    ...widget.tenantRatingData.tenantRatingDetails
                            ?.map((ratingDetail) {
                          final formattedDateStr =
                              formatDateString(ratingDetail.createdAt ?? "");

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor:
                                        Colors.grey.withOpacity(0.75),
                                    radius: 30,
                                    child: CircleAvatar(
                                      backgroundColor: AppColors.secondary_color
                                          .withOpacity(0.8),
                                      child: widget.tenantRatingData.user!
                                                      .profileImages ==
                                                  null ||
                                              widget.tenantRatingData.user!
                                                  .profileImages!.isEmpty
                                          ? const Center(
                                              child: Icon(Icons.person,
                                                  color: Colors.white))
                                          : null,
                                      backgroundImage: widget.tenantRatingData
                                                      .user!.profileImages !=
                                                  null &&
                                              widget.tenantRatingData.user!
                                                  .profileImages!.isNotEmpty
                                          ? CachedNetworkImageProvider(
                                              "${widget.tenantRatingData.user!.profileImages!}")
                                          : null,
                                      radius: 30,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                        "${widget.tenantRatingData.user!.firstName!}",
                                        style: GoogleFonts.nunito(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                        )),
                                  ),
                                  Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.green,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Row(
                                          children: [
                                            Text("${ratingDetail.rating}",
                                                style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 14)),
                                            const SizedBox(width: 4),
                                            const Icon(Icons.star,
                                                color: Colors.white, size: 16),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  RatingBarIndicator(
                                    rating:
                                        (ratingDetail.rating ?? 0).toDouble(),
                                    itemBuilder: (context, index) => const Icon(
                                        Icons.star,
                                        color: Colors.amber),
                                    itemCount: 5,
                                    itemSize: 30.0,
                                    direction: Axis.horizontal,
                                  ),
                                  Text(
                                    "Posted on $formattedDateStr",
                                    style: GoogleFonts.nunito(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black.withOpacity(0.6),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: const Color(0XFFADADAD)),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  ratingDetail.heading ?? "",
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 7),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0XFFF4F6FF),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: _buildSubcategoryList(
                                      ratingDetail.subcategories ?? []),
                                ),
                              ),
                              const SizedBox(height: 15),
                              if (ratingDetail.reviews != null &&
                                  ratingDetail.reviews!.isNotEmpty) ...[
                                Text('Comments',
                                    style: GoogleFonts.nunito(
                                      fontSize: 18,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                    )),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal:
                                          MediaQuery.of(context).size.width *
                                              0.04,
                                      vertical:
                                          MediaQuery.of(context).size.height *
                                              0.02),
                                  width: MediaQuery.of(context).size.width,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(12.0),
                                  ),
                                  child: Text(
                                    ratingDetail.reviews!,
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w400,
                                        color: Colors.black),
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ],
                          );
                        }).toList() ??
                        [],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String formatDateString(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "N/A";
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMMM yyyy').format(date);
    } catch (e) {
      return "N/A";
    }
  }

  List<Widget> _buildSubcategoryList(List<Subcategories> subcategories) {
    return List.generate(
      subcategories.length,
      (index) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: SvgPicture.asset(
                'assets/comments.svg',
                color: const Color(0XFFD9D9D9),
                height: 18,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                subcategories[index].subcategory!,
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w500,
                  color: const Color(0XFF2E2E2E),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
