import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseFirestore;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:who_we/view/homeScreen/share_container.dart';
import 'package:who_we/view/my_properties.dart';
import 'package:who_we/view/propertydetails.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart' as provider;
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:video_player/video_player.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/myPropertyModal.dart';
import 'package:who_we/modal/ownerHomeModal.dart';

import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/enrollList.dart';
import 'package:who_we/view/accountsetup.dart';

import 'package:who_we/view/bottom_modals/switchTenantorOwner.dart';
import 'package:who_we/view/chat_screen/chat_screen.dart';
import 'package:who_we/view/newAddProp/addPropHome.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/notification_screen.dart';
import 'package:who_we/view/pg/pg_details_container_home.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:who_we/view/sample_sidemenu.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';
import 'package:who_we/widgets/caraousalLoader.dart';
import 'package:who_we/widgets/customLoader.dart';
import 'package:who_we/widgets/custom_image.dart';
import 'package:who_we/widgets/gifController.dart';
import 'package:who_we/widgets/notificationIcon.dart';
import 'package:who_we/widgets/stepperForRent.dart';
import 'package:who_we/widgets/testmonialsContainer.dart';
import 'package:who_we/widgets/user_home_profile.dart';

import '../../modal/tenantHomeModal.dart' as tenants;
import '../pg/pg_details_view_screen.dart';

final RouteObserver<PageRoute> routeTenantObserver = RouteObserver<PageRoute>();

class NewOwnerHomeScreen extends riverpod.ConsumerStatefulWidget {
  const NewOwnerHomeScreen({super.key});

  @override
  riverpod.ConsumerState<NewOwnerHomeScreen> createState() =>
      _NewOwnerHomeScreenState();
}

