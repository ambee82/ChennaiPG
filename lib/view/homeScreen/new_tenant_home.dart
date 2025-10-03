import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:share_plus/share_plus.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';

import 'package:who_we/modal/tenantHomeModal.dart';

import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';

import 'package:who_we/utils/new_nearby_container.dart';
import 'package:who_we/view/UserRatings/state_management/pg_rating_state.dart';

import 'package:who_we/view/bottom_modals/switchTenantorOwner.dart';
import 'package:who_we/view/bottom_modals/verifyBottommodel.dart';
import 'package:who_we/view/chat_screen/chat_screen.dart';
import 'package:who_we/view/chat_screen/customer_chat_screen.dart';
import 'package:who_we/view/homeScreen/share_container.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/new_pg_list_screen.dart';
import 'package:who_we/view/notification_screen.dart';
import 'package:who_we/view/pg/pg_details_container.dart';
import 'package:who_we/view/pg/pg_details_container_home.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:who_we/view/property_listing.dart';
import 'package:who_we/view/propertydetails.dart';
import 'package:who_we/view/sample_sidemenu.dart';
import 'package:who_we/view/verification/verifyPersonalModal.dart';
import 'package:who_we/view/wishList.dart';
import 'package:who_we/viewmodal/searchFilter_view_modal.dart';
import 'package:who_we/widgets/caraousalLoader.dart';
import 'package:who_we/widgets/customLoader.dart';
import 'package:who_we/widgets/custom_image.dart';
import 'package:who_we/widgets/favouritresIcon.dart';
import 'package:who_we/widgets/gifController.dart';
import 'package:who_we/widgets/notificationIcon.dart';
import 'package:who_we/widgets/stepperForRent.dart';
import 'package:who_we/widgets/testmonialsContainer.dart';
import 'package:who_we/widgets/user_home_profile.dart';

import '../pg/customize_pg_request_page.dart';
import '../pg/pg_details_view_screen.dart';

final RouteObserver<PageRoute> routeOwnerObserver = RouteObserver<PageRoute>();

class NewTenantHomeScreen extends riverpod.ConsumerStatefulWidget {
  const NewTenantHomeScreen({super.key});

  @override
  riverpod.ConsumerState<NewTenantHomeScreen> createState() =>
      _NewTenantHomeScreenState();
}

