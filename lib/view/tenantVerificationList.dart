import 'dart:convert';

import 'package:ai_barcode_scanner/ai_barcode_scanner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/addEnrollResponseModal.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart' show Enrolling;
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/dialogUtils.dart';
import 'package:who_we/utils/enrollmentForm.dart';
import 'package:who_we/utils/newVerifyContainer.dart';
import 'package:who_we/utils/responsiveUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/new_enrollment_preview.dart';
import 'package:who_we/view/pg/pg_details_view_screen.dart';
import 'package:who_we/view/pg/state_management/pg_detail_state.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:who_we/view/profile.dart';
import 'package:who_we/view/propertydetails.dart';
import 'package:who_we/view/verification/verifyPreview.dart';
import 'package:who_we/widgets/customLoader.dart';
import '../modal/savedVerificationDetailsModal.dart';
import '../modal/verification_autoFillList_model.dart';
import '../utils/buttonUtils.dart';
import 'newDashBoard.dart';
import 'verification/verifyPersonalModal.dart';

class VerificationTenantListScreen extends ConsumerStatefulWidget {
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
  ConsumerState<VerificationTenantListScreen> createState() =>
      _VerificationTenantListScreenState();
}

class _VerificationTenantListScreenState
    extends ConsumerState<VerificationTenantListScreen>
    with TickerProviderStateMixin {
  //int commercialtabIndex = 0; // Current index for the Commercial tab

  Commercial? homeVerificationList;
  bool _isChecked = false;

  int tabIndex = 3; // Current index for the Home tab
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
  bool isLoading1 = false;
  bool _isLoading = true;

  ViewProfileResponse? viewprofile;
  VerificationlistS? savedverification;
  SavedVerificationData? savedVerificationData;

  bool isLogggedin = false;
  Future<Verificationlist>? _verificationFuture;
  Map<String, dynamic> verificationCount = {};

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
    return null;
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
    tabIndex = widget.tabIndex;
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

  Future<void> getViewProfileData(int verificationId) async {
    setState(() {
      isLoading1 = true;
    });
    await WebService.viewProfile(context).then((value) {
      setState(() {
        viewprofile = value;
      });
    });
    await getSavedVerificationList();
    if (verificationId != 0) {
      await gettenantVerificationList(verificationId);
    }
    setState(() {
      isLoading1 = false;
    });
  }

  Future<void> gettenantVerificationList(int verificationId) async {
    try {
      await WebService.getSavedVerificationDetail(context, verificationId)
          .then((value) {
        setState(() {
          savedverification = value;
        });
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> getSavedVerificationList() async {
    try {
      await WebService.getSavedVerificationDetails(context).then((value) {
        setState(() {
          savedVerificationData = value.data!;
        });
      });
    } catch (e) {
      print(e);
    }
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
    planName = prefs.getString("planName") ?? "";
    if (!isLogggedin) {
      Get.to(
        LoginSignup(onBackPressed: () {
          Get.off(
            const NewDashBoard(
              isRegistered: false,
              isTenant: false,
              isOwner: false,
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: const Duration(milliseconds: 500),
          );
        }),
        transition:
            Transition.rightToLeft, // Choose from various transition options
        duration: const Duration(milliseconds: 500),
      );
    } else {
      setState(() {
        _getProfileData();
        _verificationFuture = getVerificationLists(homeFilterIndex, tabIndex);
        _isLoading = false;
      });
    }
  }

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
      body: _isLoading
          ? const CustomLoader()
          : Stack(
              children: [
                SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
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
                        const SizedBox(height: 10),
                        const SizedBox(height: 10),
                        FutureBuilder<Verificationlist>(
                            future: _verificationFuture,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 120),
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
                                return const Center(
                                    child: Text('No data found.'));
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

                              return ListView.separated(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  final verificationItem = currentList[index];
                                  verificationItemList = verificationItem;

                                  return VerifyContainer(
                                    onCallUser: () async {
                                      final mobile = await ref
                                          .read(pgDetailProvider.notifier)
                                          .getMobileNo(verificationItem
                                              .verification!.propertyId!);
                                      if (mobile != null) {
                                        _makePhoneCall(
                                            mobile.user?.mobileNo ?? '');
                                      }
                                    },
                                    onViewPropertyInfo: () {
                                      Get.to(
                                        PgDetailsViewScreen(
                                          propertyId: verificationItem
                                              .verification!.propertyId!,
                                          userType: 1,
                                          isLoggedIn: isLogggedin,
                                          verificationId: verificationItem.verification?.id,
                                        ),
                                        transition: Transition.rightToLeft,
                                        // Choose from various transition options
                                        duration:
                                            const Duration(milliseconds: 500),
                                      );
                                    },
                                    title: "",
                                    verification: verificationItem,
                                    tenant: true,
                                    reSubmitInfo: verificationItem
                                        .verification!.resubmitInfoList,
                                    onTap: () => Get.to(
                                      PgDetailsViewScreen(
                                        propertyId: verificationItem
                                            .verification!.propertyId!,
                                        userType: 1,
                                        isLoggedIn: isLogggedin,
                                        verificationId: verificationItem.verification?.id,
                                      ),
                                      transition: Transition.rightToLeft,
                                      // Choose from various transition options
                                      duration:
                                          const Duration(milliseconds: 500),
                                    ),
                                    onResendVerification: () =>
                                        resendVerification(
                                            verificationItem.verificationId!),
                                    onViewRejectionMessage: () => _showMessage(
                                        verificationItem.verification!.status ==
                                                    2 ||
                                                verificationItem
                                                        .verification!.status ==
                                                    0
                                            ? "Detail query"
                                            : "Rejected reason",
                                        verificationItem
                                            .verification!.rejectReason),
                                    onResubmitVerifiaction: () async {
                                      final value = await ref
                                          .read(pgDetailProvider.notifier)
                                          .getMobileNo(verificationItem
                                              .verification!.propertyId!);
                                      _verifyBottomModal(
                                          context,
                                          verificationItem
                                              .verification!.propertyId!,
                                          verificationItem.verification!
                                              .property!.category!,
                                          verificationItem.verificationId!,
                                          verificationItem.verification!
                                                  .resubmitcount ??
                                              0,
                                          tabIndex,
                                          value?.roomCategory ?? []);
                                    },
                                    onDelete: () {
                                      modals.showDeleteConfirmationDialog(
                                        context: context,
                                        title: 'Confirm Delete',
                                        content:
                                            'Are you sure you want to delete this tenancy request?',
                                        onDelete: () {
                                          deleteVerification(
                                              verificationItem.verificationId!,
                                              tabIndex,
                                              homeFilterIndex);
                                        },
                                      );
                                    },
                                    resubmitCount: verificationItem
                                            .verification!.resubmitcount ??
                                        0,
                                  );
                                },
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 10),
                                itemCount: currentList.length,
                              );
                            })
                      ],
                    ),
                  ),
                ),
                if (isLoading1)
                  const Opacity(
                    opacity: 0.4,
                    child: ModalBarrier(
                      dismissible: false,
                      color: Colors.black,
                    ),
                  ),
                if (isLoading1)
                  const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.app_primary_color,
                    ),
                  ),
              ],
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

  Future<void> _verifyBottomModal(
    BuildContext context,
    int propertyId,
    String propertyCategory,
    int verificationId,
    int resubmitCount,
    int currentIndex,
    List<String> roomCategory,
  ) async {
    await getViewProfileData(verificationId);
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
                child: Text(
                  "$title",
                  style: AppTextStyles.heading16,
                ),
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
                secondaryColor: true,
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
          title: Text(
            title,
            style: GoogleFonts.nunito(
                color: Colors.black, fontSize: 20, fontWeight: FontWeight.w400),
          ),
          content: const SizedBox(height: 3),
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
                        border: Border.all(
                            color: AppColors.secondary_color, width: 1.5),
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(
                        'QR Code',
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondary_color,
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
                        //color: AppColors.secondary_color,
                        border: Border.all(
                            color: AppColors.secondary_color, width: 1.5),
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(
                        'Form',
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondary_color,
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
                  } else if (verificationItemList!
                              .verification!.property!.category ==
                          "PG" &&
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
                propertyCategory:
                    verificationItemList!.verification!.property!.category,
                resubmitCount: 0,
              );
            });
      } else {
        print("Error: Unexpected URI structure.");
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Unexpected URI structure.')));
      }
    } catch (e) {
      print("Error parsing URI: $e");
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error parsing the QR code.')));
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
              isHome: verificationItemList!.verification!.property!.category ==
                      "Home"
                  ? true
                  : false,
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
              padding: const EdgeInsets.symmetric(
                vertical: 20,
                horizontal: 20,
              ),
              width: double.infinity,
              height: 240,
              decoration: const BoxDecoration(
                color: Colors.white,
              ),
              child: Column(
                children: [
                  Text(
                    "This address is already linked to an existing 'home' property. Please enter a different address to continue this enrollment.",
                    style: AppTextStyles.heading14BlackMedium,
                  ),
                  const SizedBox(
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
                        const SizedBox(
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