class _NewOwnerHomeScreenState
    extends riverpod.ConsumerState<NewOwnerHomeScreen> with RouteAware {
  ViewProfileResponse? viewprofile;
  String profileImage = "";
  double latitudeL = 0.0;
  double longitudeL = 0.0;
  bool _isLoading = false;
  String? backgroundImage = "";
  String? name = "";
  String? wowId = "";
  String? firstNmae = "";
  String? lastName = "";
  String? email;
  List<OwnerBanner> homeBanners = [];
  Myproperty? myproperties;
  String? cityName = "";

  // UserDetails? userDetails;
  int? userCount = 0;
  String? overallRatings = "";
  final PageController _pageController = PageController();
  int _currentPage = 0;
  List<Testimonials> testimonials = [];
  Livecount? liveCount;
  String? subName, image, colorCode;
  Map<String, dynamic>? verificationCount;
  Map<String, dynamic>? postPropertyCount;

  final TapGestureRecognizer _tapRecognizer = TapGestureRecognizer();

  @override
  void initState() {
    super.initState();
    print('owner home screen');
    _pageController.addListener(() {
      if (_pageController.hasClients && _pageController.page != null) {
        setState(() {
          _currentPage = _pageController.page!.round();
        });
      }
    });
    _initializeData();
  }

  Future<void> _initializeData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await Future.delayed(Duration.zero);
      ref.read(pgListProvider.notifier).loadMyProperties();
      await _getProfileData();

      await _getHomeData();
      await _getCityName(latitudeL, longitudeL);
    } catch (e) {
      print('Error initializing data ===saadd: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _getProfileData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? latitute = prefs.getString("Lat");
    String? longitute = prefs.getString("Long");
    setState(() {
      latitudeL = double.parse(latitute!);
      longitudeL = double.parse(longitute!);
    });

    await WebService.viewProfile(context).then((value) async {
      setState(() {
        viewprofile = value;
        profileImage = value.data?.userdetails?.profileImages ?? "";
        firstNmae = value.data?.userdetails?.firstName!;
        lastName = value.data?.userdetails?.lastName!;
        value.data?.userdetails?.email != null
            ? email = value.data?.userdetails?.email
            : "";
        //        email = value.data!.userdetails!.email!;
        name = value.data?.userdetails?.firstName ?? '';
        wowId = value.data?.userdetails?.whoweId ?? '';
        userCount = value.data?.userdetails?.userCount;
        overallRatings = value.data?.userdetails?.overallRating;
        subName = value.data?.subscribedPlans?.name;
        image = value.data?.subscribedPlans?.image;
        colorCode = value.data?.subscribedPlans?.colorCode;
        verificationCount = {
          "verificationTotalCount":
              value.data?.limits?.verification?.totalAllowed,
          "verificationUsedCount": value.data?.limits?.verification?.used,
          "verificationRemainingCount":
              value.data?.limits?.verification?.remaining
        };
        postPropertyCount = {
          "postPropertyTotalCount": value.data?.limits?.post?.totalAllowed,
          "postPropertyUsedCount": value.data?.limits?.post?.used,
          "postPropertyRemainingCount": value.data?.limits?.post?.remaining
        };
        prefs.setInt(
            "subcription_id", value.data?.userdetails?.subscriptionPlanId ?? 0);
        prefs.setString("userId", value.data?.userdetails?.id.toString() ?? '');
      });
      print('profileimage=====>$profileImage');
      await FirebaseFirestore.instance
          .collection('appuser')
          .doc(value.data?.userdetails?.id.toString())
          .set({
        'wowId': value.data?.userdetails?.id.toString(),
        'firstName': value.data?.userdetails?.firstName,
        'lastName': value.data?.userdetails?.lastName,
        'profilePhotoUrl': value.data?.userdetails?.profileImages,
        'role': "owner"
      });
    });
    await prefs.setString("verificationCount", jsonEncode(verificationCount));
    await prefs.setString("postPropertyCount", jsonEncode(postPropertyCount));
    prefs.setString("planName", subName!);
  }

  Future<void> _getHomeData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? jsonSplash = prefs.getString('testimonials');

    if (jsonSplash != null) {
      List<dynamic> testimonialsData = jsonDecode(jsonSplash);

      setState(() {
        testimonials =
            testimonialsData.map((map) => Testimonials.fromJson(map)).toList();
      });
    }
    await WebService.getHomeowner(
            1, latitudeL.toString(), longitudeL.toString(), context)
        .then((value) {
      ref
          .read(pgListProvider.notifier)
          .setNotificationCount(value.data.notificationCount);
      setState(() {
        backgroundImage = value.data.homepageImage.image;
        homeBanners = value.data.banners;
        print("getting value==>${value.data.properties}");
        myproperties = value.data.properties;
        liveCount = value.data.livecount;
        // userDetails = value.data.userDetails;
        // _isLoading = false;
      });
    });
  }

  Future<void> _getCityName(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        setState(() {
          // cityName = place.locality;
          cityName = "Chennai";
        });
        print('City: $cityName');
      }
    } catch (e) {
      print(e);
    }
  }

  GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _switchTenantOrOwner(BuildContext context) {
    showDialog(
        // useRootNavigator: true,
        context: context,
        barrierColor: Colors.black.withOpacity(0.9),
        barrierDismissible: true,
        builder: (BuildContext context) {
          return SwitchTo(
            isRegister: false,
          );
        });
  }

  List<String> title = [
    'Registration',
    'Verification',
    'Search',
    'Enrollments',
    'Ratings',
    'Subscription'
  ];
  List<String> steps = [
    'Step 1',
    'Step 2',
    'Step 3',
    'Step 4',
    'Step 5',
    'Step 6'
  ];
  List<String> icons = [
    'assets/icons/Enrollment.png',
    'assets/property 1.png',
    'assets/Vector (6).png',
    'assets/icons/Enrollment.png',
    'assets/property 1.png',
    'assets/Vector (6).png'
  ];

  Widget buildPostPropertySection(BuildContext context) {
    return Stack(
      children: [
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => AddPropHome(
                        draftStep: 1,
                      )),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              width: MediaQuery.of(context).size.width,
              height:
                  MediaQuery.of(context).size.height * 0.2, // Adjust as needed
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                image: const DecorationImage(
                  image: AssetImage('assets/Group 2396 (1).jpg'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildMyProperties() {
    final myProperties = ref.watch(pgListProvider);
    return Container(
      color: const Color(0xFFF7F7F7),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  'My Properties',
                  style: AppTextStyles.heading18,
                ),
                if (myProperties.myProperties.isNotEmpty) ...[
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MyProperties(
                            tabs: 0,
                            email: email != null ? email! : "",
                            isBottomMenu: false,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                          color: AppColors.app_primary_color,
                          borderRadius: BorderRadius.circular(10)),
                      child: const Text(
                        'View All',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                ],
              ],
            ),
          ),
          Container(
            height: myProperties.isPropertyLoading ||
                    myProperties.myProperties.isEmpty
                ? MediaQuery.sizeOf(context).height * 0.18
                : 235,
            child: myProperties.isPropertyLoading
                ? const Padding(
                    padding: EdgeInsets.only(bottom: 15),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.app_primary_color,
                      ),
                    ),
                  )
                : myProperties.myProperties.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 15),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'No PG\'s Added Yet!',
                              style: TextStyle(fontSize: 16),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            GestureDetector(
                              onTap: () async {
                                SharedPreferences prefs =
                                    await SharedPreferences.getInstance();
                                await prefs.remove('property_id');
                                email != null
                                    ? Get.to(
                                        AddPropHome(
                                          draftStep: 1,
                                        ),
                                        transition: Transition.rightToLeft,
                                        // Choose from various transition options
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
                                                        otpViewModal: provider
                                                                .Provider
                                                            .of<OtpViewModal>(
                                                                context,
                                                                listen: false),
                                                        type: 0,
                                                        isGoogleLogin: false,
                                                        userData: const {},
                                                      )));
                                        },
                                      );
                              },
                              child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                  decoration: BoxDecoration(
                                      color: AppColors.app_primary_color,
                                      borderRadius: BorderRadius.circular(10)),
                                  child: const Text(
                                    '+ Add PG',
                                    style: TextStyle(color: Colors.white),
                                  )),
                            )
                          ],
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            shrinkWrap: true,
                            itemCount: myProperties.myProperties.length,
                            itemBuilder: (context, index) {
                              final property = myProperties.myProperties[index];
                              return Container(
                                width: MediaQuery.sizeOf(context).width * 0.7,
                                child: PgDetailsContainerHome(
                                    property: tenants.NearbyProperty(
                                        id: property.id,
                                        propertyId: null,
                                        property: tenants.Property(
                                            id: property.id,
                                            bedrooms: 0,
                                            category: property.category,
                                            expectedRent:
                                                property.pgRent.firstOrNull,
                                            isActive: 0,
                                            isFavorite: 0,
                                            media: property.media.isNotEmpty
                                                ? [
                                                    tenants.Media(
                                                        id: property
                                                            .media.first.id,
                                                        propertyId: property
                                                            .media
                                                            .first
                                                            .propertyId,
                                                        filePath: property.media
                                                            .first.filePath)
                                                  ]
                                                : [],
                                            overallRating: num.parse(
                                                property.overallRating ??
                                                    '0.0'),
                                            propertyName: property.propertyName,
                                            propertyType: 0,
                                            shortName: property.shortName,
                                            size: '',
                                            propertyVerifications: [],
                                            userId: 0,
                                            verificationStatus: null,
                                            foodcategory: null,
                                            foodprovided: null,
                                            pgbedrooms: null,
                                            pgdeposit: null,
                                            pgrent: property.pgRent.firstOrNull,
                                            preferredgender: null,
                                            roomcategory: null),
                                        area: property.location?.area,
                                        city: property.location?.city,
                                        country: property.location?.country,
                                        pincode: property.location?.pincode,
                                        state: property.location?.state,
                                        street: property.location?.street,
                                        address: property.location?.address),
                                    onTap: () async {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              PgDetailsViewScreen(
                                            propertyId: property.id!,
                                            userType: 2,
                                            isLoggedIn: false,
                                          ),
                                        ),
                                      );
                                    },
                                    onFavoriteToggle: null,
                                    onShare: null),
                              );
                            },
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    super.didChangeDependencies();
    final ModalRoute? route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeTenantObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    routeTenantObserver.unsubscribe(this);
    super.dispose();
  }

  // @override
  // void didPopNext() {
  //   // Called when the current route has been popped off,
  //   // and the previous route shows up again.
  //   _initializeData();
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: SideMenu(
        isOwner: true,
        isTenant: false,
        email: email,
        openLoginModal: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const LoginSignup(),
            ),
          );
        },
        profileName: name!,
        profileImage: profileImage,
        currentLocation: cityName!,
      ),
      body: _isLoading
          ? const CustomLoader()
          : ListView(
              children: [
                SampleHeader(
                  Subname: subName ?? '',
                  image: image ?? '',
                  colorCode: colorCode ?? '',
                  firstName: firstNmae ?? "",
                  userShortName: name!,
                  lastNmae: lastName ?? "",
                  phone: viewprofile?.data?.userdetails?.mobileNo,
                  pincode: viewprofile?.data?.userdetails?.pincode,
                  dob: viewprofile?.data?.userdetails?.dob,
                  verificationCount: verificationCount,
                  postPropertyCount: postPropertyCount,
                  email: email,
                  searchOnTap: () {
                    // _searchBottomModal(context);
                  },
                  notifyOnTap: () {
                    Get.to(
                      const NotificationScreeng(
                        isTenant: false,
                      ),
                      transition: Transition.rightToLeft,
                      duration: const Duration(milliseconds: 500),
                    );
                  },
                  guest: false,
                  sidemenuOnTap: () {
                    _scaffoldKey.currentState?.openDrawer();
                  },
                  name: name!,
                  wowId: wowId!,
                  userRating: overallRatings!,
                  userCount: userCount!,
                  profileImage: profileImage,
                  onRoleChange: () {
                    _switchTenantOrOwner(context);
                  },
                  currentCity: cityName!,
                  hoveeId: viewprofile!.data!.userdetails!.whoweId!,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildMyProperties(),
                    Padding(
                      padding:
                          const EdgeInsets.only(left: 14.0, right: 14, top: 20),
                      child: Text('How Chennai PG works?',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w600,
                            fontSize: 18.px,
                            color: Colors.black,
                          )),
                    ),
                    HorizontalTimeline(
                      user: 0,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    'From Our Users',
                    style: AppTextStyles.homeHeading,
                  ),
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.20,
                  child: TestimonialsWideget(
                    testimonialList: testimonials,
                  ),
                ),
                const ShareContainer(),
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
}