class _NewTenantHomeScreenState
    extends riverpod.ConsumerState<NewTenantHomeScreen> with RouteAware {
  ViewProfileResponse? viewprofile;
  String profileImage = "";

  double latitudeL = 0.0;
  double longitudeL = 0.0;
  bool _isLoading = true;
  String? backgroundImage = "";
  String? name = "";
  String email = '';
  String? wowId = "";
  List<Banners> homeBanners = [];
  List<PropertyType> propertyTypes = [];
  List<BHK> bhkTypes = [];
  String firstName = "";
  String lastname = "";

  // UserDetails? userDetails;
  int? userCount = 0;
  String? overallRatings = "";
  String? cityName = "";
  List<Testimonials> testimonials = [];
  int favouritesCount = 0;
  Map<String, dynamic>? verificationCount;

  final PageController _pageController = PageController();
  String? Subname, colorCode, image;
  Map<String, dynamic>? postPropertyCount;

  int currentNearbyIndex = 0;
  final ScrollController _scrollController = ScrollController();

  District? _selectedDistrict;
  String? currentCity;
  double? currentLat;
  double? currentLong;

  final List<District> _tamilNaduDistricts = [
    District(name: "Ariyalur", latitude: 11.1404, longitude: 79.0745),
    District(name: "Chengalpattu", latitude: 12.6819, longitude: 79.9888),
    District(name: "Chennai", latitude: 13.0843, longitude: 80.2705),
    District(name: "Coimbatore", latitude: 10.9974, longitude: 76.9589),
    District(name: "Cuddalore", latitude: 11.7480, longitude: 79.7714),
    District(name: "Dharmapuri", latitude: 12.1211, longitude: 78.1582),
    District(name: "Dindigul", latitude: 10.3620, longitude: 77.9736),
    District(name: "Erode", latitude: 11.3410, longitude: 77.7172),
    District(name: "Kallakurichi", latitude: 11.7384, longitude: 78.9639),
    District(name: "Kanchipuram", latitude: 12.8372, longitude: 79.7042),
    District(name: "Kanyakumari", latitude: 8.0844, longitude: 77.5495),
    District(name: "Karur", latitude: 10.9601, longitude: 78.0766),
    District(name: "Krishnagiri", latitude: 12.5266, longitude: 78.2150),
    District(name: "Madurai", latitude: 9.9252, longitude: 78.1198),
    District(name: "Mayiladuthurai", latitude: 11.1018, longitude: 79.6526),
    District(name: "Nagapattinam", latitude: 10.7672, longitude: 79.8449),
    District(name: "Namakkal", latitude: 11.2194, longitude: 78.1678),
    District(name: "Nilgiris", latitude: 11.4136, longitude: 76.7025),
    District(name: "Perambalur", latitude: 11.2342, longitude: 78.8807),
    District(name: "Pudukkottai", latitude: 10.3833, longitude: 78.8001),
    District(name: "Ramanathapuram", latitude: 9.3639, longitude: 78.8395),
    District(name: "Ranipet", latitude: 12.9487, longitude: 79.3190),
    District(name: "Salem", latitude: 11.6643, longitude: 78.1460),
    District(name: "Sivaganga", latitude: 9.8480, longitude: 78.4832),
    District(name: "Tenkasi", latitude: 8.9564, longitude: 77.3152),
    District(name: "Thanjavur", latitude: 10.7877, longitude: 79.1384),
    District(name: "Theni", latitude: 10.0079, longitude: 77.4735),
    District(name: "Thoothukudi", latitude: 8.7642, longitude: 78.1348),
    District(name: "Tiruchirappalli", latitude: 10.7905, longitude: 78.7047),
    District(name: "Tirunelveli", latitude: 8.7150, longitude: 77.7656),
    District(name: "Tirupathur", latitude: 12.4950, longitude: 78.5678),
    District(name: "Tiruppur", latitude: 11.1085, longitude: 77.3411),
    District(name: "Tiruvallur", latitude: 13.1227, longitude: 79.9118),
    District(name: "Tiruvannamalai", latitude: 12.2253, longitude: 79.0747),
    District(name: "Tiruvarur", latitude: 10.7661, longitude: 79.6344),
    District(name: "Vellore", latitude: 12.9236, longitude: 79.1331),
    District(name: "Viluppuram", latitude: 11.9401, longitude: 79.4861),
    District(name: "Virudhunagar", latitude: 9.5680, longitude: 77.9624),
  ];
  bool _isLoadingLocation = true;

  Future<int> fetchPostFav(int propertyId) async {
    final value = await WebService.postFavourite(propertyId);
    return value;
  }

  @override
  void initState() {
    _pageController.addListener(() {
      setState(() {});
    });
    _scrollController.addListener(() {
      if (_scrollController.hasClients) {
        setState(() {});
      }
    });
    _initializeData();
    _getCurrentLocation();
    super.initState();
  }

  Future<void> _initializeData() async {
    if (mounted)
      setState(() {
        _isLoading = true;
      });

    try {
      await Future.delayed(Duration.zero);
      ref.read(pgListProvider.notifier).setPropertiesHome();
      ref.read(pgListProvider.notifier).fetchFavorites();
      ref.read(pgRatingProvider.notifier).getTenantsRatings();
      await _getProfileData();
      await _getHomeData();
      await _getCityName(latitudeL, longitudeL);
    } catch (e) {
      print('Error initializing data: $e');
    } finally {
      if (mounted)
        setState(() {
          _isLoading = false;
        });
    }
  }

  _getProfileData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? latitute = prefs.getString("Lat");
      String? longitute = prefs.getString("Long");
      setState(() {
        latitudeL = double.parse(latitute!);
        longitudeL = double.parse(longitute!);
      });

      await WebService.viewProfile(context).then((value) async {
        // Map<String, dynamic> userDetails =
        print(
            "usercounrt===>${value.data!.userdetails!.userCount}====>${value.data!.userdetails!.profileImages!}");
        setState(() {
          viewprofile = value;
          profileImage = value.data!.userdetails!.profileImages!;
          name = value.data!.userdetails!.firstName! + " ";
          email = value.data!.userdetails!.email!;
          wowId = value.data!.userdetails!.whoweId!;
          firstName = value.data!.userdetails!.firstName!;
          lastname = value.data!.userdetails!.lastName!;
          userCount = value.data!.userdetails!.userCount;
          overallRatings = value.data!.userdetails!.overallRating;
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
        });
        String jsonData = jsonEncode(value.data!.toJson());
        //  var userDetails = value.data!;
        await prefs.setString('userdetails', jsonData);
        //await prefs.setString('user_details', jsonEncode(userDetails.toJson()));
        Subname = value.data!.subscribedPlans!.name;
        image = value.data!.subscribedPlans!.image;
        colorCode = value.data!.subscribedPlans!.colorCode;
        await FirebaseFirestore.instance
            .collection('appuser')
            .doc(value.data!.userdetails!.id.toString())
            .set({
          'wowId': value.data!.userdetails!.id.toString(),
          'firstName': value.data!.userdetails!.firstName,
          'lastName': value.data!.userdetails!.lastName,
          'profilePhotoUrl': value.data!.userdetails!.profileImages,
          'role': "tenant"
        });
      });
      await prefs.setString("verificationCount", jsonEncode(verificationCount));
      await prefs.setString("postPropertyCount", jsonEncode(postPropertyCount));
      prefs.setString("planName", Subname!);
    } catch (e) {
      Logger().e("=====€test==>${e}");
    }
  }

  Future<void> _getHomeData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonString = await prefs.getString('propertyTypes');
    String? jsonBhk = await prefs.getString('bhk');
    String? jsonSplash = prefs.getString('testimonials');

    if (jsonSplash != null) {
      List<dynamic> testimonialsData = jsonDecode(jsonSplash);

      setState(() {
        testimonials =
            testimonialsData.map((map) => Testimonials.fromJson(map)).toList();
      });
    }

    await WebService.getHome(
            2, latitudeL.toString(), longitudeL.toString(), context)
        .then((value) {
      ref.read(pgListProvider.notifier).setHomePropertiesTenant(value
          .data.nearbyProperties
          .where((element) => element.property?.category == 'PG')
          .toList());
      ref
          .read(pgListProvider.notifier)
          .setNotificationCount(value.data.notificationCount);
      setState(() {
        _isLoading = true;
        backgroundImage = value.data.homepageImage.image;
        favouritesCount = value.data.favouritescount;
        //
        if (jsonString != null && jsonBhk != null) {
          List<dynamic> propertyTypeMaps = jsonDecode(jsonString);
          List<dynamic> bhkTypeMaps = jsonDecode(jsonBhk);

          propertyTypes = propertyTypeMaps
              .map((map) => PropertyType.fromJson(map))
              .toList();
          bhkTypes = bhkTypeMaps.map((map) => BHK.fromJson(map)).toList();
        }

        _isLoading = false;
      });
    });
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        currentLat = position.latitude;
        currentLong = position.longitude;
      });

      await _getCityName(position.latitude, position.longitude);
    } catch (e) {
      print("Error getting location: $e");
      // Fallback to Chennai if location can't be determined
      setState(() {
        currentLat = 13.0827;
        currentLong = 80.2707;
        currentCity = "Chennai";
        _selectedDistrict = _tamilNaduDistricts.firstWhere(
          (district) => district.name == "Chennai",
          orElse: () => _tamilNaduDistricts[0],
        );
      });
    } finally {
      setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _getCityName(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        setState(() {
          currentCity = place.locality ??
              place.subAdministrativeArea ??
              place.administrativeArea;
          Logger().e("currentCity====>${currentCity}");
          // Try to match the city with our districts list
          _selectedDistrict = _tamilNaduDistricts.firstWhere(
            (district) => district.name == currentCity,
            orElse: () => _tamilNaduDistricts.firstWhere(
              (district) => district.name == "Chennai",
              orElse: () => _tamilNaduDistricts[0],
            ),
          );
        });
      }
    } catch (e) {
      print(e);
      // Fallback to Chennai if reverse geocoding fails
      setState(() {
        currentCity = "Chennai";
        _selectedDistrict = _tamilNaduDistricts.firstWhere(
          (district) => district.name == "Chennai",
          orElse: () => _tamilNaduDistricts[0],
        );
      });
    }
  }

  bool intToBool(int value) {
    return value == 1;
  }

  @override
  void dispose() {
    // Ensure you dispose the video controller when the widget is disposed
    routeOwnerObserver.unsubscribe(this);
    _scrollController.dispose();
    super.dispose();
  }

  GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final controller = PageController(viewportFraction: 1.0);

  void _switchTenantOrOwner() {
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

  String selectedTab = "Home";
  int selectedTabIndex = 1;

  void _onTabTap(String label, int index) {
    if (label != "Home") {
      // Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //         builder: (context) => LoginSignup())); // Navigate to Login page
    }
    //  final filterProvider = Provider.of<FilterProvider>(context);
    setState(() {
      selectedTab = label;
      selectedTabIndex = index;
      // filterProvider.setSelectedTab(index);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    super.didChangeDependencies();
    final ModalRoute? route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeOwnerObserver.subscribe(this, route);
    }
  }

  Future<void> startChat(BuildContext context) async {
    var agents = await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'agent')
        .where('isAvailable', isEqualTo: true)
        .limit(1)
        .get();

    if (agents.docs.isNotEmpty) {
      var agent = agents.docs.first;
      // Check if chat already exists
      var existingChat = await FirebaseFirestore.instance
          .collection('chats')
          .where('customerId', isEqualTo: wowId)
          .where('agentId', isEqualTo: agent.id)
          .limit(1)
          .get();

      if (existingChat.docs.isNotEmpty) {
        String existingChatId = existingChat.docs.first.id;
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ChatScreen(
                    chatId: existingChatId,
                    senderId: wowId ?? "",
                  )),
        );
        return;
      }

      // Ensure profile image exists
      String newImageUrl = profileImage ?? "";
      String chatId = FirebaseFirestore.instance.collection('chats').doc().id;
      // String newImageUrl = await uploadProfileImage(user.photoURL!, user.uid);

      await FirebaseFirestore.instance.collection('chats').doc(chatId).set({
        'customerId': wowId,
        'agentId': agent.id,
        'customerName': '${firstName} ${lastname}',
        'customerImage': newImageUrl,
        'isActive': true,
      });

      await FirebaseFirestore.instance.collection('users').doc(agent.id).update(
        {'isAvailable': false, 'assignedChatId': chatId},
      );
      // await _chatService.sendNotificationToAgent(
      //   chatId,
      //   user.displayName ?? "Customer",
      // );

      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ChatScreen(
                  chatId: chatId,
                  senderId: wowId ?? "",
                )),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No agents available")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final filterProvider = Provider.of<FilterProvider>(context);
    final pgListState = ref.watch(pgListProvider);
    return Scaffold(
      key: _scaffoldKey,
      drawer: SideMenu(
        isOwner: false,
        isTenant: true,
        openLoginModal: () {
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => const LoginSignup()));
        },
        profileName: name ?? "",
        profileImage: profileImage,
        currentLocation: currentCity ?? "",
        email: email,
      ),
      body: _isLoading
          ? const CustomLoader()
          : ListView(
              children: [
                SampleHeader(
                  isLoadingLocation: _isLoadingLocation,
                  onDistrictChanged: (District newDistrict) {
                    setState(() {
                      _selectedDistrict = newDistrict;
                      currentCity = newDistrict.name;
                      currentLat = newDistrict.latitude;
                      currentLong = newDistrict.longitude;
                      latitudeL = newDistrict.latitude;
                      longitudeL = newDistrict.longitude;
                      _getHomeData();
                    });
                    print(
                        "Selected ${currentCity} at ${currentLat}, ${currentLong}");
                  },
                  currentCity: '',
                  tamilNaduDistricts: _tamilNaduDistricts,
                  selectedDistrict: _selectedDistrict ?? _tamilNaduDistricts[0],
                  currentLat: currentLat ?? 0.0,
                  currentLong: currentLong ?? 0.0,
                  Subname: Subname ?? '',
                  image: image ?? '',
                  colorCode: colorCode ?? '',
                  tenant: true,
                  userShortName: name ?? '',
                  phone: viewprofile?.data?.userdetails?.mobileNo ?? '',
                  pincode: viewprofile?.data?.userdetails?.pincode ?? '',
                  dob: viewprofile?.data?.userdetails?.dob,
                  searchOnTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NewPgListScreen(
                          userType: 1,
                          currentLocation: currentCity!,
                        ),
                      ),
                    );
                  },
                  notifyOnTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationScreeng(),
                      ),
                    );
                  },
                  guest: false,
                  sidemenuOnTap: () {
                    _scaffoldKey.currentState?.openDrawer();
                  },
                  name: name!,
                  wowId: wowId!,
                  verificationCount: verificationCount,
                  userRating: overallRatings!,
                  userCount: userCount!,
                  firstName: firstName,
                  lastName: lastname,
                  profileImage: profileImage != null ? profileImage : "",
                  onRoleChange: () {
                    _switchTenantOrOwner();
                  },
                  hoveeId: viewprofile?.data?.userdetails?.whoweId ?? '',
                  viewFav: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const MyWishlists(
                                isLoggedIn: true,
                              )),
                    );
                  },
                  favouritesCount: favouritesCount,
                  selectedTab: filterProvider.category ?? selectedTab,
                  onTabTap: _onTabTap,
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  color: Colors.transparent,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15.0, vertical: 5),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'Explore PG\'s Nearby',
                              style: AppTextStyles.homeHeading,
                            ),
                          ],
                        ),
                      ),
                      pgListState.homePageTenantPgList.length != 0
                          ? Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              color: Colors.white,
                              height: 235,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  shrinkWrap: true,
                                  itemBuilder: (context, index) {
                                    final property =
                                        pgListState.homePageTenantPgList[index];
                                    currentNearbyIndex = index;
                                    return Container(
                                      width: MediaQuery.sizeOf(context).width *
                                          0.64,
                                      child: PgDetailsContainerHome(
                                          property: property,
                                          onTap: () async {
                                            Get.to(
                                              PgDetailsViewScreen(
                                                propertyId:
                                                    property.property!.id!,
                                                userType: 1,
                                                verificationId: property
                                                        .property!
                                                        .propertyVerifications
                                                        .isNotEmpty
                                                    ? property
                                                        .property!
                                                        .propertyVerifications
                                                        .first
                                                        .id
                                                    : null,
                                                isLoggedIn: true,
                                              ),
                                              transition:
                                                  Transition.rightToLeft,
                                              duration: const Duration(
                                                  milliseconds: 500),
                                            );
                                          },
                                          onFavoriteToggle: () async {
                                            ref
                                                .read(pgListProvider.notifier)
                                                .toggleFavorite(
                                                    property.property?.id ?? 0);
                                          },
                                          onShare: null),
                                    );
                                  },
                                  itemCount:
                                      pgListState.homePageTenantPgList.length,
                                ),
                              ),
                            )
                          : _buildEmptyPropertyState(),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14.0, vertical: 0),
                      child: Text('How Chennai PG works?',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w600,
                            fontSize: 18.px,
                            color: Colors.black,
                          )),
                    ),
                    HorizontalTimeline(
                      user: 1,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 5,
                ),
                if (testimonials.isNotEmpty) ...[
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
                      )),
                ],
                const ShareContainer(),
              ],
            ),
    );
  }

  String formatFirstAmount(String input) {
    // Split the input by ',' to separate each category and amount
    List<String> categories = input.split(',');

    if (categories.isNotEmpty) {
      // Take the first category (e.g., "₹5000-Single--5")
      String firstCategory = categories[0];

      // Split by '-' to extract the amount (e.g., "₹5000")
      List<String> amountParts = firstCategory.split('-');
      if (amountParts.isNotEmpty) {
        String amount = amountParts[0];

        // Format the amount as ₹5000/month
        return "$amount";
      }
    }

    return ""; // Return empty if no valid amount is found
  }

  Widget _buildEmptyPropertyState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.house_rounded,
          size: 150,
        ),
        Text(
          'No nearby PG\'s found',
          style: GoogleFonts.nunito(color: Colors.black, fontSize: 20),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  void _verifyBottomModal(
      int propertyId, String propertyCategory, int verificationId) {
    showModalBottomSheet(
        // useRootNavigator: true,
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(0.0)), // Set border radius
        ),
        builder: (BuildContext context) {
          return VerifyBottom(
            propertyId: propertyId,
            propertyCatyegory: propertyCategory,
            verificationId: verificationId ?? 0,
            onNext: () {
              showModalBottomSheet(
                backgroundColor: Colors.transparent,
                context: context,
                isScrollControlled: true,
                isDismissible: false,
                shape: const RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(0.0)),
                ),
                builder: (BuildContext context) {
                  return VerifyPersonalModal(
                    isResubmit: false,
                    propertyId: propertyId,
                    propertyCatyegory: propertyCategory,
                    resubmitCount: 0,
                  );
                },
              );
            },
          );
        });
  }
}

