import 'dart:convert';

import 'package:animated_text_kit/animated_text_kit.dart'
    show AnimatedTextKit, TypewriterAnimatedText;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart';

import 'package:geolocator/geolocator.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/guestHomeModal.dart';

import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/new_nearby_container.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';

import 'package:who_we/view/notification_screen.dart';
import 'package:who_we/view/property_listing.dart';
import 'package:who_we/view/propertydetails.dart';
import 'package:who_we/view/sample_sidemenu.dart';

import 'package:who_we/widgets/caraousalLoader.dart';
import 'package:who_we/widgets/customLoader.dart';
import 'package:who_we/widgets/gifController.dart';
import 'package:who_we/widgets/stepperForRent.dart';
import 'package:who_we/widgets/testmonialsContainer.dart';

class NewGuestHomeScreen extends StatefulWidget {
  const NewGuestHomeScreen({super.key});

  @override
  State<NewGuestHomeScreen> createState() => _NewGuestHomeScreenState();
}

class _NewGuestHomeScreenState extends State<NewGuestHomeScreen> {
  final controller = PageController(viewportFraction: 1.0);
  final PageController _pageController = PageController();
  final PageController _stepController = PageController();
  int _currentPage = 0;
  int _backButtonPressedCount = 0;

  bool isFav = false;

  // void _searchBottomModal(BuildContext context) {
  //   showModalBottomSheet(
  //       // useRootNavigator: true,
  //       barrierColor: Colors.black.withOpacity(0.8),
  //       context: context,
  //       isScrollControlled: true,
  //       shape: const RoundedRectangleBorder(
  //         borderRadius: BorderRadius.vertical(
  //             top: Radius.circular(0.0)), // Set border radius
  //       ),
  //       builder: (BuildContext context) {
  //         return SearchModal(
  //           userType: 0,
  //           currentLocation: cityName!,
  //         );
  //       });
  // }

  // late VideoPlayerController _controller;
  double latitudeL = 0.0;
  double longitudeL = 0.0;
  bool _isLoading = false;
  String? backgroundImage = "";
  List<GuestBanners> homeBanners = [];
  List<GNearbyProperty> nearByProperties = [];
  bool isGuest = false;
  bool _welcomeModalShown = false;
  final PageController _stepsController = PageController();
  int notificationCount = 0;
  int currentNearbyIndex = 0;
  final ScrollController _scrollController = ScrollController();
  double _scrollProgress = 0.0;

  // final List<StepModal> stepsRent = [
  //   StepModal(
  //     title: 'Registration',
  //     description: 'Lorem Ipsum',
  //     icon: Icons.edit, stepvalue: 'Step 1',
  //   ),
  //   StepModal(
  //     title: 'Property Selection',
  //     description: 'Lorem Ipsum',
  //     icon: Icons.home,
  //     stepvalue: 'Step 2',
  //   ),
  //   StepModal(
  //     title: 'Agreement',
  //     description: 'Lorem Ipsum',
  //     icon: Icons.search,
  //     stepvalue: 'Step 3',
  //   ),
  // ];
  int _currentSteps = 0;
  int _selectedStep = -1;
  String? cityName = "";
  List<Testimonials> testimonials = [];

  bool? isSelected;

  // void _viewAll() {
  //   if (_currentSteps < stepsRent.length - 1) {
  //     _stepsController.animateToPage(
  //       _currentSteps + 1,
  //       duration: Duration(milliseconds: 300),
  //       curve: Curves.easeInOut,
  //     );
  //   }
  // }

