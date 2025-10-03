import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart';

import 'package:geolocator/geolocator.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/guestHomeModal.dart' as guest;
import 'package:who_we/modal/tenantHomeModal.dart' as tenants;
import 'package:who_we/view/homeScreen/guest_side_menu.dart';
import 'package:who_we/view/homeScreen/share_container.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:who_we/view/propertydetails.dart';

import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/new_nearby_container.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/new_pg_list_screen.dart';

import 'package:who_we/view/notification_screen.dart';
import 'package:who_we/view/pg/pg_details_container_home.dart';
import 'package:who_we/view/property_listing.dart';
import 'package:who_we/view/sample_sidemenu.dart';
import 'package:who_we/view/wishList.dart';

import 'package:who_we/widgets/caraousalLoader.dart';
import 'package:who_we/widgets/customLoader.dart';
import 'package:who_we/widgets/custom_image.dart';
import 'package:who_we/widgets/gifController.dart';
import 'package:who_we/widgets/stepperForRent.dart';
import 'package:who_we/widgets/testmonialsContainer.dart';

import '../pg/customize_pg_request_page.dart';
import '../pg/pg_details_view_screen.dart';

class NewGuestHomeScreen extends ConsumerStatefulWidget {
  const NewGuestHomeScreen({super.key});

  @override
  ConsumerState<NewGuestHomeScreen> createState() => _NewGuestHomeScreenState();
}

class _NewGuestHomeScreenState extends ConsumerState<NewGuestHomeScreen> {
  final controller = PageController(viewportFraction: 1.0);
  final PageController _pageController = PageController();
  final PageController _stepController = PageController();

  bool isFav = false;
  double latitudeL = 0.0;
  double longitudeL = 0.0;
  bool _isLoading = false;
  String? backgroundImage = "";
  bool isGuest = false;
  int notificationCount = 0;
  int currentNearbyIndex = 0;
  final ScrollController _scrollController = ScrollController();
  String? cityName = "";
  List<Testimonials> testimonials = [];
  bool? isSelected;

  @override
  void initState() {
    _initializeData();
    super.initState();
  }

  Future<void> _initializeData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await Future.delayed(Duration.zero);
      ref.read(pgListProvider.notifier).setPropertiesGuest();
      ref.read(pgListProvider.notifier).fetchFavorites();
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
      ref.read(pgListProvider.notifier).setHomeProperties(value
          .data.nearbyProperties
          .where((element) => element.property?.category == 'PG')
          .toList());
      setState(() {
        backgroundImage = value.data.homepageImage.image;
        _isLoading = false;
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
      await Future.delayed(const Duration(seconds: 1));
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
    // if (label != "Home") {
    //   Navigator.push(
    //       context,
    //       MaterialPageRoute(
    //           builder: (context) => LoginSignup())); // Navigate to Login page
    // }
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

  @override
  Widget build(BuildContext context) {
    final nearByProperties = ref.watch(pgListProvider).homePagePgList;
    return Scaffold(
      key: _scaffoldKey,
      drawer: const GuestSideMenu(),
      body: _isLoading
          ? const CustomLoader()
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
                            builder: (context) => NewPgListScreen(
                                  currentLocation: cityName!,
                                  userType: 0,
                                )));
                  },
                  notifyOnTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const NotificationScreeng()));
                  },
                  guest: true,
                  sidemenuOnTap: () {
                    _scaffoldKey.currentState?.openDrawer();
                  },
                  currentLocation: cityName!,
                  selectedTab: selectedTab,
                  onTabTap: _onTabTap,
                ),
                const SizedBox(
                  height: 10,
                ),
                if (nearByProperties.length != 0)
                  Container(
                    color: const Color(0xFFF7F7F7),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15.0, vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                'Explore PG\'s Nearby',
                                style: AppTextStyles.heading18,
                              ),
                            ],
                          ),
                        ),
                        if (nearByProperties.length != 0)
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Container(
                              height: 235,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  shrinkWrap: true,
                                  itemBuilder: (context, index) {
                                    final property = nearByProperties[index];
                                    currentNearbyIndex = index;
                                    return Container(
                                      width: MediaQuery.sizeOf(context).width *
                                          0.7,
                                      child: PgDetailsContainerHome(
                                          property: tenants.NearbyProperty(
                                              id: property.property!.id,
                                              propertyId: null,
                                              property: tenants.Property(
                                                  id: property.id,
                                                  bedrooms: property
                                                      .property?.bedrooms,
                                                  category: property
                                                      .property?.category,
                                                  expectedRent: property
                                                      .property?.expectedRent,
                                                  isActive: property
                                                      .property?.isActive,
                                                  isFavorite: property.property
                                                          ?.isFavorite ??
                                                      0,
                                                  media: [
                                                    tenants.Media(
                                                        id: property.property
                                                            ?.media.first.id,
                                                        propertyId: property
                                                            .property
                                                            ?.media
                                                            .first
                                                            .propertyId,
                                                        filePath: property
                                                            .property
                                                            ?.media
                                                            .first
                                                            .filePath)
                                                  ],
                                                  overallRating: property
                                                          .property
                                                          ?.overallRating ??
                                                      0.0,
                                                  propertyName: property
                                                      .property?.propertyName,
                                                  propertyType: property
                                                      .property?.propertyType,
                                                  shortName: property
                                                      .property?.shortName,
                                                  size: property.property?.size,
                                                  propertyVerifications: [],
                                                  userId:
                                                      property.property?.userId,
                                                  verificationStatus: null,
                                                  foodcategory: property
                                                      .property?.foodcategory,
                                                  foodprovided: property
                                                      .property?.foodprovided,
                                                  pgbedrooms: property
                                                      .property?.pgbedrooms,
                                                  pgdeposit: property
                                                      .property?.pgdeposit,
                                                  pgrent:
                                                      property.property?.pgrent,
                                                  preferredgender: property
                                                      .property
                                                      ?.preferredgender,
                                                  roomcategory: property
                                                      .property?.roomcategory),
                                              area: property.area,
                                              city: property.city,
                                              country: property.country,
                                              pincode: property.pincode,
                                              state: property.state,
                                              street: property.street,
                                              address: property.address),
                                          onTap: () async {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    PgDetailsViewScreen(
                                                  propertyId:
                                                      property.propertyId!,
                                                  userType: 0,
                                                  isLoggedIn: false,
                                                ),
                                              ),
                                            );
                                          },
                                          onFavoriteToggle: () {
                                            ref
                                                .read(pgListProvider.notifier)
                                                .toggleFavoriteGuest(
                                                    property.property?.id ?? 0,
                                                    property.property
                                                            ?.propertyName ??
                                                        '',
                                                    '',
                                                    property.area ?? '',
                                                    property.property?.media
                                                            .first.filePath ??
                                                        '',
                                                    property.property
                                                            ?.overallRating
                                                            .toString() ??
                                                        '',
                                                    property.property?.pgrent
                                                            ?.split('-')
                                                            .firstOrNull ??
                                                        '',
                                                    [
                                                  property.property
                                                          ?.roomcategory ??
                                                      ''
                                                ]);
                                          },
                                          onShare: null),
                                    );
                                  },
                                  itemCount: nearByProperties.length,
                                ),
                              ),
                            ),
                          )
                        else
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.house_rounded,
                                size: 150,
                              ),
                              Text(
                                'No nearby PG\'s found',
                                style: GoogleFonts.nunito(
                                    color: Colors.black, fontSize: 20),
                              ),
                              const SizedBox(height: 20),
                            ],
                          )
                      ],
                    ),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14.0, vertical: 8),
                      child: Text('How Chennai PG works?',
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w600,
                            fontSize: 18.px,
                            color: Colors.black,
                          )),
                    ),
                    HorizontalTimeline(
                      user: 3,
                    ),
                  ],
                ),
                //zedBox(height: 5),
                SizedBox(height: 5.px),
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
}