class SampleHeader extends riverpod.ConsumerWidget {
  SampleHeader(
      {super.key,
      required this.userShortName,
      required this.searchOnTap,
      required this.notifyOnTap,
      required this.guest,
      required this.tenant,
      required this.sidemenuOnTap,
      required this.name,
      required this.wowId,
      required this.userRating,
      required this.userCount,
      required this.profileImage,
      required this.onRoleChange,
      required this.currentCity,
      this.firstName,
      this.lastName,
      this.phone,
      this.dob,
      required this.hoveeId,
      this.pincode,
      required this.viewFav,
      required this.favouritesCount,
      required this.Subname,
      required this.colorCode,
      this.image,
      this.verificationCount,
      required this.selectedTab,
      required this.onTabTap,
      required this.tamilNaduDistricts,
      required this.selectedDistrict,
      required this.currentLat,
      required this.currentLong,
      required this.onDistrictChanged,
      required this.isLoadingLocation});

  final String userShortName;
  final String name;
  final String wowId;
  String currentCity;

  final bool guest;
  final bool tenant;
  final VoidCallback searchOnTap;
  final VoidCallback sidemenuOnTap;
  final VoidCallback notifyOnTap;
  final String userRating;
  final int userCount;
  final String profileImage;
  final VoidCallback onRoleChange;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? dob;
  final String? pincode;
  final int favouritesCount;
  final String hoveeId;
  final VoidCallback viewFav;
  final String? Subname, colorCode, image;
  final Map<String, dynamic>? verificationCount;
  final String selectedTab;
  final Function(String, int) onTabTap;
  final List<District> tamilNaduDistricts;
  District selectedDistrict;
  double currentLat;
  double currentLong;
  final Function(District) onDistrictChanged;
  final bool isLoadingLocation;

