import 'dart:convert';

import 'package:ai_barcode_scanner/ai_barcode_scanner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/addEnrollResponseModal.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart' show Enrolling;
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/dialogUtils.dart';
import 'package:who_we/utils/enrollmentForm.dart';
import 'package:who_we/utils/newVerifyContainer.dart';
import 'package:who_we/utils/responsiveUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/new_enrollment_preview.dart';
import 'package:who_we/view/profile.dart';
import 'package:who_we/view/propertydetails.dart';
import 'package:who_we/widgets/customLoader.dart';
import '../utils/buttonUtils.dart';
import 'newDashBoard.dart';
import 'verification/verifyPersonalModal.dart';

class VerificationTenantListScreen extends StatefulWidget {
  final bool isBottomMenu;
  final int homeFilterIndex;
  final int tabIndex;
  final VoidCallback? onDashBoardBack;
  const VerificationTenantListScreen(
      {Key? key,
      required this.isBottomMenu,
      required this.homeFilterIndex,
      required this.tabIndex,
      this.onDashBoardBack})
      : super(key: key);

  @override
  State<VerificationTenantListScreen> createState() =>
      _VerificationTenantListScreenState();
}

class _VerificationTenantListScreenState
    extends State<VerificationTenantListScreen> with TickerProviderStateMixin {
  //int commercialtabIndex = 0; // Current index for the Commercial tab

  Commercial? homeVerificationList;
  bool _isChecked = false;

  int tabIndex = 1; // Current index for the Home tab
  late int
      homeFilterIndex; // Current index for selected filter option in the Home tab
  late int
      commercialFilterIndex; // Current index for selected filter option in the Commercial tab
  late int pgFilterIndex;
  int selectedIndex = 4;
  late TextEditingController _startDate;
  late TextEditingController _endDate;
  late TextEditingController _planType;
  late TextEditingController _selectedRoomCategoryType;

  // Home verification list data
  Commercial? commercialVerificationList; // Commercial verification list data
  Commercial? pgVerificationList;
  bool isLoading = false;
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
    {'icon': 'assets/updatedIcons/hovee_rent_app_query.svg', 'title': 'Queried'},
    {
      'icon': 'assets/updatedIcons/hovee_rent_app_rejected.svg',
      'title': 'Rejected'
    },
    {'icon': '', 'title': 'All'}
  ];
  bool isLogggedin = false;
  Future<Verificationlist>? _verificationFuture;
  Map<String, dynamic> verificationCount = {};
  late List<bool> selectedStatuses;
 // late TextEditingController _selectedRoommCategoryType;
 Pending? verificationItemList;
   final _dateFormatter = MaskTextInputFormatter(
    mask: '## | ## | ####',
    type: MaskAutoCompletionType.eager,
    filter: {"#": RegExp(r'[0-9]')},
  );

  static String? birthDateValidator(String? value) {
    print("value getting====>${value}");
    if (value == null || value.isEmpty) {
      return 'Date is required';
    }

  }

   void _handleCheckboxChanged(bool value) {
    setState(() {
      _isChecked = value;
    });
  }

  String? planName;
  
  @override
  void initState() {
    super.initState();
    // checkLoginStatus(context);
    tabIndex = widget.tabIndex;
    selectedStatuses = List.filled(options.length, true);
    homeFilterIndex = widget.homeFilterIndex;
    commercialFilterIndex = widget.homeFilterIndex;
    pgFilterIndex = widget.homeFilterIndex;
    _startDate = TextEditingController();
    _endDate = TextEditingController();
    _planType = TextEditingController();
    _selectedRoomCategoryType = TextEditingController();
    //  checkLoginStatus(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkLoginStatus(context);
    });
    // Fetch verification list data
  }

  _getProfileData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? latitute = prefs.getString("Lat");
    String? longitute = prefs.getString("Long");
    await WebService.viewProfile(context).then((value) async {
      // Map<String, dynamic> userDetails =
      print(
          "usercounrt===>${value.data!.userdetails!.userCount}====>${value.data!.userdetails!.profileImages!}");
      setState(() {
        verificationCount = {
          "verificationTotalCount":
              value.data!.limits!.verification!.totalAllowed,
          "verificationUsedCount": value.data!.limits!.verification!.used,
          "verificationRemainingCount":
              value.data!.limits!.verification!.remaining
        };
        prefs.setInt(
            "subcription_id", value.data!.userdetails!.subscriptionPlanId ?? 0);
        prefs.setString("userId", value.data!.userdetails!.id.toString());
      });
      String jsonData = jsonEncode(value.data!.toJson());
      //  var userDetails = value.data!;
      await prefs.setString('userdetails', jsonData);
    });
    await prefs.setString("verificationCount", jsonEncode(verificationCount));
   
    //await prefs.setString("postPropertyCount", jsonEncode(postPropertyCount));
  }

  @override
  void dispose() {
    _startDate.dispose();
    _endDate.dispose();
    _planType.dispose();
    _selectedRoomCategoryType.dispose();
    super.dispose();
  }

  void checkLoginStatus(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    isLogggedin = prefs.getBool('isLoggedIn') ?? false;

    print("isloggedIn====>$isLogggedin");
      planName = prefs.getString("planName") ?? "";
    if (!isLogggedin) {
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
      //  Navigator.pushAndRemoveUntil(
      //   context,
      //   MaterialPageRoute(
      //     builder: (context) => LoginSignup(
      //       onBackPressed: () {
      //         // Optional: Handle if user presses back on login screen
      //         Navigator.pushReplacement(
      //           context,
      //           MaterialPageRoute(
      //             builder: (context) => NewDashBoard(
      //               isRegistered: false,
      //               isTenant: false,
      //               isOwner: false,
      //             ),
      //           ),
      //         );
      //       },
      //     ),
      //   ),
      //   (route) => false, // This removes all previous routes
      // );
    } else {
      setState(() {
        _getProfileData();
        _verificationFuture = getVerificationLists(homeFilterIndex, tabIndex);
        _isLoading = false;
      });
    }

    // _loginBottomModal(context);
    // }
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
  //           shape:
  //               RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
  //                               AppColors.secondary_color.withOpacity(0.3),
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
          padding: const EdgeInsets.only(top: 170, right: 10), // Position near top-right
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
                                Text(options[index]['title'],style: GoogleFonts.nunito(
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
        childAspectRatio: 1.80, // Adjust the aspect ratio as needed
      ),
      itemCount: options.length - 1,
      itemBuilder: (context, index) {
        return InkWell(
          onTap: () {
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
            child: Text(
              "No verifications submitted yet.",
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

   checkEnrolled(List<Enrolling> enrollmentList, int? verification_id) {
    if (enrollmentList.length == 0) return false;

    for (int i = 0; i < enrollmentList.length; i++) {
      if (enrollmentList[i].verificationId == verification_id &&
          enrollmentList[i].status! > 0) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarHeader(
        isBottomMenu: widget.isBottomMenu,
        onDashBoardBack: widget.onDashBoardBack,
      ),
      body:
          //  !isLogggedin
          //     ? Center(
          //         child: InkWell(
          //           onTap: () {
          //             Navigator.push(context,
          //                 MaterialPageRoute(builder: (context) => LoginSignup()));
          //           },
          //           child: Row(
          //             mainAxisAlignment: MainAxisAlignment.center,
          //             children: [
          //               Icon(Icons.login),
          //               Text("Need to login"),
          //             ],
          //           ),
          //         ),
          //       )
          //     :
          _isLoading // Show loader if data is still being fetched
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
                                  color:  planName == 'Basic' ? Color(0XFFFFE1C9) :  planName == 'Plus' ? Color(0XFFF4F4F4) : Color(0XFFFFF3CF),
                                  border: Border.all(color:  planName == 'Basic' ? Color(0XFF4C2C17) :  planName == 'Plus' ? Color(0XFF5B5B5B) : Color(0XFFE8B33E), ),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        SvgPicture.asset(
                                          height: 20,
                                          'assets/Verification_icon_before_hover_V2.svg',
                                          fit: BoxFit.cover,
                                          color: planName == 'Basic' ? Color(0XFFAC612D) :  planName == 'Plus' ? Color(0XFF5F5F5F) : Color(0XFFD6A333),
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                            "Verification limit : ${verificationCount['verificationRemainingCount'] ?? '0'} / ${verificationCount['verificationTotalCount'] ?? '0'}",
                                            style: GoogleFonts.nunito(
    fontSize: 14.px,
    fontWeight: FontWeight.w500,
    color: planName == 'Basic' ? Color(0XFF472813) :  planName == 'Plus' ? Color(0XFF333333) : Color(0XFF705210),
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
                        SizedBox(height: 10),
                        // TabBarUtils for home and commercial tabs
                        Row(
                          //mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TabBarUtils(
                              onTabSelected: (int index) {
                                setState(() {
                                  tabIndex = index;
                                });
                                //  getVerificationLists(homeFilterIndex, index);
                              },
                              title_01: "Home",
                              title_02: "Commercial",
                              currentIndex: tabIndex,
                              title_03: "PG",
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
                                    color: AppColors.secondary_color
                                        .withOpacity(.5),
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

                                    //         height: 120,width: 120,
                                    //         child: LogoGifSs())
                                  ),
                                );
                              } else if (snapshot.hasError) {
                                return Center(
                                    child: Text('Error: ${snapshot.error}'));
                              } else if (!snapshot.hasData ||
                                  snapshot.data == null) {
                                return Center(child: Text('No data found.'));
                              }
                              final homeVerificationList = snapshot.data!.home!;
                              final commercialVerificationList =
                                  snapshot.data!.commercial!;
                              final pgVerificationList = snapshot.data!.pg!;
                              print(
                                  "gettig valhuer==>${snapshot.data!.home! == null}");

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

                              return ListView.separated(
                                physics:
                                    NeverScrollableScrollPhysics(), // Prevent inner scrolling
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                final   verificationItem = currentList[index];
                               verificationItemList =verificationItem;
                                
                                  return VerifyContainer(
                                    onViewPropertyInfo: () {
                                      Get.to(
                                        PropertyDetails(
                                            msg: verificationItem.verification!.allowEnrollmentReason!,
                                        status: verificationItem
                                              .verification!.allowEnrollment,
                                            next: false,
                                            propertyId: verificationItem!
                                                .verification!.propertyId!,
                                            userType: 1,
                                            rating: 0.toString(), isLogggedin: isLogggedin,),
                                        transition: Transition
                                            .rightToLeft, // Choose from various transition options
                                        duration: Duration(milliseconds: 500),
                                      );
                                    },
                                    title: "",
                                    verification: verificationItem!,
                                    tenant: true,
                                    isResubmit: verificationItem!
                                        .verification!.rejectReason.isNotEmpty,
                                    reSubmitInfo: verificationItem!
                                        .verification!.resubmitInfoList,
                                    onTap: () =>           
 Get.to(
                                      PropertyDetails(
                                        msg: verificationItem.verification!.allowEnrollmentReason!,
                                        status: verificationItem
                                              .verification!.allowEnrollment,
                                          next: false,
                                          propertyId: verificationItem!
                                              .verification!.propertyId!,
                                          userType: 1,
                                          rating: 0.toString(), isLogggedin: isLogggedin,),
                                      transition: Transition
                                          .rightToLeft, // Choose from various transition options
                                      duration: Duration(milliseconds: 500),
                                    ),
                                    onEnroll: () => 
                                    verificationItem!
                                              .verification!.allowEnrollment==true?
                                  
                                      showAccountConfirmationDialog(
              context: context,
              title: 'Choose Enrollment Method',
              content: "",
              onQrCodeSetup: () async {
                 Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AiBarcodeScanner(
                        onDispose: () {
                          debugPrint("Barcode scanner disposed!");
                        },
                        controller: MobileScannerController(
                            detectionSpeed: DetectionSpeed.noDuplicates,
                            facing: CameraFacing.back),
                        onDetect: (p0) async {
                          print("1234567890===>${p0.barcodes.first.rawValue}");
                          await onscan(p0.barcodes.first.rawValue!, context);
                          Navigator.pop(context);
                         
                        },
                      ),
                    ),
                  );
              },
              onAccountSetup: () async {
                  Get.to(
                                      PropertyDetails(
                                         msg: verificationItem.verification!.allowEnrollmentReason!,
                                        status: verificationItem
                                              .verification!.allowEnrollment,
                                          next: true,
                                          propertyId: verificationItem!
                                              .verification!.propertyId!,
                                          userType: 1,
                                          rating: 0.toString(), isLogggedin: isLogggedin,),
                                      transition: Transition
                                          .rightToLeft, // Choose from various transition options
                                      duration: Duration(milliseconds: 500),
                                    );
              },
            )
                                    :  
              //                       SnackBarUtils.showErrorSnackBar(
              // context,  verificationItem
              //                                 .verification!.allowEnrollmentReason!),
                                                showDeleteConfirmationDialog(
              context: context,
              title: 'Action Not Allowed',
              content:
                  verificationItem!.verification!.allowEnrollmentReason!,
              // onDelete: () async {
              //    Navigator.of(context).pop(); 
              // },
            ),
                                    onResendVerification: () =>
                                        resendVerification(
                                            verificationItem!.verificationId!),
                                    onViewRejectionMessage: () => _showMessage(
                                        verificationItem!.verification!.status ==
                                                    2 ||
                                                verificationItem!
                                                        .verification!.status ==
                                                    0
                                            ? "Detail query"
                                            : "Rejected reason",
                                        verificationItem!
                                            .verification!.rejectReason),
                                    onResubmitVerifiaction: () =>
                                        _verifyBottomModal(
                                            context,
                                            verificationItem!
                                                .verification!.propertyId!,
                                            verificationItem!.verification!
                                                .property!.category!,
                                            verificationItem!.verificationId!,
                                            verificationItem!.verification!
                                                    .resubmitcount ??
                                                0,
                                            tabIndex),
                                    onDelete: () {
                                      modals.showDeleteConfirmationDialog(
                                        context: context,
                                        title: 'Confirm Delete',
                                        content:
                                            'Are you sure you want to delete this verification request?',
                                        onDelete: () {
                                          deleteVerification(
                                              verificationItem!.verificationId!,
                                              tabIndex,
                                              homeFilterIndex);
                                          // Your delete logic here
                                          // ScaffoldMessenger.of(context)
                                          //     .showSnackBar(
                                          //   SnackBar(
                                          //       content: Text('Item deleted')),
                                          // );
                                        },
                                      );
                                    },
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
                                itemCount: currentList.length,
                              );
                            })

                        // isLoading
                        //     ? Center(child: CircularProgressIndicator())
                        //     : tabIndex == 1 && homeVerificationListCount() == 0
                        //         ? buildNoListingFoundView()
                        //         : tabIndex == 2 &&
                        //                 commercialVerificationListCount() == 0
                        //             ? buildNoListingFoundView()
                        //             : tabIndex == 3 &&
                        //                     commercialVerificationListCount() == 0
                        //                 ? buildNoListingFoundView()
                        //                 : ListView.separated(
                        //                     shrinkWrap: true,
                        //                     physics: NeverScrollableScrollPhysics(),
                        //                     itemCount: tabIndex == 1
                        //                         ? homeVerificationListCount()
                        //                         : tabIndex == 2
                        //                             ? commercialVerificationListCount()
                        //                             : pgVerificationListCount(),
                        //                     itemBuilder: (context, index) {
                        //                       int value = tabIndex == 1
                        //                           ? homeVerificationListCount()
                        //                           : tabIndex == 2
                        //                               ? commercialVerificationListCount()
                        //                               : pgVerificationListCount();
                        //                       print("ghetting value==>${value}");
                        //                       return VerifyContainer(
                        //                         isResubmit: tabIndex == 1
                        //                             ? getHomeVerificationItem(index)
                        //                                     .verification!
                        //                                     .rejectReason
                        //                                     .isNotEmpty
                        //                                 ? true
                        //                                 : false
                        //                             : tabIndex == 2
                        //                                 ? getCommercialVerificationItem(
                        //                                             index)
                        //                                         .verification!
                        //                                         .rejectReason
                        //                                         .isNotEmpty
                        //                                     ? true
                        //                                     : false
                        //                                 : getPgVerificationItem(
                        //                                             index)
                        //                                         .verification!
                        //                                         .rejectReason
                        //                                         .isNotEmpty
                        //                                     ? true
                        //                                     : false,
                        //                         tenant: true,
                        //                         verification: tabIndex == 1
                        //                             ? getHomeVerificationItem(index)
                        //                             : tabIndex == 2
                        //                                 ? getCommercialVerificationItem(
                        //                                     index)
                        //                                 : getPgVerificationItem(
                        //                                     index),
                        //                         title: '',
                        //                         reSubmitInfo: tabIndex == 1
                        //                             ? getHomeVerificationItem(index)
                        //                                     .verification!
                        //                                     .resubmitInfoList
                        //                                     .isNotEmpty
                        //                                 ? getHomeVerificationItem(
                        //                                         index)
                        //                                     .verification!
                        //                                     .resubmitInfoList
                        //                                 : []
                        //                             : tabIndex == 2
                        //                                 ? getCommercialVerificationItem(
                        //                                             index)
                        //                                         .verification!
                        //                                         .resubmitInfoList
                        //                                         .isNotEmpty
                        //                                     ? getCommercialVerificationItem(
                        //                                             index)
                        //                                         .verification!
                        //                                         .resubmitInfoList
                        //                                     : []
                        //                                 : getPgVerificationItem(
                        //                                             index)
                        //                                         .verification!
                        //                                         .resubmitInfoList
                        //                                         .isNotEmpty
                        //                                     ? getPgVerificationItem(
                        //                                             index)
                        //                                         .verification!
                        //                                         .resubmitInfoList
                        //                                     : [],
                        //                         // currentIdex: tabIndex == 1
                        //                         //     ? homeFilterIndex
                        //                         //     : commercialFilterIndex,
                        //                         onTap: () {
                        //                           Navigator.push(
                        //                             context,
                        //                             MaterialPageRoute(
                        //                               builder: (context) =>
                        //                                   PropertyDetails(
                        //                                 propertyId: tabIndex == 1
                        //                                     ? getHomeVerificationItem(
                        //                                             index)
                        //                                         .verification!
                        //                                         .propertyId!
                        //                                     : tabIndex == 2
                        //                                         ? getCommercialVerificationItem(
                        //                                                 index)
                        //                                             .verification!
                        //                                             .propertyId!
                        //                                         : getPgVerificationItem(
                        //                                                 index)
                        //                                             .verification!
                        //                                             .propertyId!,
                        //                                 userType: 1,
                        //                               ),
                        //                             ),
                        //                           );
                        //                         },
                        //                         onEnroll: () {
                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (context) =>
                        //         PropertyDetails(
                        //       next: true,
                        //       propertyId: tabIndex == 1
                        //           ? getHomeVerificationItem(
                        //                   index)
                        //               .verification!
                        //               .propertyId!
                        //           : tabIndex == 2
                        //               ? getCommercialVerificationItem(
                        //                       index)
                        //                   .verification!
                        //                   .propertyId!
                        //               : getPgVerificationItem(
                        //                       index)
                        //                   .verification!
                        //                   .propertyId!,
                        //       userType: 1,
                        //     ),
                        //   ),
                        // );
                        //                         },
                        //                         onResendVerification: () {
                        //                           resendVerification(tabIndex == 1
                        //                               ? getHomeVerificationItem(
                        //                                       index)
                        //                                   .verificationId!
                        //                               : tabIndex == 2
                        //                                   ? getCommercialVerificationItem(
                        //                                           index)
                        //                                       .verificationId!
                        //                                   : getPgVerificationItem(
                        //                                           index)
                        //                                       .verificationId!);
                        //                         },
                        //                         onViewRejectionMessage: () {
                        //                           _showMessage(
                        //                               tabIndex == 1
                        //                                   ? getHomeVerificationItem(
                        //                                                       index)
                        //                                                   .verification!
                        //                                                   .status! ==
                        //                                               2 ||
                        //                                           getHomeVerificationItem(
                        //                                                       index)
                        //                                                   .verification!
                        //                                                   .status! ==
                        //                                               0
                        //                                       ? "Detail query"
                        //                                       : "Rejected reason"
                        //                                   : tabIndex == 2
                        //                                       ? getCommercialVerificationItem(
                        //                                                           index)
                        //                                                       .verification!
                        //                                                       .status! ==
                        //                                                   2 ||
                        //                                               getHomeVerificationItem(
                        //                                                           index)
                        //                                                       .verification!
                        //                                                       .status! ==
                        //                                                   0
                        //                                           ? "Detail query"
                        //                                           : "Rejected reason"
                        //                                       : getPgVerificationItem(
                        //                                                           index)
                        //                                                       .verification!
                        //                                                       .status! ==
                        //                                                   2 ||
                        //                                               getPgVerificationItem(
                        //                                                           index)
                        //                                                       .verification!
                        //                                                       .status! ==
                        //                                                   0
                        //                                           ? "Detail query"
                        //                                           : "Rejected reason",
                        //                               tabIndex == 1
                        //                                   ? getHomeVerificationItem(
                        //                                           index)
                        //                                       .verification!
                        //                                       .rejectReason!
                        //                                   : tabIndex == 2
                        //                                       ? getCommercialVerificationItem(
                        //                                               index)
                        //                                           .verification!
                        //                                           .rejectReason
                        //                                       : getPgVerificationItem(
                        //                                               index)
                        //                                           .verification!
                        //                                           .rejectReason);
                        //                         },
                        //                         onResubmitVerifiaction: () {
                        //                           _verifyBottomModal(
                        //                               context,
                        //                               tabIndex == 1
                        //                                   ? getHomeVerificationItem(
                        //                                           index)
                        //                                       .verification!
                        //                                       .propertyId!
                        //                                   : tabIndex == 2
                        //                                       ? getCommercialVerificationItem(
                        //                                               index)
                        //                                           .verification!
                        //                                           .propertyId!
                        //                                       : getPgVerificationItem(
                        //                                               index)
                        //                                           .verification!
                        //                                           .propertyId!,
                        //                               tabIndex == 1
                        //                                   ? getHomeVerificationItem(
                        //                                           index)
                        //                                       .verification!
                        //                                       .property!
                        //                                       .category!
                        //                                   : tabIndex == 2
                        //                                       ? getCommercialVerificationItem(
                        //                                               index)
                        //                                           .verification!
                        //                                           .property!
                        //                                           .category!
                        //                                       : getPgVerificationItem(
                        //                                               index)
                        //                                           .verification!
                        //                                           .property!
                        //                                           .category!,
                        //                               tabIndex == 1
                        //                                   ? getHomeVerificationItem(
                        //                                           index)
                        //                                       .verificationId!
                        //                                   : tabIndex == 2
                        //                                       ? getCommercialVerificationItem(
                        //                                               index)
                        //                                           .verificationId!
                        //                                       : getPgVerificationItem(
                        //                                               index)
                        //                                           .verificationId!);
                        //                         },
                        //                       );
                        //                     },
                        //                     separatorBuilder:
                        //                         (BuildContext context, int index) {
                        //                       return SizedBox(
                        //                         height: 10,
                        //                       );
                        //                     },
                        //                   ),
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

  void _verifyBottomModal(
    BuildContext context,
    int propertyId,
    String propertyCategory,
    int verificationId,
    int resubmitCount,
    int currentIndex,
  ) {
    print('verify===>$propertyId');
    // showModalBottomSheet(
    //   // useRootNavigator: true,
    //   context: context,
    //   isScrollControlled: true,
    //   shape: const RoundedRectangleBorder(
    //     borderRadius: BorderRadius.vertical(
    //         top: Radius.circular(0.0)), // Set border radius
    //   ),
    //   builder: (BuildContext context) {
    //     return VerifyBottom(
    //       propertyId: propertyId,
    //       propertyCatyegory: propertyCategory,
    //       verificationId: verificationId,
    //     );
    //   },
    // );

    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(0.0)),
      ),
      builder: (BuildContext context) {
        return VerifyPersonalModal(
          isResubmit: true,
          propertyId: propertyId,
          propertyCatyegory: propertyCategory,
          verificationId: verificationId ?? null,
          resubmitCount: resubmitCount,
          onResubmitCalculation: () {
            getVerificationLists(2, currentIndex);
          },
        );
      },
    );
  }

  // _showMessage(String rejectMsg) {
  //   showDialog(
  //     context: context,
  //     builder: (context) {
  //       return AlertDialog(
  //         surfaceTintColor: Colors.white,
  //         backgroundColor: Colors.white,
  //         title: Center(child: Text("${rejectMsg}")),
  //         actions: <Widget>[
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(context).pop();
  //               // completer.complete(controller.text);
  //             },
  //             child: Text('Ok'),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }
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
                child: Text(
                  "$title",
                  style: AppTextStyles.heading16,
                ),
              ),
              // IconButton(
              //   icon: Icon(Icons.close),
              //   onPressed: () {
              //     //  if(controller.text.isEmpty){
              //     //   SnackBarUtils.showErrorSnackBar(context, "Please fill the reason");
              //     // } else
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
              child: Text(
                "$msg",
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
  }

  Future<void> resendVerification(int verificationId) async {
    setState(() {
      isLoading = true;
    });
    await WebService.resendVerification(verificationId, context).then((value) {
      setState(() {
        isLoading = false;
      });
      print("rrrrrrrrrrrrrrrr value $value");
      if (value == 200) {
        SnackBarUtils.showSuccessSnackBar(
            context, 'Verification re-requested successfully');
        _verificationFuture = getVerificationLists(homeFilterIndex, tabIndex);
      } else {
        SnackBarUtils.showErrorSnackBar(context, 'Something went wrong');
      }

      // Navigator.pushReplacement(
      //     context,
      //     MaterialPageRoute(
      //         builder: (context) => VerificationTenantListScreen(
      //               isBottomMenu: widget.isBottomMenu,
      //             )));
    });
  }

//   Future<List> getVerificationList(int tabIndex) async {
//   var value = await WebService.getVerificationList();

//   switch (tabIndex) {
//     case 1:
//       homeVerificationList = value.home!;
//       return homeVerificationList;
//     case 2:
//       commercialVerificationList = value.commercial!;
//       return commercialVerificationList;
//     default:
//       pgVerificationList = value.pg!;
//       return pgVerificationList;
//   }
// }

  Future<Verificationlist> getVerificationLists(
      int navigatevalue, int tabvalue) async {
    // setState(() {
    //   tabIndex = tabvalue;
    //   homeFilterIndex = navigatevalue;
    //   commercialFilterIndex = navigatevalue;
    //   pgFilterIndex = navigatevalue;
    // });

    // return await WebService.getVerificationList();

    var result = await getEnrollmentListWithRetry();

    // Update state once the result is available
    setState(() {
      tabIndex = tabvalue;
      homeFilterIndex = navigatevalue;
      commercialFilterIndex = navigatevalue;
      pgFilterIndex = navigatevalue;
    });
    return result;
  }

  Future<Verificationlist> getEnrollmentListWithRetry(
      {int retryCount = 3,
      Duration retryDelay = const Duration(seconds: 2)}) async {
    for (int attempt = 0; attempt < retryCount; attempt++) {
      try {
        return await WebService.getVerificationList();
      } catch (e) {
        if (attempt == retryCount - 1) {
          throw Exception("Max retry attempts reached");
        }
        await Future.delayed(retryDelay);
      }
    }
    throw Exception("Failed after retrying");
  }

  List<Pending> getFilteredVerificationList(
      Commercial verificationList, int filterIndex) {
    switch (filterIndex) {
      case 0: // Pending
        return verificationList.pending;
      case 1: // Accepted
        return verificationList.accepted;
      case 2: // Rejected
        return verificationList.rejected;
      case 3: // No-Action
        return verificationList.noaction;
      case 4: // All
        return verificationList.all;
      default:
        return [];
    }
  }

  // Function to fetch verification list data for both home and commercial
  // Future<void> getVerificationLists(int navigatevalue, int tabvalue) async {

  //   setState(() {
  //     isLoading = true;
  //   });

  //   await WebService.getVerificationList().then((value) {
  //     print("getting value from api==>${value.pg!.pending.length}");
  //     // if (!mounted) return;
  //     setState(() {
  // tabIndex = tabvalue;
  // homeFilterIndex = navigatevalue;
  // commercialFilterIndex = navigatevalue;
  // pgFilterIndex = navigatevalue;

  //       homeVerificationList = value.home!;
  //       commercialVerificationList = value.commercial!;
  //       pgVerificationList = value.pg!;
  //       isLoading = false;
  //     });
  //   });

  //   setState(() {}); // Refresh UI after fetching data
  // }

  int homeVerificationListCount() {
    switch (homeFilterIndex) {
      case 0:
        return homeVerificationList!.pending.length; // Pending
      case 1:
        return homeVerificationList!.accepted.length; // Accepted
      case 2:
        return homeVerificationList!.rejected.length; // Rejected
      case 3:
        return homeVerificationList!.noaction.length; // No-Action
      case 4:
        return homeVerificationList!.all.length;
      default:
        return homeVerificationList!.all.length; // Default to 4
    }
  }

  int pgVerificationListCount() {
    switch (pgFilterIndex) {
      case 0:
        return pgVerificationList!.pending.length; // Pending
      case 1:
        return pgVerificationList!.accepted.length; // Accepted
      case 2:
        return pgVerificationList!.rejected.length; // Rejected
      case 3:
        return pgVerificationList!.noaction.length; // No-Action
      case 4:
        return pgVerificationList!.all.length;
      default:
        return pgVerificationList!.all.length; // Default to 4
    }
  }

  // Function to get the count of commercial verification list items based on the current filter option
  int commercialVerificationListCount() {
    switch (commercialFilterIndex) {
      case 0:
        return commercialVerificationList!.pending.length; // Pending
      case 1:
        return commercialVerificationList!.accepted.length; // Accepted
      case 2:
        return commercialVerificationList!.rejected.length; // Rejected
      case 3:
        return commercialVerificationList!.noaction.length; // No-Action
      case 4:
        return commercialVerificationList!.all.length;
      default:
        return commercialVerificationList!.all.length; // Default to 4
    }
  }

  // Function to get home verification item based on the index and current filter option
  List<Pending> getHomeVerificationItem(int index) {
    switch (homeFilterIndex) {
      case 0:
        return homeVerificationList!.pending; // Pending
      case 1:
        return homeVerificationList!.accepted; // Accepted
      case 2:
        return homeVerificationList!.rejected; // Rejected
      case 3:
        return homeVerificationList!.noaction; // No-Action
      case 4:
        return homeVerificationList!.all;
      default:
        return homeVerificationList!.all; // Default to 4
    }
  }

  Pending getPgVerificationItem(int index) {
    switch (pgFilterIndex) {
      case 0:
        return pgVerificationList!.pending[index]; // Pending
      case 1:
        return pgVerificationList!.accepted[index]; // Accepted
      case 2:
        return pgVerificationList!.rejected[index]; // Rejected
      case 3:
        return pgVerificationList!.noaction[index]; // No-Action
      case 4:
        return pgVerificationList!.all[index];
      default:
        return pgVerificationList!.all[index]; // Default to 4
    }
  }

  // Function to get commercial verification item based on the index and current filter option
  Pending getCommercialVerificationItem(int index) {
    switch (commercialFilterIndex) {
      case 0:
        return commercialVerificationList!.pending[index]; // Pending
      case 1:
        return commercialVerificationList!.accepted[index]; // Accepted
      case 2:
        return commercialVerificationList!.rejected[index]; // Rejected
      case 3:
        return commercialVerificationList!.noaction[index]; // No-Action
      case 4:
        return commercialVerificationList!.all[index];
      default:
        return commercialVerificationList!.all[index]; // Default to 4
    }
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

  void onFiltersApplied() {
    setState(() {
      // If "All" is selected, show everything
      if (selectedStatuses.last) {
        selectedIndex = 4;
        homeFilterIndex = 4;
        commercialFilterIndex = 4;
        pgFilterIndex = 4;
      } else {
        List<int> selectedIndices = [];

        for (int i = 0; i < options.length - 1; i++) {
          if (selectedStatuses[i]) {
            selectedIndices.add(i);
          }
        }

        if (selectedIndices.isNotEmpty) {
          selectedIndex = selectedIndices.first;
          homeFilterIndex = selectedIndices.first;
          commercialFilterIndex = selectedIndices.first;
          pgFilterIndex = selectedIndices.first;
        } else {
          selectedIndex = -1;
          homeFilterIndex = -1;
          commercialFilterIndex = -1;
          pgFilterIndex = -1;
        }
      }
    });

    Navigator.pop(context);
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
          title: Text(title,style: GoogleFonts.nunito(color: Colors.black,fontSize: 20,fontWeight: FontWeight.w400),),
          content: SizedBox(height: 3),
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
                        //color: AppColors.primary_color,
                        border: Border.all(color: AppColors.secondary_color,width: 1.5),
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(
                        'QR Code',
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500, color: AppColors.secondary_color,fontSize: 16),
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
                    //color: AppColors.secondary_color,
                    border: Border.all(color: AppColors.secondary_color,width: 1.5),
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'Form',
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500, color: AppColors.secondary_color,fontSize: 16),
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

    static String convertDateString(String inputDate) {
    DateFormat inputFormat = DateFormat('dd | MM | yyyy');
    DateFormat outputFormat = DateFormat('yyyy-MM-dd');

    DateTime dateTime = inputFormat.parse(inputDate);

    String outputDate = outputFormat.format(dateTime);

    return outputDate;
  }

  Future<void> onscan(String value, BuildContext scanContext) async {

    print("Values getting from scanner: $value");

    // Ensure URL parsing works correctly
    try {
      final uri = Uri.parse(value);
      final segments = uri.pathSegments;

      if (segments.length >= 6) {
        final verificationId = segments[3].split('-')[1];
        final acceptanceCode = segments[4].split('-')[1];
        final userId = segments[5].split('-')[1];

        print("verificationId===>: $verificationId");
        print("acceptanceCode====>: $acceptanceCode");
        print("userId>>>>>: $userId");
        SharedPreferences prefs = await SharedPreferences.getInstance();

        await prefs.remove("acceptance_code");
        await prefs.setString('acceptance_code', acceptanceCode);

        // Close the scanner screen
        Navigator.pop(context);

        // Show the bottom modal sheet with the enrollment form
        await showModalBottomSheet(
            isDismissible: true,
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (BuildContext context) {
              return EnrollmentForm(
                startDateController: _startDate,
                endDateController: _endDate,
                planTypeController: _planType,
                dateFormatter: _dateFormatter,
                dateValidator: birthDateValidator,
                onCheckboxChanged: _handleCheckboxChanged,
                onSubmit: () {
                  if (_startDate.text == "") {
                    SnackBarUtils.showErrorSnackBar(
                        context, "Please select the start date");
                  } else if (_endDate.text == "") {
                    SnackBarUtils.showErrorSnackBar(
                        context, "Please select the end date");
                  } else if ( verificationItemList!.verification!.property!.category == "PG" &&
                      _selectedRoomCategoryType.text.isEmpty) {
                    SnackBarUtils.showErrorSnackBar(
                        context, "Please select the Room type");
                  } else {
                    print("getting values===>${_startDate.text}");
                    print("getting values===>${_endDate.text}");
                    postEnrollment(
                        context,
                        _startDate.text,
                        _endDate.text,
                        int.parse("${verificationId}"),
                        true,
                        acceptanceCode,
                       verificationItemList!.verification!.property!.category!,
                        _selectedRoomCategoryType.text);
                  }
                },
                isChecked: _isChecked,
                verificationId: verificationItemList!.verification!.id,
                profileImage: '',
                profileName: '',
                wowId: '',
                ratings: 0.0,
                userRated: '',
                roomCategory: verificationItemList!.verification!.roomcategory!,
                selectedRoomCategory: _selectedRoomCategoryType,
                propertyCategory: verificationItemList!.verification!.property!.category,
                resubmitCount: 0,
              );
            });
      } else {
        print("Error: Unexpected URI structure.");
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Unexpected URI structure.')));
      }
    } catch (e) {
      print("Error parsing URI: $e");
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error parsing the QR code.')));
    }
  }


  void postEnrollment(
      BuildContext context,
      String startDate,
      endDate,
      int verificationId,
      bool isQR,
      String acceptanceCode,
      String propertryCategory,
      String selectedRoomCategory) async {
    print("valuesssgetting===>${propertryCategory}");
    SharedPreferences prefs = await SharedPreferences.getInstance();

    try {
      final value = await WebService.addEnrollment(
          context,
          convertDateString(startDate),
          convertDateString(endDate),
          verificationId,
          acceptanceCode,
          isQR,
          propertryCategory,
          "",
          selectedRoomCategory);
      if (value is TenantEnrollResponse) {
        await prefs
            .setStringList("EnrollmentStartandEnddate", [startDate, endDate]);
        showModalBottomSheet(
          isDismissible: false,
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) {
            return NewEnrollmentPreview(
              onRefrence: () {},
              qrFlow: isQR,
              previewDetails: value,
              userType: 1,
              isHome: verificationItemList!.verification!.property!.category == "Home" ? true : false,
              tenantProfile: "",
              category: propertryCategory,
              selectedRoomCatyegory: selectedRoomCategory,
            );
          },
        );
      } else if (value == 202) {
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
                    style: AppTextStyles.heading14BlackMedium,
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
                              //Navigator.pop(context);
                              print("getting1234567890");
                              bool? isAddressUpdated = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      Profile(role: "Tenant", tabValue: 2),
                                ),
                              );
                              if (isAddressUpdated!) {
                                postEnrollment(
                                    context,
                                    startDate,
                                    endDate,
                                    verificationId,
                                    isQR,
                                    acceptanceCode,
                                    propertryCategory,
                                    selectedRoomCategory);
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  borderRadius: BorderRadius.circular(12)),
                              child: Center(
                                child: Text(
                                  'Change Address',
                                  style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 20.px,
                                      color: Colors.white),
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
                              Navigator.pop(context);
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  borderRadius: BorderRadius.circular(12)),
                              child: Center(
                                child: Text(
                                  'Cancel',
                                 style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 20.px,
                                      color: Colors.white),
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
      } else {
        print("unexpectedError");
      }
    } catch (e) {
      print(e);
    }
  }
}