class SampleHeader extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(children: [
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
                            color: AppColors.app_primary_color,
                          ),
                        ),
                      ),
                    )),
                const SizedBox(
                  width: 3,
                ),
                const CustomImage(height: 55),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            iconSize: 30,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const MyWishlists(
                                    isLoggedIn: false,
                                  ),
                                ),
                              );
                            },
                            icon: Icon(
                              ref
                                      .watch(pgListProvider)
                                      .favoriteProperties
                                      .isEmpty
                                  ? Icons.favorite_outline_sharp
                                  : Icons.favorite,
                              color: AppColors.app_primary_color,
                              size: 35,
                            ),
                          ),
                          if (ref
                                  .watch(pgListProvider)
                                  .favoriteProperties
                                  .length >
                              0)
                            Positioned(
                              right: 4,
                              top: 4,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 18,
                                  minHeight: 18,
                                ),
                                child: Center(
                                  child: Text(
                                    ref
                                        .watch(pgListProvider)
                                        .favoriteProperties
                                        .length
                                        .toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(
                        width: 5,
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const CustomizePgRequestPage(
                                        userType: 0,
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
                          "Customize\n PG🏠",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                )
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
                            const Icon(
                              Icons.location_on_rounded,
                              color: AppColors.primary_color,
                            ),
                          const SizedBox(
                            width: 5,
                          ),
                          Text(
                            '$currentLocation',
                            style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: AppColors.app_primary_color,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            const SizedBox(
              height: 10,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 8.0),
              child: InkWell(
                onTap: searchOnTap,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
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
                      right: BorderSide(
                        color: AppColors.app_primary_color,
                        width: 1.0,
                      ), // No bottom border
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
                            borderRadius: BorderRadius.circular(4)),
                        padding: const EdgeInsets.all(8),
                        child: SvgPicture.asset(
                          'assets/sidemenu/Search icon.svg',
                          height: 22,
                          width: 22,
                          color: Colors.white,
                          // You can use this to color the SVG, if needed
                        ),
                      )
                    ],
                  ),
                ),
              ),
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
        ),
        child: Row(
          children: [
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
