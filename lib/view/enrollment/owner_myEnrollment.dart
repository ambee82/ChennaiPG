import 'dart:async';
import 'dart:convert' show jsonDecode;

import 'package:cloud_firestore/cloud_firestore.dart'
    show DocumentSnapshot, FirebaseFirestore, QuerySnapshot;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart'
    show SharedPreferences;
import 'package:url_launcher/url_launcher.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/otpModal.dart' show UserData;
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/dialogUtils.dart';
import 'package:who_we/utils/enrollmentForm.dart';
import 'package:who_we/utils/newEnrollmentContainer.dart';
import 'package:who_we/utils/responsiveUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/UserRatings/postRatings.dart';
import 'package:who_we/view/bottom_modals/submittedModel.dart';
import 'package:who_we/view/chat_screen/user_chat_conversation.dart'
    show ChatConversationScreen;
import 'package:who_we/view/enrollment/enrollmentPreview.dart';
import 'package:who_we/view/new_enrollment_preview.dart';
import 'package:who_we/view/profile.dart';
import 'package:who_we/widgets/customLoader.dart';
// import 'package:who_we/view/new_enrollment_preview.dart';

class OwnerMyEnrollments extends StatefulWidget {
  final bool isBottomMenu;
  final int homeFilterIndex;
  final int? currentIndex;
  final VoidCallback? onDashBoardBack;

  const OwnerMyEnrollments(
      {super.key,
      required this.isBottomMenu,
      required this.homeFilterIndex,
      this.currentIndex,
      this.onDashBoardBack});

  @override
  State<OwnerMyEnrollments> createState() => _OwnerMyEnrollmentsState();
}

class _OwnerMyEnrollmentsState extends State<OwnerMyEnrollments> {
  bool? isLogggedin;

  int currentindex = 3;
  late int homeFilterIndex;
  late int commercialFilterIndex;
  late int pgFilterIndex;
  int selectedIndex = 5;

  bool isLoading = false;
  late Commercial homeEnrollmentList;
  late Commercial commercialEnrollmentList;
  Commercial? pgEnrollmentList;
  UserData? userDetails;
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
      'title': 'Queried'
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
  Future<TenantMyEnrollments>? _enrollmentFuture;
  bool _isLoading = true;
  bool _isChecked = false;
  final _dateFormatter = MaskTextInputFormatter(
    mask: '## | ## | ####',
    type: MaskAutoCompletionType.eager,
    filter: {"#": RegExp(r'[0-9]')},
  );

  Enrolling? enrollmentItem;
  final int roleType = 0;
  late List<bool> selectedStatuses;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    selectedStatuses = List.filled(options.length, true);
    homeFilterIndex = 5;
    commercialFilterIndex = widget.homeFilterIndex;
    pgFilterIndex = 5;
    if (widget.currentIndex != null) {
      currentindex = widget.currentIndex!;
    }

    _startDate = TextEditingController();
    _endDate = TextEditingController();
    _planType = TextEditingController();
    _rejectReason = TextEditingController();
    _selectedRoomCategoryType = TextEditingController();
    _enrollmentFuture = getEnrollmentLists(homeFilterIndex, currentindex);
    _isLoading = false;