class SampleHeader extends riverpod.ConsumerWidget {
  const SampleHeader({
    super.key,
    required this.userShortName,
    required this.searchOnTap,
    required this.notifyOnTap,
    required this.guest,
    required this.sidemenuOnTap,
    required this.name,
    required this.wowId,
    required this.userRating,
    required this.userCount,
    required this.profileImage,
    required this.onRoleChange,
    required this.currentCity,
    required this.firstName,
    required this.lastNmae,
    required this.hoveeId,
    this.phone,
    this.dob,
    this.pincode,
    required this.Subname,
    required this.colorCode,
    required this.image,
    this.verificationCount,
    this.postPropertyCount,
    this.email,
  });

  final String userShortName;
  final String name;
  final String wowId;
  final String firstName;
  final String lastNmae;

  final bool guest;
  final VoidCallback searchOnTap;
  final VoidCallback sidemenuOnTap;
  final VoidCallback notifyOnTap;
  final String userRating;
  final int userCount;
  final String profileImage;
  final VoidCallback onRoleChange;
  final String currentCity;
  final String? phone;
  final String? dob;
  final String? pincode;
  final String hoveeId;
  final String? Subname, colorCode, image;
  final Map<String, dynamic>? verificationCount;
  final Map<String, dynamic>? postPropertyCount;
  final String? email;

