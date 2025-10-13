import 'dart:async';
import 'dart:convert';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/modal/propertyDetailModal.dart';
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/custom_dialog_box.dart';
import 'package:who_we/utils/dialogUtils.dart';
import 'package:who_we/utils/newVerifyContainer.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/new_verify_formpreview.dart';
import 'package:who_we/view/pg/pg_details_view_screen.dart';
import 'package:who_we/view/verification/state_management/owner_enquiries_state.dart';
import 'package:who_we/widgets/customLoader.dart';
import 'package:who_we/utils/no_leading_space_formatter.dart';

class OwnerEnquiriesList extends ConsumerStatefulWidget {
  final bool isBottomMenu;
  final Function? onBack;

  const OwnerEnquiriesList({
    super.key,
    required this.isBottomMenu,
    this.onBack,
  });

  @override
  ConsumerState<OwnerEnquiriesList> createState() => _OwnerEnquiriesListState();
}

class _OwnerEnquiriesListState extends ConsumerState<OwnerEnquiriesList>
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
  String selectedValue = "All";

  final List<String> items = [
    "All",
    "Processing",
    "Query",
    "Accepted",
    "Rejected",
  ];

  @override
  void initState() {
    super.initState();
    selectedStatuses = List.filled(options.length, true);
    tabIndex = 3;
    homeFilterIndex = 4;
    commercialFilterIndex = 4;
    pgFilterIndex = 4;
    _startDate = TextEditingController();
    _endDate = TextEditingController();
    _planType = TextEditingController();

    getVerificationLists(homeFilterIndex, tabIndex);
    loadLimits();
  }

  @override
  void dispose() {
    _startDate.dispose();
    _endDate.dispose();
    _planType.dispose();

    super.dispose();
  }

  _getProfileData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await WebService.viewProfile(context).then((value) async {
      if (mounted)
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
          prefs.setInt("subcription_id",
              value.data!.userdetails!.subscriptionPlanId ?? 0);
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

  Future<void> getVerificationLists(int navigatevalue, int tabvalue) async {
    Future.microtask(
      () => ref.read(ownerEnquiriesProvider.notifier).fetchVerificationList(),
    );
    if (mounted)
      setState(() {
        tabIndex = tabvalue;
        homeFilterIndex = navigatevalue;
        commercialFilterIndex = navigatevalue;
        pgFilterIndex = navigatevalue;
      });
    await _getProfileData();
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
        userDetails = null;
      }
    }

    setState(() {});
  }

  Future<int?> getUserRole() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_role');
  }

  @override
  Widget build(BuildContext context) {
    final ownerEnquiriesState = ref.watch(ownerEnquiriesProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'My Enquiries',
          style: TextStyle(fontSize: 20),
        ),
        automaticallyImplyLeading: false,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: () {
              if (widget.onBack != null) {
                widget.onBack!();
              } else {
                Navigator.pop(context);
              }
            }),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 3),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.app_primary_color),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton2<String>(
                  value: selectedValue,
                  isExpanded: false,
                  buttonStyleData: const ButtonStyleData(
                    height: 20,
                    width: 100,
                    padding: EdgeInsets.symmetric(horizontal: 8),
                  ),
                  dropdownStyleData: DropdownStyleData(
                    maxHeight: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white,
                    ),
                  ),
                  menuItemStyleData: const MenuItemStyleData(
                    height: 30,
                  ),
                  style: const TextStyle(fontSize: 14, color: Colors.black),
                  iconStyleData: const IconStyleData(
                    icon: Icon(Icons.arrow_drop_down, size: 18),
                  ),
                  items: items.map((value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, style: const TextStyle(fontSize: 14)),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() => selectedValue = newValue!);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      body: ownerEnquiriesState.isLoading
          ? const CustomLoader()
          : SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: MediaQuery.sizeOf(context).height * 0.01,
                    ),
                    if (ownerEnquiriesState.verificationList == null)
                      buildNoListingFoundView()
                    else ...[
                      Builder(builder: (context) {
                        final pgVerificationList =
                            ownerEnquiriesState.verificationList!.pg;

                        List<Pending> currentList = [];

                        if (selectedValue == "All") {
                          currentList = pgVerificationList?.all ?? [];
                        } else if (selectedValue == "Processing") {
                          currentList = pgVerificationList?.pending ?? [];
                        } else if (selectedValue == "Query") {
                          currentList = pgVerificationList?.rejected ?? [];
                        } else if (selectedValue == "Accepted") {
                          currentList = pgVerificationList?.accepted ?? [];
                        } else if (selectedValue == "Rejected") {
                          currentList = pgVerificationList?.noaction ?? [];
                        }
                        // currentList.sort((a, b) => (b.verification!.createdAt ??
                        //         DateTime.now())
                        //     .compareTo(
                        //         a.verification!.createdAt ?? DateTime.now()));

                        if (currentList.isEmpty) {
                          return buildNoListingFoundView();
                        }

                        return ListView.separated(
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
                                  duration: const Duration(milliseconds: 500),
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
                                          subtitle: "",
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
                                              ref
                                                  .read(ownerEnquiriesProvider
                                                      .notifier)
                                                  .fetchVerificationList();
                                              SnackBarUtils.showSuccessSnackBar(
                                                  context,
                                                  'Enquiry Accepted Successfully');
                                            } else {
                                              ref
                                                  .read(ownerEnquiriesProvider
                                                      .notifier)
                                                  .fetchVerificationList();
                                            }
                                          },
                                          color: AppColors.app_primary_color,
                                          singleBtn: false);
                                    });
                              },
                              onReject: () async {
                                var status;
                                String? reason =
                                    await _showRejectionReasonDialog(
                                        context, 1);
                                if (reason != null && reason.isNotEmpty) {
                                  status = await onRejectVerification(
                                    verificationItem.verification!.id!,
                                    reason,
                                  );
                                  if (status == 200) {
                                    ref
                                        .read(ownerEnquiriesProvider.notifier)
                                        .fetchVerificationList();
                                    SnackBarUtils.showSuccessSnackBar(
                                        context, 'Query sent Successfully');
                                  } else {
                                    ref
                                        .read(ownerEnquiriesProvider.notifier)
                                        .fetchVerificationList();
                                  }
                                }
                              },
                              onRejectPermanently: () async {
                                var status;
                                String? reason =
                                    await _showRejectionReasonDialog(
                                        context, 2);
                                if (reason != null && reason.isNotEmpty) {
                                  status = await onRejectPermanentVerification(
                                    verificationItem.verification!.id!,
                                    context,
                                    reason,
                                    tabIndex,
                                  );
                                  if (status == 200) {
                                    ref
                                        .read(ownerEnquiriesProvider.notifier)
                                        .fetchVerificationList();
                                    SnackBarUtils.showSuccessSnackBar(context,
                                        'Enquiry Rejected Successfully');
                                  } else {
                                    ref
                                        .read(ownerEnquiriesProvider.notifier)
                                        .fetchVerificationList();
                                  }
                                }
                              },
                              onTap: () async {
                                final value = await onMarkedView(
                                    verificationItem.verification!.id!,
                                    verificationItem.verification!.propertyId,
                                    context);
                                if (value == 200) {
                                  showModalBottomSheet(
                                    isDismissible: false,
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) {
                                      return PreViewSheet(
                                        propertyDetail: propertyDetail,
                                        varification: verificationItem,
                                        onAccept: () async {
                                          showDialog(
                                              barrierDismissible: false,
                                              context: context,
                                              builder: (context) {
                                                return CustomDialogBox(
                                                    isRegister: false,
                                                    title1:
                                                        'Do you want to accept this request?',
                                                    title2: "",
                                                    subtitle: "",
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
                                                        ref
                                                            .read(
                                                                ownerEnquiriesProvider
                                                                    .notifier)
                                                            .fetchVerificationList();
                                                        SnackBarUtils
                                                            .showSuccessSnackBar(
                                                                context,
                                                                'Enquiry Accepted Successfully');
                                                      } else {
                                                        ref
                                                            .read(
                                                                ownerEnquiriesProvider
                                                                    .notifier)
                                                            .fetchVerificationList();
                                                      }
                                                    },
                                                    color: AppColors
                                                        .secondary_color,
                                                    singleBtn: false);
                                              });
                                        },
                                        onReject: () async {
                                          var status;
                                          String? reason =
                                              await _showRejectionReasonDialog(
                                                  context, 1);
                                          if (reason != null &&
                                              reason.isNotEmpty) {
                                            status = await onRejectVerification(
                                              verificationItem
                                                  .verification!.id!,
                                              reason,
                                            );
                                            if (status == 200) {
                                              ref
                                                  .read(ownerEnquiriesProvider
                                                      .notifier)
                                                  .fetchVerificationList();
                                              SnackBarUtils.showSuccessSnackBar(
                                                  context,
                                                  'Query sent Successfully');
                                            } else {
                                              ref
                                                  .read(ownerEnquiriesProvider
                                                      .notifier)
                                                  .fetchVerificationList();
                                            }
                                          }
                                        },
                                        tabIndex: tabIndex,
                                        getVerificationLists:
                                            getVerificationLists,
                                        onRefrence: () {},
                                      );
                                    },
                                  );
                                }
                              },
                              reSubmitInfo: verificationItem
                                  .verification!.resubmitInfoList,
                              onDelete: () {
                                modals.showDeleteConfirmationDialog(
                                  context: context,
                                  title: 'Confirm Delete',
                                  content:
                                      'Are you sure you want to delete this enquiry?',
                                  onDelete: () async {
                                    // Your delete logic here
                                    deleteVerification(
                                        verificationItem.verificationId!,
                                        tabIndex,
                                        homeFilterIndex);
                                  },
                                );
                              },
                              onViewRejectionMessage: () => _showMessage(
                                  verificationItem.verification!.status == 2 ||
                                          verificationItem
                                                  .verification!.status ==
                                              0
                                      ? "Detail query"
                                      : "Rejected reason",
                                  verificationItem.verification!.rejectReason),
                              resubmitCount: verificationItem
                                      .verification!.resubmitcount ??
                                  0,
                            );
                          },
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 10),
                          itemCount: currentList.length,
                        );
                      }),
                    ]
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
          getVerificationLists(filterIndex, tabValue);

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

  Future<int> onAcceptVerification(
      int verificationId, BuildContext context, int tabValue) async {
    try {
      int finalValue = await WebService.acceptVerification(verificationId);

      return finalValue;
    } catch (error) {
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

  Future<int> onRejectPermanentVerification(int verificationId,
      BuildContext scaffoldContext, String reasonValue, int tabValue) async {
    try {
      await WebService.rejectPermanentVerification(verificationId, reasonValue)
          .then((value) {
        if (value == 200) {
          return value;
        } else {
          return 0;
        }
      });
    } catch (e) {
      print("Error during navigation: $e");
      return 0;
    }
    return 200;
  }

  Future<int> onRejectVerification(
      int verificationId, String reasonValue) async {
    try {
      setState(() {
        isLoading = true;
      });

      int response =
          await WebService.rejectVerification(verificationId, reasonValue);

      setState(() {
        isLoading = false;
      });

      if (response == 200) {
        return response;
      } else {
        return 0;
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print("Error during API call: $e");
      return 0;
    }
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
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: dialogController,
                  textInputAction: TextInputAction.done,
                  maxLines: 3,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r"[a-zA-Z0-9\s@&_.,'!?():;\/\-+*=<>#%^$|\\[\]{}]"),
                    ),
                    NoLeadingSpaceFormatter()
                  ],
                  decoration: InputDecoration(
                      fillColor: Colors.white,
                      filled: true,
                      hintText: type != 1
                          ? "Enter your reason here..."
                          : "Describe your query",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(7),
                          borderSide: const BorderSide(
                              color: AppColors.app_primary_color)),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(7),
                          borderSide: const BorderSide(
                              color: AppColors.app_primary_color)),
                      disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(7),
                          borderSide: const BorderSide(
                              color: AppColors.app_primary_color)),
                      enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(7),
                          borderSide: const BorderSide(
                              color: AppColors.app_primary_color))),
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
                    SnackBarUtils.showErrorSnackBar(
                        context,
                        type == 1
                            ? "Please fill the query atleast 3 characters"
                            : "Please fill the reason atleast 3 characters");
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

  Widget buildNoListingFoundView() {
    return Center(
      child: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.15,
          ),
          Image.asset(
            'assets/no_enquiry.webp',
            height: 300,
          ),
          Text(
            "No Enquiries received yet.",
            style: GoogleFonts.nunito(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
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
                              ? ""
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