    // getEnrollmentList(homeFilterIndex, currentindex);
  }

  Future<TenantMyEnrollments> getEnrollmentLists(
      int navigatevalue, int tabvalue) async {
    // setState(() {
    //   currentindex = tabvalue;
    //   homeFilterIndex = navigatevalue;
    //   commercialFilterIndex = navigatevalue;
    //   pgFilterIndex = navigatevalue;
    // });
    // return await WebService.getEnrollmentListOwner();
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
        return await WebService.getEnrollmentListOwner(context);
      } catch (e) {
        if (attempt == retryCount - 1) {
          throw Exception("Max retry attempts reached");
        }
        await Future.delayed(retryDelay);
      }
    }
    throw Exception("Failed after retrying");
  }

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

  void showTopRightFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 170, right: 10),
            // Position near top-right
            child: Material(
              borderRadius: BorderRadius.circular(7),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.53,
                height: 270,
                decoration: BoxDecoration(
                  color: const Color(0XFFEEF1FF),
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
                                    const SizedBox(width: 10),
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
      padding: const EdgeInsets.symmetric(horizontal: 10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
            // padding: EdgeInsets.symmetric(
            //   vertical: 4,
            // ),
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

  // Enrolling getEnrollmentItem(int index) {
  //   return currentindex == 1
  //       ? getHomeEnrollmentItem(index)
  //       : getCommercialEnrollmentItem(index);
  // }

  @override
  void dispose() {
    _startDate.dispose();
    _endDate.dispose();
    _planType.dispose();

    super.dispose();
  }

  void _handleCheckboxChanged(bool value) {
    setState(() {
      _isChecked = value;
    });
  }

  Widget buildNoListingFoundView() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          const SizedBox(height: 30),
          Image.asset(
            'assets/sampleUse/No_Enrollment_Found_Image_web.png',
            height: 200,
          ),
          const SizedBox(height: 30),
          Center(
            child: Text("No properties enrolled yet.",
                style: AppTextStyles.heading16),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarHeader(
        isBottomMenu: widget.isBottomMenu,
        onDashBoardBack: widget.onDashBoardBack,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: _isLoading // Show loader if data is still being fetched
            ? const CustomLoader()
            : SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'My Enrollments',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w600,
                            fontSize: 20.px,
                            color: Colors.black,
                          ),
                        ),

                        GestureDetector(
                          onTap: () {
                            showTopRightFilterDialog(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(5),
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
                        ), // GestureDetector(
                        //   onTap: () {
                        //     // Show dropdown menu for filter options
                        //     // showFilterDropdown(context);
                        //     filterDialog(context);
                        //   },
                        //   child: Icon(Icons.filter_list),
                        // )
                      ],
                    ),
                    const SizedBox(height: 20),
                    FutureBuilder(
                        future: _enrollmentFuture,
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
                            return const Center(child: Text(''));
                          }
                          print("ptinty errkmrg");
                          final homeVerificationList =
                              snapshot.data!.data!.home!;
                          final commercialVerificationList =
                              snapshot.data!.data!.commercial!;
                          final pgVerificationList = snapshot.data!.data!.pg;

                          List<Enrolling> currentList;
                          print(
                              "ptinty 2md==>?${commercialVerificationList.enrolling.length}");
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

                          return ListView.separated(
                              physics: const NeverScrollableScrollPhysics(),
                              // Prevent inner scrolling
                              shrinkWrap: true,
                              itemBuilder: (context, index) {
                                return InkWell(
                                  onTap: () {
                                    showModalBottomSheet(
                                      isDismissible: false,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      context: context,
                                      builder: (context) => EnrollmentPreview(
                                        onSubmitAcceptancecode: () async {
                                          showModalBottomSheet(
                                              // useRootNavigator: true,
                                              barrierColor:
                                                  Colors.black.withOpacity(0.8),
                                              context: context,
                                              isScrollControlled: true,
                                              shape:
                                                  const RoundedRectangleBorder(
                                                borderRadius: BorderRadius.vertical(
                                                    top: Radius.circular(
                                                        0.0)), // Set border radius
                                              ),
                                              builder: (BuildContext context) {
                                                return RemoveVerificationModal(
                                                  onAccept: () async {
                                                    final parentContext =
                                                        Navigator.of(context,
                                                                rootNavigator:
                                                                    true)
                                                            .context;
                                                    int statuscode =
                                                        await WebService
                                                            .submitAcceptanceCode(
                                                                parentContext,
                                                                currentList[
                                                                        index]
                                                                    .id!,
                                                                '');
                                                    print(
                                                        "getting status code after getting the ====>$statuscode");
                                                    if (statuscode == 200) {
                                                      // Navigator.pop(context);

                                                      showModalBottomSheet(
                                                          // useRootNavigator: true,
                                                          barrierColor: Colors
                                                              .black
                                                              .withOpacity(
                                                            0.8,
                                                          ),
                                                          context:
                                                              parentContext,
                                                          isScrollControlled:
                                                              true,
                                                          isDismissible: false,
                                                          enableDrag: false,
                                                          shape:
                                                              const RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .vertical(
                                                              top: Radius
                                                                  .circular(
                                                                0.0,
                                                              ),
                                                            ), // Set border radius
                                                          ),
                                                          builder: (BuildContext
                                                              context) {
                                                            return const EnrollSuccessPopUp(
                                                              userType: 0,
                                                            );
                                                          });
                                                      _enrollmentFuture =
                                                          getEnrollmentLists(
                                                              1, currentindex);
                                                    } else if (statuscode ==
                                                        201) {
                                                      print(
                                                          "getting status code==>${"qwe"}");
                                                      showModalBottomSheet(
                                                        isDismissible: false,
                                                        context: parentContext,
                                                        isScrollControlled:
                                                            true,
                                                        backgroundColor:
                                                            Colors.transparent,
                                                        builder: (context) {
                                                          return Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                              vertical: 20,
                                                              horizontal: 20,
                                                            ),
                                                            width:
                                                                double.infinity,
                                                            height: 240,
                                                            decoration:
                                                                const BoxDecoration(
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                            child: Column(
                                                              children: [
                                                                Text(
                                                                  "This address is already linked to an existing 'home' property. Please enter a different address to continue this enrollment.",
                                                                  style: AppTextStyles
                                                                      .heading16,
                                                                ),
                                                                const SizedBox(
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
                                                                            Navigator.pop(context);
                                                                            print("getting1234567890");
                                                                            bool?
                                                                                isAddressUpdated =
                                                                                await Navigator.push(
                                                                              context,
                                                                              MaterialPageRoute(
                                                                                builder: (context) => Profile(role: "Tenant", tabValue: 2),
                                                                              ),
                                                                            );
                                                                            if (isAddressUpdated!) {}
                                                                          },
                                                                          child:
                                                                              Container(
                                                                            decoration:
                                                                                BoxDecoration(color: AppColors.primary_color, borderRadius: BorderRadius.circular(12)),
                                                                            child:
                                                                                Center(
                                                                              child: Text(
                                                                                'Change Address',
                                                                                style: AppTextStyles.quoteMark,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      const SizedBox(
                                                                        height:
                                                                            12,
                                                                      ),
                                                                      Expanded(
                                                                        child:
                                                                            InkWell(
                                                                          onTap:
                                                                              () {
                                                                            Navigator.pop(context);
                                                                          },
                                                                          child:
                                                                              Container(
                                                                            decoration:
                                                                                BoxDecoration(color: AppColors.primary_color, borderRadius: BorderRadius.circular(12)),
                                                                            child:
                                                                                Center(
                                                                              child: Text(
                                                                                'Cancel',
                                                                                style: AppTextStyles.quoteMark,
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
                                                    ;
                                                  },
                                                  isResend: currentList[index]
                                                          .isCodeGenerated !=
                                                      0,
                                                );
                                              });
                                        },
                                        onReasonView: () {
                                          String rejectMsg =
                                              currentList[index].rejectReason!;
                                          String cancelMsg =
                                              currentList[index].cancelReason ??
                                                  "";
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
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                          "${currentList[index].status == 0 || currentList[index].status == 1 || currentList[index].status == 3 ? "Detail query" : currentList[index].status == 5 ? "Enrollment Closure Reason" : "Rejected reason"}",
                                                          style: AppTextStyles
                                                              .heading16),
                                                    ),
                                                  ],
                                                ),
                                                content: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 12,
                                                      vertical: 16),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            4.0),
                                                    color: Colors.grey
                                                        .withOpacity(0.2),
                                                  ),
                                                  child: SingleChildScrollView(
                                                    child: Text(
                                                      currentList[index]
                                                                  .status ==
                                                              5
                                                          ? cancelMsg
                                                          : rejectMsg,
                                                      style: GoogleFonts.nunito(
                                                        color: Colors.black,
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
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
                                        onCancelEnrollment: () async {
                                          String? reason =
                                              await _showRejectionReasonDialog(
                                                  context, 2, 0);

                                          if (reason != null &&
                                              reason.isNotEmpty) {
                                            onCancelEnrollment(
                                                currentList[index].id!,
                                                reason,
                                                currentindex);
                                          }
                                        },
                                        onReject: () {
                                          showModalBottomSheet(
                                              // useRootNavigator: true,
                                              barrierColor:
                                                  Colors.black.withOpacity(0.8),
                                              context: context,
                                              isScrollControlled: true,
                                              shape:
                                                  const RoundedRectangleBorder(
                                                borderRadius: BorderRadius.vertical(
                                                    top: Radius.circular(
                                                        0.0)), // Set border radius
                                              ),
                                              builder: (BuildContext context) {
                                                return RejectConfirmationModal(
                                                    onReject: () async {
                                                  var status;
                                                  String? reason =
                                                      await _showRejectionReasonDialog(
                                                    context,
                                                    1,
                                                    currentList[index].id!,
                                                  );
                                                  //onRejection
                                                  if (reason != null &&
                                                      reason.isNotEmpty) {
                                                    onRejection(
                                                        1,
                                                        currentList[index].id!,
                                                        reason);
                                                  }
                                                }, onRejectPermanently:
                                                        () async {
                                                  String? reason =
                                                      await _showRejectionReasonDialog(
                                                    context,
                                                    3,
                                                    currentList[index].id!,
                                                  );
                                                  //onRejection
                                                  if (reason != null &&
                                                      reason.isNotEmpty) {
                                                    onRejection(
                                                        2,
                                                        currentList[index].id!,
                                                        reason);
                                                  }
                                                });
                                              });
                                        },
                                        onGenarateCode: () {
                                          // showModalBottomSheet(
                                          //     // useRootNavigator: true,
                                          //     barrierColor:
                                          //         Colors.black.withOpacity(0.8),
                                          //     context: context,
                                          //     isScrollControlled: true,
                                          //     shape:
                                          //         const RoundedRectangleBorder(
                                          //       borderRadius: BorderRadius.vertical(
                                          //           top: Radius.circular(
                                          //               0.0)), // Set border radius
                                          //     ),
                                          //     builder: (BuildContext context) {
                                          //       return RemoveVerificationModal(
                                          //         onAccept: () {
                                          //           onGenerateCode(
                                          //               currentList[index].id!,
                                          //               currentindex,
                                          //               currentList[index]
                                          //                       .isCodeGenerated !=
                                          //                   0);
                                          //         },
                                          //         isResend: currentList[index]
                                          //                 .isCodeGenerated !=
                                          //             0,
                                          //       );
                                          //     });
                                          SnackBarUtils.showSuccessSnackBar(
                                              context,
                                              'Enrollment re-requested successfully!');
                                        },
                                        isResubmit: currentList[index]
                                            .rejectReason!
                                            .isNotEmpty,
                                        enrollmentData: currentList[index],
                                        userType: 0,
                                        filterType: currentindex == 1
                                            ? homeFilterIndex
                                            : commercialFilterIndex,
                                        isShowBottom:
                                            currentList[index].initiate_role !=
                                                2,
                                        isHome:
                                            currentindex == 1 ? true : false,
                                        onResubmitEnrollment: () {
                                          print(
                                              "printn outside ethew enrololmebnt condey");
                                          DateTime startdate = DateTime.parse(
                                              currentList[index]
                                                  .startDate
                                                  .toString());
                                          String formattedStartDate =
                                              DateFormat('dd | MM | yyyy')
                                                  .format(startdate);
                                          DateTime enddate = DateTime.parse(
                                              currentList[index]
                                                  .endDate
                                                  .toString());
                                          String formattedendDate =
                                              DateFormat('dd | MM | yyyy')
                                                  .format(enddate);
                                          print(
                                              "12334455==>${currentList[index].room_category}");
                                          setState(() {
                                            _startDate.text =
                                                formattedStartDate;
                                            _endDate.text = formattedendDate;
                                            _selectedRoomCategoryType.text =
                                                currentList[index]
                                                        .room_category! ??
                                                    "";
                                          });
                                          showModalBottomSheet(
                                              barrierColor:
                                                  Colors.black.withOpacity(0.8),
                                              // useRootNavigator: true,
                                              isDismissible: false,
                                              context: context,
                                              isScrollControlled: true,
                                              backgroundColor:
                                                  Colors.transparent,

                                              // backgroundColor: Colors.white,
                                              // context: context,
                                              // showDragHandle: true,
                                              // isScrollControlled: true,
                                              // useSafeArea: true,
                                              shape:
                                                  const RoundedRectangleBorder(
                                                borderRadius: BorderRadius.vertical(
                                                    top: Radius.circular(
                                                        0.0)), // Set border radius
                                              ),
                                              builder: (BuildContext context) {
                                                return EnrollmentForm(
                                                  isResubmit: true,
                                                  resubmitReason: _rejectReason,
                                                  startDateController:
                                                      _startDate,
                                                  endDateController: _endDate,
                                                  planTypeController: _planType,
                                                  dateFormatter: _dateFormatter,
                                                  dateValidator:
                                                      birthDateValidator,
                                                  selectedRoomCategory:
                                                      _selectedRoomCategoryType,
                                                  onCheckboxChanged:
                                                      _handleCheckboxChanged,
                                                  onSubmit: () {
                                                    print(
                                                        "getting start and endate===>${_startDate.text} ${_endDate.text}");
                                                    if (_startDate.text == "") {
                                                      SnackBarUtils
                                                          .showErrorSnackBar(
                                                              context,
                                                              "Please select the start date");
                                                    } else if (_endDate.text ==
                                                        "") {
                                                      SnackBarUtils
                                                          .showErrorSnackBar(
                                                              context,
                                                              "Please select the end date");
                                                    } else if (currentList[
                                                                    index]
                                                                .status ==
                                                            3 &&
                                                        _selectedRoomCategoryType
                                                                .text ==
                                                            "" &&
                                                        currentList[index]
                                                                .property!
                                                                .category ==
                                                            "PG") {
                                                      SnackBarUtils
                                                          .showErrorSnackBar(
                                                              context,
                                                              "Please choose the Room type");
                                                    } else if (_rejectReason
                                                        .text.isEmpty) {
                                                      SnackBarUtils
                                                          .showErrorSnackBar(
                                                              context,
                                                              "Enter the reason for Query");
                                                    } else {
                                                      postEnrollment(
                                                          context,
                                                          convertDateString(
                                                              _startDate.text),
                                                          convertDateString(
                                                              _endDate.text),
                                                          currentList[index]
                                                              .verification!
                                                              .id!,
                                                          1,
                                                          _rejectReason.text,
                                                          true,
                                                          currentList[index]
                                                              .property!
                                                              .category!,
                                                          _selectedRoomCategoryType
                                                              .text,
                                                          currentList[index]
                                                                  .resubmitcount ??
                                                              0);
                                                    }
                                                  },
                                                  isChecked: _isChecked,
                                                  verificationId:
                                                      currentList[index]
                                                          .verification!
                                                          .id!,
                                                  profileImage: '',
                                                  profileName: '',
                                                  wowId: '',
                                                  ratings: 0.0,
                                                  userRated: '',
                                                  roomCategory:
                                                      currentList[index]
                                                          .verification!
                                                          .roomcategory!,
                                                  propertyCategory:
                                                      currentList[index]
                                                          .property!
                                                          .category,
                                                  resubmitCount:
                                                      currentList[index]
                                                              .resubmitcount ??
                                                          0,
                                                );
                                              });
                                        },
                                      ),
                                    );
                                  },
                                  child: EnrollmentContainer(
                                      onSubmitAcceptancecode: () async {
                                        showModalBottomSheet(
                                            // useRootNavigator: true,
                                            barrierColor:
                                                Colors.black.withOpacity(0.8),
                                            context: context,
                                            isScrollControlled: true,
                                            shape: const RoundedRectangleBorder(
                                              borderRadius: BorderRadius.vertical(
                                                  top: Radius.circular(
                                                      0.0)), // Set border radius
                                            ),
                                            builder: (BuildContext context) {
                                              return RemoveVerificationModal(
                                                onAccept: () async {
                                                  final parentContext =
                                                      Navigator.of(context,
                                                              rootNavigator:
                                                                  true)
                                                          .context;
                                                  int statuscode =
                                                      await WebService
                                                          .submitAcceptanceCode(
                                                              parentContext,
                                                              currentList[index]
                                                                  .id!,
                                                              '');
                                                  print(
                                                      "getting status code after getting the ====>$statuscode");
                                                  if (statuscode == 200) {
                                                    // Navigator.pop(context);

                                                    showModalBottomSheet(
                                                        // useRootNavigator: true,
                                                        barrierColor: Colors
                                                            .black
                                                            .withOpacity(
                                                          0.8,
                                                        ),
                                                        context: parentContext,
                                                        isScrollControlled:
                                                            true,
                                                        isDismissible: false,
                                                        enableDrag: false,
                                                        shape:
                                                            const RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .vertical(
                                                            top:
                                                                Radius.circular(
                                                              0.0,
                                                            ),
                                                          ), // Set border radius
                                                        ),
                                                        builder: (BuildContext
                                                            context) {
                                                          return const EnrollSuccessPopUp(
                                                            userType: 0,
                                                          );
                                                        });
                                                    _enrollmentFuture =
                                                        getEnrollmentLists(
                                                            1, currentindex);
                                                  } else if (statuscode ==
                                                      201) {
                                                    print(
                                                        "getting status code==>${"qwe"}");
                                                    showModalBottomSheet(
                                                      isDismissible: false,
                                                      context: parentContext,
                                                      isScrollControlled: true,
                                                      backgroundColor:
                                                          Colors.transparent,
                                                      builder: (context) {
                                                        return Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            vertical: 20,
                                                            horizontal: 20,
                                                          ),
                                                          width:
                                                              double.infinity,
                                                          height: 240,
                                                          decoration:
                                                              const BoxDecoration(
                                                            color: Colors.white,
                                                          ),
                                                          child: Column(
                                                            children: [
                                                              Text(
                                                                "This address is already linked to an existing 'home' property. Please enter a different address to continue this enrollment.",
                                                                style: AppTextStyles
                                                                    .heading16,
                                                              ),
                                                              const SizedBox(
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
                                                                          print(
                                                                              "getting1234567890");
                                                                          bool?
                                                                              isAddressUpdated =
                                                                              await Navigator.push(
                                                                            context,
                                                                            MaterialPageRoute(
                                                                              builder: (context) => Profile(role: "Tenant", tabValue: 2),
                                                                            ),
                                                                          );
                                                                          if (isAddressUpdated!) {}
                                                                        },
                                                                        child:
                                                                            Container(
                                                                          decoration: BoxDecoration(
                                                                              color: AppColors.primary_color,
                                                                              borderRadius: BorderRadius.circular(12)),
                                                                          child:
                                                                              Center(
                                                                            child:
                                                                                Text(
                                                                              'Change Address',
                                                                              style: AppTextStyles.quoteMark,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    const SizedBox(
                                                                      height:
                                                                          12,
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
                                                                              color: AppColors.primary_color,
                                                                              borderRadius: BorderRadius.circular(12)),
                                                                          child:
                                                                              Center(
                                                                            child:
                                                                                Text(
                                                                              'Cancel',
                                                                              style: AppTextStyles.quoteMark,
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
                                                  ;
                                                },
                                                isResend: currentList[index]
                                                        .isCodeGenerated !=
                                                    0,
                                              );
                                            });
                                      },
                                      onRejectPermanently: () async {
                                        String? reason =
                                            await _showRejectionReasonDialog(
                                                context,
                                                3,
                                                currentList[index].id!);
                                        //onRejection
                                        if (reason != null &&
                                            reason.isNotEmpty) {
                                          onRejection(2, currentList[index].id!,
                                              reason);
                                        }
                                      },
                                      onCallUser: () {
                                        _makePhoneCall(
                                            '${currentList[index].mobileNumber}');
                                        // showDialog(
                                        //       barrierDismissible: false,
                                        //       context: context,
                                        //       builder: (context) {
                                        //         return CustomDialogBox(
                                        //             isRegister: true,
                                        //             title1:
                                        //                 'Call Notice',
                                        //             title2: "",
                                        //             subtitle:
                                        //                 "Note: Charges may apply for this call.",
                                        //             btnName: "Cancel",
                                        //             onTap: () async {
                                        //               print(
                                        //                   "qqqqqqqqqqqqqqqq3");
                                        //               Navigator.pop(context);
                                        //             },
                                        //             icon: const Icon(
                                        //               Icons.info,
                                        //               color: Colors.white,
                                        //             ),
                                        //             btnName2: 'Continue',
                                        //             onTap2: () async {
                                        //               Navigator.pop(context);

                                        //                _makePhoneCall(
                                        //                   '${currentList[index]
                                        //                       .mobileNumber}');
                                        //             },
                                        //             color: AppColors
                                        //                 .secondary_color,
                                        //             singleBtn: false);
                                        //       });
                                      },
                                      onChat: () => onChat(
                                          ownerId: currentList[index]
                                              .ownerId
                                              .toString(),
                                          tenantId: currentList[index]
                                              .tenantId
                                              .toString()),
                                      enrollData: currentList[index],
                                      roleType: 0,
                                      reSubmitInfo:
                                          currentList[index].resubmitInfoList,
                                      oncancelEnrollment: () async {
                                        String? reason =
                                            await _showRejectionReasonDialog(
                                                context, 2, 0);

                                        if (reason != null &&
                                            reason.isNotEmpty) {
                                          onCancelEnrollment(
                                              currentList[index].id!,
                                              reason,
                                              currentindex);
                                        }
                                      },
                                      isResubmit: currentList[index]
                                          .rejectReason!
                                          .isNotEmpty,
                                      onPostRating: () {
                                        Get.to(
                                          PostRatings(
                                            propertyImage: currentList[index]
                                                .property!
                                                .media[0]
                                                .filePath!,
                                            verificationId:
                                                currentList[index].verification?.id ?? 0,
                                            userType: 0,
                                          ),
                                          transition: Transition.rightToLeft,
                                          // Choose from various transition options
                                          duration:
                                              const Duration(milliseconds: 500),
                                        );
                                        // Navigator.push(
                                        //     context,
                                        //     MaterialPageRoute(
                                        //         builder: (context) => PostRatings(
                                        //               propertyImage:
                                        //                   enrollmentItem.property!
                                        //                       .media[0].filePath!,
                                        //               propertyType: enrollmentItem
                                        //                   .property!
                                        //                   .propertyType!
                                        //                   .type!,
                                        //               shortName: enrollmentItem
                                        //                   .property!.shortName!,
                                        //               area: enrollmentItem
                                        //                   .property!
                                        //                   .location!
                                        //                   .street!,
                                        //               city: enrollmentItem
                                        //                   .property!
                                        //                   .location!
                                        //                   .city!,
                                        //               enrollmentId:
                                        //                   enrollmentItem.id!,
                                        //               userType: 0,
                                        //             )));
                                      },
                                      onResubmitReason: () {
                                        String rejectMsg =
                                            currentList[index].rejectReason!;
                                        showDialog(
                                          context: context,
                                          builder: (context) {
                                            return AlertDialog(
                                              surfaceTintColor: Colors.white,
                                              backgroundColor: Colors.white,
                                              title: Center(
                                                  child: Text("${rejectMsg}")),
                                              actions: <Widget>[
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.of(context).pop();
                                                    // completer.complete(controller.text);
                                                  },
                                                  child: const Text('Ok'),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      },
                                      onGenarateCode: () {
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
                                        //       return RemoveVerificationModal(
                                        //         onAccept: () {
                                        //           onGenerateCode(
                                        //               currentList[index].id!,
                                        //               currentindex,
                                        //               currentList[index]
                                        //                       .isCodeGenerated !=
                                        //                   0);
                                        //         },
                                        //         isResend: currentList[index]
                                        //                 .isCodeGenerated !=
                                        //             0,
                                        //       );
                                        //     });
                                        SnackBarUtils.showSuccessSnackBar(
                                            context,
                                            'Enrollment re-requested successfully!');
                                      },
                                      onResendEnrollment: () async {
                                        await WebService.resendEnrollmentTenant(
                                                context, currentList[index].id!)
                                            .then((value) {
                                          if (value == 200) {
                                            _enrollmentFuture =
                                                getEnrollmentLists(
                                                    0, currentindex);
                                          } else {
                                            print(
                                                "Unexpected error occure while resend ");
                                          }
                                        });
                                      },
                                      onReasonView: () {
                                        String rejectMsg =
                                            currentList[index].rejectReason ??
                                                "";
                                        String cancelMsg =
                                            currentList[index].cancelReason ??
                                                "";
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
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      "${currentList[index].status == 0 || currentList[index].status == 1 || currentList[index].status == 3 ? "Detail query" : currentList[index].status == 5 ? "Enrollment Closure Reason" : "Rejected reason"}",
                                                      style: GoogleFonts.nunito(
                                                        color: Colors.black,
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              content: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 16),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          4.0),
                                                  color: Colors.grey
                                                      .withOpacity(0.2),
                                                ),
                                                child: SingleChildScrollView(
                                                  child:
                                                      // Text(
                                                      //  rejectMsg!=null? "$rejectMsg":"$cancelMsg",
                                                      // style: GoogleFonts.nunito(
                                                      //   color: Colors.black,
                                                      //   fontSize: 16,
                                                      //   fontWeight: FontWeight.w600,
                                                      // ),
                                                      // ),
                                                      Text(
                                                    currentList[index].status ==
                                                            5
                                                        ? cancelMsg
                                                        : rejectMsg,
                                                    style: GoogleFonts.nunito(
                                                      color: Colors.black,
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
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
                                        var status;
                                        String? reason =
                                            await _showRejectionReasonDialog(
                                                context,
                                                1,
                                                currentList[index].id!);
                                        //onRejection
                                        if (reason != null &&
                                            reason.isNotEmpty) {
                                          onRejection(1, currentList[index].id!,
                                              reason);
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
                                        //         var status;
                                        //         String? reason =
                                        //             await _showRejectionReasonDialog(
                                        //                 context,
                                        //                 1,
                                        //                 enrollmentItem.id!);
                                        //         //onRejection
                                        //         if (reason != null &&
                                        //             reason.isNotEmpty) {
                                        //           onRejection(1,
                                        //               enrollmentItem.id!, reason);
                                        //         }
                                        //       }, onRejectPermanently: () async {
                                        //         print(
                                        //             "getting delete permannetly");
                                        //         String? reason =
                                        //             await _showRejectionReasonDialog(
                                        //                 context,
                                        //                 3,
                                        //                 enrollmentItem.id!);
                                        //         //onRejection
                                        //         if (reason != null &&
                                        //             reason.isNotEmpty) {
                                        //           onRejection(2,
                                        //               enrollmentItem.id!, reason);
                                        //         }
                                        //       });
                                        //     });
                                      },
                                      onResubmit: () {
                                        print(
                                            "printn insid ethew enrololmebnt condey");
                                        DateTime startdate = DateTime.parse(
                                            currentList[index]
                                                .startDate
                                                .toString());
                                        String formattedStartDate =
                                            DateFormat('dd | MM | yyyy')
                                                .format(startdate);
                                        DateTime enddate = DateTime.parse(
                                            currentList[index]
                                                .endDate
                                                .toString());
                                        String formattedendDate =
                                            DateFormat('dd | MM | yyyy')
                                                .format(enddate);
                                        print(
                                            "getting the room vcategory==>${currentList[index].room_category}");
                                        setState(() {
                                          _startDate.text = formattedStartDate;
                                          _endDate.text = formattedendDate;
                                          _selectedRoomCategoryType.text =
                                              currentList[index]
                                                      .room_category ??
                                                  "";
                                        });
                                        showModalBottomSheet(
                                            barrierColor:
                                                Colors.black.withOpacity(0.8),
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
                                                  top: Radius.circular(
                                                      0.0)), // Set border radius
                                            ),
                                            builder: (BuildContext context) {
                                              return EnrollmentForm(
                                                isResubmit: true,
                                                resubmitReason: _rejectReason,
                                                startDateController: _startDate,
                                                endDateController: _endDate,
                                                planTypeController: _planType,
                                                dateFormatter: _dateFormatter,
                                                dateValidator:
                                                    birthDateValidator,
                                                onCheckboxChanged:
                                                    _handleCheckboxChanged,
                                                onSubmit: () {
                                                  print(
                                                      "getting start and endate===>${_startDate.text} ${_endDate.text}");
                                                  if (_startDate.text == "") {
                                                    SnackBarUtils.showErrorSnackBar(
                                                        context,
                                                        "Please select the start date");
                                                  } else if (_endDate.text ==
                                                      "") {
                                                    SnackBarUtils.showErrorSnackBar(
                                                        context,
                                                        "Please select the end date");
                                                  } else if (currentList[index]
                                                              .status ==
                                                          3 &&
                                                      _selectedRoomCategoryType
                                                              .text ==
                                                          "" &&
                                                      currentList[index]
                                                              .property!
                                                              .category ==
                                                          "PG") {
                                                    SnackBarUtils.showErrorSnackBar(
                                                        context,
                                                        "Please choose the Room type");
                                                  } else if (_rejectReason
                                                      .text.isEmpty) {
                                                    SnackBarUtils.showErrorSnackBar(
                                                        context,
                                                        "Enter the reason for Query");
                                                  } else {
                                                    postEnrollment(
                                                        context,
                                                        convertDateString(
                                                            _startDate.text),
                                                        convertDateString(
                                                            _endDate.text),
                                                        currentList[index]
                                                            .verification!
                                                            .id!,
                                                        1,
                                                        _rejectReason.text,
                                                        true,
                                                        currentList[index]
                                                            .property!
                                                            .category!,
                                                        _selectedRoomCategoryType
                                                            .text,
                                                        currentList[index]
                                                                .resubmitcount ??
                                                            0);
                                                  }
                                                },
                                                isChecked: _isChecked,
                                                verificationId:
                                                    currentList[index]
                                                        .verification!
                                                        .id!,
                                                profileImage: '',
                                                profileName: '',
                                                wowId: '',
                                                ratings: 0.0,
                                                selectedRoomCategory:
                                                    _selectedRoomCategoryType,
                                                userRated: '',
                                                roomCategory: currentList[index]
                                                    .verification!
                                                    .roomcategory!,
                                                propertyCategory:
                                                    currentList[index]
                                                        .property!
                                                        .category,
                                                resubmitCount:
                                                    currentList[index]
                                                            .resubmitcount ??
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
                                                currentList[index].id!,
                                                currentindex);
                                            // ScaffoldMessenger.of(context)
                                            //     .showSnackBar(
                                            //   SnackBar(
                                            //       content: Text('Item deleted')),
                                            // );
                                          },
                                        );
                                      },
                                      tenant: false,
                                      resubmitCount:
                                          currentList[index].resubmitcount!),
                                );
                              },
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 10),
                              itemCount: currentList.length);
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

      await WebService.deleteEnrollmentOwner(enrolmentId, context)
          .then((value) {
        if (value == 200) {
          _enrollmentFuture = getEnrollmentLists(0, tabIndex);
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
    await WebService.cancelEnrollmentOwner(context, cancelReason, enrollmentId)
        .then((value) {
      if (value == 200) {
        _enrollmentFuture = getEnrollmentLists(5, currentIndex);
      }
    });
  }

  void onGenerateCode(
    int enrollmentId,
    int currentIndex,
    bool isResubmit,
  ) async {
    await WebService.onGenerateCodeOwner(
            context, enrollmentId, isResubmit, false, 1)
        .then((value) {
      if (value == 200) {
        _enrollmentFuture = getEnrollmentLists(0, currentIndex);
        //  enrollmentItem!.initiate_role == 2 &&
        //                           enrollmentItem!.status == 1 &&
        roleType == 0 && isResubmit
            ? SnackBarUtils.showSuccessSnackBar(
                context, "Code resent successfully!")
            : null;
        if (!isResubmit)
          showModalBottomSheet(
              // useRootNavigator: true,
              barrierColor: Colors.black.withOpacity(0.8),
              context: context,
              isScrollControlled: true,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                    top: Radius.circular(0.0)), // Set border radius
              ),
              builder: (BuildContext context) {
                return const EnrollSuccessPopUp(
                  userType: 0,
                );
              });
      }
    });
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
                icon: const Icon(Icons.close),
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
              //   maxLines: 2,
              //   controller: dialogController,
              //   decoration: InputDecoration(
              //       errorText: errorMessage,
              // hintText: type == 1
              //     ? "Ask your question here..."
              //     : "Enter your reason"),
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
              const SizedBox(
                height: 10,
              ),
              if (type != 1 && type != 2)
                Text('Note : If you reject, the tenant cannot resubmit.',
                    style: AppTextStyles.resubmitText)
            ],
          ),
          actions: <Widget>[
            CustomButtons(
                title: type == 1 ? "Send query" : "Submit",
                buttonTypeOutline: false,
                borderPriColor: false,
                onPress: () {
                  // Navigator.of(context).pop();
                  // // completer.complete(controller.text);
                  // onRejection(type, enrollmentId);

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

  void onRejection(int type, int enrollmentId, rejectionMessage) async {
    if (type == 1)
      await WebService.rejectEnrollmentOwner(
              context, enrollmentId, rejectionMessage)
          .then((value) {
        if (value == 200) {
          _enrollmentFuture = getEnrollmentLists(2, currentindex);

          showModalBottomSheet(
            enableDrag: false,
            context: context,
            builder: (context) => const SubmittedModel(
              type: 3,
              tabIndex: 0,
            ),
          );
        }
      });
    else
      await WebService.rejectEnrollmentPermanentOwner(
              context, enrollmentId, rejectionMessage)
          .then((value) {
        if (value == 200) {
          _enrollmentFuture = getEnrollmentLists(3, currentindex);
          // Navigator.pushReplacement(
          //     context,
          //     MaterialPageRoute(
          //         builder: (context) => OwnerMyEnrollments(
          //               isBottomMenu: false,
          //             )));
        }
      });
  }

  static String convertDateString(String inputDate) {
    print("incoming string====>${inputDate}");
    DateFormat inputFormat = DateFormat('dd | MM | yyyy');
    DateFormat outputFormat = DateFormat('yyyy-MM-dd');

    DateTime dateTime = inputFormat.parse(inputDate);

    String outputDate = outputFormat.format(dateTime);

    print("return output====>${outputDate}");

    return outputDate;
  }

  void postEnrollment(
      BuildContext context,
      String startDate,
      endDate,
      int verificationId,
      int accepted,
      String resubmitReason,
      bool? isResubmit,
      String category,
      String selectedRomCategory,
      int reSubmitCount) async {
    print("post methode String startdate ==== >${startDate}");
    print("post methode String enddate ==== >${endDate}");
    await WebService.addEnrollmentOwner(
            context,
            startDate,
            endDate,
            verificationId,
            accepted,
            resubmitReason,
            category,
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
                userType: 0,
                isHome: currentindex == 1 ? true : false,
                tenantProfile: value.data!.tenantdetails!.profileImage!,
                isResubmit: isResubmit,
                category: category,
                selectedRoomCatyegory: selectedRomCategory,
              );
            },
          );
          // Navigator.push(
          //     context,
          //     MaterialPageRoute(
          //         builder: (context) => NewEnrollmentPreview(
          //               previewDetails: value,
          //               userType: 0,
          //               isHome: currentindex == 1 ? true : false,
          //             )));
        } else if (value.statuscode == 400) {
          if (isResubmit! && reSubmitCount >= 4) {
            _enrollmentFuture = getEnrollmentLists(3, currentindex);
          }
        } else {
          print("unexpectedError");
        }
      } catch (e) {
        print(e);
      }
    });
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

  void onFilterTapped(index) {
    setState(() {
      selectedIndex = index;
      homeFilterIndex = index;
      commercialFilterIndex = index;
      pgFilterIndex = index;
    });
    Navigator.pop(context);
  }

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
    // Check if a chat already exists between owner and tenant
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
          'initiateRole': 'owner'
        });

        // Navigate to Chat Conversation Screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ChatConversationScreen(chatId: chatId, myWowId: ownerId),
          ),
        );
      } else {
        // Use the existing chatId from reverse combination
        var chat = reverseChats.docs.first.data() as Map<String, dynamic>;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatConversationScreen(
                chatId: chat['chatId'], myWowId: ownerId),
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
              ChatConversationScreen(chatId: chat['chatId'], myWowId: ownerId),
        ),
      );
    }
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
//    Future<void> onChat(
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
// await FirebaseFirestore.instance.collection('appuser').doc(ownerId).set({
//   'wowId': ownerId,
//   'firstName': userDetails!.userDetails!.firstName,
//   'lastName': userDetails!.userDetails!.lastName,
//   'profilePhotoUrl': '',
// });

//     // Check if the other user exists
//     DocumentSnapshot otherUser = await FirebaseFirestore.instance.collection('appuser').doc(tenantId).get();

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
//         builder: (context) => ChatConversationScreen(chatId: chatId, myWowId: ownerId),
//       ),
//     );
//   }
}

class RemoveVerificationModal extends StatelessWidget {
  final VoidCallback onAccept;
  final bool isResend;

  const RemoveVerificationModal(
      {super.key, required this.onAccept, required this.isResend});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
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
          const SizedBox(
            height: 15,
          ),
          Visibility(
            visible: isResend,
            child: Text(
              'Enrollment Confirmation',
              style: AppTextStyles.heading18,
            ),
          ),
          Visibility(
            visible: isResend,
            child: const SizedBox(
              height: 10,
            ),
          ),
          Text(
              isResend
                  ? "Note : Resend acceptance code?"
                  : 'Note : If accepted, all other tenancy requests for this property will be rejected.',
              textAlign: TextAlign.center,
              style: AppTextStyles.noteGrey14),
          const SizedBox(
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
                  },
                  child: Container(
                    // height: 50,
                    // width: ,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 35, vertical: 15),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.secondary_color)),
                    child: Center(
                      child: Text(
                        isResend ? "No" : "Cancel",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary_color),
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    onAccept();
                  },
                  child: Container(
                    // height: 50,
                    // width: ,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 35, vertical: 15),
                    decoration: BoxDecoration(
                        color: AppColors.secondary_color,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.secondary_color)),
                    child: Center(
                      child: Text(
                        isResend ? "Yes" : "Accept",
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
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
