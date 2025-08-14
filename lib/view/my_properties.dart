// ignore_for_file: must_be_immutable

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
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
import 'package:who_we/utils/responsiveUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/accountsetup.dart';

import 'package:who_we/view/newAddProp/addPropHome.dart';
import 'package:who_we/view/propertydetails.dart';
import 'package:collection/collection.dart';
import 'package:who_we/view/subscription/addon_screen.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';
import 'package:who_we/widgets/customLoader.dart';

// import 'package:who_we/modal/appconfigModal.dart' ;

class MyProperties extends StatefulWidget {
  int tabs;
  final String email;
  MyProperties({super.key, required this.tabs, required this.email});

  @override
  State<MyProperties> createState() => _MyPropertiesState();
}

class _MyPropertiesState extends State<MyProperties>
    with TickerProviderStateMixin {
  int currentindex = 1;
  late Future<List<Myproperty>> properties;

  TabController? verifyController;
  bool isLoading = false;
  Widget? loadingWidget;
  List<Map<String, dynamic>> propertyTypes = [];
  List<Map<String, dynamic>> commercialpropertyTypes = [];
  int selectedIndex = 0;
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
    properties = getProperty();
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
  Future<List<Myproperty>> getProperty() async {
    setState(() {
      isLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};
    debugPrint("my properties====>${headers}");

    try {
      final response = await http.get(
        Uri.parse(
            '${WebService.baseUrl}properties'), // Make sure to adjust the endpoint according to your API
        headers: headers,
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        List<Home> homeList = (jsonResponse['home'] as List)
            .map((data) => Home.fromJson(data))
            .toList();

        List<Commercial> commercialList = (jsonResponse['commercial'] as List)
            .map((data) => Commercial.fromJson(data))
            .toList();
        List<PayingGest> pgList = (jsonResponse['PG'] as List)
            .map((data) => PayingGest.fromJson(data))
            .toList();
             // ✅ Extract first PG's pg_bed_count
      if (jsonResponse['PG'] is List && jsonResponse['PG'].isNotEmpty) {
        pgCount = jsonResponse['PG'][0]['pg_bed_count'] ?? 0;
      }

      debugPrint("PG Bed Count: $pgCount");
        setState(() {
          isLoading = false;
        });
        return [
          Myproperty(
              home: homeList, commercial: commercialList, payingGest: pgList)
        ];
      } else {
        throw Exception('Failed to get properties: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to get properties: $e');
    }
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
    return Scaffold(
      appBar: CustomAppBarHeader(
          // isBottomMenu: false,
          ),
      body: isLoading
          ? CustomLoader()
          : FutureBuilder<List<Myproperty>>(
              future: properties,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                } else if (snapshot.hasData) {
                  return Column(
                    children: [
                      // TabBar(
                      //   onTap: (v) {
                      //     print("vvvvvvvvvvvvvv $v");
                      //   },
                      //   tabs: [
                      //     Tab(text: 'Home'),
                      //     Tab(text: 'Commercial'),
                      //   ],
                      // ),
                      // TabBarUtils(onTabSelected: (value){
                      //   setState(() {
                      //     selectedIndex = value;
                      //   });
                      // }, title_01: 'Home', title_02:  'Commercial', currentIndex: selectedIndex),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 20,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'My Properties',
                              textScaler: TextScaler.linear(1.4),
                              style: AppTextStyles.propertySize,
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding:
                            EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TabBarUtils(
                              onTabSelected: (int index) {
                                //print("wwwwwwwwwwwwww $index");
                                setState(() {
                                  selectedIndex = index - 1;
                                  //print("rrrrrrrrrrrrrrrr $selectedIndex");
                                });
                              },
                              title_01: 'Home',
                              title_02: 'Commercial',
                              title_03: "PG",
                              // icon_01: 'assets/icons/hovee_rent_profile_info.svg',
                              // icon_02: 'assets/icons/hovee_rent_address.svg',
                              currentIndex: selectedIndex + 1,
                            ),
                            //     GestureDetector(
                            //   onTap: () {
                            //     //filterDialog(context);
                            //   },
                            //   child: Container(
                            //     padding: EdgeInsets.all(5),
                            //     //width: 50,
                            //     height: ScreenUtils.calculateHeightPercentage(
                            //         context, 338),
                            //     decoration: BoxDecoration(
                            //       //color:  AppColors.secondary_color,
                            //       borderRadius: BorderRadius.circular(10),
                            //       border: Border.all(
                            //         color:
                            //             AppColors.secondary_color.withOpacity(.5),
                            //         width: 1,
                            //       ),
                            //     ),
                            //     child:
                            //         //Icon(Icons.tune, color: AppColors.secondary_color,size: 30,),
                            //         SvgPicture.asset(
                            //       'assets/filter.svg',
                            //       // height: 30,
                            //       width: 30,
                            //     ),
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                      Expanded(
                          child: selectedIndex == 0
                              ? snapshot.data![0].home!.isNotEmpty
                                  ? _buildHomeTab(snapshot.data![0].home)
                                  : _buildEmptyPropertyState(
                                      context,
                                      "assets/decorationImage/mypropertyempty.jpg",
                                      "No listing found",
                                      () {
                                        widget.email != null &&
                                                widget.email != ""
                                            ? Get.to(
                                                AddPropHome(
                                                  draftStep: 1,
                                                  propertyCategory: 0,
                                                ),
                                                transition: Transition
                                                    .rightToLeft, // Choose from various transition options
                                                duration:
                                                    Duration(milliseconds: 500),
                                              )
                                            : showAccountConfirmationDialog(
                                                context: context,
                                                title:
                                                    'Profile Setup Incomplete',
                                                content:
                                                    'Please complete your profile to continue',
                                                onAccountSetup: () async {
                                                  Navigator.pushReplacement(
                                                      context,
                                                      MaterialPageRoute(
                                                          builder: (context) =>
                                                              AccountSetUp(
                                                                otpViewModal:
                                                                    Provider.of<
                                                                            OtpViewModal>(
                                                                        context,
                                                                        listen:
                                                                            false),
                                                                type: 0,
                                                                isGoogleLogin:
                                                                    false,
                                                                userData: {},
                                                              )));
                                                },
                                              );
                                        // Navigator.pushReplacement(
                                        //   context,
                                        //   MaterialPageRoute(
                                        //     builder: (context) => AddPropHome(
                                        //       draftStep: 1,
                                        //       propertyCategory: 0,
                                        //     ),
                                        //   ),
                                        // );
                                      },
                                    )
                              : selectedIndex == 1
                                  ? snapshot.data![0].commercial!.isNotEmpty
                                      ? _buildCommercialTab(
                                          snapshot.data![0].commercial)
                                      : _buildEmptyPropertyState(
                                          context,
                                          "assets/decorationImage/mypropertyempty.jpg",
                                          "No listing found",
                                          () {
                                            widget.email != null &&
                                                    widget.email != ""
                                                ? Get.to(
                                                    AddPropHome(
                                                      draftStep: 1,
                                                      propertyCategory: 1,
                                                    ),
                                                    transition: Transition
                                                        .rightToLeft, // Choose from various transition options
                                                    duration: Duration(
                                                        milliseconds: 500),
                                                  )
                                                : showAccountConfirmationDialog(
                                                    context: context,
                                                    title:
                                                        'Profile Setup Incomplete',
                                                    content:
                                                        'Please complete your profile to continue',
                                                    onAccountSetup: () async {
                                                      Navigator.pushReplacement(
                                                          context,
                                                          MaterialPageRoute(
                                                              builder:
                                                                  (context) =>
                                                                      AccountSetUp(
                                                                        otpViewModal: Provider.of<OtpViewModal>(
                                                                            context,
                                                                            listen:
                                                                                false),
                                                                        type: 0,
                                                                        isGoogleLogin:
                                                                            false,
                                                                        userData: {},
                                                                      )));
                                                    },
                                                  );
                                          },
                                        )
                                  : selectedIndex == 2
                                      ? snapshot.data![0].payingGest!.isNotEmpty
                                          ? _buildPGTab(
                                              snapshot.data![0].payingGest)
                                          : _buildEmptyPropertyState(
                                              context,
                                              "assets/decorationImage/mypropertyempty.jpg",
                                              "No listing found",
                                              () {
                                                widget.email != null &&
                                                        widget.email != ""
                                                    ? Get.to(
                                                        AddPropHome(
                                                          draftStep: 1,
                                                          propertyCategory: 2,
                                                        ),
                                                        transition: Transition
                                                            .rightToLeft, // Choose from various transition options
                                                        duration: Duration(
                                                            milliseconds: 500),
                                                      )
                                                    : showAccountConfirmationDialog(
                                                        context: context,
                                                        title:
                                                            'Profile Setup Incomplete',
                                                        content:
                                                            'Please complete your profile to continue',
                                                        onAccountSetup:
                                                            () async {
                                                          Navigator
                                                              .pushReplacement(
                                                                  context,
                                                                  MaterialPageRoute(
                                                                      builder: (context) =>
                                                                          AccountSetUp(
                                                                            otpViewModal:
                                                                                Provider.of<OtpViewModal>(context, listen: false),
                                                                            type:
                                                                                0,
                                                                            isGoogleLogin:
                                                                                false,
                                                                            userData: {},
                                                                          )));
                                                        },
                                                      );
                                              },
                                            )
                                      : SizedBox()),
                    ],
                  );
                } else {
                  return Center(
                    child: Text('No listing found'),
                  );
                }
              },
            ),
    );
  }

  Widget _buildHomeTab(
    List<Home>? homes,
  ) {
    List<Home> groupedHomes = [];
    final groupedMap = groupBy(homes!, (Home home) => home.status);
    final sortedKeys = groupedMap.keys.toList()..sort();

    for (var status in sortedKeys) {
      groupedHomes.addAll(groupedMap[status]!);
    }
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      itemBuilder: (context, index) {
        // print("111111111111 index $index isActive ${homes[index].status}");

        // print("222222222222 index $index status ${homes[index]}");

        final home = groupedHomes[index];
        String propertyType = home.propertyTypes!.type ?? "";
        // if (home.propertyType != null) {
        //   propertyType = propertyTypes.firstWhere(
        //       (element) => element['id'] == home.propertyType,
        //       orElse: () => {'type': ''})['type'];
        // }

        // print("wwwwwwwwwwwwwwww inedx $index home.status!  ${home.status!}");

        // print("wwwwwwwwwwwwwwww inedx $index home.draftstep  ${home.draftstep!}");

        return homes.length != 0
            ? InkWell(
                onTap: () {
                  print("open issue==>${home.draftstep!}");
                  if (home.draftstep! >= 4)
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => PropertyDetails(
                                  propertyId: home.id!,
                                  userType: 0,
                                  rating: 0.toString(),
                                  isLogggedin: isLogggedin,
                                )));
                },
                child: NewMyPropConatiner(
                  isPgPaymentCheck: true,
                  totalPgCount: 0,
                   pgCount: 0,
                  onViewPropertyInfo: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => PropertyDetails(
                                propertyId: home.id!,
                                userType: 0,
                                rating: 0.toString(),
                                isLogggedin: isLogggedin,
                              ))),
                  isHome: selectedIndex == 0 ? true : false,
                  isEnrolled: home.isEnrolled!,
                  propertyId: home.id!,
                  propertyImage:
                      home.media!.isNotEmpty ? home.media![0].filePath! : "",
                  propertyName: home.propertyName!,
                  area: home.location!.area ?? "",
                  city: home.location!.city ?? "",
                  sqft: home.size ?? "",
                  propertyStatus: home.status!,
                  draftstep: home.draftstep!,
                  propertyType: propertyType,
                  propertycategory: home.category,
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
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 8.0),
                                      child: Text(
                                        home.reason!,
                                        style: GoogleFonts.nunito(
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    )
                                  ]
                                  // home. resubmitInfoList != null && home.resubmitInfoList!.isNotEmpty
                                  //     ? home.resubmitInfoList!.map((info) {
                                  // return Padding(
                                  //   padding: const EdgeInsets.only(bottom: 8.0),
                                  //   child: Text(
                                  //    home.reason!,
                                  //     style: GoogleFonts.nunito(
                                  //       color: Colors.black,
                                  //       fontSize: 16,
                                  //       fontWeight: FontWeight.w600,
                                  //     ),
                                  //   ),
                                  // );
                                  //       }).toList()
                                  //     : [
                                  //         Text(
                                  //           "No rejection reason available.",
                                  //           style: GoogleFonts.nunito(
                                  //             color: Colors.black,
                                  //             fontSize: 16,
                                  //             fontWeight: FontWeight.w600,
                                  //           ),
                                  //         ),
                                  //       ],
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
                  reSubmitInfo: home.resubmitInfoList,
                  onResubmit: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => AddPropHome(
                                  draftStep: 1,
                                  propertyCategory: 0,
                                  isresubmit: true,
                                  propertyId: home.id,
                                )));
                  },
                  onDeactivatePropert: () async {
                    // await WebService.deActivateProperty(home.id!).then((value) {
                    //   if (value == 200) {
                    //     Navigator.pushReplacement(
                    //         context,
                    //         MaterialPageRoute(
                    //             builder: (context) => MyProperties(
                    //                   tabs: 0,
                    //                 )));
                    //   }
                    // });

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
                            icon: Icon(
                              Icons.check,
                              color: Colors.white,
                            ),
                            color: Colors.green,
                            singleBtn: false,
                            btnName2: "Yes",
                            onTap2: () async {
                              await WebService.deActivateProperty(home.id!)
                                  .then((value) {
                                if (value == 200) {
                                  Navigator.pop(context);
                                  Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => MyProperties(
                                                tabs: 0,
                                                email: widget.email ?? "",
                                              )));
                                }
                              });
                            },
                          );
                        });
                  },
                  onActivateProperty: () async {
                    // await WebService.activateProperty(home.id!).then((value) {
                    //   if (value == 200) {
                    //     Navigator.pushReplacement(
                    //         context,
                    //         MaterialPageRoute(
                    //             builder: (context) => MyProperties(
                    //                   tabs: 0,
                    //                 )));
                    //   }
                    // });

                    showModalBottomSheet(
                        isDismissible: true,
                        enableDrag: false,
                        context: context,
                        backgroundColor: Colors.transparent,
                        builder: (context) {
                          return CustomDialogBox(
                            isRegister: false,
                            title1: 'Would you like to list',
                            title2: '\nthis property now?',
                            subtitle: 'subtitle',
                            btnName: 'No',
                            // btnName2:'Yes' ,
                            onTap: () async {
                              // Navigator.of(context).pop();
                              Navigator.pop(context);
                            },
                            // onTap2: () => Navigator.of(context).pop(true),
                            icon: Icon(
                              Icons.check,
                              color: Colors.white,
                            ),
                            color: Colors.green,
                            singleBtn: false,
                            btnName2: "Yes",
                            onTap2: () async {
                              final result = await WebService.activateProperty(
                                  home.id!, context);
                              Navigator.pop(context);
                              if (result['status'] == 200) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => MyProperties(
                                      tabs: 0,
                                      email: widget.email ?? "",
                                    ),
                                  ),
                                );
                              }
                            },
                          );
                        });
                  },
                  onDeleteProperty: () {
                    showDialog(
                        context: context,
                        builder: (BuildContext context) =>
                            DeleteConfirmationDialog(
                              onDelete: () async {
                                await WebService.deleteProperty(
                                        home.id!, context)
                                    .then((value) {
                                  SnackBarUtils.showSuccessSnackBar(
                                      context, "Property deleted successfully");
                                  Navigator.pop(context);
                                  if (value == 200) {
                                    Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => MyProperties(
                                                  tabs: selectedIndex,
                                                  email: widget.email ?? "",
                                                )));

                                    //  setState(() {
                                    //    properties = getProperty();
                                    //  });
                                  }
                                });
                              },
                            ));
                  },
                  selectedTab: selectedIndex,
                  rentAmount: home.expectedRent ?? '',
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
        return SizedBox(
          height: 10,
        );
      },
      itemCount: homes.length,
    );
  }

  Widget _buildCommercialTab(
    List<Commercial>? commercials,
  ) {
    List<Commercial> groupedHomes = [];
    final groupedMap = groupBy(commercials!, (Commercial home) => home.status);
    final sortedKeys = groupedMap.keys.toList()..sort();

    for (var status in sortedKeys) {
      groupedHomes.addAll(groupedMap[status]!);
    }
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      itemBuilder: (context, index) {
        final commercial = groupedHomes[index];
        String propertyType = commercial.propertyTypes!.type ?? "";
        // if (commercial.propertyType != null) {
        //   propertyType = commercialpropertyTypes.firstWhere(
        //       (element) => element['id'] == commercial.propertyType,
        //       orElse: () => {'type': ''})['type'];
        // }
        // print(
        //     "wwwwwwwwwwwwwwww inedx $index commercial.status!  ${commercial.status!}");
        // print(
        //     "wwwwwwwwwwwwwwww inedx $index commercial.draftstep  ${commercial.draftstep!}");
        return commercials.length != 0
            ? InkWell(
                onTap: () {
                  if (commercial.draftstep! >= 4)
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => PropertyDetails(
                                  propertyId: commercial.id!,
                                  userType: 0,
                                  rating: 0.toString(),
                                  isLogggedin: isLogggedin,
                                )));
                },
                child: NewMyPropConatiner(
                  isPgPaymentCheck: true,
                   totalPgCount: 0,
                   pgCount: 0,
                  onViewPropertyInfo: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => PropertyDetails(
                                propertyId: commercial.id!,
                                userType: 0,
                                rating: 0.toString(),
                                isLogggedin: isLogggedin,
                              ))),
                  rentAmount: commercial.expectedRent ?? '',
                  isHome: selectedIndex == 0 ? true : false,
                  isEnrolled: commercial.isEnrolled!,
                  propertyId: commercial.id!,
                  propertycategory: commercial.category,
                  propertyImage: commercial.media!.isNotEmpty
                      ? commercial.media![0].filePath!
                      : "",
                  propertyName: commercial.propertyName!,
                  area: commercial.location!.area ?? "",
                  city: commercial.location!.city ?? "",
                  sqft: commercial.size!,
                  propertyStatus: commercial.status!,
                  propertyType: propertyType,
                  draftstep: commercial.draftstep!,
                  onReasonView: () {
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
                        // print(
                        //     "${getHomeEnrollmentItem(index).status!}");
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
                            padding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4.0),
                              color: Colors.grey.withOpacity(0.2),
                            ),
                            child: SingleChildScrollView(
                              child: Text(
                                "${commercial.rejectReason}",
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
                  reSubmitInfo: commercial.resubmitInfoList,
                  onResubmit: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => AddPropHome(
                                  draftStep: 1,
                                  propertyCategory: 1,
                                  isresubmit: true,
                                  propertyId: commercial.id,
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
                            icon: Icon(
                              Icons.check,
                              color: Colors.white,
                            ),
                            color: Colors.green,
                            singleBtn: false,
                            btnName2: "Yes",
                            onTap2: () async {
                              await WebService.deActivateProperty(
                                      commercial.id!)
                                  .then((value) {
                                if (value == 200) {
                                  Navigator.pop(context);
                                  Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => MyProperties(
                                                tabs: 1,
                                                email: widget.email ?? "",
                                              )));
                                }
                              });
                            },
                          );
                        });
                  },
                  onActivateProperty: () async {
                    showModalBottomSheet(
                        isDismissible: true,
                        enableDrag: false,
                        context: context,
                        backgroundColor: Colors.transparent,
                        builder: (context) {
                          return CustomDialogBox(
                            isRegister: false,
                            title1: 'Would you like to list',
                            title2: '\nthis property now?',
                            subtitle: 'subtitle',
                            btnName: 'No',
                            // btnName2:'Yes' ,
                            onTap: () async {
                              // Navigator.of(context).pop();
                              Navigator.pop(context);
                            },
                            // onTap2: () => Navigator.of(context).pop(true),
                            icon: Icon(
                              Icons.check,
                              color: Colors.white,
                            ),
                            color: Colors.green,
                            singleBtn: false,
                            btnName2: "Yes",
                            onTap2: () async {
                              final result = await WebService.activateProperty(
                                  commercial.id!, context);
                              Navigator.pop(context);
                              if (result['status'] == 200) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => MyProperties(
                                      tabs: 1,
                                      email: widget.email ?? "",
                                    ),
                                  ),
                                );
                              }
                            },
                          );
                        });
                  },
                  onDeleteProperty: () {
                    showDialog(
                        context: context,
                        builder: (BuildContext context) =>
                            DeleteConfirmationDialog(
                              onDelete: () async {
                                await WebService.deleteProperty(
                                        commercial.id!, context)
                                    .then((value) {
                                  SnackBarUtils.showSuccessSnackBar(
                                      context, "Property deleted successfully");
                                  Navigator.pop(context);
                                  if (value == 200) {
                                    Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => MyProperties(
                                                  tabs: 1,
                                                  email: widget.email ?? "",
                                                )));
                                    // setState(() {

                                    // });
                                  }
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
        return SizedBox(
          height: 10,
        );
      },
      itemCount: commercials.length,
    );
  }

  void SavedPrefrerredType(PayingGest payingGuest) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('prefferedgender', payingGuest.preferredGender!);
  }

  Widget _buildPGTab(
    List<PayingGest>? pg,
  ) {
    // pg!.sort((a, b) => a.status!.compareTo(b.status!));
    List<PayingGest> groupedHomes = [];
    final groupedMap = groupBy(pg!, (PayingGest home) => home.status);
    final sortedKeys = groupedMap.keys.toList()..sort();

    for (var status in sortedKeys) {
      groupedHomes.addAll(groupedMap[status]!);
    }
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      itemBuilder: (context, index) {
        final payingGuest = groupedHomes[index];
        String propertyType = '';
        // SavedPrefrerredType(payingGuest);
        // if (commercial.propertyType != null) {
        //   propertyType = commercialpropertyTypes.firstWhere(
        //       (element) => element['id'] == commercial.propertyType,
        //       orElse: () => {'type': ''})['type'];
        // }
        // print(
        //     "wwwwwwwwwwwwwwww inedx $index commercial.status!  ${commercial.status!}");
        // print(
        //     "wwwwwwwwwwwwwwww inedx $index commercial.draftstep  ${commercial.draftstep!}");
        return pg.length != 0
            ? InkWell(
                onTap: () {
                  if (payingGuest.draftstep! >= 4)
                    Get.to(() => PropertyDetails(
                          propertyId: payingGuest.id!,
                          userType: 0,
                          rating: 0.toString(),
                          isLogggedin: isLogggedin,
                        ));
                  // Navigator.push(
                  //     context,
                  //     MaterialPageRoute(
                  // builder: (context) => PropertyDetails(
                  //       propertyId: payingGuest.id!,
                  //       userType: 0,
                  //     )));
                },
                child: NewMyPropConatiner(
                  isPgPaymentCheck: payingGuest.isPGPaymentCheck,
                   totalPgCount: payingGuest.pgTotalCount,
                  pgCount: payingGuest.pgCount,
                  onViewPropertyInfo: () => Get.to(() => PropertyDetails(
                        propertyId: payingGuest.id!,
                        userType: 0,
                        rating: 0.toString(),
                        isLogggedin: isLogggedin,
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
                        // print(
                        //     "${getHomeEnrollmentItem(index).status!}");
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
                            padding: EdgeInsets.symmetric(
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
                            icon: Icon(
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
                                  Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => MyProperties(
                                                tabs: 2,
                                                email: widget.email ?? "",
                                              )));
                                }
                              });
                            },
                          );
                        });
                  },
                  onActivateProperty: () async {
                    final parentContext =
                        context; // Save the stable context BEFORE any async call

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
                          icon: Icon(Icons.check, color: Colors.white),
                          color: Colors.green,
                          singleBtn: false,
                          btnName2: "Yes",
                          onTap2: () async {
                            Navigator.pop(context); // Close bottom sheet first

                            // Delay added for safety to allow modal closing transition
                            await Future.delayed(Duration(milliseconds: 300));

                            final result = await WebService.activateProperty(
                                payingGuest.id!, parentContext);

                            if (result['status'] == 200) {
                              if (result['type'] == "razorpay") {
                                showDeleteConfirmationDialog(
                                  context: parentContext, // Use parent context
                                  title: 'Choose a plan',
                                  content: result['message'],
                                  onDelete: () {
                                    Navigator.push(
                                      parentContext,
                                      MaterialPageRoute(
                                        builder: (context) => AddOnScreen(
                                            propertyId: payingGuest.id!,
                                            pgCount: payingGuest.pgCount,
                                            pgTotalCount: payingGuest.pgTotalCount,
                                            isPgPaymentCheck: payingGuest.isPGPaymentCheck,),
                                      ),
                                    );
                                  },
                                );
                              } else {
                                Navigator.pushReplacement(
                                  parentContext,
                                  MaterialPageRoute(
                                    builder: (context) => MyProperties(
                                      tabs: 2,
                                      email: widget.email ?? "",
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                        );
                      },
                    );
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
                                  SnackBarUtils.showSuccessSnackBar(
                                      context, "Property deleted successfully");
                                  Navigator.pop(context);
                                  if (value == 200) {
                                    Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => MyProperties(
                                                  tabs: 2,
                                                  email: widget.email ?? "",
                                                )));
                                    // setState(() {

                                    // });
                                  }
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
        return SizedBox(
          height: 10,
        );
      },
      itemCount: pg.length,
    );
  }

  Widget _buildEmptyPropertyState(BuildContext context, String imagePath,
      String message, VoidCallback onAddProperty) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 50),
        Image.asset(
          imagePath,
          height: 150,
          width: 150,
        ),
        Text(
          message,
          style: GoogleFonts.nunito(color: Colors.black, fontSize: 20),
        ),
        SizedBox(height: 10),
        InkWell(
          onTap: onAddProperty,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 55, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.secondary_color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('Add Property', style: AppTextStyles.buttonWhite16Bold),
          ),
        ),
      ],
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
                        color: AppColors.primary_color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          'Later',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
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
                        color: AppColors.secondary_color,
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
      surfaceTintColor: Colors.white,
      title: Text('Delete Property'),
      content: Text('Are you sure you want to delete this property?'),
      actions: [
        InkWell(
          onTap: () {
            Navigator.of(context).pop();
          },
          child: Container(
            height: 50,
            width: 70,
            decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: AppColors.secondary_color),
                borderRadius: BorderRadius.circular(8)),
            child: Center(
              child: Text(
                'No',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500,
                    color: AppColors.secondary_color),
              ),
            ),
          ),
        ),
        InkWell(
          onTap: onDelete,
          child: Container(
            height: 50,
            width: 70,
            decoration: BoxDecoration(
                color: AppColors.secondary_color,
                borderRadius: BorderRadius.circular(8)),
            child: Center(
              child: Text(
                'Yes',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