  @override
  void initState() {
    print('guest home screen');
    _stepController.addListener(() {
      setState(() {
        _currentSteps = _stepController.page!.round();
      });
    });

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
    // _getLocation();
    _initializeData();

    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   Future.delayed(Duration(milliseconds: 500), () {
    //     if (!_welcomeModalShown || !_scaffoldKey.currentState!.isDrawerOpen) {
    //       _welcomeBottomModal(context);
    //       setState(() {
    //         _welcomeModalShown = true;
    //       });
    //     }
    //   });
    // });

    super.initState();
  }

  Future<void> _initializeData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // await _getLocation();
      // await _getProfileData();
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

  Future<void> _getHomeData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? latitute = prefs.getString("Lat");
    String? longitute = prefs.getString("Long");

    setState(() {
      isGuest = prefs.getBool("isLoggedIn") == true;
      latitudeL = double.parse(latitute!);
      longitudeL = double.parse(longitute!);
    });
    String? jsonSplash = prefs.getString('testimonials');

    if (jsonSplash != null) {
      List<dynamic> testimonialsData = jsonDecode(jsonSplash);

      setState(() {
        testimonials =
            testimonialsData.map((map) => Testimonials.fromJson(map)).toList();
      });
    }

    await WebService.getGuestHome(
            latitudeL.toString(), longitudeL.toString(), context)
        .then((value) {
      setState(() {
        backgroundImage = value.data.homepageImage.image;
        homeBanners = value.data.banners;
        nearByProperties = value.data.nearbyProperties;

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
  //     await _getCityName(latitude, longitude);

  //     setState(() {
  //       latitudeL = latitude;
  //       longitudeL = longitude;
  //     });

  //     // _getHomeData();
  //     // print('initialized');
  //   } catch (e) {
  //     print(e);
  //     setState(() {});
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

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      bool locationServiceRequest = await Geolocator.openLocationSettings();
      if (!locationServiceRequest) {
        throw 'Location services are disabled.';
      }
      // Wait for the user to enable location services
      await Future.delayed(Duration(seconds: 1));
      // throw 'Location services are disabled.';
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Location permissions are denied';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw 'Location permissions are permanently denied, we cannot request permissions.';
    }

    return await Geolocator.getCurrentPosition();
  }

  GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool tenant = false;
  bool owner = false;

  List<String> title = [
    'Registration',
    'Verification',
    'Search',
    'Enrollments',
    'Ratings',
    'Subscription'
  ];
  // List<String> steps = [
  //   'Step 1',
  //   'Step 2',
  //   'Step 3',
  //   'Step 4',
  //   'Step 5',
  //   'Step 6'
  // ];
  List<String> icons = [
    'assets/icons/Enrollment.png',
    'assets/property 1.png',
    'assets/Vector (6).png',
    'assets/icons/Enrollment.png',
    'assets/property 1.png',
    'assets/Vector (6).png'
  ];

  String selectedTab = "Home";

  void _onTabTap(String label) {
    if (label != "Home") {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => LoginSignup())); // Navigate to Login page
    }
    setState(() {
      selectedTab = label;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

   final TapGestureRecognizer _tapRecognizer = TapGestureRecognizer();

  @override
  Widget build(BuildContext context) {
    final activeBanners = homeBanners.where((banner) => banner.isActive == 1 && banner.category == "app").toList();
    return Scaffold(
      key: _scaffoldKey,
      drawer: SideMenu(
        isOwner: owner,
        isTenant: tenant,
        openLoginModal: () {
          Navigator.push(
              context, MaterialPageRoute(builder: (context) => LoginSignup()));
          // _loginBottomModal(context);
        },
        profileName: '',
        profileImage: '',
        currentLocation: cityName!,
      ),
      body: _isLoading
          ? CustomLoader()
          : ListView(
              children: [
                SampleHeader(
                  searchOnTap: () async {
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    await prefs.setInt('selectedPropertyType', -1);
                    await prefs.setInt('selectedBhkType', -1);
                    await prefs.setInt('selectedFurnishing', -1);
                    await prefs.setInt('selectedTenantType', -1);
                    await prefs.setInt('selectedAvailability', -1);
                    await prefs.setInt('selectedMinPrice', 0);
                    await prefs.setInt('selectedMaxPrice', 1000000);
                    await prefs.setString('selectedCategory', "");
                    await prefs.setString('selectedRange', "");
                    await prefs.setString('selectedDisabled', "");
                    await prefs.setInt('selectedRating', 0);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => PropertyListing(
                                userType: 0, currentlocation: cityName!)));
                  },
                  notifyOnTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => NotificationScreeng()));
                  },
                  guest: true,
                  sidemenuOnTap: () {
                    _scaffoldKey.currentState?.openDrawer();
                  },
                  currentLocation: cityName!,
                  selectedTab: selectedTab,
                  onTabTap: _onTabTap,
                ),
                Container(
                  height: 116,
                  // color: Colors.amber,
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
                              builder: (context) => LoginSignup()));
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
                    userType: 3,
                  ),
                ),
                SizedBox(height: 10),
                // Padding(
                //   padding: const EdgeInsets.symmetric(
                //     horizontal: 10.0,
                //   ),
                //   child: Row(
                //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //     children: [
                //       Text(
                //         'How hovee renting works',
                //         style: AppTextStyles.homeHeading,
                //       ),
                //       GestureDetector(
                //         onTap: () {
                //           Navigator.push(
                //               context,
                //               MaterialPageRoute(
                //                   builder: (context) => LoginSignup()));
                //         },
                //         child: Text(
                //           'View all',
                //           style: AppTextStyles.rentAmount,
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8),
                      child: Text(
                      'How hovee Rent works',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w600,
                          fontSize: 16.px,
                          color: Colors.black,
                        )
                                        ),
                    ),
                    Container(
                        padding: EdgeInsets.symmetric(horizontal:10),
                        //height: MediaQuery.of(context).size.height * 0.12,
                        decoration: BoxDecoration(
                           image: DecorationImage(
                               colorFilter: ColorFilter.mode(
                              Colors.white.withOpacity(0.4), // Adjust opacity to make it lighter
                              BlendMode.srcATop,
                            ),
                                  image: AssetImage("assets/home_bg.jpg",),
                                 // fit: BoxFit.contain,
                                ),
                        ),
                        child: HorizontalTimeline()),
                  ],
                ),
                 //zedBox(height: 5),

               Container(
                width: MediaQuery.of(context).size.width,
      color: Color(0xFFFFE8C9),
      padding: const EdgeInsets.symmetric( vertical: 5,horizontal: 14),
      child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
        children: [
         RichText(
      text: TextSpan(
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: Color(0xff50350E),
        ),
        children: [
          const TextSpan(text: "List Your Property. "),
          TextSpan(
            text: "Welcome your next tenant",
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 14,
              color: Color(0xff50350E),
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => LoginSignup()));
            }
          ),
        ],
      ),
    ),
          const SizedBox(width: 10),
          Image.asset(
                  'assets/List_your_property_side_image.png', // <-- your house image asset
                  fit: BoxFit.cover,
                  height  : 35
                ),
          // Image.asset(
          //   'assets/clipboard_icon.png', // Add your image to assets and set path in pubspec.yaml
          //   height: 40,
          //   width: 40,
          // ),
        ],
      ),
    ),
                if (nearByProperties.length != 0)
                  Container(
                    color: Color(0xFFF7F7F7),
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
                                style: AppTextStyles.heading18,
                              ),
                              // InkWell(
                              //   onTap: () {
                                  // Navigator.push(
                                  //     context,
                                  //     MaterialPageRoute(
                                  //         builder: (context) => PropertyListing(
                                  //               userType: 0,
                                  //               currentlocation: cityName!,
                                  //             )));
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
                          height: MediaQuery.sizeOf(context).height * 0.27,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              shrinkWrap: true,
                              controller: _scrollController,
                              itemBuilder: (context, index) {
                                final property = nearByProperties[index];
                                var category =
                                    nearByProperties[index].property!.category;
                                bool isFav = false;
                                currentNearbyIndex = index;
                                return Container(
                                  width: MediaQuery.sizeOf(context).width * 0.7,
                                  child: InkWell(
                                    onTap: () {
                                          Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => LoginSignup(
                  
                                              )));
                                    },
                                    child: NewNearbyContainer(
                                      isFavourite: isFav,
                                      tapToFav: () {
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
                                      },
                                      isEnroll: false,
                                      rent: category == "PG"
                                          ? formatFirstAmount(
                                              property.property!.pgrent ?? "")
                                          : property.property!.expectedRent!,
                                      shortName:
                                          property.property!.propertyName!,
                                      city: '${property.city!}' + '.',
                                      propertyImage:
                                          property.property!.media.isEmpty
                                              ? ""
                                              : property
                                                  .property!.media[0].filePath!,
                                      propertySize: category == "PG"
                                          ? ""
                                          : property.property!.size!,
                                      buttonValue: 'Show contacts',
                                      verificationStatus: 0,
                                      propertyType: category!,
                                      area: '${property.area!}',
                                      category:
                                          property.property!.preferredgender!,
                                      index: index, overallRating: property.property!.overallRating,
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
                              // progress: _scrollProgress
                            ),
                          ),
                          SizedBox(height: 10),
                      ],
                    ),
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
                    )),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      "assets/App-Bottom-Design_final.png",
                      fit: BoxFit.fill,
                    ),
                  ),
                )
                
                
                // Image.asset("assets/bottommenu/App-Bottom-Design.png")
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
}

