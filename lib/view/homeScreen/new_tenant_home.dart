import 'dart:convert';

import 'package:animated_text_kit/animated_text_kit.dart'
    show AnimatedTextController, AnimatedTextKit, TypewriterAnimatedText;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart';

import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';

import 'package:who_we/modal/tenantHomeModal.dart';

import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';

import 'package:who_we/utils/new_nearby_container.dart';

import 'package:who_we/view/bottom_modals/switchTenantorOwner.dart';
import 'package:who_we/view/bottom_modals/verifyBottommodel.dart';
import 'package:who_we/view/chat_screen/chat_screen.dart';
import 'package:who_we/view/chat_screen/customer_chat_screen.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/notification_screen.dart';
import 'package:who_we/view/property_listing.dart';
import 'package:who_we/view/propertydetails.dart';
import 'package:who_we/view/sample_sidemenu.dart';
import 'package:who_we/view/verification/verifyPersonalModal.dart';
import 'package:who_we/view/wishList.dart';
import 'package:who_we/viewmodal/searchFilter_view_modal.dart';
import 'package:who_we/widgets/caraousalLoader.dart';
import 'package:who_we/widgets/customLoader.dart';
import 'package:who_we/widgets/favouritresIcon.dart';
import 'package:who_we/widgets/gifController.dart';
import 'package:who_we/widgets/notificationIcon.dart';
import 'package:who_we/widgets/stepperForRent.dart';
import 'package:who_we/widgets/testmonialsContainer.dart';
import 'package:who_we/widgets/user_home_profile.dart';

final RouteObserver<PageRoute> routeOwnerObserver = RouteObserver<PageRoute>();

class NewTenantHomeScreen extends StatefulWidget {
  const NewTenantHomeScreen({super.key});

  @override
  State<NewTenantHomeScreen> createState() => _NewTenantHomeScreenState();
}