  @override
  Widget build(BuildContext context, riverpod.WidgetRef ref) {
    return Stack(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    InkWell(
                        onTap: sidemenuOnTap,
                        child: Container(
                          height: 35,
                          width: 35,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: Image.asset(
                                'assets/icons/Group (2).png',
                                color: AppColors.app_primary_color,
                              ),
                            ),
                          ),
                        )),
                    const SizedBox(
                      width: 3,
                    ),
                    const CustomImage(height: 55),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 14,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: NotificationBellIcon(
                        notificationCount: ref.watch(pgListProvider.select(
                          (value) => value.notificationCount,
                        )),
                        isOwner: true,
                        onTap: () => notifyOnTap(),
                      ),
                    ),
                  ],
                )
              ],
            ),

            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Hi, Looking for a place in",
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Text(
                          //   'Current Location',
                          //   style: GoogleFonts.nunito(
                          //       fontWeight: FontWeight.w600,
                          //       fontSize: 14,
                          //       color: Colors.black),
                          // ),
                          const Icon(
                            Icons.location_on_rounded,
                            color: AppColors.primary_color,
                          ),
                          const SizedBox(
                            width: 5,
                          ),
                          Text('$currentCity',
                              style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: AppColors.app_primary_color,
                              )),
                          // SizedBox(
                          //   width: 10,
                          // ),
                          // Image.asset(
                          //   'assets/icons/droparrow.png',
                          //   color: Colors.grey,
                          // ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            GestureDetector(
              onTap: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                await prefs.remove('property_id');
                email != null
                    ? Get.to(
                        AddPropHome(
                          draftStep: 1,
                        ),
                        transition: Transition
                            .rightToLeft, // Choose from various transition options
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
                                                listen: false),
                                        type: 0,
                                        isGoogleLogin: false,
                                        userData: const {},
                                      )));
                        },
                      );
              },
              child: Container(
                height: 50,
                width: MediaQuery.of(context).size.width,
                margin:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                decoration: BoxDecoration(
                  color: AppColors.app_primary_color,
                  borderRadius: BorderRadius.circular(8),
                  // boxShadow: [
                  //   BoxShadow(
                  //     color: Colors.black.withOpacity(0.2),
                  //     blurRadius: 6,
                  //     offset: const Offset(0, 3),
                  //   ),
                  // ],
                ),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        height: 38,
                        width: MediaQuery.of(context).size.width,
                        child: Opacity(
                          opacity: 0.1,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.asset(
                              'assets/city_images.png',
                              fit: BoxFit.fitWidth,
                              width: MediaQuery.of(context).size.width * 0.1,
                              height: 45,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Center(
                      child: Text(
                        '+ Post Property',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // ),
                  ],
                ),
              ),
            ),
            const SizedBox(
              height: 15,
            ),
            // UserProfileCard(
            //   firstname: firstName,
            //   lastName: lastNmae,
            //   name: name,
            //   wowId: wowId,
            //   roundedValue: roundedValue,
            //   userCount: userCount,
            //   profileImage: profileImage,
            //   onRoleChange: onRoleChange,
            //   isTenant: false,
            //   phone: phone,
            //   pincode: pincode,
            //   dob: dob,
            //   hoveeId: hoveeId,
            //   subname: Subname ?? '',
            //   image: image ?? '',
            //   colorCode: colorCode ?? '',
            //   verificationCount: verificationCount,
            //   postPropertyCount: postPropertyCount,
            // ),

            const SizedBox(
              height: 10,
            ),
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 0),
            //   child: Align(
            //     alignment: Alignment.centerLeft,
            //     child: Text(
            //       'Our offers',
            //        style: AppTextStyles.homeHeading,
            //     ),
            //   ),
            // ),
            // Padding(
            //   padding: const EdgeInsets.only(bottom: 0, top: 10),
            //   child: Row(
            //     mainAxisAlignment: MainAxisAlignment.spaceAround,
            //     children: [
            //       _buildOption(
            //           iconPath: "assets/sampleUse/Whatweoffer_rent.svg",
            //           text: 'rent',
            //           color: AppColors.secondary_color,
            //           backgroundColor1: Colors.white,
            //           backgroundColor2: Colors.white),
            //       _buildOption(
            //           iconPath: "assets/sampleUse/Whatweoffer_attendance.svg",
            //           text: 'attendance',
            //           color: Color.fromRGBO(186, 1, 97, 1),
            //           borderColor: AppColors.secondary_color,
            //           textColor: Colors.white,
            //           backgroundColor1: Colors.white,
            //           backgroundColor2: Colors.white),
            //       _buildOption(
            //           iconPath: "assets/sampleUse/Whatweoffer_ride.svg",
            //           text: 'ride',
            //           color: Colors.black,
            //           borderColor: AppColors.secondary_color,
            //           textColor: Colors.white,
            //           backgroundColor1: Colors.white,
            //           backgroundColor2: Colors.white),
            //     ],
            //   ),
            // )
          ],
        ),
      ),
    ]);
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

  Widget _buildOption({
    required String iconPath,
    required String text,
    required Color color,
    required Color backgroundColor1,
    required Color backgroundColor2,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          // height: 170,
          width: 100,
          padding: const EdgeInsets.all(10),

          decoration: BoxDecoration(
            // image: DecorationImage(
            //     image: AssetImage(
            //       iconPath,
            //     ),
            //     fit: BoxFit.cover),
            borderRadius: BorderRadius.circular(12),
            // color: backgroundColor,
            gradient: LinearGradient(
              colors: [backgroundColor1, backgroundColor2],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.5),
                spreadRadius: 5,
                blurRadius: 7,
                offset: const Offset(0, 3), // changes position of shadow
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                child: SvgPicture.asset(
                  iconPath,
                  height: 70,
                ),
              ),
              Text(
                text,
                textAlign: TextAlign.center,
                style: AppTextStyles.optionLabel,
              ),
            ],
          ),
        ),
        // SizedBox(
        //   height: 5,
        // ),
      ],
    );
  }
}