  @override
  Widget build(BuildContext context, riverpod.WidgetRef ref) {
    final filterProvider = Provider.of<FilterProvider>(context);
    double roundedValue;
    try {
      double doubleValue = double.parse(userRating.toString());
      roundedValue = doubleValue;
    } catch (e) {
      roundedValue = 0; // Default value in case of conversion failure
      print("Error parsing userRating: $e");
    }
    return Stack(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  // crossAxisAlignment: CrossAxisAlignment.center,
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
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: FavouritesIcon(
                        onTap: () {
                          viewFav();
                        },
                      ),
                    ),
                    const SizedBox(
                      width: 2,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: NotificationBellIcon(
                        notificationCount: ref.watch(pgListProvider.select(
                          (value) => value.notificationCount,
                        )),
                        isOwner: false,
                        onTap: () {
                          notifyOnTap();
                        },
                      ),
                    ),
                  ],
                )
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Hi, Looking for a place in",
                          style:
                              TextStyle(fontSize: 14, color: Colors.grey[600]),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              color: AppColors.primary_color,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 10),
                                width: 140,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(selectedDistrict.name),
                                // isLoadingLocation
                                //     ? const Padding(
                                //         padding:
                                //             EdgeInsets.symmetric(horizontal: 8),
                                //         child: Text(
                                //           "Detecting location...",
                                //           style: TextStyle(fontSize: 12),
                                //         ),
                                //       )
                                //     : DropdownButtonHideUnderline(
                                //         child: DropdownButton2<District>(
                                //           isExpanded: true,
                                //           hint: const Text(
                                //             'Select District',
                                //             style: TextStyle(fontSize: 14),
                                //           ),
                                //           value: selectedDistrict,
                                //           items: tamilNaduDistricts
                                //               .map((District district) {
                                //             return DropdownMenuItem<District>(
                                //               value: district,
                                //               child: Text(
                                //                 district.name,
                                //                 style: const TextStyle(
                                //                   fontSize: 14,
                                //                 ),
                                //               ),
                                //             );
                                //           }).toList(),
                                //           onChanged: (District? newValue) {
                                //             if (newValue != null) {
                                //               onDistrictChanged(newValue);
                                //             }
                                //           },
                                //           buttonStyleData: ButtonStyleData(
                                //             height: 40,
                                //             padding: const EdgeInsets.all(4),
                                //             decoration: BoxDecoration(
                                //               borderRadius:
                                //                   BorderRadius.circular(8),
                                //               color: Colors.white,
                                //             ),
                                //           ),
                                //           iconStyleData: const IconStyleData(
                                //             icon: Icon(Icons.arrow_drop_down,
                                //                 color: AppColors.secondary_color),
                                //           ),
                                //           dropdownStyleData: DropdownStyleData(
                                //             maxHeight:
                                //                 200, // 👈 Set your dropdown height here
                                //             decoration: BoxDecoration(
                                //               borderRadius:
                                //                   BorderRadius.circular(8),
                                //               color: Colors.white,
                                //             ),
                                //             scrollbarTheme: ScrollbarThemeData(
                                //               radius: const Radius.circular(40),
                                //               thickness:
                                //                   WidgetStateProperty.all(6),
                                //               thumbVisibility:
                                //                   WidgetStateProperty.all(true),
                                //             ),
                                //           ),
                                //           menuItemStyleData:
                                //               const MenuItemStyleData(
                                //             height: 40,
                                //             padding: EdgeInsets.all(4),
                                //           ),
                                //         ),
                                //       ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const CustomizePgRequestPage(
                                      userType: 1,
                                    )));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.app_primary_color,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Customize PG🏠",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            InkWell(
              onTap: searchOnTap,
              child: Container(
                height: 50,
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                  border: const Border(
                    top: BorderSide(color: AppColors.app_primary_color),
                    left: BorderSide(
                      color: AppColors.app_primary_color,
                      width: 1.0,
                    ),
                    bottom: BorderSide(
                      color: AppColors.app_primary_color,
                      width: 1.0,
                    ),
                    right: BorderSide(color: AppColors.app_primary_color),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Search by City or location',
                      style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 16,
                          fontWeight: FontWeight.w500),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.app_primary_color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 5, horizontal: 5),
                      child: SvgPicture.asset(
                        'assets/sidemenu/Search icon.svg',
                        height: 30,
                        width: 30,
                        color: Colors.white,
                        // You can use this to color the SVG, if needed
                      ),
                    )
                    // Image.asset(
                    //   'assets/Vector (7).png',
                    //   color: AppColors.secondary_color,
                    // ),
                  ],
                ),
              ),
            ),
            const SizedBox(
              height: 15,
            ),
            const SizedBox(
              height: 6,
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildTab({
    required String image,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? label != 'PG'
                  ? AppColors.secondary_color
                  : const Color(0XFF3656C8)
              : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: selected
              ? Border.all(color: AppColors.secondary_color)
              : const Border(
                  top: BorderSide(color: AppColors.secondary_color),
                  left: BorderSide(color: AppColors.secondary_color),
                  right: BorderSide(
                      color: AppColors.secondary_color), // Top border only
                ),
          boxShadow: selected
              ? [
                  BoxShadow(
                      color: Colors.orange.withOpacity(0.3), blurRadius: 6)
                ]
              : [],
        ),
        child: Row(
          children: [
            // Icon(
            //   icon,
            //   color: selected
            //       ? Colors.white
            //       : AppColors
            //           .secondary_color, // Use AppColors.secondary_color if needed
            //   size: 20,
            // ),
            SvgPicture.asset(
              image,
              color: selected ? Colors.white : AppColors.secondary_color,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.secondary_color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class District {
  final String name;
  final double latitude;
  final double longitude;

  District(
      {required this.name, required this.latitude, required this.longitude});
}