class _NewTenantHomeScreenState extends State<NewTenantHomeScreen>
    with RouteAware {
  ViewProfileResponse? viewprofile;
  String profileImage = "";

  double latitudeL = 0.0;
  double longitudeL = 0.0;
  bool _isLoading = true;
  String? backgroundImage = "";
  String? name = "";
  String? wowId = "";
  List<Banners> homeBanners = [];
  List<NearbyProperty> nearByProperties = [];
  List<PropertyType> propertyTypes = [];
  List<BHK> bhkTypes = [];
  String firstName = "";
  String lastname = "";
  // UserDetails? userDetails;
  int? userCount = 0;
  String? overallRatings = "";
  String? cityName = "";
  List<Testimonials> testimonials = [];
  int notificationCount = 0;
  int favouritesCount = 0;
  Map<String, dynamic>? verificationCount;

  final PageController _pageController = PageController();
  int _currentPage = 0;
  String? Subname, colorCode, image;
  Map<String, dynamic>? postPropertyCount;

  int currentNearbyIndex = 0;
  final ScrollController _scrollController = ScrollController();
  double _scrollProgress = 0.0;

  Future<int> fetchPostFav(int propertyId) async {
    final value = await WebService.postFavourite(propertyId);
    return value;
  }

  @override
  void initState() {
    print('tennt home screen');
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page!.round();
      });
    });
    _scrollController.addListener(() {
      if (_scrollController.hasClients) {
        double maxScroll = _scrollController.position.maxScrollExtent;
        double currentScroll = _scrollController.position.pixels;
        setState(() {
          _scrollProgress = maxScroll > 0 ? currentScroll / maxScroll : 0.0;
        });
      }
    });
    _initializeData();
    // _getLocation();
    super.initState();
  }

  Future<void> _initializeData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // await _getLocation();
      await _getProfileData();
      await _getHomeData();
      await _getCityName(latitudeL, longitudeL);
    } catch (e) {
      print('Error initializing data: $e');
    } finally {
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
      prefs.setString("planName",Subname! );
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
      print('true');
      setState(() {
        _isLoading = true;
        print('details====>${value.data.banners.length}');
        //  profileImage = value.data!.userDetails!.profileImages;
        backgroundImage = value.data.homepageImage.image;
        homeBanners = value.data.banners;
        nearByProperties = value.data.nearbyProperties;
        notificationCount = value.data.notificationCount;
        favouritesCount = value.data.favouritescount;
        // userDetails = value.data.userDetails!;
        print("checking the values of userdetails====>${notificationCount}");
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

  // Future<void> _getLocation() async {
  //   setState(() {
  //     _isLoading = true;
  //   });
  //   try {
  //     Position position = await _determinePosition();
  //     double latitude = position.latitude;
  //     double longitude = position.longitude;
  //     print('Latitude: $latitude, Longitude: $longitude');

  //     setState(() {
  //       latitudeL = latitude;
  //       longitudeL = longitude;
  //     });
  //     await _getCityName(latitude, longitude);
  //     print('initialized');
  //     // setState(() {
  //     //   _isLoading = true;
  //     // });
  //     // _getProfileData();
  //     // _getHomeData();
  //   } catch (e) {
  //     print(e);
  //     // setState(() {});
  //   }finally {
  //     setState(() {
  //       _isLoading = false;
  //     });
  //   }
  // }

  Future<void> _getCityName(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        setState(() {
          cityName = place.locality;
        });
        print('City: $cityName');
      }
    } catch (e) {
      print(e);
    }
  }

  // Future<Position> _determinePosition() async {
  //   bool serviceEnabled;
  //   LocationPermission permission;

  //   serviceEnabled = await Geolocator.isLocationServiceEnabled();
  //   if (!serviceEnabled) {
  //     bool locationServiceRequest = await Geolocator.openLocationSettings();
  //     if (!locationServiceRequest) {
  //       throw 'Location services are disabled.';
  //     }
  //     // Wait for the user to enable location services
  //     await Future.delayed(Duration(seconds: 1));
  //   }

  //   permission = await Geolocator.checkPermission();
  //   if (permission == LocationPermission.denied) {
  //     permission = await Geolocator.requestPermission();
  //     if (permission == LocationPermission.denied) {
  //       throw 'Location permissions are denied';
  //     }
  //   }

  //   if (permission == LocationPermission.deniedForever) {
  //     throw 'Location permissions are permanently denied, we cannot request permissions.';
  //   }

  //   return await Geolocator.getCurrentPosition();
  // }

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
        barrierDismissible: false,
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

  @override
  void didPopNext() {
    // Called when the current route has been popped off,
    // and the previous route shows up again.
    setState(() {
      _isLoading = true;
    });
    _getNavigations(context);
    // _initializeData();
  }

  _getNavigations(BuildContext context) async {
    await WebService.changeRole(2).then((value) {
      if (value == 200) {
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => NewDashBoard(
                      isRegistered: true,
                      isTenant: true,
                      isOwner: false,
                      bottomTab: 0,
                    )));
      }
    });
