import 'dart:async';
import 'dart:convert' show jsonDecode;

import 'package:cloud_firestore/cloud_firestore.dart'
    show DocumentSnapshot, FirebaseFirestore, QuerySnapshot;
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:shared_preferences/shared_preferences.dart'
    show SharedPreferences;
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/otpModal.dart' show UserData;
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/dialogUtils.dart';
import 'package:who_we/utils/enrollmentForm.dart';
import 'package:who_we/utils/newEnrollmentContainer.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/UserRatings/postRatings.dart';
import 'package:who_we/view/bottom_modals/submittedModel.dart';
import 'package:who_we/view/chat_screen/user_chat_conversation.dart'
    show ChatConversationScreen;
import 'package:who_we/view/enrollment/enrollmentPreview.dart';
import 'package:who_we/view/new_enrollment_preview.dart';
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

  int currentindex = 1;
  late int homeFilterIndex;
  late int commercialFilterIndex;
  late int pgFilterIndex;
  int selectedIndex = 4;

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
      'title': 'Processed'
    },
    {'icon': 'assets/updatedIcons/hovee_rent_app_query.svg', 'title': 'Query'},
    {
      'icon': 'assets/updatedIcons/hovee_rent_app_rejected.svg',
      'title': 'Rejected'
    },
    {'icon': 'assets/updatedIcons/hovee_rent_app_pending.svg', 'title': 'All'},
    {
      'icon': 'assets/updatedIcons/hovee_rent_app_rejected.svg',
      'title': 'Closed'
    }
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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    homeFilterIndex = widget.homeFilterIndex;
    commercialFilterIndex = widget.homeFilterIndex;
    pgFilterIndex = widget.homeFilterIndex;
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
        return await WebService.getEnrollmentListOwner();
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
        return enrollmentList.all;
      case 5:
        return enrollmentList.cancel;
      default:
        return [];
    }
  }

  void filterDialog(BuildContext context) {
    showModalBottomSheet(
      isDismissible: false,
      enableDrag: false,
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(top: 30),
          width: MediaQuery.of(context).size.width,
          child: Dialog(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Container(
                  padding: EdgeInsets.only(top: 60),
                  color: Colors.transparent,
                  child: Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 280,
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 36),
                                child: _buildGridOptions(),
                              ),
                              // Padding(
                              //   padding: const EdgeInsets.only(top: 10),
                              //   child: GestureDetector(
                              //     onTap: () {
                              //       onFilterTapped(4);
                              //     },
                              //     child: Container(
                              //       width: double.infinity,
                              //       height: 50,
                              //       margin: EdgeInsets.symmetric(horizontal: 9),
                              //       decoration: BoxDecoration(
                              //         borderRadius: BorderRadius.circular(8),
                              //         color: selectedIndex == 4
                              //             ? AppColors.primary_color
                              //                 .withOpacity(0.3)
                              //             : AppColors.secondary_color
                              //                 .withOpacity(0.25),
                              //       ),
                              //       child: Center(
                              //           child: Text(options[4]['title'])),
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 15,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Material(
                      color: Colors.transparent,
                      child: Card(
                        shape: StadiumBorder(),
                        elevation: 10.0,
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 30,
                            backgroundColor:
                                AppColors.secondary_color.withOpacity(0.5),
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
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
          SizedBox(height: 30),
          Image.asset(
            'assets/sampleUse/No_Enrollment_Found_Image_web.png',
            height: 200,
          ),
          SizedBox(height: 30),
          Center(
            child: Text(
              "No listing found",
              style: GoogleFonts.nunito(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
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
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: _isLoading // Show loader if data is still being fetched
            ? CustomLoader()
            : SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'My enrollments',
                          style: GoogleFonts.nunito(
                              fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        GestureDetector(
                          onTap: () {
                            // Show dropdown menu for filter options
                            // showFilterDropdown(context);
                            filterDialog(context);
                          },
                          child: Icon(Icons.filter_list),
                        )
                      ],
                    ),
                    SizedBox(height: 10),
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
                    SizedBox(height: 10),
                    FutureBuilder(
                        future: _enrollmentFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Container(
                              margin: EdgeInsets.symmetric(vertical: 120),
                              child: Center(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12.0),
                                  child: Image.asset(
                                    'assets/updatedIcons/Whowe_curvededge.png',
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
                              physics:
                                  NeverScrollableScrollPhysics(), // Prevent inner scrolling
                              shrinkWrap: true,
                              itemBuilder: (context, index) {
                                var enrollmentItem = currentList[index];
                                return InkWell(
                                  onTap: () {
                                    showModalBottomSheet(
                                      isDismissible: false,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      context: context,
                                      builder: (context) => EnrollmentPreview(
                                        onReasonView: () {
                                          String rejectMsg =
                                              enrollmentItem.rejectReason!;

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
                                                        "${enrollmentItem.status == 0 || enrollmentItem.status == 1 || enrollmentItem.status == 3 ? "Detail query" : enrollmentItem.status == 5 ? "Closed reason" : "Rejected reason"}",
                                                        style:
                                                            GoogleFonts.nunito(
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
                                                  padding: EdgeInsets.symmetric(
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
                                                      "$rejectMsg",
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
                                                enrollmentItem.id!,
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
                                                    enrollmentItem.id!,
                                                  );
                                                  //onRejection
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
                                                  //onRejection
                                                  if (reason != null &&
                                                      reason.isNotEmpty) {
                                                    onRejection(
                                                        2,
                                                        enrollmentItem.id!,
                                                        reason);
                                                  }
                                                });
                                              });
                                        },
                                        onGenarateCode: () {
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
                                                  onAccept: () {
                                                    onGenerateCode(
                                                        enrollmentItem.id!,
                                                        currentindex,
                                                        enrollmentItem
                                                                .isCodeGenerated !=
                                                            0);
                                                  },
                                                  isResend: enrollmentItem
                                                          .isCodeGenerated !=
                                                      0,
                                                );
                                              });
                                        },
                                        isResubmit: enrollmentItem
                                            .rejectReason!.isNotEmpty,
                                        enrollmentData: enrollmentItem,
                                        userType: 0,
                                        filterType: currentindex == 1
                                            ? homeFilterIndex
                                            : commercialFilterIndex,
                                        isShowBottom:
                                            enrollmentItem.initiate_role != 2,
                                        isHome:
                                            currentindex == 1 ? true : false,
                                        onResubmitEnrollment: () {
                                          print(
                                              "printn outside ethew enrololmebnt condey");
                                          DateTime startdate = DateTime.parse(
                                              enrollmentItem.startDate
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
                                          print(
                                              "12334455==>${enrollmentItem.room_category}");
                                          setState(() {
                                            _startDate.text =
                                                formattedStartDate;
                                            _endDate.text = formattedendDate;
                                            _selectedRoomCategoryType.text =
                                                enrollmentItem.room_category! ??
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
                                                    } else if (enrollmentItem
                                                                .status ==
                                                            3 &&
                                                        _selectedRoomCategoryType
                                                                .text ==
                                                            "" &&
                                                        enrollmentItem.property!
                                                                .category ==
                                                            "PG") {
                                                      SnackBarUtils
                                                          .showErrorSnackBar(
                                                              context,
                                                              "Please choose the Room type");
                                                    } else {
                                                      postEnrollment(
                                                          context,
                                                          convertDateString(
                                                              _startDate.text),
                                                          convertDateString(
                                                              _endDate.text),
                                                          enrollmentItem
                                                              .verification!
                                                              .id!,
                                                          1,
                                                          _rejectReason.text,
                                                          true,
                                                          enrollmentItem
                                                              .property!
                                                              .category!,
                                                          _selectedRoomCategoryType
                                                              .text,
                                                          enrollmentItem
                                                                  .resubmitcount ??
                                                              0);
                                                    }
                                                  },
                                                  isChecked: _isChecked,
                                                  verificationId: enrollmentItem
                                                      .verification!.id!,
                                                  profileImage: '',
                                                  profileName: '',
                                                  wowId: '',
                                                  ratings: 0.0,
                                                  userRated: '',
                                                  roomCategory: enrollmentItem
                                                      .verification!
                                                      .roomcategory!,
                                                  propertyCategory:
                                                      enrollmentItem
                                                          .property!.category,
                                                  resubmitCount: enrollmentItem
                                                          .resubmitcount ??
                                                      0,
                                                );
                                              });
                                        },
                                      ),
                                    );
                                  },
                                  child: EnrollmentContainer(
                                    onChat: () => onChat(
                                        ownerId:
                                            enrollmentItem.ownerId.toString(),
                                        tenantId:
                                            enrollmentItem.tenantId.toString()),
                                    enrollData: enrollmentItem,
                                    roleType: 0,
                                    reSubmitInfo:
                                        enrollmentItem.resubmitInfoList,
                                    oncancelEnrollment: () async {
                                      String? reason =
                                          await _showRejectionReasonDialog(
                                              context, 2, 0);

                                      if (reason != null && reason.isNotEmpty) {
                                        onCancelEnrollment(enrollmentItem.id!,
                                            reason, currentindex);
                                      }
                                    },
                                    isResubmit:
                                        enrollmentItem.rejectReason!.isNotEmpty,
                                    onPostRating: () {
                                      Get.to(
                                        PostRatings(
                                          propertyImage: enrollmentItem
                                              .property!.media[0].filePath!,
                                          propertyType: enrollmentItem
                                              .property!.propertyType!.type!,
                                          shortName: enrollmentItem
                                              .property!.shortName!,
                                          area: enrollmentItem
                                              .property!.location!.street!,
                                          city: enrollmentItem
                                              .property!.location!.city!,
                                          enrollmentId: enrollmentItem.id!,
                                          userType: 0,
                                          enrollData: enrollmentItem,
                                          size: enrollmentItem.property!.size ??
                                              "",
                                        ),
                                        transition: Transition
                                            .rightToLeft, // Choose from various transition options
                                        duration: Duration(milliseconds: 500),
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
                                          enrollmentItem.rejectReason!;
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
                                                child: Text('Ok'),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    onGenarateCode: () {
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
                                              onAccept: () {
                                                onGenerateCode(
                                                    enrollmentItem.id!,
                                                    currentindex,
                                                    enrollmentItem
                                                            .isCodeGenerated !=
                                                        0);
                                              },
                                              isResend: enrollmentItem
                                                      .isCodeGenerated !=
                                                  0,
                                            );
                                          });
                                    },
                                    onResendEnrollment: () async {
                                      await WebService.resendEnrollmentTenant(
                                              context, enrollmentItem.id!)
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
                                          enrollmentItem.rejectReason!;
                                      String cancelMsg =
                                          enrollmentItem.rejectReason!;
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
                                                    "${enrollmentItem.status == 0 || enrollmentItem.status == 1 || enrollmentItem.status == 3 ? "Detail query" : enrollmentItem.status == 5 ? "Closed reason" : "Rejected reason"}",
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
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 12, vertical: 16),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(4.0),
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
                                                  (rejectMsg != null &&
                                                          rejectMsg
                                                              .trim()
                                                              .isNotEmpty)
                                                      ? rejectMsg
                                                      : cancelMsg,
                                                  style: GoogleFonts.nunito(
                                                    color: Colors.black,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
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
                                    onReject: () {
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
                                            return RejectConfirmationModal(
                                                onReject: () async {
                                              var status;
                                              String? reason =
                                                  await _showRejectionReasonDialog(
                                                      context,
                                                      1,
                                                      enrollmentItem.id!);
                                              //onRejection
                                              if (reason != null &&
                                                  reason.isNotEmpty) {
                                                onRejection(1,
                                                    enrollmentItem.id!, reason);
                                              }
                                            }, onRejectPermanently: () async {
                                              print(
                                                  "getting delete permannetly");
                                              String? reason =
                                                  await _showRejectionReasonDialog(
                                                      context,
                                                      3,
                                                      enrollmentItem.id!);
                                              //onRejection
                                              if (reason != null &&
                                                  reason.isNotEmpty) {
                                                onRejection(2,
                                                    enrollmentItem.id!, reason);
                                              }
                                            });
                                          });
                                    },
                                    onResubmit: () {
                                      print(
                                          "printn insid ethew enrololmebnt condey");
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
                                      print(
                                          "getting the room vcategory==>${enrollmentItem.room_category}");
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
                                              dateValidator: birthDateValidator,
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
                                                } else if (enrollmentItem
                                                            .status ==
                                                        3 &&
                                                    _selectedRoomCategoryType
                                                            .text ==
                                                        "" &&
                                                    enrollmentItem.property!
                                                            .category ==
                                                        "PG") {
                                                  SnackBarUtils.showErrorSnackBar(
                                                      context,
                                                      "Please choose the Room type");
                                                } else {
                                                  postEnrollment(
                                                      context,
                                                      convertDateString(
                                                          _startDate.text),
                                                      convertDateString(
                                                          _endDate.text),
                                                      enrollmentItem
                                                          .verification!.id!,
                                                      1,
                                                      _rejectReason.text,
                                                      true,
                                                      enrollmentItem
                                                          .property!.category!,
                                                      _selectedRoomCategoryType
                                                          .text,
                                                      enrollmentItem
                                                              .resubmitcount ??
                                                          0);
                                                }
                                              },
                                              isChecked: _isChecked,
                                              verificationId: enrollmentItem
                                                  .verification!.id!,
                                              profileImage: '',
                                              profileName: '',
                                              wowId: '',
                                              ratings: 0.0,
                                              selectedRoomCategory:
                                                  _selectedRoomCategoryType,
                                              userRated: '',
                                              roomCategory: enrollmentItem
                                                  .verification!.roomcategory!,
                                              propertyCategory: enrollmentItem
                                                  .property!.category,
                                              resubmitCount: enrollmentItem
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
                                              enrollmentItem.id!, currentindex);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text('Item deleted')),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                );
                              },
                              separatorBuilder: (context, index) =>
                                  SizedBox(height: 10),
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
            context, enrollmentId, isResubmit, false)
        .then((value) {
      if (value == 200) {
        _enrollmentFuture = getEnrollmentLists(0, currentIndex);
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
                return EnrollSuccessPopUp(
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
                        "What information are you seeking?",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black),
                      )
                    : type == 2
                        ? Text(
                            "Can you specify the reason for close?",
                            style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black),
                            softWrap: true,
                          )
                        : Text(
                            "Can you specify the reason for rejection?",
                            style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black),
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
              TextField(
                controller: dialogController,
                decoration: InputDecoration(
                    errorText: errorMessage,
                    hintText: type == 1
                        ? "Describe your query"
                        : "Enter your reason"),
              ),
              SizedBox(
                height: 10,
              ),
              if (type != 1 && type != 2)
                Text(
                  'Note : If you reject, the tenant cannot resubmit.',
                  style: GoogleFonts.nunito(
                      color: Colors.grey,
                      fontSize: 14,
                      fontWeight: FontWeight.w600),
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
    print("print====>${type}");
    if (type == 1)
      await WebService.rejectEnrollmentOwner(
              context, enrollmentId, rejectionMessage)
          .then((value) {
        if (value == 200) {
          _enrollmentFuture = getEnrollmentLists(2, currentindex);

          // Navigator.pushReplacement(
          //     context,
          //     MaterialPageRoute(
          //         builder: (context) => OwnerMyEnrollments(
          //               isBottomMenu: false,
          //             )));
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
                tenantProfile: '',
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

    //   await FirebaseFirestore.instance.collection('appuser').doc(ownerId).set({
    //   'wowId': ownerId,
    //   'firstName': userDetails!.userDetails!.firstName,
    //   'lastName': userDetails!.userDetails!.lastName,
    //   'profilePhotoUrl': '',

    // });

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
          Visibility(
            visible: isResend,
            child: Text(
              'Enrollment generation confirmation',
              style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black),
            ),
          ),
          Visibility(
            visible: isResend,
            child: SizedBox(
              height: 10,
            ),
          ),
          Text(
            isResend
                ? "Note : Do you want to resend the acceptance code ?"
                : 'Note : If accept, all verification requests for this property can be rejected.',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
                fontSize: 14, fontWeight: FontWeight.w400, color: Colors.grey),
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
                  },
                  child: Container(
                    // height: 50,
                    // width: ,
                    padding: EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primary_color)),
                    child: Center(
                      child: Text(
                        isResend ? "No" : "Cancel",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary_color),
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
                    padding: EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                    decoration: BoxDecoration(
                        color: AppColors.primary_color,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primary_color)),
                    child: Center(
                      child: Text(
                        isResend ? "Yes" : "Accept",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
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