class EnrolledBox extends StatelessWidget {
  const EnrolledBox(
      {super.key,
      required this.image,
      required this.color1,
      required this.color2});

  final Color color1;
  final Color color2;
  final String image;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      shadowColor: Colors.blueGrey,
      surfaceTintColor: Colors.white,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/sampleUse/homeImage.jpeg',
                  height: 120,
                  fit: BoxFit.fitWidth,
                ),
              ),
              Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20)),
                    child: Text('Active',
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: Colors.green,
                        )),
                  ))
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 5, 0, 5),
              child: Text('Golden Flates,',
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: Colors.black,
                  )),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 0, 5),
              child: Text('Guindy.',
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                    color: Colors.black,
                  )),
            ),
          ],
        ),
      ),
    );
  }
}

class SampleContainer extends StatelessWidget {
  const SampleContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 20,
      shadowColor: Colors.black,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8), color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Image.asset(
                'assets/owner_home_bg.png',
                fit: BoxFit.contain,
              ),
            ),
            const Text('3BHK'),
            const Text('Aditya Gold Apartment,\nChennai.'),
            Row(
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '70,000',
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: AppColors.secondary_color,
                        ),
                      ),
                      TextSpan(
                        text: '/ month',
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  width: 40,
                ),
                Text(
                  '1200 sqft',
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: Colors.black,
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}

class BannerCard extends StatelessWidget {
  const BannerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.20,
        child: Stack(
          alignment: AlignmentDirectional.bottomCenter,
          children: [
            Card(
              elevation: 0,
              shadowColor: Colors.white10,
              surfaceTintColor: Colors.white,
              child: Container(
                // width: MediaQuery.sizeOf(context).width,
                height: MediaQuery.sizeOf(context).height * 0.16,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: const LinearGradient(
                        colors: [AppColors.primary_color, Colors.yellow],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: MediaQuery.sizeOf(context).width * 0.15,
                          vertical: 5),
                      child: Text(
                        'For Rent',
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 25,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: MediaQuery.sizeOf(context).width * 0.15,
                          vertical: 8),
                      child: Text(
                        'From 5000',
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: MediaQuery.sizeOf(context).width * 0.15),
                      child: Text(
                        'Happening\nNow',
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 5,
              right: MediaQuery.sizeOf(context).width * 0.05,
              child: Image.asset(
                'assets/animation/image 55.png',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
