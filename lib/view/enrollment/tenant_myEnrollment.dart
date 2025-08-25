import 'dart:async';
import 'dart:convert' show jsonDecode;

import 'package:cloud_firestore/cloud_firestore.dart'
    show DocumentSnapshot, FirebaseFirestore, QuerySnapshot;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/otpModal.dart' show UserData;
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';

import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/custom_dialog_box.dart';
import 'package:who_we/utils/dialogUtils.dart';
import 'package:who_we/utils/enrollmentForm.dart';
import 'package:who_we/utils/newEnrollmentContainer.dart';
import 'package:who_we/utils/responsiveUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/UserRatings/postRatings.dart';
import 'package:who_we/view/acceptanceCode.dart';
import 'package:who_we/view/bottom_modals/submittedModel.dart';
import 'package:who_we/view/chat_screen/user_chat_conversation.dart'
    show ChatConversationScreen;
import 'package:who_we/view/enrollment/enrollmentPreview.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/new_enrollment_preview.dart';
import 'package:who_we/view/profile.dart';
import 'package:who_we/widgets/customLoader.dart';

import '../newDashBoard.dart';

class MyEnrollments extends StatefulWidget {
  final int currentindex;
  final int homeFilterIndex;
  final bool isBottomMenu;
  final VoidCallback? onDashBoardBack;
  const MyEnrollments(
      {super.key,
      required this.currentindex,
      required this.homeFilterIndex,
      required this.isBottomMenu,
      this.onDashBoardBack});

  @override
  State<MyEnrollments> createState() => _MyEnrollmentsState();
}

class _MyEnrollmentsState extends State<MyEnrollments>
    with TickerProviderStateMixin {
  bool? isLogggedin = false;

  static int currentindex = 1;
  late int homeFilterIndex;
  late int commercialFilterIndex;
  late int pgFilterIndex;
  int selectedIndex = 5;

  bool isLoading = false;
  Commercial? homeEnrollmentList;
  Commercial? commercialEnrollmentList;
  Commercial? pgEnrollmentList;
  List<Map<String, dynamic>> options = [
    {
      'icon': 'assets/updatedIcons/hovee_rent_app_pending.svg',
      'title': 'Processing'
    },
    {
      'icon': 'assets/updatedIcons/hovee_rent_app_accepted.svg',
      'title': 'Enrolled'
    },
    {
      'icon': 'assets/updatedIcons/hovee_rent_app_query.svg',
      'title': 'Queried',
    },
    {
      'icon': 'assets/updatedIcons/hovee_rent_app_rejected.svg',
      'title': 'Rejected'
    },
    {
      'icon': 'assets/updatedIcons/hovee_rent_app_rejected.svg',
      'title': 'Closed'
    },
    {'icon': 'assets/updatedIcons/hovee_rent_app_pending.svg', 'title': 'All'},
  ];
  late TextEditingController _startDate;
  late TextEditingController _endDate;
  late TextEditingController _planType;
  late TextEditingController _rejectReason;
  late TextEditingController _selectedRoomCategoryType;
  Future<TenantMyEnrollments>? enrollmentFuture;
  bool _isChecked = false;
  final _dateFormatter = MaskTextInputFormatter(
    mask: '## | ## | ####',
    type: MaskAutoCompletionType.eager,
    filter: {"#": RegExp(r'[0-9]')},
  );
  bool _isLoading = true;

  UserData? userDetails;

  late List<bool> selectedStatuses;

  void getLoggedin(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    isLogggedin = prefs.getBool('isLoggedIn');
    print("getting islog==>${isLogggedin}");
    if (isLogggedin == false || isLogggedin == null) {
      Get.to(
        LoginSignup(onBackPressed: () {
          Get.off(
            NewDashBoard(
              isRegistered: false,
              isTenant: false,
              isOwner: false,
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: Duration(milliseconds: 500),
          );
          // Navigator.pushReplacement(
          //   context,
          //   MaterialPageRoute(
          //     builder: (context) => NewDashBoard(
          //       isRegistered: false,
          //       isTenant: false,
          //       isOwner: false,
          //     ),
          //   ),
          // );
        }),
        transition:
            Transition.rightToLeft, // Choose from various transition options
        duration: Duration(milliseconds: 500),
      );
      // Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //         builder: (context) => LoginSignup(
      //               onBackPressed: () {
      //                 Navigator.pushReplacement(
      //                   context,
      //                   MaterialPageRoute(
      //                     builder: (context) => NewDashBoard(
      //                       isRegistered: false,
      //                       isTenant: false,
      //                       isOwner: false,
      //                     ),
      //                   ),
      //                 );
      //               },
      //             )));
    } else {
      setState(() {
        enrollmentFuture = getEnrollmentLists(homeFilterIndex, currentindex);
        _isLoading = false; // Disable loading state once future is assigned
      });
      // enrollmentFuture = getEnrollmentLists(homeFilterIndex, currentindex);
    }

    //  else {
    //   getEnrollmentList(homeFilterIndex, currentindex);
    // }
  }

  @override
  void initState() {
    super.initState();
    selectedStatuses = List.filled(options.length, true);
    currentindex = widget.currentindex;
    homeFilterIndex = 5;
    commercialFilterIndex = widget.homeFilterIndex;
    pgFilterIndex = widget.homeFilterIndex;

    _startDate = TextEditingController();
    _endDate = TextEditingController();
    _planType = TextEditingController();
    _rejectReason = TextEditingController();
    _selectedRoomCategoryType = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getLoggedin(context);
    });

    //  if(isLogggedin!)
    // getEnrollmentList(0, 1);
  }

  Future<TenantMyEnrollments> getEnrollmentLists(
      int navigatevalue, int tabvalue) async {
    // setState(() {
    //   currentindex = tabvalue;
    //   homeFilterIndex = navigatevalue;
    //   commercialFilterIndex = navigatevalue;
    //   pgFilterIndex = navigatevalue;
    // });
    //  return await getEnrollmentListWithRetry();
    // return await WebService.getEnrollmentListtenant();

    var result = await getEnrollmentListWithRetry();

    // Update state once the result is available
    setState(() {
      currentindex = tabvalue;
      homeFilterIndex = navigatevalue;
      commercialFilterIndex = navigatevalue;
      pgFilterIndex = navigatevalue;
    });
    return result;
  }

  Future<TenantMyEnrollments> getEnrollmentListWithRetry(
      {int retryCount = 3,
      Duration retryDelay = const Duration(seconds: 2)}) async {
    for (int attempt = 0; attempt < retryCount; attempt++) {
      try {
        // If the API call is successful, return the result and exit the loop
        final result = await WebService.getEnrollmentListtenant();
        return result;
      } catch (e) {
        // If the max retry attempts are reached, throw an exception
        if (attempt == retryCount - 1) {
          throw Exception("Max retry attempts reached");
        }
        // Wait for the retry delay before the next attempt
        await Future.delayed(retryDelay);
      }
    }
    // This line will never be reached due to the return statements above
    throw Exception("Failed after retrying");
  }