//  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>NewDashBoard(isRegistered: true, isTenant: true, isOwner: false,)));
  }

  Future<void> startChat(BuildContext context) async {
    // User? user = FirebaseAuth.instance.currentUser;
    // if (user == null) return;

    // // Check if customer already has an active chat
    // var existingChat =
    //     await FirebaseFirestore.instance
    //         .collection('chats')
    //         .where('customerId', isEqualTo: user.uid)
    //         .where('isActive', isEqualTo: true)
    //         .limit(1)
    //         .get();

    // if (existingChat.docs.isNotEmpty) {
    //   // Navigate to the existing chat instead of creating a new one
    //   String existingChatId = existingChat.docs.first.id;
    //   Navigator.push(
    //     context,
    //     MaterialPageRoute(builder: (_) => ChatScreen(chatId: existingChatId)),
    //   );
    //   return;
    // }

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
      ).showSnackBar(SnackBar(content: Text("No agents available")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeBanners = homeBanners
        .where((banner) => banner.isActive == 1 && banner.category == "app")
        .toList();
    final filterProvider = Provider.of<FilterProvider>(context);
    return Scaffold(
      key: _scaffoldKey,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          //startChat(context);
          Navigator.push(
              context, MaterialPageRoute(builder: (context) => CustomerChat()));
        },
        backgroundColor: AppColors.secondary_color,
        foregroundColor: Colors.white,
        elevation: 10.0,
        child: Icon(AntDesign.wechat_fill),
      ),
      drawer: SideMenu(
        isOwner: false,
        isTenant: true,
        openLoginModal: () {
          // _loginBottomModal(context);
          Navigator.push(
              context, MaterialPageRoute(builder: (context) => LoginSignup()));
        },
        profileName: name ?? "",
        profileImage: profileImage,
        currentLocation: cityName!,
      ),
      body: _isLoading
          ? CustomLoader()
          : ListView(
              children: [
                
                SampleHeader(
                  Subname: Subname ?? '',
                  image: image ?? '',
                  colorCode: colorCode ?? '',
                  tenant: true,
                  userShortName: name!,
                  phone: viewprofile!.data!.userdetails!.mobileNo,
                  pincode: viewprofile!.data!.userdetails!.pincode,
                  dob: viewprofile!.data!.userdetails!.dob,
                  searchOnTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PropertyListing(
                          userType: 1,
                          currentlocation: cityName!,
                          selectedtab: filterProvider.selectedTab,
                        ),
                      ),
                    );
                  },
                  notifyOnTap: () {
                    print("getting into notificationm");
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NotificationScreeng(),
                      ),
                    );
                  },
                  guest: false,
                  sidemenuOnTap: () {
                    _scaffoldKey.currentState?.openDrawer();
                    // Navigator.push(
                    //     context,
                    //     MaterialPageRoute(
                    //       builder: (context) => SideMenu(
                    //         openLoginModal: () {},
                    //         isOwner: false,
                    //         isTenant: true,
                    //       ),
                    //     ));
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
                  currentCity: cityName!,
                  notificationCount: notificationCount,
                  hoveeId: viewprofile!.data!.userdetails!.whoweId!,
                  viewFav: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => MyWishlists()),
                    );
                  },
                  favouritesCount: favouritesCount,
                  selectedTab: filterProvider.category ?? selectedTab,
                  onTabTap: _onTabTap,
                ),
                SizedBox(
                  height: 12,
                ),
                Container(
                  height: 116,
                  color: Colors.transparent,
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                  // decoration: BoxDecoration(
                  //   borderRadius: BorderRadius.circular(8)
                  // ),
                  // height: ScreenUtils.calculateHeightPercentage(context, 1265),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => PropertyListing(
                                    userType: 1,
                                    currentlocation: cityName!,
                                  )));
                    },
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: activeBanners.length,
                      itemBuilder: (BuildContext context, int index) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            // width: MediaQuery.of(context).size.width * 0.1,
                            // height: 157.px,
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: CachedNetworkImage(
                              imageUrl: activeBanners[index].image,
                              fit: BoxFit.fitWidth,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 19.0,
                  ),
                  child: LoaderIndicator(
                    controller: _pageController,
                    itemCount: activeBanners.length,
                    currentPage: _currentPage,
                    userType: 2,
                  ),
                ),
                SizedBox(height: 10),
                // Padding(
                //   padding:
                //       const EdgeInsets.symmetric(horizontal: 14.0, vertical: 0),
                //   child: Text(
                //     'How hovee Rent works',
                //     style: AppTextStyles.homeHeading,
                //   ),
                // ),
                // SizedBox(height: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14.0, vertical: 8),
                      child: Text('How hovee Rent works?',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w600,
                            fontSize: 18.px,
                            color: Colors.black,
                          )),
                    ),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                      //height: MediaQuery.of(context).size.height * 0.120,
                      decoration: BoxDecoration(
                        color: Color(0XFFF3F6FF),
                        image: DecorationImage(
                          //    colorFilter: ColorFilter.mode(
                          //   Colors.white.withOpacity(0.1), // Adjust opacity to make it lighter
                          //   BlendMode.srcATop,
                          // ),
                          image: AssetImage(
                            "assets/home_bg.jpg",
                          ),
                          // fit: BoxFit.contain,
                        ),
                      ),
                      child: HorizontalTimeline(user: 1,),
                    ),
                  ],
                ),
                SizedBox(
                  height: 5,
                ),

                if (nearByProperties.length != 0)
                  Card(
                    color: Colors.white,
                    shadowColor: Colors.white,
                    // elevation: 10,
                    surfaceTintColor: Colors.white,
                    child: Container(
                      color: Colors.white,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15.0, vertical: 5),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Text(
                                  'Explore Rentals Nearby',
                                  style: AppTextStyles.homeHeading,
                                ),
                                // InkWell(
                                //   onTap: () {
                                //     Navigator.push(
                                //         context,
                                //         MaterialPageRoute(
                                //             builder: (context) =>
                                //                 PropertyListing(
                                //                   userType: 1,
                                //                   currentlocation: cityName!,
                                //                 )));
                                //   },
                                //   child: Text(
                                //     'See all',
                                //     textScaler: TextScaler.linear(1.2),
                                //     style: GoogleFonts.nunito(
                                //         color: AppColors.secondary_color),
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                          Container(
                            color: Colors.white,
                            height: MediaQuery.sizeOf(context).height * 0.27,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                shrinkWrap: true,
                                controller: _scrollController,
                                itemBuilder: (context, index) {
                                  final property = nearByProperties[index];
                                  currentNearbyIndex = index;
                                  //bool isFav = intToBool(property.property!.isFavorite);
                                  var category = nearByProperties[index]
                                      .property!
                                      .category;
                                  return InkWell(
                                    onTap: () async {
                                      SharedPreferences prefs =
                                          await SharedPreferences.getInstance();
                                      bool? isLogggedin =
                                          prefs.getBool('isLoggedIn') ?? false;

                                      // if (property
                                      //         .propertyVerifications.isNotEmpty &&
                                      //     property.propertyVerifications.first
                                      //             .status ==
                                      //         1) {

                                      if (isLogggedin) {
                                        Get.to(
                                          PropertyDetails(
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
                                                  : 0,
                                              rating: property
                                                  .property!.overallRating
                                                  .toString(), isLogggedin: isLogggedin,
                                              // verificationId: property
                                              //         .propertyVerifications
                                              //         .isNotEmpty
                                              //     ? property.propertyVerifications
                                              //         .first.id
                                              //     : 0,
                                              ),
                                          transition: Transition
                                              .rightToLeft, // Choose from various transition options
                                          duration: Duration(milliseconds: 500),
                                        );
                                        // Navigator.push(
                                        //   context,
                                        //   MaterialPageRoute(
                                        //     builder: (context) =>
                                        //         PropertyDetails(
                                        //       propertyId:
                                        //           property.property!.id!,
                                        //       userType: 1,
                                        //       verificationId: property
                                        //               .property!
                                        //               .propertyVerifications!
                                        //               .isNotEmpty
                                        //           ? property
                                        //               .property!
                                        //               .propertyVerifications!
                                        //               .first
                                        //               .id
                                        //           : 0,
                                        //       // verificationId: property
                                        //       //         .propertyVerifications
                                        //       //         .isNotEmpty
                                        //       //     ? property.propertyVerifications
                                        //       //         .first.id
                                        //       //     : 0,
                                        //     ),
                                        //   ),
                                        // );
                                      } else {
                                        Get.to(
                                          LoginSignup(),
                                          transition: Transition
                                              .rightToLeft, // Choose from various transition options
                                          duration: Duration(milliseconds: 500),
                                        );
                                        // Navigator.push(
                                        //     context,
                                        //     MaterialPageRoute(
                                        //         builder: (context) =>
                                        //             LoginSignup()));
                                        // _loginBottomModal(context);
                                      }
                                    },
                                    child: Container(
                                      width: MediaQuery.sizeOf(context).width *
                                          0.64, // Set a width for each item
                                      child: NewNearbyContainer(
                                        isFavourite: intToBool(
                                            nearByProperties[index]
                                                .property!
                                                .isFavorite),
                                        tapToFav: () async {
                                          // setState(() {
                                          //   //isFav = !isFav;
                                          //   if (nearByProperties[index]
                                          //           .property!
                                          //           .isFavorite ==
                                          //       1)
                                          //     nearByProperties[index]
                                          //         .property!
                                          //         .isFavorite = 0;
                                          //   else
                                          //     nearByProperties[index]
                                          //         .property!
                                          //         .isFavorite = 1;
                                          // });
                                          final value = await fetchPostFav(
                                              property.property!.id!);
                                          print("value==>${value}");

                                          if (value == 200) {
                                            setState(() {
                                              //isFav = !isFav;
                                              if (nearByProperties[index]
                                                      .property!
                                                      .isFavorite ==
                                                  1)
                                                nearByProperties[index]
                                                    .property!
                                                    .isFavorite = 0;
                                              else
                                                nearByProperties[index]
                                                    .property!
                                                    .isFavorite = 1;
                                            });
                                            setState(() {});
                                            // _getHomeData();
                                            // Get.offAll(() => NewDashBoard(
                                            //       isRegistered: true,
                                            //       isTenant: true,
                                            //       isOwner: false,
                                            //     ));

                                            // Navigator.pushReplacement(
                                            // context,
                                            // MaterialPageRoute(
                                            //     builder: (context) =>
                                            //         NewDashBoard(
                                            //           isRegistered: true,
                                            //           isTenant: true,
                                            //           isOwner: false,
                                            //         )));
                                          }
                                        },
                                        verification: () async {
                                          // if (property.property!
                                          //     .propertyVerifications.isEmpty)
                                          //   _verifyBottomModal(
                                          //       property.property!.id!,
                                          //       property.property!.category!);
                                           SharedPreferences prefs =
                                          await SharedPreferences.getInstance();
                                                bool? isLogggedin =
                                          prefs.getBool('isLoggedIn') ?? false;
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => PropertyDetails(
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
                                                      : 0,
                                                  rating: property
                                                      .property!.overallRating
                                                      .toString(), isLogggedin: isLogggedin,
                                                  // verificationId: property
                                                  //         .propertyVerifications
                                                  //         .isNotEmpty
                                                  //     ? property.propertyVerifications
                                                  //         .first.id
                                                  //     : 0,
                                                  ),
                                            ),
                                          );
                                        },
                                        isEnroll: false,
                                        rent: category == "PG"
                                            ? formatFirstAmount(
                                                property.property!.pgrent ?? "")
                                            : property.property!.expectedRent!,
                                        shortName:
                                            property.property!.propertyName!,
                                        city: '${property.city!}.',
                                        propertyImage:
                                            property.property!.media.isEmpty
                                                ? ""
                                                : property.property!.media[0]
                                                    .filePath!,
                                        propertySize: category == "PG"
                                            ? ""
                                            : property.property!.size!,
                                        buttonValue: 'Show contacts',
                                        verificationStatus: property.property!
                                                .propertyVerifications.isEmpty
                                            ? 0
                                            : property
                                                .property!
                                                .propertyVerifications
                                                .first
                                                .status!,
                                        propertyType: category!,
                                        area: '${property.area!}.',
                                        category:
                                            property.property!.preferredgender!,
                                        index: index,
                                        overallRating:
                                            property.property!.overallRating,
                                      ),
                                    ),
                                  );
                                },
                                itemCount: nearByProperties.length,
                              ),
                            ),
                          ),
                          SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 19.0,
                            ),
                            child: LoaderIndicator(
                              controller: PageController(),
                              itemCount: nearByProperties.length,
                              currentPage: currentNearbyIndex,
                              userType: 2,
                              progresss: _scrollProgress,
                            ),
                          ),
                          SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),

                // Container(
                //   height: MediaQuery.sizeOf(context).height * 0.3,
                //   child: ListView.builder(
                //     scrollDirection: Axis.horizontal,
                //     shrinkWrap: true,
                //     itemBuilder: (context, index) {
                //       final property = nearByProperties[index];
                //       bool isFav = intToBool(property.property!.isFavorite);
                //       return NewNearbyContainer(
                //         isFavourite: isFav,
                //         tapToFav: () {
                //           setState(() {
                //             isFav = !isFav;
                //           });
                //           print('add to my fav==========');
                //           fetchPostFav(property.property!.id!);
                //           Navigator.pushReplacement(
                //               context,
                //               MaterialPageRoute(
                //                   builder: (context) => NewDashBoard(
                //                       isRegistered: true,
                //                       isTenant: true,
                //                       isOwner: false)));
                //         },
                //         verification: () {
                //           _verifyBottomModal(context, property.property!.id!,
                //               property.property!.category!);
                //         },
                //         isEnroll: false,
                //         rent: property.property!.expectedRent!,
                //         shortName: property.property!.shortName!,
                //         city: '${property.city!}' + '.',
                //         propertyImage: property.property!.media.isEmpty
                //             ? ""
                //             : property.property!.media[0].filePath!,
                //         propertySize: property.property!.size!,
                //         buttonValue: 'Access details',
                //         verificationStatus:
                //             property.property!.propertyVerifications.isEmpty
                //                 ? 0
                //                 : property
                //                     .property!.propertyVerifications.first.status!,
                //       );
                //     },
                //     itemCount: nearByProperties.length,
                //   ),
                // ),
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
                SizedBox(height: 10),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14.0, vertical: 5),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      "assets/App-Bottom-Design_final.png",
                      width: MediaQuery.of(context).size.width,
                      fit: BoxFit.fill,
                    ),
                  ),
                )
                // Image.asset("assets/bottommenu/App-Bottom-Design.png"),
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

