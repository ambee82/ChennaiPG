// ignore_for_file: must_be_immutable

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart' as provider;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/myPropertyModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:http/http.dart' as http;
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/custom_dialog_box.dart';
import 'package:who_we/utils/newOgMyPropertyConatiner.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/accountsetup.dart';

import 'package:who_we/view/newAddProp/addPropHome.dart';
import 'package:who_we/view/pg/pg_details_view_screen.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:who_we/view/propertydetails.dart';
import 'package:collection/collection.dart';
import 'package:who_we/view/subscription/addon_screen.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';
import 'package:who_we/widgets/customLoader.dart';

class MyProperties extends ConsumerStatefulWidget {
  int tabs;
  final String email;
  final bool isBottomMenu;

  MyProperties(
      {super.key,
      required this.tabs,
      required this.email,
      required this.isBottomMenu});

  @override
  ConsumerState<MyProperties> createState() => _MyPropertiesState();
}

class _MyPropertiesState extends ConsumerState<MyProperties>
    with TickerProviderStateMixin {
  int currentindex = 1;

  TabController? verifyController;
  Widget? loadingWidget;
  List<Map<String, dynamic>> propertyTypes = [];
  List<Map<String, dynamic>> commercialpropertyTypes = [];
  int selectedIndex = 2;
  bool isLogggedin = false;
  Map<String, dynamic> pGRoomCount = {};
  int totalDepositCount = 0;
  int pgCount = 0;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.tabs;
    verifyController =
        TabController(length: 3, vsync: this, initialIndex: widget.tabs);
    getProperty();
    _getProfileData();
    getSource();
  }

  void getSource() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonString = await prefs.getString('propertyTypes');
    String? jsonCommercialPropertyType =
        await await prefs.getString('commercialpropertyTypes');
    String? pGRoomString = prefs.getString("pGRoomCount");
    if (jsonString != null && jsonCommercialPropertyType != null) {
      setState(() {
        isLogggedin = prefs.getBool('isLoggedIn') ?? false;
        propertyTypes = List<Map<String, dynamic>>.from(jsonDecode(jsonString));
        commercialpropertyTypes = List<Map<String, dynamic>>.from(
            jsonDecode(jsonCommercialPropertyType));
      });
    }

    if (pGRoomString != null) {
      setState(() {
        pGRoomCount = jsonDecode(pGRoomString);
      });
    }
  }

  List<int> activeLists = [];

  Future<void> getProperty() async {
    await Future.delayed(Duration.zero);
    ref.read(pgListProvider.notifier).loadMyProperties();
  }

  _getProfileData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await WebService.viewProfile(context).then((value) async {
      setState(() {
        pGRoomCount = {
          "pGRoomTotalCount": value.data!.limits!.roomCount!.totalAllowed,
          "pGRoomUsedCount": value.data!.limits!.roomCount!.used,
          "pGRoomRemainingCount": value.data!.limits!.roomCount!.remaining
        };
      });
      String jsonData = jsonEncode(value.data!.toJson());
      await prefs.setString('userdetails', jsonData);
    });
    await prefs.setString("pGRoomCount", jsonEncode(pGRoomCount));
  }

  @override
  void dispose() {
    verifyController!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pgListState = ref.watch(pgListProvider);
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Colors.white,
          title: const Text(
            'My Properties',
            style: TextStyle(fontSize: 20),
          ),
          automaticallyImplyLeading: false,
          leading: widget.isBottomMenu
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back_ios),
                  onPressed: () {
                    Navigator.pop(context);
                  })),
      body: pgListState.isPropertyLoading
          ? const CustomLoader()
          : pgListState.myProperties.isEmpty
              ? _buildEmptyPropertyState(
                  context,
                  "assets/decorationImage/mypropertyempty.jpg",
                  "No properties added yet.",
                  () {
                    widget.email != ""
                        ? Get.to(
                            AddPropHome(
                              draftStep: 1,
                              propertyCategory: 2,
                            ),
                            transition: Transition.rightToLeft,
                            duration: const Duration(milliseconds: 500),
                          )
                        : showAccountConfirmationDialog(
                            context: context,
                            title: 'Profile Setup Incomplete',
                            content: 'Please complete your profile to continue',
                            onAccountSetup: () async {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AccountSetUp(
                                    otpViewModal:
                                        provider.Provider.of<OtpViewModal>(
                                      context,
                                      listen: false,
                                    ),
                                    type: 0,
                                    isGoogleLogin: false,
                                    userData: const {},
                                  ),
                                ),
                              );
                            },
                          );
                  },
                )
              : Column(
                  children: [
                    Expanded(
                      child: pgListState.myProperties.isNotEmpty
                          ? _buildPGTab(pgListState.myProperties)
                          : _buildEmptyPropertyState(
                              context,
                              "assets/decorationImage/mypropertyempty.jpg",
                              "No PGs found for this property.",
                              () {
                                widget.email != ""
                                    ? Get.to(
                                        AddPropHome(
                                          draftStep: 1,
                                          propertyCategory: 2,
                                        ),
                                        transition: Transition.rightToLeft,
                                        duration:
                                            const Duration(milliseconds: 500),
                                      )
                                    : showAccountConfirmationDialog(
                                        context: context,
                                        title: 'Profile Setup Incomplete',
                                        content:
                                            'Please complete your profile to continue',
                                        onAccountSetup: () async {
                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  AccountSetUp(
                                                otpViewModal: provider.Provider
                                                    .of<OtpViewModal>(
                                                  context,
                                                  listen: false,
                                                ),
                                                type: 0,
                                                isGoogleLogin: false,
                                                userData: const {},
                                              ),
                                            ),
                                          );
                                        },
                                      );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }

  void SavedPrefrerredType(PayingGest payingGuest) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('prefferedgender', payingGuest.preferredGender!);
  }

  Widget _buildPGTab(
    List<PayingGest> pg,
  ) {
    List<PayingGest> groupedHomes = pg ?? [];
    // final groupedMap = groupBy(pg!, (PayingGest home) => home.status);
    // final sortedKeys = groupedMap.keys.toList()..sort();
    //
    // for (var status in sortedKeys) {
    //   groupedHomes.addAll(groupedMap[status]!);
    // }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      itemBuilder: (context, index) {
        final payingGuest = groupedHomes[index];

        return pg.length != 0
            ? InkWell(
                onTap: () {
                  Get.to(() => PgDetailsViewScreen(
                        propertyId: payingGuest.id!,
                        userType: 2,
                        isLoggedIn: isLogggedin,
                      ));
                },
                child: NewMyPropConatiner(
                  isPgPaymentCheck: payingGuest.isPGPaymentCheck,
                  totalPgCount: payingGuest.pgTotalCount,
                  pgCount: payingGuest.pgCount,
                  onViewPropertyInfo: () => Get.to(() => PgDetailsViewScreen(
                        propertyId: payingGuest.id!,
                        userType: 2,
                        isLoggedIn: isLogggedin,
                      )),
                  rentAmount: '',
                  isHome: selectedIndex == 0 ? true : false,
                  isEnrolled: payingGuest.isEnrolled!,
                  propertyId: payingGuest.id!,
                  propertycategory: payingGuest.category,
                  propertyImage: payingGuest.media.isNotEmpty
                      ? payingGuest.media[0].filePath!
                      : "",
                  propertyName: payingGuest.propertyName!,
                  area: payingGuest.location!.area ?? "",
                  city: payingGuest.location!.city ?? "",
                  sqft: payingGuest.pgRent.isEmpty
                      ? ""
                      : "₹${payingGuest.pgRent.first..split('-')[0]} /Month",
                  propertyStatus: payingGuest.status!,
                  propertyType: payingGuest.roomCategory.join(',').toString(),
                  draftstep: payingGuest.draftstep!,
                  onReasonView: () {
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
                                  "Rejected reason",
                                  style: GoogleFonts.nunito(
                                    color: Colors.black,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          content: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4.0),
                              color: Colors.grey.withOpacity(0.2),
                            ),
                            child: SingleChildScrollView(
                              child: Text(
                                "${payingGuest.reason}",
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
                  reSubmitInfo: payingGuest.resubmitInfoList,
                  onResubmit: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => AddPropHome(
                                  draftStep: 1,
                                  propertyCategory: 1,
                                  isresubmit: true,
                                  propertyId: payingGuest.id,
                                )));
                  },
                  onDeactivatePropert: () async {
                    showModalBottomSheet(
                        isDismissible: true,
                        enableDrag: false,
                        context: context,
                        backgroundColor: Colors.transparent,
                        builder: (context) {
                          return CustomDialogBox(
                            isRegister: false,
                            title1: 'Do you want to remove',
                            title2: 'this property from live listings?',
                            subtitle: 'subtitle',
                            btnName: 'No',
                            // btnName2:'Yes' ,
                            onTap: () async {
                              Navigator.pop(context);
                            },
                            // onTap2: () => Navigator.of(context).pop(true),
                            icon: const Icon(
                              Icons.check,
                              color: Colors.white,
                            ),
                            color: Colors.green,
                            singleBtn: false,
                            btnName2: "Yes",
                            onTap2: () async {
                              await WebService.deActivateProperty(
                                      payingGuest.id!)
                                  .then((value) {
                                if (value == 200) {
                                  Navigator.pop(context);
                                  SnackBarUtils.showSuccessSnackBar(context,
                                      "Property deactivated successfully");
                                  Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => MyProperties(
                                                tabs: 2,
                                                email: widget.email,
                                                isBottomMenu:
                                                    widget.isBottomMenu,
                                              )));
                                } else {
                                  Navigator.pop(context);
                                  SnackBarUtils.showErrorSnackBar(
                                      context, "Something went wrong");
                                }
                              });
                            },
                          );
                        });
                  },
                  onActivateProperty: () async {
                    final parentContext = context;
                    final image = payingGuest.media.isNotEmpty
                        ? payingGuest.media[0].filePath!
                        : "";
                    if (image.isEmpty) {
                      showDialog(
                          context: context,
                          builder: (BuildContext context) => CompleteProperty(
                                onDelete: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => AddPropHome(
                                                draftStep: 1,
                                                propertyCategory: 1,
                                                isresubmit: true,
                                                propertyId: payingGuest.id,
                                              )));
                                },
                              ));
                    } else {
                      showModalBottomSheet(
                        isDismissible: true,
                        enableDrag: false,
                        context: parentContext,
                        backgroundColor: Colors.transparent,
                        builder: (context) {
                          return CustomDialogBox(
                            isRegister: false,
                            title1: 'Would you like to list',
                            title2: '\nthis property now?',
                            subtitle: 'subtitle',
                            btnName: 'No',
                            onTap: () {
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.check, color: Colors.white),
                            color: Colors.green,
                            singleBtn: false,
                            btnName2: "Yes",
                            onTap2: () async {
                              final result = await WebService.activateProperty(
                                  payingGuest.id!, parentContext);
                              if (result['status'] == 200) {
                                Navigator.pop(context);
                                Navigator.pushReplacement(
                                  parentContext,
                                  MaterialPageRoute(
                                    builder: (context) => MyProperties(
                                      tabs: 2,
                                      email: widget.email,
                                      isBottomMenu: widget.isBottomMenu,
                                    ),
                                  ),
                                );
                              } else {
                                Navigator.pop(context);
                              }
                            },
                          );
                        },
                      );
                    }
                  },
                  onDeleteProperty: () {
                    showDialog(
                        context: context,
                        builder: (BuildContext context) =>
                            DeleteConfirmationDialog(
                              onDelete: () async {
                                await WebService.deleteProperty(
                                        payingGuest.id!, context)
                                    .then((value) {
                                  Navigator.pop(context);
                                  if (value == 200) {
                                    SnackBarUtils.showSuccessSnackBar(context,
                                        "Property deleted successfully");
                                    ref
                                        .read(pgListProvider.notifier)
                                        .removeProperty(payingGuest.id!);
                                    Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => MyProperties(
                                                  tabs: 2,
                                                  email: widget.email ?? "",
                                                  isBottomMenu:
                                                      widget.isBottomMenu,
                                                )));
                                  } else {}
                                });
                              },
                            ));
                  },
                  selectedTab: selectedIndex,
                ),
              )
            : Center(
                child: Text(
                  "'No listing found'",
                  style: GoogleFonts.nunito(color: Colors.black),
                ),
              );
      },
      separatorBuilder: (BuildContext context, int index) {
        return const SizedBox(
          height: 10,
        );
      },
      itemCount: pg.length,
    );
  }

  Widget _buildEmptyPropertyState(BuildContext context, String imagePath,
      String message, VoidCallback onAddProperty) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.home,
            size: 150,
            color: Colors.grey,
          ),
          Text(
            message,
            style: GoogleFonts.nunito(color: Colors.black, fontSize: 20),
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: onAddProperty,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 55, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.app_primary_color,
                borderRadius: BorderRadius.circular(8),
              ),
              child:
                  Text('Add Property', style: AppTextStyles.buttonWhite16Bold),
            ),
          ),
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  static Future<void> showAccountConfirmationDialog({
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
            InkWell(
              onTap: () {
                Navigator.of(context).pop(); // Close the dialog
                onAccountSetup(); // Call the onDelete callback
              },
              child: Container(
                height: 50,
                width: 150,
                decoration: BoxDecoration(
                    color: AppColors.secondary_color,
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'Complete Now',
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

  static Future<void> showDeleteConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onDelete,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(
            content,
            style: GoogleFonts.nunito(color: Colors.black),
          ),
          actionsPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // "Later" button
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        border: Border.all(color: AppColors.app_primary_color),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          'Later',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500,
                            color: AppColors.app_primary_color,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // "Upgrade Now" button
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      onDelete();
                    },
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.app_primary_color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          'Upgrade Now',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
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
}

class DeleteConfirmationDialog extends StatelessWidget {
  final VoidCallback onDelete;

  const DeleteConfirmationDialog({Key? key, required this.onDelete})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      title: const Text("Delete Property"),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Are you sure you want to delete this property?"),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      side:
                          const BorderSide(color: AppColors.app_primary_color)),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "No",
                    style: TextStyle(color: AppColors.app_primary_color),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.app_primary_color,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: onDelete,
                  child: const Text(
                    "Yes",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class CompleteProperty extends StatelessWidget {
  final VoidCallback onDelete;

  const CompleteProperty({Key? key, required this.onDelete}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      title: const Text("Move to Live"),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
              "Please complete all property details before moving to live. Incomplete details can't be published."),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      side:
                          const BorderSide(color: AppColors.app_primary_color)),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Not now",
                    style: TextStyle(color: AppColors.app_primary_color),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.app_primary_color,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: onDelete,
                  child: const Text(
                    "Update",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