//   Future<TenantMyEnrollments> getEnrollmentListWithRetry(
//     {int retryCount = 3, Duration retryDelay = const Duration(seconds: 2)}) async {
//   for (int attempt = 0; attempt < retryCount; attempt++) {
//     try {
//       return await WebService.getEnrollmentListtenant();
//     } catch (e) {
//       if (attempt == retryCount - 1) {
//         throw Exception("Max retry attempts reached");
//       }
//       await Future.delayed(retryDelay);
//     }
//   }
//   throw Exception("Failed after retrying");
// }

  List<Enrolling> getFilteredEnrollList(
      Commercial enrollmentList, int filterIndex) {
    print("getting values printed==>${filterIndex}");
    switch (filterIndex) {
      case 0: // Pending
        return enrollmentList.enrolling;
      case 1: // Accepted
        return enrollmentList.enrolled;
      case 2: // Rejected
        return enrollmentList.rejected;
      case 3: // No-Action
        return enrollmentList.rejectedPermanently;
      case 4: // All
        return enrollmentList.cancel;
      case 5:
        return enrollmentList.all;
      default:
        return [];
    }
  }

  @override
  void dispose() {
    // verifyController!.dispose();
    _startDate.dispose();
    _endDate.dispose();
    _planType.dispose();
    super.dispose();
  }

  Widget buildNoListingFoundView() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          SizedBox(height: 30),
          Image.asset(
            'assets/sampleUse/No_Enrollment_Found_Image_web.png',
            height: 200,
          ),
          SizedBox(height: 30),
          Center(
            child: Text(
              "No properties enrolled yet.",
              style: AppTextStyles.heading16,
            ),
          ),
        ],
      ),
    );
  }

  void _handleCheckboxChanged(bool value) {
    setState(() {
      _isChecked = value;
    });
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('My Enrollments',
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w600,
                              fontSize: 20.px,
                              color: Colors.black,
                            )),
                        // GestureDetector(
                        //   onTap: () {
                        //     // Show dropdown menu for filter options
                        //     // showFilterDropdown(context);
                        //     filterDialog(context);
                        //   },
                        //   child: Icon(Icons.filter_list),
                        // )
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        TabBarUtils(
                          onTabSelected: (int index) {
                            setState(() {
                              currentindex = index;
                            });
                          },
                          title_01: "Home",
                          title_02: "Commercial",
                          title_03: "PG",
                          currentIndex: currentindex,
                        ),
                        GestureDetector(
                          onTap: () {
                            // filterDialog(context);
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
                    SizedBox(height: 10),
                    FutureBuilder(
                        future: enrollmentFuture,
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
                          print("ptinty errkmrg");
                          final homeVerificationList =
                              snapshot.data!.data!.home!;
                          final commercialVerificationList =
                              snapshot.data!.data!.commercial!;
                          final pgVerificationList = snapshot.data!.data!.pg;

                          List<Enrolling> currentList;
                          print("ptinty 2md==>?${pgVerificationList == null}");
                          switch (currentindex) {
                            case 1:
                              currentList = getFilteredEnrollList(
                                  homeVerificationList, homeFilterIndex);
                              ;
                              print("ptinty 0d");
                              break;
                            case 2:
                              currentList = getFilteredEnrollList(
                                  commercialVerificationList,
                                  commercialFilterIndex);
                              print("ptinty 1md");
                              break;
                            case 3:
                              currentList = getFilteredEnrollList(
                                  pgVerificationList!, pgFilterIndex);
                              print("ptinty 3md");
                              break;
                            default:
                              currentList = [];
                          }

                          if (currentList.isEmpty) {
                            return buildNoListingFoundView();
                          }
                          print("ptin123456ty 2md");
                          return ListView.separated(
                            physics:
                                NeverScrollableScrollPhysics(), // Prevent inner scrolling
                            shrinkWrap: true,
                            separatorBuilder: (context, index) =>
                                SizedBox(height: 10),
                            itemCount: currentList.length,
                            itemBuilder: (context, index) {
                              var enrollmentItem = currentList[index];

                              return InkWell(
                                onTap: () {
                                  showModalBottomSheet(
                                      context: context,
                                      isDismissible: false,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) => EnrollmentPreview(
                                            onReasonView: () {
                                              String rejectMsg =
                                                  enrollmentItem.rejectReason!;
                                              String cancelMsg =
                                                  enrollmentItem.cancelReason!;

                                              showDialog(
                                                context: context,
                                                builder: (context) {
                                                  return AlertDialog(
                                                    surfaceTintColor:
                                                        Colors.white,
                                                    backgroundColor:
                                                        Colors.white,
                                                    actionsAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    title: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Expanded(
                                                          child: Text(
                                                            "${enrollmentItem.status == 0 || enrollmentItem.status == 1 || enrollmentItem.status == 3 ? "Detail query" : enrollmentItem.status == 5 ? "Enrollment Closure Reason" : "Rejected reason"}",
                                                            style: AppTextStyles
                                                                .heading16,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    content: Container(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 12,
                                                              vertical: 16),
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(4.0),
                                                        color: Colors.grey
                                                            .withOpacity(0.2),
                                                      ),
                                                      child:
                                                          SingleChildScrollView(
                                                        child: Text(
                                                          (rejectMsg
                                                                      .trim()
                                                                      .isNotEmpty ||
                                                                  rejectMsg !=
                                                                      "")
                                                              ? rejectMsg
                                                              : cancelMsg,
                                                          style: AppTextStyles
                                                              .heading16,
                                                        ),
                                                      ),
                                                    ),
                                                    actions: <Widget>[
                                                      Container(
                                                        width: 120,
                                                        height: 48,
                                                        child: CustomButtons(
                                                          title: "Close",
                                                          buttonTypeOutline:
                                                              false,
                                                          borderPriColor: false,
                                                          onPress: () {
                                                            Navigator.pop(
                                                                context);
                                                          },
                                                          buttonfullwidth: true,
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                },
                                              );
                                            },
                                            onCancelEnrollment: () async {
                                              String? reason =
                                                  await _showRejectionReasonDialog(
                                                      context, 2, 0);

                                              if (reason != null &&
                                                  reason.isNotEmpty) {
                                                onCancelEnrollment(
                                                    enrollmentItem.id!,
                                                    reason,
                                                    currentindex);
                                              }
                                            },
                                            onResendEnrollment: () async {
                                              // final currentContext = context;
                                              var result = await WebService
                                                  .resendEnrollmentTenant(
                                                context,
                                                enrollmentItem.id!,
                                              );
                                              if (result == 200) {
                                                SnackBarUtils.showSuccessSnackBar(
                                                    context,
                                                    'Enrollment re-requested successfully!');
                                                Navigator.pop(context);
                                              }
                                            },
                                            onSubmitAcceptancecode: () async {
                                              if (enrollmentItem
                                                  .allowEnrollment == true) {
                                                final parentContext =
                                                    Navigator.of(context,
                                                            rootNavigator: true)
                                                        .context;

                                                int statuscode =
                                                    await WebService
                                                        .submitAcceptanceCode(
                                                            parentContext,
                                                            enrollmentItem.id!,
                                                            '');

                                                if (statuscode == 200) {
                                                  showModalBottomSheet(
                                                      barrierColor: Colors.black
                                                          .withOpacity(
                                                        0.8,
                                                      ),
                                                      context: parentContext,
                                                      isScrollControlled: true,
                                                      isDismissible: false,
                                                      enableDrag: false,
                                                      shape:
                                                          const RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .vertical(
                                                          top: Radius.circular(
                                                            0.0,
                                                          ),
                                                        ), // Set border radius
                                                      ),
                                                      builder: (BuildContext
                                                          context) {
                                                        return EnrollSuccessPopUp(
                                                          userType: 1,
                                                        );
                                                      });
                                                  // Navigator.pop(
                                                  // context);
                                                  enrollmentFuture =
                                                      getEnrollmentLists(
                                                          1, currentindex);
                                                } else if (statuscode == 201) {
                                                  showModalBottomSheet(
                                                    isDismissible: false,
                                                    context: parentContext,
                                                    isScrollControlled: true,
                                                    backgroundColor:
                                                        Colors.transparent,
                                                    builder: (context) {
                                                      return Container(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                          vertical: 20,
                                                          horizontal: 20,
                                                        ),
                                                        width: double.infinity,
                                                        height: 240,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                        ),
                                                        child: Column(
                                                          children: [
                                                            Text(
                                                              "This address is already linked to an existing 'home' property. Please enter a different address to continue this enrollment.",
                                                              style:
                                                                  AppTextStyles
                                                                      .heading16,
                                                            ),
                                                            SizedBox(
                                                              height: 20,
                                                            ),
                                                            Container(
                                                              height: 112,
                                                              child: Column(
                                                                children: [
                                                                  Expanded(
                                                                    child:
                                                                        InkWell(
                                                                      onTap:
                                                                          () async {
                                                                        Navigator.pop(
                                                                            context);

                                                                        bool?
                                                                            isAddressUpdated =
                                                                            await Navigator.push(
                                                                          context,
                                                                          MaterialPageRoute(
                                                                            builder: (context) =>
                                                                                Profile(role: "Tenant", tabValue: 2),
                                                                          ),
                                                                        );
                                                                        if (isAddressUpdated !=
                                                                                null &&
                                                                            isAddressUpdated) {}
                                                                      },
                                                                      child:
                                                                          Container(
                                                                        decoration: BoxDecoration(
                                                                            color:
                                                                                AppColors.primary_color,
                                                                            borderRadius: BorderRadius.circular(12)),
                                                                        child:
                                                                            Center(
                                                                          child:
                                                                              Text(
                                                                            'Change Address',
                                                                            style:
                                                                                AppTextStyles.quoteMark,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  SizedBox(
                                                                    height: 12,
                                                                  ),
                                                                  Expanded(
                                                                    child:
                                                                        InkWell(
                                                                      onTap:
                                                                          () {
                                                                        Navigator.pop(
                                                                            context);
                                                                      },
                                                                      child:
                                                                          Container(
                                                                        decoration: BoxDecoration(
                                                                            color:
                                                                                AppColors.primary_color,
                                                                            borderRadius: BorderRadius.circular(12)),
                                                                        child:
                                                                            Center(
                                                                          child:
                                                                              Text(
                                                                            'Cancel',
                                                                            style:
                                                                                AppTextStyles.quoteMark,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    },
                                                  );
                                                }
                                              } else {
                                                showDeleteConfirmationDialog(
                                                  context: context,
                                                  title: 'Action Not Allowed',
                                                  content: enrollmentItem!
                                                      .allowEnrollmentReason!,
                                                  // onDelete: () async {
                                                  //    Navigator.of(context).pop();
                                                  // },
                                                );
                                              }

                                              // showModalBottomSheet(
                                              //     // useRootNavigator: true,
                                              //     barrierColor: Colors.black
                                              //         .withOpacity(0.8),
                                              //     context: context,
                                              //     isScrollControlled: true,
                                              //     shape:
                                              //         const RoundedRectangleBorder(
                                              //       borderRadius:
                                              //           BorderRadius.vertical(
                                              //               top: Radius.circular(
                                              //                   0.0)), // Set border radius
                                              //     ),
                                              //     builder:
                                              //         (BuildContext context) {
                                              //       return AcceptanceCode(
                                              //         onSubmitCode:
                                              //             (String value) async {
                                              //           int statuscode =
                                              //               await WebService
                                              //                   .submitAcceptanceCode(
                                              //                       context,
                                              //                       enrollmentItem
                                              //                           .id!,
                                              //                       value);

                                              //           if (statuscode == 200) {
                                              //             Navigator.pop(
                                              //                 context);

                                              //             showModalBottomSheet(
                                              //                 // useRootNavigator: true,
                                              //                 barrierColor: Colors
                                              //                     .black
                                              //                     .withOpacity(
                                              //                   0.8,
                                              //                 ),
                                              //                 context: context,
                                              //                 isScrollControlled:
                                              //                     true,
                                              //                 isDismissible:
                                              //                     false,
                                              //                 enableDrag: false,
                                              //                 shape:
                                              //                     const RoundedRectangleBorder(
                                              //                   borderRadius:
                                              //                       BorderRadius
                                              //                           .vertical(
                                              //                     top: Radius
                                              //                         .circular(
                                              //                       0.0,
                                              //                     ),
                                              //                   ), // Set border radius
                                              //                 ),
                                              //                 builder:
                                              //                     (BuildContext
                                              //                         context) {
                                              //                   return EnrollSuccessPopUp(
                                              //                     userType: 1,
                                              //                   );
                                              //                 });
                                              //             enrollmentFuture =
                                              //                 getEnrollmentLists(
                                              //                     1,
                                              //                     currentindex);
                                              //           } else if (statuscode ==
                                              //               201) {
                                              //             showModalBottomSheet(
                                              //               isDismissible:
                                              //                   false,
                                              //               context: context,
                                              //               isScrollControlled:
                                              //                   true,
                                              //               backgroundColor:
                                              //                   Colors
                                              //                       .transparent,
                                              //               builder: (context) {
                                              //                 return Container(
                                              //                   padding: EdgeInsets
                                              //                       .symmetric(
                                              //                     vertical: 20,
                                              //                     horizontal:
                                              //                         20,
                                              //                   ),
                                              //                   width: double
                                              //                       .infinity,
                                              //                   height: 240,
                                              //                   decoration:
                                              //                       BoxDecoration(
                                              //                     color: Colors
                                              //                         .white,
                                              //                   ),
                                              //                   child: Column(
                                              //                     children: [
                                              //                       Text(
                                              //                         "This address is already linked to an existing 'home' property. Please enter a different address to continue this enrollment.",
                                              //                         style: AppTextStyles
                                              //                             .heading16,
                                              //                       ),
                                              //                       SizedBox(
                                              //                         height:
                                              //                             20,
                                              //                       ),
                                              //                       Container(
                                              //                         height:
                                              //                             112,
                                              //                         child:
                                              //                             Column(
                                              //                           children: [
                                              //                             Expanded(
                                              //                               child:
                                              //                                   InkWell(
                                              //                                 onTap: () async {
                                              //                                   Navigator.pop(context);

                                              //                                   bool? isAddressUpdated = await Navigator.push(
                                              //                                     context,
                                              //                                     MaterialPageRoute(
                                              //                                       builder: (context) => Profile(role: "Tenant", tabValue: 2),
                                              //                                     ),
                                              //                                   );
                                              //                                   if (isAddressUpdated!) {}
                                              //                                 },
                                              //                                 child: Container(
                                              //                                   decoration: BoxDecoration(color: AppColors.primary_color, borderRadius: BorderRadius.circular(12)),
                                              //                                   child: Center(
                                              //                                     child: Text(
                                              //                                       'Change Address',
                                              //                                       style: AppTextStyles.quoteMark,
                                              //                                     ),
                                              //                                   ),
                                              //                                 ),
                                              //                               ),
                                              //                             ),
                                              //                             SizedBox(
                                              //                               height:
                                              //                                   12,
                                              //                             ),
                                              //                             Expanded(
                                              //                               child:
                                              //                                   InkWell(
                                              //                                 onTap: () {
                                              //                                   Navigator.pop(context);
                                              //                                 },
                                              //                                 child: Container(
                                              //                                   decoration: BoxDecoration(color: AppColors.primary_color, borderRadius: BorderRadius.circular(12)),
                                              //                                   child: Center(
                                              //                                     child: Text(
                                              //                                       'Cancel',
                                              //                                       style: AppTextStyles.quoteMark,
                                              //                                     ),
                                              //                                   ),
                                              //                                 ),
                                              //                               ),
                                              //                             ),
                                              //                           ],
                                              //                         ),
                                              //                       ),
                                              //                     ],
                                              //                   ),
                                              //                 );
                                              //               },
                                              //             );
                                              //           }
                                              //         },
                                              //       );
                                              //     });
                                            },
                                            onReject: () {
                                              enrollmentItem
                                                  .allowEnrollment == true?
                                              showModalBottomSheet(
                                                  // useRootNavigator: true,
                                                  barrierColor: Colors.black
                                                      .withOpacity(0.8),
                                                  context: context,
                                                  isScrollControlled: true,
                                                  shape:
                                                      const RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.vertical(
                                                            top: Radius.circular(
                                                                0.0)), // Set border radius
                                                  ),
                                                  builder:
                                                      (BuildContext context) {
                                                    return RejectConfirmationModal(
                                                        onReject: () async {
                                                      String? reason =
                                                          await _showRejectionReasonDialog(
                                                        context,
                                                        1,
                                                        enrollmentItem.id!,
                                                      );

                                                      if (reason != null &&
                                                          reason.isNotEmpty) {
                                                        onRejection(
                                                            1,
                                                            enrollmentItem.id!,
                                                            reason);
                                                      }
                                                    }, onRejectPermanently:
                                                            () async {
                                                      String? reason =
                                                          await _showRejectionReasonDialog(
                                                        context,
                                                        3,
                                                        enrollmentItem.id!,
                                                      );
                                                      if (reason != null &&
                                                          reason.isNotEmpty) {
                                                        onRejection(
                                                            2,
                                                            enrollmentItem.id!,
                                                            reason);
                                                      }
                                                    });
                                                  }) :         showDeleteConfirmationDialog(
                                                  context: context,
                                                  title: 'Action Not Allowed',
                                                  content: enrollmentItem!
                                                      .allowEnrollmentReason!,
                                                  // onDelete: () async {
                                                  //    Navigator.of(context).pop();
                                                  // },
                                                );;
                                            },
                                            onResubmitEnrollment: () {
                                              DateTime startdate =
                                                  DateTime.parse(enrollmentItem
                                                      .startDate
                                                      .toString());
                                              String formattedStartDate =
                                                  DateFormat('dd | MM | yyyy')
                                                      .format(startdate);
                                              DateTime enddate = DateTime.parse(
                                                  enrollmentItem.endDate
                                                      .toString());
                                              String formattedendDate =
                                                  DateFormat('dd | MM | yyyy')
                                                      .format(enddate);
                                              setState(() {
                                                _startDate.text =
                                                    formattedStartDate;
                                                _endDate.text =
                                                    formattedendDate;
                                                _selectedRoomCategoryType.text =
                                                    enrollmentItem
                                                            .room_category ??
                                                        "";
                                              });
                                              showModalBottomSheet(
                                                  barrierColor: Colors.black
                                                      .withOpacity(0.8),
                                                  isDismissible: false,
                                                  context: context,
                                                  isScrollControlled: true,
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  shape:
                                                      const RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.vertical(
                                                      top: Radius.circular(
                                                        0.0,
                                                      ),
                                                    ), // Set border radius
                                                  ),
                                                  builder:
                                                      (BuildContext context) {
                                                    return EnrollmentForm(
                                                      resubmitReason:
                                                          _rejectReason,
                                                      isResubmit: true,
                                                      startDateController:
                                                          _startDate,
                                                      endDateController:
                                                          _endDate,
                                                      planTypeController:
                                                          _planType,
                                                      dateFormatter:
                                                          _dateFormatter,
                                                      dateValidator:
                                                          birthDateValidator,
                                                      onCheckboxChanged:
                                                          _handleCheckboxChanged,
                                                      onSubmit: () {
                                                        if (_startDate.text ==
                                                            "") {
                                                          SnackBarUtils
                                                              .showErrorSnackBar(
                                                                  context,
                                                                  "Please select the start date");
                                                        } else if (_endDate
                                                                .text ==
                                                            "") {
                                                          SnackBarUtils
                                                              .showErrorSnackBar(
                                                                  context,
                                                                  "Please select the end date");
                                                        } else if (enrollmentItem
                                                                    .property!
                                                                    .category ==
                                                                "PG" &&
                                                            _selectedRoomCategoryType
                                                                .text.isEmpty) {
                                                          SnackBarUtils
                                                              .showErrorSnackBar(
                                                                  context,
                                                                  "Please select the ");
                                                        } 
                                                          else if(_rejectReason.text.isEmpty){
                                                      SnackBarUtils
                                                          .showErrorSnackBar(
                                                              context,
                                                              "Enter the reason for Query");
                                                    }
                                                        else {
                                                          postEnrollment(
                                                              context,
                                                              _startDate.text,
                                                              _endDate.text,
                                                              enrollmentItem
                                                                  .verification!
                                                                  .id!,
                                                              enrollmentItem
                                                                  .property!
                                                                  .category!,
                                                              _rejectReason
                                                                  .text,
                                                              true,
                                                              _selectedRoomCategoryType
                                                                  .text,
                                                              enrollmentItem
                                                                      .resubmitcount ??
                                                                  0);
                                                          _startDate.clear();
                                                          _endDate.clear();
                                                        }
                                                      },
                                                      isChecked: _isChecked,
                                                      verificationId:
                                                          enrollmentItem
                                                              .verification!
                                                              .id!,
                                                      profileImage: '',
                                                      profileName: '',
                                                      wowId: '',
                                                      ratings: 0.0,
                                                      selectedRoomCategory:
                                                          _selectedRoomCategoryType,
                                                      userRated: '',
                                                      roomCategory:
                                                          enrollmentItem
                                                              .verification!
                                                              .roomcategory!,
                                                      propertyCategory:
                                                          enrollmentItem
                                                              .property!
                                                              .category,
                                                      resubmitCount: enrollmentItem
                                                              .resubmitcount ??
                                                          0,
                                                    );
                                                  });
                                            },
                                            isResubmit: enrollmentItem
                                                .rejectReason!.isNotEmpty,
                                            enrollmentData: enrollmentItem,
                                            userType: 1,
                                            filterType: currentindex == 1
                                                ? homeFilterIndex
                                                : currentindex == 2
                                                    ? commercialFilterIndex
                                                    : pgFilterIndex,
                                            isShowBottom:
                                                enrollmentItem.initiate_role !=
                                                    2,
                                            isHome: currentindex == 1,
                                          ));
                                },
                                child: EnrollmentContainer(
                                  onRejectPermanently: () async {
                                    String? reason =
                                        await _showRejectionReasonDialog(
                                      context,
                                      3,
                                      enrollmentItem.id!,
                                    );
                                    if (reason != null && reason.isNotEmpty) {
                                      onRejection(
                                          2, enrollmentItem.id!, reason);
                                    }
                                  },
                                  onCallUser: () {
                                    _makePhoneCall(
                                        '${currentList[index].mobileNumber}');
                                    //  showDialog(
                                    //           barrierDismissible: false,
                                    //           context: context,
                                    //           builder: (context) {
                                    //             return CustomDialogBox(
                                    //                 isRegister: true,
                                    //                 title1:
                                    //                     'Call Notice',
                                    //                 title2: "",
                                    //                 subtitle:
                                    //                     "Note: Charges may apply for this call.",
                                    //                 btnName: "Cancel",
                                    //                 onTap: () async {
                                    //                   print(
                                    //                       "qqqqqqqqqqqqqqqq3");
                                    //                   Navigator.pop(context);
                                    //                 },
                                    //                 icon: const Icon(
                                    //                   Icons.info,
                                    //                   color: Colors.white,
                                    //                 ),
                                    //                 btnName2: 'Continue',
                                    //                 onTap2: () async {
                                    //                   Navigator.pop(context);

                                    //                    _makePhoneCall(
                                    //                       '${currentList[index]
                                    //                           .mobileNumber}');
                                    //                 },
                                    //                 color: AppColors
                                    //                     .secondary_color,
                                    //                 singleBtn: false);
                                    //           });
                                  },
                                  resubmitCount: enrollmentItem.resubmitcount!,
                                  tenant: true,
                                  onChat: () => onChat(
                                      ownerId:
                                          enrollmentItem.ownerId.toString(),
                                      tenantId:
                                          enrollmentItem.tenantId.toString()),
                                  enrollData: enrollmentItem,
                                  roleType: 1,
                                  reSubmitInfo: enrollmentItem.resubmitInfoList,
                                  isResubmit:
                                      enrollmentItem.rejectReason!.isNotEmpty,
                                  oncancelEnrollment: () async {
                                    String? reason =
                                        await _showRejectionReasonDialog(
                                            context, 2, 0);

                                    if (reason != null && reason.isNotEmpty) {
                                      onCancelEnrollment(enrollmentItem.id!,
                                          reason, currentindex);
                                    }
                                  },
                                  onPostRating: () {
                                    Get.to(
                                      PostRatings(
                                        propertyImage: enrollmentItem
                                            .property!.media[0].filePath!,
                                        propertyType: enrollmentItem
                                            .property!.propertyType!.type!,
                                        shortName:
                                            enrollmentItem.property!.shortName!,
                                        area: enrollmentItem
                                            .property!.location!.street!,
                                        city: enrollmentItem
                                            .property!.location!.city!,
                                        enrollmentId: enrollmentItem.id!,
                                        userType: 1,
                                        enrollData: enrollmentItem,
                                        size:
                                            enrollmentItem.property!.size ?? "",
                                      ),
                                      transition: Transition
                                          .rightToLeft, // Choose from various transition options
                                      duration: Duration(milliseconds: 500),
                                    );
                                    // Navigator.push(
                                    //     context,
                                    //     MaterialPageRoute(
                                    //         builder: (context) => PostRatings(
                                    //               propertyImage: enrollmentItem
                                    //                   .property!.media[0].filePath!,
                                    //               propertyType: enrollmentItem
                                    //                   .property!.propertyType!.type!,
                                    //               shortName: enrollmentItem
                                    //                   .property!.shortName!,
                                    //               area: enrollmentItem
                                    //                   .property!.location!.street!,
                                    //               city: enrollmentItem
                                    //                   .property!.location!.city!,
                                    //               enrollmentId: enrollmentItem.id!,
                                    //               userType: 1,
                                    //             )));
                                  },
                                  onResendEnrollment: () async {
                                    await WebService.resendEnrollmentTenant(
                                            context, enrollmentItem.id!)
                                        .then((value) {
                                      print("rrrrrrrrrrrrrrrr value $value");
                                      if (value == 200) {
                                        SnackBarUtils.showSuccessSnackBar(
                                            context,
                                            'Enrollment re-requested successfully!');
                                        enrollmentFuture =
                                            getEnrollmentLists(0, currentindex);
                                      } else {
                                        SnackBarUtils.showErrorSnackBar(
                                            context, 'Something went wrong');
                                      }
                                    });
                                  },
                                  onSubmitAcceptancecode: () async {
                                    if (enrollmentItem.allowEnrollment ==
                                        true) {
                                      int statuscode =
                                          await WebService.submitAcceptanceCode(
                                              context, enrollmentItem.id!, '');
                                      print(
                                          "getting status code after getting the ====>$statuscode");
                                      if (statuscode == 200) {
                                        // Navigator.pop(context);

                                        showModalBottomSheet(
                                            // useRootNavigator: true,
                                            barrierColor:
                                                Colors.black.withOpacity(
                                              0.8,
                                            ),
                                            context: context,
                                            isScrollControlled: true,
                                            isDismissible: false,
                                            enableDrag: false,
                                            shape: const RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.vertical(
                                                top: Radius.circular(
                                                  0.0,
                                                ),
                                              ), // Set border radius
                                            ),
                                            builder: (BuildContext context) {
                                              return EnrollSuccessPopUp(
                                                userType: 1,
                                              );
                                            });
                                        enrollmentFuture =
                                            getEnrollmentLists(1, currentindex);
                                      } else if (statuscode == 201) {
                                        print("getting status code==>${"qwe"}");
                                        showModalBottomSheet(
                                          isDismissible: false,
                                          context: context,
                                          isScrollControlled: true,
                                          backgroundColor: Colors.transparent,
                                          builder: (context) {
                                            return Container(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 20,
                                                horizontal: 20,
                                              ),
                                              width: double.infinity,
                                              height: 240,
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                              ),
                                              child: Column(
                                                children: [
                                                  Text(
                                                    "This address is already linked to an existing 'home' property. Please enter a different address to continue this enrollment.",
                                                    style:
                                                        AppTextStyles.heading16,
                                                  ),
                                                  SizedBox(
                                                    height: 20,
                                                  ),
                                                  Container(
                                                    height: 112,
                                                    child: Column(
                                                      children: [
                                                        Expanded(
                                                          child: InkWell(
                                                            onTap: () async {
                                                              Navigator.pop(
                                                                  context);
                                                              print(
                                                                  "getting1234567890");
                                                              bool?
                                                                  isAddressUpdated =
                                                                  await Navigator
                                                                      .push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (context) =>
                                                                      Profile(
                                                                          role:
                                                                              "Tenant",
                                                                          tabValue:
                                                                              2),
                                                                ),
                                                              );
                                                              if (isAddressUpdated!) {}
                                                            },
                                                            child: Container(
                                                              decoration: BoxDecoration(
                                                                  color: AppColors
                                                                      .primary_color,
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              12)),
                                                              child: Center(
                                                                child: Text(
                                                                  'Change Address',
                                                                  style: AppTextStyles
                                                                      .quoteMark,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          height: 12,
                                                        ),
                                                        Expanded(
                                                          child: InkWell(
                                                            onTap: () {
                                                              Navigator.pop(
                                                                  context);
                                                            },
                                                            child: Container(
                                                              decoration: BoxDecoration(
                                                                  color: AppColors
                                                                      .primary_color,
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              12)),
                                                              child: Center(
                                                                child: Text(
                                                                  'Cancel',
                                                                  style: AppTextStyles
                                                                      .quoteMark,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        );
                                      }
                                    } else {
                                      showDeleteConfirmationDialog(
                                        context: context,
                                        title: 'Action Not Allowed',
                                        content: enrollmentItem
                                            .allowEnrollmentReason!,
                                        // onDelete: () async {
                                        //    Navigator.of(context).pop();
                                        // },
                                      );
                                    }

                                    // showModalBottomSheet(
                                    //     // useRootNavigator: true,
                                    //     barrierColor:
                                    //         Colors.black.withOpacity(0.8),
                                    //     context: context,
                                    //     isScrollControlled: true,
                                    //     shape: const RoundedRectangleBorder(
                                    //       borderRadius: BorderRadius.vertical(
                                    //           top: Radius.circular(
                                    //               0.0)), // Set border radius
                                    //     ),
                                    //     builder: (BuildContext context) {
                                    //       return AcceptanceCode(
                                    //         onSubmitCode: (String value) async {
                                    //           print("submitcode===>$value");
                                    //           int statuscode = await WebService
                                    //               .submitAcceptanceCode(
                                    //                   context,
                                    //                   enrollmentItem.id!,
                                    //                   value);
                                    //           print(
                                    //               "getting status code after getting the ====>$statuscode");
                                    //           if (statuscode == 200) {
                                    //             Navigator.pop(context);

                                    //             showModalBottomSheet(
                                    //                 // useRootNavigator: true,
                                    //                 barrierColor: Colors.black
                                    //                     .withOpacity(
                                    //                   0.8,
                                    //                 ),
                                    //                 context: context,
                                    //                 isScrollControlled: true,
                                    //                 isDismissible: false,
                                    //                 enableDrag: false,
                                    //                 shape:
                                    //                     const RoundedRectangleBorder(
                                    //                   borderRadius:
                                    //                       BorderRadius.vertical(
                                    //                     top: Radius.circular(
                                    //                       0.0,
                                    //                     ),
                                    //                   ), // Set border radius
                                    //                 ),
                                    //                 builder:
                                    //                     (BuildContext context) {
                                    //                   return EnrollSuccessPopUp(
                                    //                     userType: 1,
                                    //                   );
                                    //                 });
                                    //             enrollmentFuture =
                                    //                 getEnrollmentLists(
                                    //                     1, currentindex);
                                    //           } else if (statuscode == 201) {
                                    //             print(
                                    //                 "getting status code==>${"qwe"}");
                                    //             showModalBottomSheet(
                                    //               isDismissible: false,
                                    //               context: context,
                                    //               isScrollControlled: true,
                                    //               backgroundColor:
                                    //                   Colors.transparent,
                                    //               builder: (context) {
                                    //                 return Container(
                                    //                   padding:
                                    //                       EdgeInsets.symmetric(
                                    //                     vertical: 20,
                                    //                     horizontal: 20,
                                    //                   ),
                                    //                   width: double.infinity,
                                    //                   height: 240,
                                    //                   decoration: BoxDecoration(
                                    //                     color: Colors.white,
                                    //                   ),
                                    //                   child: Column(
                                    //                     children: [
                                    //                       Text(
                                    //                         "This address is already linked to an existing 'home' property. Please enter a different address to continue this enrollment.",
                                    //                         style: AppTextStyles
                                    //                             .heading16,
                                    //                       ),
                                    //                       SizedBox(
                                    //                         height: 20,
                                    //                       ),
                                    //                       Container(
                                    //                         height: 112,
                                    //                         child: Column(
                                    //                           children: [
                                    //                             Expanded(
                                    //                               child:
                                    //                                   InkWell(
                                    //                                 onTap:
                                    //                                     () async {
                                    //                                   Navigator.pop(
                                    //                                       context);
                                    //                                   print(
                                    //                                       "getting1234567890");
                                    //                                   bool?
                                    //                                       isAddressUpdated =
                                    //                                       await Navigator
                                    //                                           .push(
                                    //                                     context,
                                    //                                     MaterialPageRoute(
                                    //                                       builder: (context) => Profile(
                                    //                                           role: "Tenant",
                                    //                                           tabValue: 2),
                                    //                                     ),
                                    //                                   );
                                    //                                   if (isAddressUpdated!) {}
                                    //                                 },
                                    //                                 child:
                                    //                                     Container(
                                    //                                   decoration: BoxDecoration(
                                    //                                       color: AppColors
                                    //                                           .primary_color,
                                    //                                       borderRadius:
                                    //                                           BorderRadius.circular(12)),
                                    //                                   child:
                                    //                                       Center(
                                    //                                     child:
                                    //                                         Text(
                                    //                                       'Change Address',
                                    //                                       style:
                                    //                                           AppTextStyles.quoteMark,
                                    //                                     ),
                                    //                                   ),
                                    //                                 ),
                                    //                               ),
                                    //                             ),
                                    //                             SizedBox(
                                    //                               height: 12,
                                    //                             ),
                                    //                             Expanded(
                                    //                               child:
                                    //                                   InkWell(
                                    //                                 onTap: () {
                                    //                                   Navigator.pop(
                                    //                                       context);
                                    //                                 },
                                    //                                 child:
                                    //                                     Container(
                                    //                                   decoration: BoxDecoration(
                                    //                                       color: AppColors
                                    //                                           .primary_color,
                                    //                                       borderRadius:
                                    //                                           BorderRadius.circular(12)),
                                    //                                   child:
                                    //                                       Center(
                                    //                                     child:
                                    //                                         Text(
                                    //                                       'Cancel',
                                    //                                       style:
                                    //                                           AppTextStyles.quoteMark,
                                    //                                     ),
                                    //                                   ),
                                    //                                 ),
                                    //                               ),
                                    //                             ),
                                    //                           ],
                                    //                         ),
                                    //                       ),
                                    //                     ],
                                    //                   ),
                                    //                 );
                                    //               },
                                    //             );
                                    //           }
                                    //         },
                                    //       );
                                    //     });
                                  },
                                  onReasonView: () {
                                    String rejectMsg =
                                        enrollmentItem.rejectReason ?? '';
                                    String cancelMsg =
                                        enrollmentItem.cancelReason ?? '';
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          surfaceTintColor: Colors.white,
                                          backgroundColor: Colors.white,
                                          actionsAlignment:
                                              MainAxisAlignment.center,
                                          title: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  "${enrollmentItem.status == 1 || enrollmentItem.status == 3 || enrollmentItem.status == 0 ? "Detail query" : enrollmentItem.status == 5 ? "Enrollment Closure Reason" : "Rejected reason"}",
                                                  style:
                                                      AppTextStyles.heading16,
                                                ),
                                              ),
                                            ],
                                          ),
                                          content: Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 16),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(4.0),
                                              color:
                                                  Colors.grey.withOpacity(0.2),
                                            ),
                                            child: SingleChildScrollView(
                                              child: Text(
                                                enrollmentItem.status == 5
                                                    ? cancelMsg
                                                    : rejectMsg,
                                                style: AppTextStyles.heading16,
                                              ),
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
                                  },
                                  onReject: () async {
                                    if(enrollmentItem.allowEnrollment == true){
                                      
                                    
                                    String? reason =
                                        await _showRejectionReasonDialog(
                                      context,
                                      1,
                                      enrollmentItem.id!,
                                    );
                                    print("reason==========>${reason}");
                                    if (reason != null && reason.isNotEmpty) {
                                      onRejection(
                                          1, enrollmentItem.id!, reason);
                                    }
                                    }
                                    else{
                                               showDeleteConfirmationDialog(
                                                  context: context,
                                                  title: 'Action Not Allowed',
                                                  content: enrollmentItem!
                                                      .allowEnrollmentReason!,
                                                  // onDelete: () async {
                                                  //    Navigator.of(context).pop();
                                                  // },
                                                );
                                    }
                                    // showModalBottomSheet(
                                    //     // useRootNavigator: true,
                                    //     barrierColor:
                                    //         Colors.black.withOpacity(0.8),
                                    //     context: context,
                                    //     isScrollControlled: true,
                                    //     shape: const RoundedRectangleBorder(
                                    //       borderRadius: BorderRadius.vertical(
                                    //           top: Radius.circular(
                                    //               0.0)), // Set border radius
                                    //     ),
                                    //     builder: (BuildContext context) {
                                    //       return RejectConfirmationModal(
                                    //           onReject: () async {
                                    //         String? reason =
                                    //             await _showRejectionReasonDialog(
                                    //           context,
                                    //           1,
                                    //           enrollmentItem.id!,
                                    //         );
                                    //         print("reason==========>${reason}");
                                    //         if (reason != null &&
                                    //             reason.isNotEmpty) {
                                    //           onRejection(1, enrollmentItem.id!,
                                    //               reason);
                                    //         }
                                    //       }, onRejectPermanently: () async {
                                    //   String? reason =
                                    //       await _showRejectionReasonDialog(
                                    //     context,
                                    //     3,
                                    //     enrollmentItem.id!,
                                    //   );
                                    //   if (reason != null &&
                                    //       reason.isNotEmpty) {
                                    //     onRejection(2, enrollmentItem.id!,
                                    //         reason);
                                    //   }
                                    // });
                                    //     });
                                  },
                                  onResubmit: () {
                                    DateTime startdate = DateTime.parse(
                                        enrollmentItem.startDate.toString());
                                    String formattedStartDate =
                                        DateFormat('dd | MM | yyyy')
                                            .format(startdate);
                                    DateTime enddate = DateTime.parse(
                                        enrollmentItem.endDate.toString());
                                    String formattedendDate =
                                        DateFormat('dd | MM | yyyy')
                                            .format(enddate);
                                    setState(() {
                                      _startDate.text = formattedStartDate;
                                      _endDate.text = formattedendDate;
                                      _selectedRoomCategoryType.text =
                                          enrollmentItem.room_category ?? "";
                                    });
                                    showModalBottomSheet(
                                        barrierColor:
                                            Colors.black.withOpacity(0.8),
                                        // useRootNavigator: true,
                                        isDismissible: false,
                                        context: context,
                                        isScrollControlled: true,
                                        backgroundColor: Colors.transparent,
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.vertical(
                                            top: Radius.circular(
                                              0.0,
                                            ),
                                          ), // Set border radius
                                        ),
                                        builder: (BuildContext context) {
                                          return EnrollmentForm(
                                            resubmitReason: _rejectReason,
                                            isResubmit: true,
                                            startDateController: _startDate,
                                            endDateController: _endDate,
                                            planTypeController: _planType,
                                            dateFormatter: _dateFormatter,
                                            dateValidator: birthDateValidator,
                                            onCheckboxChanged:
                                                _handleCheckboxChanged,
                                            selectedRoomCategory:
                                                _selectedRoomCategoryType,
                                            onSubmit: () async {
                                              if (_startDate.text == "") {
                                                SnackBarUtils.showErrorSnackBar(
                                                    context,
                                                    "Please select the start date");
                                              } else if (_endDate.text == "") {
                                                SnackBarUtils.showErrorSnackBar(
                                                    context,
                                                    "Please select the end date");
                                              } else if (enrollmentItem
                                                          .status ==
                                                      3 &&
                                                  _selectedRoomCategoryType
                                                          .text ==
                                                      "" &&
                                                  enrollmentItem
                                                          .property!.category ==
                                                      "PG") {
                                                SnackBarUtils.showErrorSnackBar(
                                                    context,
                                                    "Please choose the Room type");
                                              } 
                                                else if(_rejectReason.text.isEmpty){
                                                      SnackBarUtils
                                                          .showErrorSnackBar(
                                                              context,
                                                              "Enter the reason for Query");
                                                    }
                                              else {
                                                await postEnrollment(
                                                    context,
                                                    _startDate.text,
                                                    _endDate.text,
                                                    enrollmentItem
                                                        .verification!.id!,
                                                    enrollmentItem
                                                        .property!.category!,
                                                    _rejectReason.text,
                                                    true,
                                                    _selectedRoomCategoryType
                                                        .text,
                                                    enrollmentItem
                                                            .resubmitcount ??
                                                        0);
                                                _startDate.clear();
                                                _endDate.clear();
                                                _selectedRoomCategoryType
                                                    .clear();
                                              }
                                            },
                                            isChecked: _isChecked,
                                            verificationId:
                                                enrollmentItem.verificationId,
                                            profileImage: enrollmentItem
                                                    .tenant!.profile_images ??
                                                "",
                                            profileName: enrollmentItem
                                                    .tenant!.firstName! +
                                                "" +
                                                enrollmentItem
                                                    .tenant!.lastName!,
                                            wowId: "",
                                            ratings: 0.0,
                                            userRated: '',
                                            roomCategory: enrollmentItem
                                                .verification!.roomcategory!,
                                            propertyCategory: enrollmentItem
                                                .property!.category,
                                            resubmitCount:
                                                enrollmentItem.resubmitcount ??
                                                    0,
                                          );
                                        });
                                  },
                                  onDelete: () {
                                    modals.showDeleteConfirmationDialog(
                                      context: context,
                                      title: 'Confirm Delete',
                                      content:
                                          'Are you sure you want to delete this item?',
                                      onDelete: () async {
                                        // Your delete logic here
                                        deleteEnrollment(
                                            enrollmentItem.id!, currentindex);
                                        // ScaffoldMessenger.of(context)
                                        //     .showSnackBar(
                                        //   SnackBar(
                                        //       content: Text('Item deleted')),
                                        // );
                                      },
                                    );
                                  },
                                ),
                              );
                            },
                          );
                        })
                  ],
                ),
              ),
            ),
    );
  }

  void deleteEnrollment(int enrolmentId, int tabIndex) async {
    try {
      setState(() {
        isLoading = true;
      });

      await WebService.deleteEnrollmentTenant(enrolmentId, context)
          .then((value) {
        if (value == 200) {
          enrollmentFuture = getEnrollmentLists(0, tabIndex);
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

  void onCancelEnrollment(
    int enrollmentId,
    String cancelReason,
    int currentIndex,
  ) async {
    await WebService.cancelEnrollmentTenant(context, cancelReason, enrollmentId)
        .then((value) {
      if (value == 200) {
        // SnackBarUtils.showSuccessSnackBar(
        //     context, "Enrollment cancelled successfully");
        enrollmentFuture = getEnrollmentLists(5, currentIndex);
      }
    });
  }

  static Future<void> showDeleteConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(
            content,
            style: GoogleFonts.nunito(color: Colors.black),
          ), // Text(content,),
          actions: <Widget>[
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                height: 50,
                width: 80,
                decoration: BoxDecoration(
                    color: AppColors.primary_color,
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'Got it',
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void filterDialog(BuildContext context) {
    // showModalBottomSheet(
    //   isDismissible: false,
    //   enableDrag: false,
    //   context: context,
    //   backgroundColor: Colors.transparent,
    //   builder: (context) {
    //     return Container(
    //       padding: EdgeInsets.only(top: 30),
    //       width: MediaQuery.of(context).size.width,
    //       child: Dialog(
    //         backgroundColor: Colors.transparent,
    //         surfaceTintColor: Colors.transparent,
    //         shape:
    //             RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    //         child: Stack(
    //           clipBehavior: Clip.none,
    //           alignment: Alignment.topCenter,
    //           children: [
    //             Container(
    //               padding: EdgeInsets.only(top: 60),
    //               color: Colors.transparent,
    //               child: Container(
    //                 padding: EdgeInsets.all(15),
    //                 decoration: BoxDecoration(
    //                   color: Colors.white,
    //                   borderRadius: BorderRadius.circular(8),
    //                 ),
    //                 child: Column(
    //                   mainAxisSize: MainAxisSize.min,
    //                   children: [
    //                     Container(
    //                       height: 280,
    //                       child: Stack(
    //                         alignment: Alignment.bottomCenter,
    //                         children: [
    //                           Padding(
    //                             padding: const EdgeInsets.only(top: 36),
    //                             child: _buildGridOptions(),
    //                           ),
    //                           // GestureDetector(
    //                           //   onTap: () {
    //                           //     onFilterTapped(4);
    //                           //   },
    //                           //   child: Container(
    //                           //     width: double.infinity,
    //                           //     height: 50,
    //                           //     margin: EdgeInsets.symmetric(horizontal: 9),
    //                           //     decoration: BoxDecoration(
    //                           //       borderRadius: BorderRadius.circular(8),
    //                           //       color: selectedIndex == 4
    //                           //           ? AppColors.primary_color
    //                           //               .withOpacity(0.3)
    //                           //           : AppColors.secondary_color
    //                           //               .withOpacity(0.25),
    //                           //     ),
    //                           //     child:
    //                           //         Center(child: Text(options[4]['title'])),
    //                           //   ),
    //                           // ),
    //                         ],
    //                       ),
    //                     ),
    //                   ],
    //                 ),
    //               ),
    //             ),
    //             Positioned(
    //               top: 15,
    //               child: GestureDetector(
    //                 onTap: () {
    //                   Navigator.pop(context);
    //                 },
    //                 child: Material(
    //                   color: Colors.transparent,
    //                   child: Card(
    //                     shape: StadiumBorder(),
    //                     elevation: 10.0,
    //                     child: CircleAvatar(
    //                       radius: 40,
    //                       backgroundColor: Colors.white,
    //                       child: CircleAvatar(
    //                         radius: 30,
    //                         backgroundColor:
    //                             AppColors.secondary_color.withOpacity(0.5),
    //                         child: Icon(
    //                           Icons.close,
    //                           color: Colors.white,
    //                         ),
    //                       ),
    //                     ),
    //                   ),
    //                 ),
    //               ),
    //             ),
    //           ],
    //         ),
    //       ),
    //     );
    //   },
    // );
  }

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
                height: 270,
                decoration: BoxDecoration(
                  color: Color(0XFFEEF1FF),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: StatefulBuilder(
                  builder: (BuildContext context, StateSetter setModalState) {
                    return Column(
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

//   Future<void> onChat(
//       {required String ownerId, required String tenantId}) async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     var fcmToken = await prefs.getString("FCM_TOKEN");
//     String? user_details = prefs.getString('user_details') ?? '';
//     if (user_details.isNotEmpty) {
//       try {
//         userDetails = UserData.fromJson(jsonDecode(user_details));
//       } catch (e) {
//         print("Error decoding user_details: $e");
//         userDetails = null; // Handle invalid data gracefully
//       }
//     }

//     // Add user with profile photo URL
//     await FirebaseFirestore.instance.collection('appuser').doc(tenantId).set({
//       'wowId': tenantId,
//       'firstName': userDetails!.userDetails!.firstName,
//       'lastName': userDetails!.userDetails!.lastName,
//       'profilePhotoUrl': '',
//     });

//     // Check if the other user exists
//     DocumentSnapshot otherUser = await FirebaseFirestore.instance.collection('appuser').doc(ownerId).get();

//     if (!otherUser.exists) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('The other user does not exist')),
//       );
//       return;
//     }

//     // Create a new chat
//    String chatId = FirebaseFirestore.instance.collection('userchats').doc().id;
// await FirebaseFirestore.instance.collection('userchats').doc(chatId).set({
//   'chatId': chatId,
//   'tenantWowId': tenantId,
//   'ownerWowId': ownerId,
//   'createdAt': DateTime.now(),
//   'updatedAt': DateTime.now(),
// });

//     // Navigate directly to Chat Conversation Screen
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => ChatConversationScreen(chatId: chatId, myWowId: tenantId),
//       ),
//     );
//   }

  Future<void> onChat(
      {required String ownerId, required String tenantId}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var fcmToken = await prefs.getString("FCM_TOKEN");
    String? user_details = prefs.getString('user_details') ?? '';
    if (user_details.isNotEmpty) {
      try {
        userDetails = UserData.fromJson(jsonDecode(user_details));
      } catch (e) {
        print("Error decoding user_details: $e");
        userDetails = null; // Handle invalid data gracefully
      }
    }
    //  await FirebaseFirestore.instance.collection('appuser').doc(tenantId).set({
    //     'wowId': tenantId,
    //     'firstName': userDetails!.userDetails!.firstName,
    //     'lastName': userDetails!.userDetails!.lastName,
    //     'profilePhotoUrl': '',

    //   });

    // Check if a chat already exists between tenant and owner
    QuerySnapshot existingChats = await FirebaseFirestore.instance
        .collection('userchats')
        .where('tenantWowId', isEqualTo: tenantId)
        .where('ownerWowId', isEqualTo: ownerId)
        .limit(1)
        .get();

    if (existingChats.docs.isEmpty) {
      // If no chat exists, check the reverse combination
      QuerySnapshot reverseChats = await FirebaseFirestore.instance
          .collection('userchats')
          .where('tenantWowId', isEqualTo: ownerId)
          .where('ownerWowId', isEqualTo: tenantId)
          .limit(1)
          .get();

      if (reverseChats.docs.isEmpty) {
        // No chat exists, create a new one
        String chatId =
            FirebaseFirestore.instance.collection('userchats').doc().id;
        await FirebaseFirestore.instance
            .collection('userchats')
            .doc(chatId)
            .set({
          'chatId': chatId,
          'tenantWowId': tenantId,
          'ownerWowId': ownerId,
          'createdAt': DateTime.now(),
          'updatedAt': DateTime.now(),
          'initiateRole': 'tenant'
        });

        // Navigate to Chat Conversation Screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ChatConversationScreen(chatId: chatId, myWowId: tenantId),
          ),
        );
      } else {
        // Use the existing chatId from reverse combination
        var chat = reverseChats.docs.first.data() as Map<String, dynamic>;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatConversationScreen(
                chatId: chat['chatId'], myWowId: tenantId),
          ),
        );
      }
    } else {
      // Use the existing chatId
      var chat = existingChats.docs.first.data() as Map<String, dynamic>;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              ChatConversationScreen(chatId: chat['chatId'], myWowId: tenantId),
        ),
      );
    }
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

  Future<void> postEnrollment(
      BuildContext context,
      String startDate,
      endDate,
      int verificationId,
      String propertyCategory,
      String resubmitReason,
      bool isResubmit,
      String selectedRomCategory,
      int reSubmitCount) async {
    Logger().i("===>${reSubmitCount}");
    await WebService.addEnrollment(
            context,
            convertDateString(startDate),
            convertDateString(endDate),
            verificationId,
            "",
            false,
            propertyCategory,
            resubmitReason,
            selectedRomCategory)
        .then((value) {
      try {
        if (value.statuscode == 200) {
          Navigator.pop(context);
          showModalBottomSheet(
            isDismissible: false,
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) {
              return NewEnrollmentPreview(
                previewDetails: value,
                userType: 1,
                isHome: currentindex == 1 ? true : false,
                tenantProfile: value.data!.tenantdetails!.profileImage!,
                isResubmit: isResubmit,
                category: propertyCategory,
                selectedRoomCatyegory: selectedRomCategory,
              );
            },
          );
        } else if (value.statuscode == 400) {
          if (isResubmit && reSubmitCount >= 4) {
            enrollmentFuture = getEnrollmentLists(3, currentindex);
          }
        } else {
          print("unexpectedError");
        }
      } catch (e) {
        print(e);
      }
    });
  }

  static String convertDateString(String inputDate) {
    DateFormat inputFormat = DateFormat('dd | MM | yyyy');
    DateFormat outputFormat = DateFormat('yyyy-MM-dd');

    DateTime dateTime = inputFormat.parse(inputDate);

    String outputDate = outputFormat.format(dateTime);

    return outputDate;
  }

  Widget _buildGridOptions() {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: 10),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 15,
        crossAxisSpacing: 10,
        childAspectRatio: 1.80, // Adjust the aspect ratio as needed
      ),
      itemCount: options.length,
      itemBuilder: (context, index) {
        return InkWell(
          onTap: () {
            print("indexxxx $index");
            onFilterTapped(index);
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
                SvgPicture.asset(options[index]['icon'], color: Colors.black),
                // Image.asset(options[index]['icon'], color: Colors.black),
                Text(options[index]['title']),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<String?> _showRejectionReasonDialog(
      BuildContext context, int type, int enrollmentId) {
    String? errorMessage;
    TextEditingController dialogController = TextEditingController();
    Completer<String?> completer = Completer<String?>();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          surfaceTintColor: Colors.white,
          backgroundColor: Colors.white,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: type == 1
                    ? Text(
                        "What would you like to know?",
                        style: AppTextStyles.heading16,
                      )
                    : type == 2
                        ? Text(
                            "Please share a reason for ending this enrollment",
                            style: AppTextStyles.heading16,
                            softWrap: true,
                          )
                        : Text(
                            "Could you please provide the reason for the rejection?",
                            style: AppTextStyles.heading16,
                            softWrap: true,
                          ),
              ),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: () {
                  //   if(controller.text.isEmpty){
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
              //       hintText: type == 1
              //           ? "Ask your question here..."
              //           : "Enter your reason"),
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
                                            hintText: type == 1
                        ? "Ask your question here..."
                        : "Enter your reason",
                                           border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(7),
                          ),
                                        ),
                                      ),
              SizedBox(
                height: 10,
              ),
              if (type != 1 && type != 2)
                Text(
                  'Note : If you reject, the owner cannot resubmit.',
                  style: AppTextStyles.noteGrey14,
                )
            ],
          ),
          actions: <Widget>[
            CustomButtons(
                title: type == 1 ? "Send query" : "Submit",
                buttonTypeOutline: false,
                borderPriColor: false,
                onPress: () {
                  // Navigator.of(context).pop();
                  // completer.complete(controller.text);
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
                buttonfullwidth: false),
          ],
        );
      },
    );
    return completer.future;
  }

  void onRejection(int type, int enrollmentId, String reason) async {
    if (type == 1)
      await WebService.rejectEnrollmentTenant(context, enrollmentId, reason)
          .then((value) {
        if (value == 200) {
          enrollmentFuture = getEnrollmentLists(2, currentindex);
           showModalBottomSheet(
                                                                    enableDrag:
                                                                        false,
                                                                    context:
                                                                        context,
                                                                    builder:
                                                                        (context) =>
                                                                            SubmittedModel(
                                                                      type: 3,
                                                                      tabIndex:
                                                                          0,
                                                                    ),
                                                                  );
        }
      });
    else
      await WebService.rejectEnrollmentPermanentTenant(
              context, enrollmentId, reason)
          .then((value) {
        if (value == 200) {
          enrollmentFuture = getEnrollmentLists(3, currentindex);
          // Navigator.pushReplacement(
          //     context,
          //     MaterialPageRoute(
          //         builder: (context) => MyEnrollments(
          //               currentindex: 1,
          //               homeFilterIndex: 3,
          //               isBottomMenu: false,
          //             )));
        }
      });
  }

  void onFilterTapped(index) {
    setState(() {
      selectedIndex = index;
      homeFilterIndex = index;
      commercialFilterIndex = index;
      pgFilterIndex = index;
    });
    Navigator.pop(context);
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
                borderRadius: BorderRadius.circular(12)),
          ),
          SizedBox(
            height: 15,
          ),
          Text(
            'Ask a query or reject the enrollment request?',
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
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    onReject();
                  },
                  child: Container(
                    // width: ,
                    padding: EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: AppColors.secondary_color,
                        border: Border.all(color: AppColors.secondary_color)),
                    child: Center(
                      child: Text(
                        "Query",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    // onAccept();

                    onRejectPermanently();
                  },
                  child: Container(
                    // height: 70,
                    // width: ,
                    padding: EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.secondary_color),
                    ),
                    child: Center(
                      child: Text(
                        "Reject",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary_color),
                      ),
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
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
                    : widget.type == 1
                    ?'Tenancy Request Rejected.'
                    : 'Query Sent Successfully',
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
                          : widget.type == 1
                          ?"Check 'My Verifications' to manage pending verifications."
                          :"Your message has been shared with the other party. You’ll be notified when they respond.",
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