class SampleHeader extends StatelessWidget {
  const SampleHeader(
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
      required this.notificationCount,
      required this.viewFav,
      required this.favouritesCount,
      required this.Subname,
      required this.colorCode,
      this.image,
      this.verificationCount,
      required this.selectedTab,
      required this.onTabTap});
  final String userShortName;
  final String name;
  final String wowId;
  final String currentCity;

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
  final int notificationCount;
  final int favouritesCount;
  final String hoveeId;
  final VoidCallback viewFav;
  final String? Subname, colorCode, image;
  final Map<String, dynamic>? verificationCount;
  final String selectedTab;
  final Function(String, int) onTabTap;
  @override
  Widget build(BuildContext context) {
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
      if (tenant)
        Positioned.fill(
          child: Image.asset(
            'assets/decorationImage/Home_layer copy.png',
            fit: BoxFit.cover,
          ),
        ),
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
                              ),
                            ),
                          ),
                        )),
                    SizedBox(
                      width: 3,
                    ),
                    LogoGif()
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: FavoutitesIcon(
                        notificationCount: favouritesCount,
                        isOwner: false,
                        onTap: () {
                          viewFav();
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: NotificationBellIcon(
                        notificationCount: notificationCount,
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

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        Icon(
                          Icons.location_on_rounded,
                          color: AppColors.primary_color,
                        ),
                        SizedBox(
                          width: 5,
                        ),
                        Text('$currentCity',
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: AppColors.secondary_color,
                            )),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 8.0, top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildTab(
                    image: 'assets/Home_Icon_before_selection.svg',
                    label: "Home",
                    selected: selectedTab == "Home",
                    onTap: () async {
                      onTabTap("Home", 1);
                      filterProvider.setSelectedTab(1);
                      if (selectedTab != "Home") {
                        await filterProvider.clearAllFilter();
                        filterProvider.setIsFilter(false);

                      
                         filterProvider.setSelectedTab(1);
                      }
                    },
                  ),
                  _buildTab(
                    image: 'assets/Commercial_Icon_before_selection.svg',
                    label: "Commercial",
                    selected: selectedTab == "Commercial",
                    onTap: () async {
                      onTabTap("Commercial", 2);
                      filterProvider.setSelectedTab(2);
                      if (selectedTab != "Commercial") {
                        await filterProvider.clearAllFilter();
                        filterProvider.setIsFilter(false);
                             filterProvider.setSelectedTab(2);
                      }
                    },
                  ),
                  _buildTab(
                    image: 'assets/PG_Icon_before_selection.svg',
                    label: "PG",
                    selected: selectedTab == "PG",
                    onTap: () async {
                      onTabTap("PG", 3);
                      filterProvider.setSelectedTab(3);
                      if (selectedTab != "PG") {
                        await filterProvider.clearAllFilter();
                        filterProvider.setIsFilter(false);
                             filterProvider.setSelectedTab(3);
                      }
                    },
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 10,
            ),
            InkWell(
              onTap: searchOnTap,
              child: Container(
                height: 50,
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: AppColors.primary_color),
                    left: BorderSide(
                      color: AppColors.primary_color,
                      width: 1.0,
                    ),
                    bottom: BorderSide(
                      color: AppColors.primary_color,
                      width: 1.0,
                    ),
                    right: BorderSide.none, // No bottom border
                  ),
                  // boxShadow: [
                  //   BoxShadow(
                  //     color: Colors.grey.withOpacity(0.5),
                  //     spreadRadius: 5,
                  //     blurRadius: 7,
                  //     offset: Offset(0, 3), // changes position of shadow
                  //   ),
                  // ],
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
                      //
                      decoration: BoxDecoration(
                        color: AppColors.secondary_color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 5, horizontal: 5),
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
            SizedBox(
              height: 15,
            ),
            UserProfileCard(
              firstname: firstName,
              lastName: lastName,
              name: "${name}",
              wowId: wowId,
              roundedValue: roundedValue,
              userCount: userCount,
              profileImage: profileImage,
              onRoleChange: onRoleChange,
              isTenant: true,
              phone: phone,
              pincode: pincode,
              dob: dob,
              hoveeId: hoveeId,
              subname: Subname ?? '',
              image: image ?? '',
              colorCode: colorCode ?? '',
              verificationCount: verificationCount ?? null,
            ),

            SizedBox(
              height: 6,
            ),
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 0),
            //   child: Align(
            //     alignment: Alignment.centerLeft,
            //     child: Text(
            //       'Our offers',
            //       style: AppTextStyles.homeHeading,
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
                  : Color(0XFF3656C8)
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

  Widget _buildOption({
    required String iconPath,
    required String text,
    required Color color,
    Color? borderColor,
    Color? textColor,
    required Color backgroundColor1,
    required Color backgroundColor2,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          // height: 170,
          width: 100,
          padding: EdgeInsets.all(10),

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
                offset: Offset(0, 3), // changes position of shadow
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
                // child: Image.asset(
                //   iconPath,
                //   height: 70,
                // ),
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
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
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
                    gradient: LinearGradient(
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
                    )
                  ],
                ),
              ),
            ),
            Positioned(
                bottom: 5,
                right: MediaQuery.sizeOf(context).width * 0.05,
                child: Image.asset(
                  'assets/animation/image 55.png',
                ))
          ],
        ),
      ),
    );
  }
}