class SampleHeader extends StatelessWidget {
  const SampleHeader({
    super.key,
    required this.searchOnTap,
    required this.notifyOnTap,
    required this.guest,
    required this.sidemenuOnTap,
    required this.currentLocation,
    required this.selectedTab,
    required this.onTabTap,
  });

  final bool guest;
  final VoidCallback searchOnTap;
  final VoidCallback sidemenuOnTap;
  final VoidCallback notifyOnTap;
  final String currentLocation;
  final String selectedTab;
  final Function(String) onTabTap;

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned.fill(
        child: Image.asset(
          'assets/decorationImage/Home_layer copy.png',
          fit: BoxFit.cover,
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                    onTap: sidemenuOnTap,
                    child: Container(
                      height: 40,
                      width: 40,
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
                  width: 5,
                ),
                LogoGif(),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 8.0),
              child: Row(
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
                          if (!guest)
                            Text(
                              'Hello!',
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  color: Colors.black),
                            )
                          else
                            Icon(
                              Icons.location_on_rounded,
                              color: AppColors.primary_color,
                            ),
                          SizedBox(
                            width: 5,
                          ),
                          Text(
                            '$currentLocation',
                            style: GoogleFonts.nunito(
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: AppColors.secondary_color,
  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => LoginSignup()));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF2643C4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      "+ Post property",
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                ],
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  _buildTab(
                    image: 'assets/Home_Icon_before_selection.svg',
                    label: "Home",
                    selected: selectedTab == "Home",
                    onTap: () => onTabTap("Home"),
                  ),
                  SizedBox(
                    width: 8
                  ),
                  _buildTab(
                    image: 'assets/Commercial_Icon_before_selection.svg',
                    label: "Commercial",
                    selected: selectedTab == "Commercial",
                    onTap: () => onTabTap("Commercial"),
                  ),
                   SizedBox(
                    width: 8,
                  ),
                  _buildTab(
                    image: 'assets/PG_Icon_before_selection.svg',
                    label: "PG",
                    selected: selectedTab == "PG",
                    onTap: () => onTabTap("PG"),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 8.0),
              child: InkWell(
                onTap: searchOnTap,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white,
                     border: Border(
                top: BorderSide(
                  color:
                       AppColors.primary_color
                      
                ),
                left: BorderSide(
                  color:  AppColors.primary_color
                      ,
                  width: 1.0,
                ),
                bottom: BorderSide(
                  color:  AppColors.primary_color
                      ,
                  width: 1.0,
                ),
                right: BorderSide.none, // No bottom border
              ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AnimatedTextKit(
                        pause: Duration(milliseconds: 500),
                        repeatForever: true,
                        isRepeatingAnimation: true,
                        animatedTexts: [
                          TypewriterAnimatedText(
                            'Search by City, Location, landmark',
                            speed: Duration(milliseconds: 300),
                          ),
                        ],
                        onTap: () {
                          print("Tap Event");
                        },
                      ),
                      Container(
                        //
                        decoration: BoxDecoration(
                            color: AppColors.secondary_color,
                            borderRadius: BorderRadius.circular(4)),
                        padding: EdgeInsets.all(8),
                        child: SvgPicture.asset(
                          'assets/sidemenu/Search icon.svg',
                          height: 22,
                          width: 22,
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
            ),
            // Padding(
            //   padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
            //   child: Column(
            //     children: [
            //       Padding(
            //         padding: const EdgeInsets.symmetric(
            //             horizontal: 10.0, vertical: 0),
            //         child: Align(
            //           alignment: Alignment.centerLeft,
            //           child: Text(
            //             'Our offers',
            //             style: AppTextStyles.homeHeading,
            //           ),
            //         ),
            //       ),
            //       Padding(
            //         padding: const EdgeInsets.only(bottom: 0, top: 10),
            //         child: Row(
            //           mainAxisAlignment: MainAxisAlignment.spaceAround,
            //           children: [
            //             _buildOption(
            //                 iconPath: "assets/sampleUse/Whatweoffer_rent.svg",
            //                 text: 'rent',
            //                 color: AppColors.secondary_color,
            //                 backgroundColor1: Colors.white,
            //                 backgroundColor2: Colors.white),
            //             _buildOption(
            //                 iconPath:
            //                     "assets/sampleUse/Whatweoffer_attendance.svg",
            //                 text: 'attendance',
            //                 color: Color.fromRGBO(186, 1, 97, 1),
            //                 borderColor: AppColors.secondary_color,
            //                 textColor: Colors.white,
            //                 backgroundColor1: Colors.white,
            //                 backgroundColor2: Colors.white),
            //             _buildOption(
            //                 iconPath: "assets/sampleUse/Whatweoffer_ride.svg",
            //                 text: 'ride',
            //                 color: Colors.black,
            //                 borderColor: AppColors.secondary_color,
            //                 textColor: Colors.white,
            //                 backgroundColor1: Colors.white,
            //                 backgroundColor2: Colors.white),
            //           ],
            //         ),
            //       )
            //     ],
            //   ),
            // ),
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
          color: selected ? AppColors.secondary_color : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: selected
              ? Border.all(color: AppColors.secondary_color)
              : const Border(
                  top: BorderSide(color: AppColors.secondary_color),
                  left: BorderSide(color: AppColors.secondary_color),
                  right: BorderSide(
                      color: AppColors.secondary_color), // Top border only
                ),
          // boxShadow: selected
          //     ? [
          //         BoxShadow(
          //             color: Colors.orange.withOpacity(0.3), blurRadius: 6)
          //       ]
          //     : [],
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
            SvgPicture.asset(image,color: selected ? Colors.white : AppColors.secondary_color,),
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
