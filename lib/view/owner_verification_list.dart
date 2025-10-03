import 'dart:async';
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/svg.dart';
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
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/new_enrollment_preview.dart';
import 'package:who_we/view/new_verify_formpreview.dart';
import 'package:who_we/view/pg/pg_details_view_screen.dart';
import 'package:who_we/view/propertydetails.dart';
import 'package:who_we/view/subscription/mypaymentsList.dart';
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

  int tabIndex = 3;
  late int homeFilterIndex;
  late int commercialFilterIndex;
  int selectedIndex = 4;

  late Commercial homeVerificationList;
  late Commercial commercialVerificationList;
  Commercial? pgVerificationList;
  late int pgFilterIndex;
  bool isLoading = false;

  late TextEditingController _startDate;
  late TextEditingController _endDate;
  late TextEditingController _planType;
  late List<bool> selectedStatuses;
  late Razorpay _razorpay;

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
  Map<String, dynamic> pGRoomCount = {};
  bool? ratingPaymentStatus;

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
    selectedStatuses = List.filled(options.length, true);
    tabIndex = widget.tabIndex;
    homeFilterIndex = widget.homeFilterIndex;
    commercialFilterIndex = widget.homeFilterIndex;
    pgFilterIndex = widget.homeFilterIndex;
    _startDate = TextEditingController();
    _endDate = TextEditingController();
    _planType = TextEditingController();

    _verificationFuture = getVerificationLists(homeFilterIndex, tabIndex);
    _isLoading = false;
    loadLimits();
    _razorpay = Razorpay();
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

    await WebService.viewProfile(context).then((value) async {
      setState(() {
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
        pGRoomCount = {
          "pGRoomTotalCount": value.data!.limits!.roomCount!.totalAllowed,
          "pGRoomUsedCount": value.data!.limits!.roomCount!.used,
          "pGRoomRemainingCount": value.data!.limits!.roomCount!.remaining
        };
      });
      String jsonData = jsonEncode(value.data!.toJson());
      await prefs.setString('userdetails', jsonData);
    });
    await prefs.setString("verificationCount", jsonEncode(verificationCount));
    await prefs.setString("postPropertyCount", jsonEncode(postPropertyCount));
    await prefs.setString("pGRoomCount", jsonEncode(pGRoomCount));
  }

  Future<Verificationlist> getVerificationLists(
      int navigatevalue, int tabvalue) async {
    var result = await getEnrollmentList();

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
      body: _isLoading
          ? const CustomLoader()
          : SingleChildScrollView(
        child: Padding(
          padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                      'My Enquiries',
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w600,
                        fontSize: 20.px,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.01,
              ),
              const SizedBox(
                height: 5,
              ),
              FutureBuilder<Verificationlist>(
                  future: _verificationFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 120),
                        child: Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12.0),
                            child: Image.asset(
                              'assets/chennai_pg.png',
                              height: 70,
                            ),
                          ),
                        ),
                      );
                    } else if (snapshot.hasError) {
                      return Center(
                          child: Text('Error: ${snapshot.error}'));
                    } else if (!snapshot.hasData ||
                        snapshot.data == null) {
                      return const Center(child: Text(''));
                    }

                    final homeVerificationList = snapshot.data!.home!;
                    final commercialVerificationList =
                    snapshot.data!.commercial!;
                    final pgVerificationList = snapshot.data!.pg!;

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
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemBuilder: (context, index) {
                              final verificationItem = currentList[index];

                              return VerifyContainer(
                                onCallUser: () async {
                                  _makePhoneCall(verificationItem
                                      .verification!.user!.mobileNo!);
                                },
                                onViewPropertyInfo: () async {
                                  Get.to(
                                    PgDetailsViewScreen(
                                      propertyId: verificationItem
                                          .verification!.propertyId!,
                                      userType: 2,
                                      isLoggedIn: isLogggedin,
                                    ),
                                    transition: Transition.rightToLeft,
                                    // Choose from various transition options
                                    duration:
                                    const Duration(milliseconds: 500),
                                  );
                                },
                                title: "",
                                verification: verificationItem,
                                tenant: false,
                                onAccept: () {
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
                                                .app_primary_color,
                                            singleBtn: false);
                                      });
                                },
                                onReject: () async {
                                  if (verificationItem
                                      .verification!.resubmitcount !=
                                      4) {
                                    var status;
                                    String? reason =
                                    await _showRejectionReasonDialog(
                                        context, 1);
                                    if (reason != null &&
                                        reason.isNotEmpty) {
                                      status = await onRejectVerification(
                                        verificationItem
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
                                                type: 2,
                                                tabIndex: tabIndex,
                                              ),
                                        );
                                      }
                                    }
                                  } else {
                                    await showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (context) {
                                        Future.delayed(
                                            const Duration(seconds: 3),
                                                () {
                                              if (Navigator.canPop(context)) {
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
                                                margin:
                                                const EdgeInsets.only(
                                                    top: 30),
                                                padding:
                                                const EdgeInsets.only(
                                                    top: 40,
                                                    left: 20,
                                                    right: 20,
                                                    bottom: 20),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                  BorderRadius
                                                      .circular(20),
                                                ),
                                                child: const Text(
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
                                              const CircleAvatar(
                                                backgroundColor:
                                                Colors.white,
                                                radius: 30,
                                                child: CircleAvatar(
                                                  backgroundColor:
                                                  AppColors
                                                      .secondary_color,
                                                  radius: 25,
                                                  child: Icon(Icons.info,
                                                      color: Colors.white,
                                                      size: 30),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    );

                                    var status;
                                    String? reason =
                                    await _showRejectionReasonDialog(
                                        context, 1);
                                    if (reason != null &&
                                        reason.isNotEmpty) {
                                      status = await onRejectVerification(
                                        verificationItem
                                            .verification!.id!,
                                        context,
                                        reason,
                                        tabIndex,
                                      );
                                      if (status == 200) {}
                                    }
                                  }
                                },
                                onRejectPermanently: () async {
                                  var status;
                                  String? reason =
                                  await _showRejectionReasonDialog(
                                      context, 2);
                                  if (reason != null &&
                                      reason.isNotEmpty) {
                                    status =
                                    await onRejectPermanentVerification(
                                      verificationItem.verification!.id!,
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
                                },
                                onTap: () async {
                                  if (verificationItem.verification!
                                      .property!.view_status ==
                                      true) {
                                    SnackBarUtils.showErrorSnackBar(
                                        context,
                                        verificationItem.verification!
                                            .property!.message ??
                                            '');
                                    return; // Exit early
                                  } else {
                                    final value = await onMarkedView(
                                        verificationItem
                                            .verification!.id!,
                                        verificationItem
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
                                            verificationItem,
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
                                                            verificationItem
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
                                            onReject: () async {
                                              if (verificationItem
                                                  .verification!
                                                  .property!
                                                  .view_status ==
                                                  true) {
                                                SnackBarUtils
                                                    .showErrorSnackBar(
                                                    context,
                                                    verificationItem
                                                        .verification!
                                                        .property!
                                                        .message ??
                                                        '');
                                                return; // Exit early
                                              } else {
                                                if (verificationItem
                                                    .verification!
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
                                                          .verification!
                                                          .id!,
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
                                                              type: 2,
                                                              tabIndex:
                                                              tabIndex,
                                                            ),
                                                      );
                                                    }
                                                  }
                                                } else {
                                                  await showDialog(
                                                    context: context,
                                                    barrierDismissible:
                                                    false,
                                                    builder: (context) {
                                                      Future.delayed(
                                                          const Duration(
                                                              seconds: 3),
                                                              () {
                                                            if (Navigator
                                                                .canPop(
                                                                context)) {
                                                              Navigator.of(
                                                                  context)
                                                                  .pop();
                                                            }
                                                          });

                                                      return Dialog(
                                                        backgroundColor:
                                                        Colors
                                                            .transparent,
                                                        child: Stack(
                                                          alignment:
                                                          Alignment
                                                              .topCenter,
                                                          children: [
                                                            // Main Dialog Body
                                                            Container(
                                                              margin: const EdgeInsets
                                                                  .only(
                                                                  top:
                                                                  30),
                                                              padding: const EdgeInsets
                                                                  .only(
                                                                  top: 40,
                                                                  left:
                                                                  20,
                                                                  right:
                                                                  20,
                                                                  bottom:
                                                                  20),
                                                              decoration:
                                                              BoxDecoration(
                                                                color: Colors
                                                                    .white,
                                                                borderRadius:
                                                                BorderRadius.circular(
                                                                    20),
                                                              ),
                                                              child:
                                                              const Text(
                                                                "You’ve reached the maximum limit of 4 resubmissions. This query will be automatically rejected.",
                                                                textAlign:
                                                                TextAlign
                                                                    .center,
                                                                style:
                                                                TextStyle(
                                                                  fontSize:
                                                                  16,
                                                                  fontWeight:
                                                                  FontWeight.w500,
                                                                ),
                                                              ),
                                                            ),
                                                            // Top Circular Success Icon
                                                            const CircleAvatar(
                                                              backgroundColor:
                                                              Colors
                                                                  .white,
                                                              radius: 30,
                                                              child:
                                                              CircleAvatar(
                                                                backgroundColor:
                                                                AppColors
                                                                    .secondary_color,
                                                                radius:
                                                                25,
                                                                child: Icon(
                                                                    Icons
                                                                        .info,
                                                                    color: Colors
                                                                        .white,
                                                                    size:
                                                                    30),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    },
                                                  );

                                                  var status;
                                                  String? reason =
                                                  await _showRejectionReasonDialog(
                                                      context, 1);
                                                  if (reason != null &&
                                                      reason.isNotEmpty) {
                                                    status =
                                                    await onRejectVerification(
                                                      verificationItem
                                                          .verification!
                                                          .id!,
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
                                reSubmitInfo: verificationItem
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
                                          verificationItem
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
                                        verificationItem.verification!
                                            .status ==
                                            2 ||
                                            verificationItem
                                                .verification!
                                                .status ==
                                                0
                                            ? "Detail query"
                                            : "Rejected reason",
                                        verificationItem
                                            .verification!.rejectReason),
                                resubmitCount: verificationItem
                                    .verification!.resubmitcount ??
                                    0,
                              );
                            },
                            separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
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

  static String convertDateString(String inputDate) {
    DateFormat inputFormat = DateFormat('dd | MM | yyyy');
    DateFormat outputFormat = DateFormat('yyyy-MM-dd');

    DateTime dateTime = inputFormat.parse(inputDate);

    String outputDate = outputFormat.format(dateTime);

    return outputDate;
  }

  Future<int> onAcceptVerification(int verificationId, BuildContext context,
      /*int navigateValue,*/ int tabValue) async {
    setState(() {
      isLoading = true;
    });

    try {
      int finalValue = await WebService.acceptVerification(verificationId);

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

  Future<String?> _showRejectionReasonDialog(BuildContext context, int type) {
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
                  icon: const Icon(Icons.close),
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
                const SizedBox(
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
                secondaryColor: true,
                onPress: () {
                  FocusScope.of(context).unfocus();
                  if (dialogController.text.trim().length <= 3) {
                    setState(() {});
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
            ],
          ),
          content: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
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
          const SizedBox(height: 30),
          Image.asset(
            'assets/logo/No_Verification_Found_Image_app.png',
            height: 200,
          ),
          const SizedBox(height: 30),
          Center(
            child: Text("No verifications submitted yet.",
                style: AppTextStyles.heading16),
          ),
        ],
      ),
    );
  }

//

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

  Future<void> getPropertyDetail(int id) async {
    setState(() {
      _isLoading = true;
    });
    await WebService.propertyDetailUser(id).then((value) {
      print("getting values==>getting values");
      setState(() {
        propertyDetail = value;
        _isLoading = false;
      });
      Logger().d("propertyDetail==>${propertyDetail}");
    });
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
            const SizedBox(
              height: 5.59,
            ),
            Container(
              width: 54,
              height: 10,
              decoration: BoxDecoration(
                  color: AppColors.textfield_color,
                  border: const Border(),
                  borderRadius: BorderRadius.circular(25)),
            ),
            const SizedBox(
              height: 30,
            ),
            Image.asset(
              'assets/sampleUse/submit.png',
              height: 200,
              width: 200,
            ),
            const SizedBox(
              height: 20,
            ),
            Text(
                widget.type == 0
                    ? 'Tenancy Request Accepted'
                    : widget.type == 1
                    ? 'Tenancy Request Rejected.'
                    : 'Query Sent Successfully',
                style: AppTextStyles.submissionMessage),
            const SizedBox(
              height: 10,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: MediaQuery.of(context).size.width * 0.75,
                  child: Text(
                      widget.type == 0
                          ? "You’ve successfully accepted the tenant’s request. Their phone number is now visible to you, and your contact details have been shared with them as well."
                          : widget.type == 1
                          ? "Check 'My Verifications' to manage pending verifications."
                          : "Your message has been shared with the other party. You’ll be notified when they respond.",
                      textAlign: TextAlign.center,
                      style: AppTextStyles.paragraph14Black),
                ),
              ],
            ),
            const SizedBox(
              height: 15,
            ),
            CustomButtons(
                title: "Got it",
                buttonTypeOutline: false,
                borderPriColor: false,
                secondaryColor: true,
                onPress: () {
                  Navigator.pop(context);
                },
                buttonfullwidth: false),
            const SizedBox(
              height: 25,
            ),
          ],
        ),
      ),
    );
  }
}
