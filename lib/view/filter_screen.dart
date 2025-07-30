import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/keyboardActionUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/tabBarUtils.dart';
import 'package:who_we/view/property_listing.dart';
import 'package:who_we/viewmodal/searchFilter_view_modal.dart';
import 'package:who_we/widgets/placeSearchContainer.dart';

class FilterScreen extends StatefulWidget {
  final int userType;
  final List<String> selectedAreas;
  final String currentLocation;
  final int selectedTab;
  FilterScreen({
    Key? key,
    required this.userType,
    required this.selectedAreas,
    required this.currentLocation,
    required this.selectedTab,
  }) : super(key: key);

  @override
  State<FilterScreen> createState() => FilterScreenState();
}

class FilterScreenState extends State<FilterScreen> {
  // final FilterService filterService = FilterService();
  final List<String> units = ['sqft'];
  String? selectedUnit = 'sqft';
  List<String> selectedRoomcategoriesTypes = [];
  // int _selectedIndex = 0;

  List<Commercial> propertyTypes = [];
  List<BHK> bhkTypes = [];
  List<Furnishing> furnishingTypes = [];
  List<TenantType> tenantTypes = [];
  List<Availability> availabilities = [];
  List<PropertyAge> propertyAge = [];
  List<Commercial> commercialpropertyTypes = [];
  List<String> categoryTypes = ["Home", "Commercial"];
  List<String> diaabledTypes = ["Yes", "No"];
  List<String> comunityTypes = ["Gated", "Non-Gated"];
  final List<String> _faceType = ['East', 'West', "North", "South"];

  int? propertyType;
  int? bhkType;
  int? propertFurnishing;
  int? propertTenantType;
  int? selectedAvailability;
  int? ageCurrentIndex;
  // int? minPrice;
  // int? maxPrice;
  String? category;
  String? selectedDisables;
  String? selectedFaceType;
  String? selectedCommunity;
  String? selectedGender;
  String? selectedFoodProvider;
  int? rating;
  List<Amenity> amenitiesTypes = [];
  Map<int, bool> selectedAmenities = {};

  String? maxArea = "";
  String? pgMinPrice = "";
  String? pgMaxPrice = "";

  List<TenantType> roomCategoryTypes = [];
  List<TenantType> foodProvidedTypes = [];
  List<TenantType> prefferedgenderTypes = [];

  final ScrollController _scrollController = ScrollController();
  final GlobalKey<SearchContainerState> searchContainerKey =
      GlobalKey<SearchContainerState>();
  TextEditingController controller = TextEditingController();
  String _lastLocationKey = '';
  final _locationCacheDuration = Duration(minutes: 5);
  DateTime? _lastLocationUpdate;
  Map<String, List<String>> _locationCache = {};
  List<String> similarLocalities = [];

  List<String> selectedPopularAreas = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final filterProvider =
          Provider.of<FilterProvider>(context, listen: false);
      // filterProvider.setSelectedTab(widget.selectedTab);
      _initFilter();
    });
    getSource();
    _loadSelectedPopularAreas();
    //  getPrefSource();
  }

  Future<void> _initFilter() async {
    final provider = Provider.of<FilterProvider>(context, listen: false);
    await provider.init(); // Await init() if it's async
    provider.setSelectedTab(widget.selectedTab); // Now this works
  }

  void getSource() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonString = await prefs.getString('propertyTypes');
    String? jsonBhk = await prefs.getString('bhk');
    String? jsonFurnishing = await prefs.getString('furnishing');
    String? jsonTenant = await prefs.getString('tenantType');
    String? jsonAvailability = await prefs.getString('availability');
    String? jsonCommercialPropertyType =
        await prefs.getString('commercialpropertyTypes');
    String? jsonAmenities = await prefs.getString('amenities');
    String? jsonPropertAge = await prefs.getString('propertyAge');
    String? roomCategoryType = await prefs.getString('roomCategory');
    String? foodProvidedType = await prefs.getString('foodProvided');
    String? prefferedgenderType = await prefs.getString('prefferedgender');

    if (jsonString != null &&
        jsonBhk != null &&
        jsonFurnishing != null &&
        jsonTenant != null &&
        jsonAvailability != null &&
        jsonCommercialPropertyType != null &&
        jsonAmenities != null &&
        jsonPropertAge != null &&
        roomCategoryType != null &&
        foodProvidedType != null &&
        prefferedgenderType != null) {
      List<dynamic> commercialpropertyTypeMaps =
          jsonDecode(jsonCommercialPropertyType);
      List<dynamic> propertyTypeMaps = jsonDecode(jsonString);
      List<dynamic> bhkTypeMaps = jsonDecode(jsonBhk);
      List<dynamic> furnishingMaps = jsonDecode(jsonFurnishing);
      List<dynamic> tenantMaps = jsonDecode(jsonTenant);
      // List<dynamic> amenitiesMaps = jsonDecode(jsonAmenities);
      List<dynamic> availabilityMaps = jsonDecode(jsonAvailability);
      List<dynamic> propertyAgeMaps = jsonDecode(jsonPropertAge);
      List<dynamic> roomCategoryMaps = jsonDecode(roomCategoryType);
      List<dynamic> foodProvidedMaps = jsonDecode(foodProvidedType);
      List<dynamic> genderMaps = jsonDecode(prefferedgenderType);

      setState(() {
        propertyTypes =
            propertyTypeMaps.map((map) => Commercial.fromJson(map)).toList();
        bhkTypes = bhkTypeMaps.map((map) => BHK.fromJson(map)).toList();
        commercialpropertyTypes = commercialpropertyTypeMaps
            .map((map) => Commercial.fromJson(map))
            .toList();
        // amenitiesTypes =
        //     amenitiesMaps.map((map) => Amenity.fromJson(map)).toList();
        furnishingTypes =
            furnishingMaps.map((map) => Furnishing.fromJson(map)).toList();
        tenantTypes =
            tenantMaps.map((map) => TenantType.fromJson(map)).toList();
        availabilities =
            availabilityMaps.map((map) => Availability.fromJson(map)).toList();

        roomCategoryTypes =
            roomCategoryMaps.map((map) => TenantType.fromJson(map)).toList();
        foodProvidedTypes =
            foodProvidedMaps.map((map) => TenantType.fromJson(map)).toList();
        prefferedgenderTypes =
            genderMaps.map((map) => TenantType.fromJson(map)).toList();
        //pg module
        // selectedAmenities = Map.fromIterable(
        //   amenitiesMaps,
        //   key: (amenity) => Amenity.fromJson(amenity).id,
        //   value: (amenity) => false,
        // );

        //             amenitiesTypes =
        //     amenitiesMaps.map((map) => Amenity.fromJson(map)).toList();
        //       selectedAmenities = Map.fromIterable(
        //   amenitiesMaps,
        //   key: (amenity) => Amenity.fromJson(amenity).id,
        //   value: (amenity) => false,
        // );

        // //amenties
        // For amenities
        // amenitiesTypes = amenitiesMaps.values.map((map) => Amenity.fromJson(map)).toList();

        // // Create selectedAmenities map from the amenitiesMap keys
        // selectedAmenities = amenitiesMaps.map(
        //   (key, value) => MapEntry(Amenity.fromJson(value).id, false),
        // );

        propertyAge =
            propertyAgeMaps.map((map) => PropertyAge.fromJson(map)).toList();
      });
    } else {
      print('No data found in SharedPreferences');
    }
  }

  // Widget buildCheckboxes(BuildContext context,) {
  //   return Column(
  //     mainAxisSize: MainAxisSize.min,
  //     children: amenitiesTypes.map((amenity) {
  //       return Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Row(
  //             children: [
  //               Text(
  //                 amenity.name,
  //                 style: GoogleFonts.nunito(
  //                   fontSize: 16.0,
  //                 ),
  //               ),
  //             ],
  //           ),
  //           Checkbox(
  //             value: selectedAmenities[amenity.id] ?? false,
  //             onChanged: (bool? value) {
  //               // toggleAmenity(amenity.id, value ?? false);
  //             },
  //             activeColor: AppColors
  //                 .secondary_color, // Change the box color when checked
  //             checkColor: Colors.white, // Change the check color
  //             // hoverColor: Colors.green, // Change the color when hovering
  //           ),
  //         ],
  //       );
  //     }).toList(),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final filterProvider = Provider.of<FilterProvider>(context);
    // filterProvider.setSelectedTab(widget.selectedTab);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBarHeader(),
      bottomNavigationBar: Card(
        elevation: 15,
        shadowColor: Colors.grey,
        surfaceTintColor: Colors.white,
        color: Colors.white,
        child: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(
                  'assets/login_bg.jpg'), // Replace with your image path
              fit: BoxFit.cover,
            ),
            borderRadius:
                BorderRadius.circular(4), // match Card corner radius if needed
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Color(0XFFC8D2F3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: filterProvider.clearAllFilter,
                  child: Text(
                    'Clear All',
                    style: GoogleFonts.nunito(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary_color,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () async {
                    await filterProvider.saveFilter();
                    filterProvider.setIsFilter(true);
                    Navigator.pop(context);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PropertyListing(
                          selectedtab: filterProvider.selectedTab,
                          userType: widget.userType,
                          currentlocation: widget.currentLocation,
                          isFilter: filterProvider.isFilter,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    height: 40,
                    width: 160,
                    decoration: BoxDecoration(
                      color: AppColors.primary_color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        "Apply Filter",
                        style: AppTextStyles.buttonWhite16Bold,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Container(
          color: Color(0XFFFFF8EF),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Padding(
              //   padding: const EdgeInsets.only(top: 20, left: 8, right: 8),
              //   child: Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //     children: [
              //       // Left side: "You are searching in Chennai"
              //       RichText(
              //         text: const TextSpan(
              //           style: TextStyle(fontSize: 14, color: Colors.black),
              //           children: [
              //             TextSpan(text: 'You are searching in '),
              //             TextSpan(
              //               text: 'Chennai',
              //               style: TextStyle(
              //                 color: Color(0xFFDA9B26), // Orange color
              //                 fontWeight: FontWeight.w600,
              //               ),
              //             ),
              //           ],
              //         ),
              //       ),

              //       // Right side: "Change location >"
              //       Row(
              //         children: const [
              //           Text(
              //             'Change location',
              //             style: TextStyle(
              //               color: Colors.black54,
              //               fontSize: 14,
              //             ),
              //           ),
              //           SizedBox(width: 4),
              //           Icon(
              //             Icons.chevron_right,
              //             color: Colors.black54,
              //           ),
              //         ],
              //       ),
              //     ],
              //   ),
              // ),

              // SizedBox(
              //   height: 30,
              // ),

              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: Card(
                  surfaceTintColor: Colors.white,
                  color: Colors.white,
                  elevation: 15,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: [Colors.white, Color(0XFFE9EEFF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: Color(0XFF91A9FF), width: 2),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12.0, vertical: 8),
                      child: SizedBox(
                        // height: MediaQuery.sizeOf(context).height * 0.68,
                        child: SingleChildScrollView(
                          controller: _scrollController,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 10,
                              ),
                              TabBarUtils(
                                onTabSelected: (int index) {
                                  filterProvider.setSelectedTab(index);
                                },
                                title_01: "Home",
                                title_02: "Commercial",
                                title_03: "PG",
                                currentIndex: filterProvider.selectedTab!,
                              ),
                              if (filterProvider.selectedTab != 3)
                                SizedBox(
                                  height: 10,
                                ),
                              // if (filterProvider.selectedTab == 3)
                              //   SizedBox(
                              //     height: 10,
                              //   ),
                              // Text('Choose Localities',
                              //     style: AppTextStyles.heading14BlackMedium),
                              // SizedBox(
                              //   height: 6,
                              // ),
                              // SearchContainer1(
                              //   key: searchContainerKey,
                              //   controller: controller,
                              //   width: MediaQuery.of(context).size.width * 0.98,
                              //   onLocationLatLng: (p0, p1) {
                              //     _updateSelectedPopularArea(p0, p1);
                              //     _updateSimilarLocalities(p0, p1);
                              //   },
                              // ),
                              // if (selectedPopularAreas.isNotEmpty)
                              //   SizedBox(
                              //     height: 10,
                              //   ),
                              // if (selectedPopularAreas.isNotEmpty)
                              //   Text('Choose Localities',
                              //       style: AppTextStyles.heading14BlackMedium),
                              // SizedBox(
                              //   height: 6,
                              // ),
                              // if (selectedPopularAreas.isNotEmpty)
                              //   Padding(
                              //     padding: const EdgeInsets.only(top: 10),
                              //     child: Row(
                              //       mainAxisAlignment: MainAxisAlignment.start,
                              //       children: [
                              //         // Container(
                              //         //   padding: EdgeInsets.all(8),
                              //         //   decoration: BoxDecoration(
                              //         //       borderRadius:
                              //         //           BorderRadius.circular(7),
                              //         //       color: AppColors.secondary_color),
                              //         //   child: Text('Add more',
                              //         //       style: GoogleFonts.nunito(
                              //         //         fontSize: 15.0,
                              //         //         fontWeight: FontWeight.w600,
                              //         //         color: Colors.white,
                              //         //       )),
                              //         // ),
                              //         SizedBox(
                              //           width: 10,
                              //         ),
                              //         Container(
                              //           child: Wrap(
                              //             spacing:
                              //                 10, // Space between items in the main axis
                              //             runSpacing:
                              //                 10, // Space between rows (wraps)
                              //             children: selectedPopularAreas.map(
                              //               (area) {
                              //                 int index = selectedPopularAreas
                              //                     .indexOf(area);
                              //                 return Container(
                              //                   padding: EdgeInsets.all(8),
                              //                   decoration: BoxDecoration(
                              //                     color: AppColors
                              //                         .secondary_color
                              //                         .withOpacity(0.3),
                              //                     borderRadius:
                              //                         BorderRadius.circular(15),
                              //                   ),
                              //                   child: Row(
                              //                     mainAxisSize:
                              //                         MainAxisSize.min,
                              //                     children: [
                              //                       Text("$area"),
                              //                       SizedBox(
                              //                         width: 5,
                              //                       ),
                              //                       InkWell(
                              //                         onTap: () async {
                              //                           setState(() {
                              //                             selectedPopularAreas
                              //                                 .removeAt(index);
                              //                             if (index == 0) {
                              //                               similarLocalities
                              //                                   .clear();
                              //                             }
                              //                           });
                              //                           // Save updated list to SharedPreferences
                              //                           SharedPreferences
                              //                               prefs =
                              //                               await SharedPreferences
                              //                                   .getInstance();
                              //                           prefs.setStringList(
                              //                               "selectedPopularAreas",
                              //                               selectedPopularAreas);
                              //                         },
                              //                         child: Icon(
                              //                           Icons.close,
                              //                           size: 18,
                              //                         ),
                              //                       )
                              //                     ],
                              //                   ),
                              //                 );
                              //               },
                              //             ).toList(),
                              //           ),
                              //         ),
                              //       ],
                              //     ),
                              //   ),
                              if (filterProvider.selectedTab! != 3)
                                SizedBox(
                                  height: 10,
                                ),
                              if (filterProvider.selectedTab! != 3)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Property Type',
                                      style: AppTextStyles.wowId(),
                                    ),
                                    const SizedBox(height: 6),
                                    SizedBox(
                                      height:
                                          33, // Adjust height based on your UI
                                      child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount:
                                            (filterProvider.selectedTab! == 1
                                                    ? propertyTypes
                                                    : commercialpropertyTypes)
                                                .length,
                                        itemBuilder: (context, index) {
                                          final list =
                                              filterProvider.selectedTab! == 1
                                                  ? propertyTypes
                                                  : commercialpropertyTypes;
                                          final propertyTypeItem = list[index];
                                          final isSelected =
                                              filterProvider.propertyType ==
                                                  propertyTypeItem.id;

                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                right: 12),
                                            child: InkWell(
                                              onTap: () {
                                                filterProvider.setPropertyType(
                                                  isSelected
                                                      ? null
                                                      : propertyTypeItem.id,
                                                );
                                              },
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 8),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? AppColors
                                                          .secondary_color
                                                          .withOpacity(0.1)
                                                      : Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: isSelected
                                                        ? AppColors
                                                            .secondary_color
                                                        : Color(0XFF6676B0),
                                                  ),
                                                ),
                                                child: Text(
                                                  propertyTypeItem.type!,
                                                  style: GoogleFonts.nunito(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w500,
                                                    color: isSelected
                                                        ? AppColors
                                                            .secondary_color
                                                        : Color(0XFF6676B0),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),

                              // if (filterProvider.selectedTab! != 3)
                              //   Text('Properties type',
                              //       style: AppTextStyles.heading14BlackMedium),
                              // if (filterProvider.selectedTab! != 3)
                              //   SizedBox(
                              //     height: 6,
                              //   ),
                              // if (filterProvider.selectedTab! != 3)
                              //   if (filterProvider.selectedTab! == 1)
                              //     SizedBox(
                              //       height: 35,
                              //       child: ListView.separated(
                              //         scrollDirection: Axis.horizontal,
                              //         itemCount: propertyTypes.length,
                              //         itemBuilder: (context, index) {
                              //           final propertyTypeItem =
                              //               propertyTypes[index];
                              //           final isSelected =
                              //               filterProvider.propertyType ==
                              //                   propertyTypeItem.id;
                              //           return InkWell(
                              //             onTap: () => filterProvider
                              //                 .setPropertyType(isSelected
                              //                     ? null
                              //                     : propertyTypeItem.id),
                              //             child: isSelected
                              //                 ? FilledTabs(
                              //                     title: propertyTypeItem.type!)
                              //                 : UnfilledTab(
                              //                     title:
                              //                         propertyTypeItem.type!),
                              //           );
                              //         },
                              //         separatorBuilder:
                              //             (BuildContext context, int index) {
                              //           return SizedBox(
                              //             width: 13,
                              //           );
                              //         },
                              //       ),
                              //     )
                              //   else
                              //     SizedBox(
                              //       height: 35,
                              //       child: ListView.separated(
                              //         scrollDirection: Axis.horizontal,
                              //         itemCount: commercialpropertyTypes.length,
                              //         itemBuilder: (context, index) {
                              //           final propertyTypeItem =
                              //               commercialpropertyTypes[index];
                              //           // final isSelected =
                              //           //     propertyTypeItem.id == propertyType;
                              //           final isSelected =
                              //               filterProvider.propertyType ==
                              //                   propertyTypeItem.id;
                              //           // final isSelected = index == propertyType;
                              //           return InkWell(
                              //             onTap: () => filterProvider
                              //                 .setPropertyType(isSelected
                              //                     ? null
                              //                     : propertyTypeItem.id),
                              //             child: isSelected
                              //                 ? FilledTabs(
                              //                     title:
                              //                         commercialpropertyTypes[
                              //                                 index]
                              //                             .type!)
                              //                 : UnfilledTab(
                              //                     title:
                              //                         commercialpropertyTypes[
                              //                                 index]
                              //                             .type!,
                              //                   ),
                              //           );
                              //         },
                              //         separatorBuilder:
                              //             (BuildContext context, int index) {
                              //           return SizedBox(
                              //             width: 13,
                              //           );
                              //         },
                              //       ),
                              //     ),
                              if (filterProvider.selectedTab! != 3)
                                SizedBox(
                                  height: 25,
                                ),
                              if (filterProvider.selectedTab! == 1)
                                Text(
                                  'BHK Type',
                                  style: AppTextStyles.wowId(),
                                ),
                              if (filterProvider.selectedTab! == 1)
                                SizedBox(
                                  height: 6,
                                ),
                              if (filterProvider.selectedTab! == 1)
                                // SizedBox(
                                //   height: 35,
                                //   child: ListView.separated(
                                //     scrollDirection: Axis.horizontal,
                                //     itemCount: bhkTypes.length,
                                //     itemBuilder: (context, index) {
                                //       final propertyTypeItem = bhkTypes[index];
                                //       // final isSelected =
                                //       //     propertyTypeItem.id == bhkType;
                                //       final isSelected = propertyTypeItem.id ==
                                //           filterProvider.bhkType;

                                //       // final isSelected = index == bhkType;
                                //       return InkWell(
                                //         onTap: () => filterProvider.setBhkType(
                                //             isSelected
                                //                 ? null
                                //                 : propertyTypeItem.id),
                                //         child: isSelected
                                //             ? FilledTabs(
                                //                 title: bhkTypes[index].name)
                                //             : UnfilledTab(
                                //                 title: bhkTypes[index].name,
                                //               ),
                                //       );
                                //     },
                                //     separatorBuilder:
                                //         (BuildContext context, int index) {
                                //       return SizedBox(
                                //         width: 13,
                                //       );
                                //     },
                                //   ),
                                // ),
                                if (filterProvider.selectedTab! == 1)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 8),
                                    child: SizedBox(
                                      height:
                                          33, // Set an appropriate height for horizontal ListView
                                      child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: bhkTypes.length,
                                        itemBuilder: (context, index) {
                                          final propertyTypeItem =
                                              bhkTypes[index];
                                          final isSelected =
                                              propertyTypeItem.id ==
                                                  filterProvider.bhkType;

                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                right: 12),
                                            child: InkWell(
                                              onTap: () {
                                                filterProvider.setBhkType(
                                                  isSelected
                                                      ? null
                                                      : propertyTypeItem.id,
                                                );
                                              },
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 8),
                                                decoration: BoxDecoration(
                                                  color: isSelected
                                                      ? AppColors
                                                          .secondary_color
                                                          .withOpacity(0.1)
                                                      : Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: isSelected
                                                        ? AppColors
                                                            .secondary_color
                                                        : Color(0XFF6676B0),
                                                  ),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    propertyTypeItem.name,
                                                    style: GoogleFonts.nunito(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: isSelected
                                                          ? AppColors
                                                              .secondary_color
                                                          : Color(0XFF6676B0),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),

                              if (filterProvider.selectedTab! == 1)
                                SizedBox(
                                  height: 15,
                                ),
                              if (filterProvider.selectedTab! != 3)
                                Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Price Range",
                                      style: AppTextStyles.wowId(),
                                    ),
                                    SizedBox(
                                      height: 6,
                                    ),
                                    filterProvider.selectedTab == 1
                                        ? Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: SizedBox(
                                                  height: 35,
                                                  // width: MediaQuery.of(context)
                                                  //         .size
                                                  //         .width *
                                                  //     0.25,
                                                  child: KeyboardActions(
                                                    disableScroll: true,
                                                    config: KeyboardActionsUtils
                                                        .getKeyboardActionsConfig(
                                                            filterProvider
                                                                .minHomefocusNode,
                                                            TextInputType
                                                                .number),
                                                    child: TextFormField(
                                                      focusNode: filterProvider
                                                          .minHomefocusNode,
                                                      textInputAction:
                                                          TextInputAction.done,
                                                      // initialValue: _minArea ?? "",
                                                      // controller: TextEditingController(text: _minArea??""),
                                                      controller: filterProvider
                                                          .minHomePriceController,

                                                      keyboardType: TextInputType
                                                          .numberWithOptions(
                                                              decimal: false),
                                                      onChanged: filterProvider
                                                          .setHomeminPrice,
                                                      decoration:
                                                          InputDecoration(
                                                        contentPadding:
                                                            EdgeInsets
                                                                .symmetric(
                                                                    vertical: 5,
                                                                    horizontal:
                                                                        5),
                                                        hintText: "Min price",
                                                        prefixText: "₹",
                                                        hintStyle: TextStyle(
                                                            color: Color(
                                                                0XFF6676B0)),
                                                        border:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Color(
                                                                      0XFF6676B0)),
                                                        ),
                                                        enabledBorder:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Color(
                                                                      0XFF6676B0)),
                                                        ),
                                                        focusedBorder:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Color(
                                                                      0XFF6676B0),
                                                                  width: 2),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 10,
                                              ),
                                              Expanded(
                                                child: SizedBox(
                                                  height: 35,
                                                  child: KeyboardActions(
                                                    disableScroll: true,
                                                    config: KeyboardActionsUtils
                                                        .getKeyboardActionsConfig(
                                                            filterProvider
                                                                .maxHomefocusNode,
                                                            TextInputType
                                                                .number),
                                                    child: TextFormField(
                                                      focusNode: filterProvider
                                                          .maxHomefocusNode,
                                                      controller: filterProvider
                                                          .maxHomePriceController,
                                                      textInputAction:
                                                          TextInputAction.done,
                                                      keyboardType: TextInputType
                                                          .numberWithOptions(
                                                              decimal: false),
                                                      //  controller: TextEditingController(text: maxArea??""),
                                                      onChanged: filterProvider
                                                          .setHomemaxPrice,

                                                      //  (value) {
                                                      //   setState(() {
                                                      //     pgMaxPrice = value;
                                                      //   });
                                                      // },
                                                      decoration:
                                                          InputDecoration(
                                                        hintStyle: TextStyle(
                                                            color: Color(
                                                                0XFF6676B0)),
                                                        hintText: "Max Price",
                                                        prefixText: "₹",
                                                        contentPadding:
                                                            EdgeInsets
                                                                .symmetric(
                                                                    vertical: 5,
                                                                    horizontal:
                                                                        5),
                                                        border:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Color(
                                                                      0XFF6676B0)),
                                                        ),
                                                        enabledBorder:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Color(
                                                                      0XFF6676B0)),
                                                        ),
                                                        focusedBorder:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Color(
                                                                      0XFF6676B0),
                                                                  width: 2),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: SizedBox(
                                                  height: 35,
                                                  // width: MediaQuery.of(context)
                                                  //         .size
                                                  //         .width *
                                                  //     0.25,
                                                  child: KeyboardActions(
                                                    disableScroll: true,
                                                    config: KeyboardActionsUtils
                                                        .getKeyboardActionsConfig(
                                                            filterProvider
                                                                .minCommercialfocusNode,
                                                            TextInputType
                                                                .number),
                                                    child: TextFormField(
                                                      focusNode: filterProvider
                                                          .minCommercialfocusNode,
                                                      textInputAction:
                                                          TextInputAction.done,
                                                      // initialValue: _minArea ?? "",
                                                      // controller: TextEditingController(text: _minArea??""),
                                                      controller: filterProvider
                                                          .minCommercialPriceController,

                                                      keyboardType: TextInputType
                                                          .numberWithOptions(
                                                              decimal: false),
                                                      onChanged: filterProvider
                                                          .setCommercialminPrice,
                                                      decoration:
                                                          InputDecoration(
                                                        contentPadding:
                                                            EdgeInsets
                                                                .symmetric(
                                                                    vertical: 5,
                                                                    horizontal:
                                                                        5),
                                                        hintText: "Min price",
                                                        prefixText: "₹",
                                                        hintStyle: TextStyle(
                                                            color: Color(
                                                                0XFF6676B0)),
                                                        border:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Color(
                                                                      0XFF6676B0)),
                                                        ),
                                                        enabledBorder:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Color(
                                                                      0XFF6676B0)),
                                                        ),
                                                        focusedBorder:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Color(
                                                                      0XFF6676B0),
                                                                  width: 2),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 10,
                                              ),
                                              Expanded(
                                                child: SizedBox(
                                                  height: 35,
                                                  child: KeyboardActions(
                                                    disableScroll: true,
                                                    config: KeyboardActionsUtils
                                                        .getKeyboardActionsConfig(
                                                            filterProvider
                                                                .maxCommercialfocusNode,
                                                            TextInputType
                                                                .number),
                                                    child: TextFormField(
                                                      focusNode: filterProvider
                                                          .maxCommercialfocusNode,
                                                      controller: filterProvider
                                                          .maxCommercialPriceController,
                                                      textInputAction:
                                                          TextInputAction.done,
                                                      keyboardType: TextInputType
                                                          .numberWithOptions(
                                                              decimal: false),
                                                      //  controller: TextEditingController(text: maxArea??""),
                                                      onChanged: filterProvider
                                                          .setCommercialmaxPrice,

                                                      //  (value) {
                                                      //   setState(() {
                                                      //     pgMaxPrice = value;
                                                      //   });
                                                      // },
                                                      decoration:
                                                          InputDecoration(
                                                        hintStyle: TextStyle(
                                                            color: Color(
                                                                0XFF6676B0)),
                                                        hintText: "Max Price",
                                                        prefixText: "₹",
                                                        contentPadding:
                                                            EdgeInsets
                                                                .symmetric(
                                                                    vertical: 5,
                                                                    horizontal:
                                                                        5),
                                                        border:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Color(
                                                                      0XFF6676B0)),
                                                        ),
                                                        enabledBorder:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Color(
                                                                      0XFF6676B0)),
                                                        ),
                                                        focusedBorder:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                          borderSide:
                                                              const BorderSide(
                                                                  color: Color(
                                                                      0XFF6676B0),
                                                                  width: 2),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),

                                    // Text(
                                    //   "₹${formatPrice(filterProvider.minPrice ?? 0)} - ₹${formatPrice(filterProvider.selectedTab == 1 ? 300000 : 1000000)} /month",
                                    //   style: AppTextStyles.wowId(),
                                    // )
                                    // Row(
                                    //   mainAxisAlignment:
                                    //       MainAxisAlignment.spaceBetween,
                                    //   children: [
                                    //     RichText(
                                    //       text: TextSpan(
                                    //         style: TextStyle(
                                    //             fontSize: 14,
                                    //             color: Colors.black),
                                    //         children: [
                                    //           TextSpan(
                                    //               text: 'Min :',
                                    //               style: GoogleFonts.nunito(
                                    //                 fontSize: 10,
                                    //                 fontWeight: FontWeight.w700,
                                    //                 color: Color(0XFF787878),
                                    //               )),
                                    //           TextSpan(
                                    //             text:
                                    //                 '₹ ${formatPrice(filterProvider.minPrice ?? 5000)}/Month',
                                    //             style: TextStyle(
                                    //               color: AppColors
                                    //                   .secondary_color, // Orange color
                                    //               fontWeight: FontWeight.w600,
                                    //               fontSize: 11,
                                    //             ),
                                    //           ),
                                    //         ],
                                    //       ),
                                    //     ),
                                    //     RichText(
                                    //       text: TextSpan(
                                    //         style: TextStyle(
                                    //             fontSize: 14,
                                    //             color: Colors.black),
                                    //         children: [
                                    //           TextSpan(
                                    //               text: 'Max :',
                                    //               style: GoogleFonts.nunito(
                                    //                 fontSize: 10,
                                    //                 fontWeight: FontWeight.w700,
                                    //                 color: Color(0XFF787878),
                                    //               )),
                                    //           TextSpan(
                                    //             text: () {
                                    //               if (filterProvider
                                    //                       .selectedTab ==
                                    //                   1) {
                                    //                 final maxPrice =
                                    //                     filterProvider
                                    //                             .maxPrice ??
                                    //                         300000;
                                    //                 return '₹ ${maxPrice}/Month';
                                    //               } else {
                                    //                 final maxPrice1 =
                                    //                     filterProvider
                                    //                             .maxPrice1 ??
                                    //                         1000000;
                                    //                 return '₹ ${maxPrice1}/Month';
                                    //               }
                                    //             }(),
                                    //             style: TextStyle(
                                    //               color:
                                    //                   AppColors.secondary_color,
                                    //               fontWeight: FontWeight.w600,
                                    //               fontSize: 11,
                                    //             ),
                                    //           )
                                    //         ],
                                    //       ),
                                    //     ),
                                    //   ],
                                    // )
                                  ],
                                ),

                              if (filterProvider.selectedTab! != 3)
                                SizedBox(
                                  height: 10,
                                ),
                              if (filterProvider.selectedTab! != 3)
                                // filterProvider.selectedTab == 1
                                //     ? SliderTheme(
                                //         data: SliderTheme.of(context).copyWith(
                                //           trackHeight: 1,
                                //           thumbColor: Colors.white,
                                //           activeTrackColor:
                                //               AppColors.secondary_color,
                                //           inactiveTrackColor: Color(0xFFDADADA),
                                //           overlayColor:
                                //               Colors.blue.withOpacity(0.1),
                                //           thumbShape: RoundSliderThumbShape(
                                //               enabledThumbRadius: 8),
                                //           overlayShape: RoundSliderOverlayShape(
                                //               overlayRadius: 14),
                                //         ),
                                //         child: RangeSlider(
                                //           values: RangeValues(
                                //             filterProvider
                                //                     .currentRangeValues?.start
                                //                     .clamp(5000, 300000) ??
                                //                 5000,
                                //             filterProvider
                                //                     .currentRangeValues?.end
                                //                     .clamp(5000, 300000) ??
                                //                 300000,
                                //           ),
                                //           min: 5000,
                                //           max: 300000,
                                //           divisions:
                                //               ((300000 - 5000) / 500).round(),
                                //           // activeColor: AppColors.secondary_color,inactiveColor: Colors.white,
                                //           labels: RangeLabels(
                                //             "₹${filterProvider.currentRangeValues?.start.round().toString() ?? '5000'}",
                                //             filterProvider.currentRangeValues
                                //                         ?.end ==
                                //                     300000
                                //                 ? '300000'
                                //                 : "₹${filterProvider.currentRangeValues?.end.round().toString() ?? '300000'}",
                                //           ),
                                //           onChanged: (RangeValues values) {
                                //             double snappedStart =
                                //                 (values.start / 500).round() *
                                //                     500;
                                //             double snappedEnd =
                                //                 (values.end / 1000).round() *
                                //                     1000;
                                //             snappedStart = snappedStart.clamp(
                                //                 5000, snappedEnd - 500);
                                //             snappedEnd =
                                //                 snappedEnd.clamp(5000, 300000);
                                //             filterProvider
                                //                 .setCurrentRangeValues(
                                //               RangeValues(
                                //                   snappedStart, snappedEnd),
                                //             );
                                //           },
                                //           // onChanged: (RangeValues values) =>
                                //           //     filterProvider
                                //           //         .setCurrentRangeValues(
                                //           //             values)
                                //         ),
                                //       )
                                //     : SliderTheme(
                                //         data: SliderTheme.of(context).copyWith(
                                //           trackHeight: 1,
                                //           thumbColor: Colors.white,
                                //           activeTrackColor:
                                //               AppColors.secondary_color,
                                //           inactiveTrackColor: Color(0xFFDADADA),
                                //           overlayColor:
                                //               Colors.blue.withOpacity(0.1),
                                //           thumbShape: RoundSliderThumbShape(
                                //               enabledThumbRadius: 8),
                                //           overlayShape: RoundSliderOverlayShape(
                                //               overlayRadius: 14),
                                //         ),
                                //         child: RangeSlider(
                                //           values: RangeValues(
                                //             filterProvider
                                //                     .currentRangeValues1?.start
                                //                     .clamp(5000, 1000000) ??
                                //                 5000,
                                //             filterProvider
                                //                     .currentRangeValues1?.end
                                //                     .clamp(5000, 1000000) ??
                                //                 1000000,
                                //           ),
                                //           min: 5000,
                                //           max: 1000000,
                                //           divisions:
                                //               ((1000000 - 5000) / 500).round(),
                                //           // activeColor: AppColors.secondary_color,inactiveColor: Colors.white,
                                //           labels: RangeLabels(
                                //             "₹${filterProvider.currentRangeValues1?.start.round().toString() ?? '5000'}",
                                //             filterProvider.currentRangeValues1
                                //                         ?.end ==
                                //                     1000000
                                //                 ? '1000000'
                                //                 : "₹${filterProvider.currentRangeValues1?.end.round().toString() ?? '1000000'}",
                                //           ),
                                //           onChanged: (RangeValues values) {
                                //             double snappedStart =
                                //                 (values.start / 500).round() *
                                //                     500;
                                //             double snappedEnd =
                                //                 (values.end / 1000).round() *
                                //                     1000;
                                //             snappedStart = snappedStart.clamp(
                                //                 5000, snappedEnd - 500);
                                //             snappedEnd =
                                //                 snappedEnd.clamp(5000, 1000000);
                                //             filterProvider
                                //                 .setCurrentRangeValues1(
                                //               RangeValues(
                                //                   snappedStart, snappedEnd),
                                //             );
                                //           },
                                //           // onChanged: (RangeValues values) =>
                                //           //     filterProvider
                                //           //         .setCurrentRangeValues1(
                                //           //             values)
                                //         ),
                                //       ),
                                // if (filterProvider.selectedTab! != 3)
                                //   Row(
                                //     mainAxisAlignment:
                                //         MainAxisAlignment.spaceBetween,
                                //     children: [
                                //       Text(
                                //         "₹ 5000",
                                //         style: AppTextStyles.wowId(),
                                //       ),
                                //       Text(
                                //         filterProvider.selectedTab == 1
                                //             ? "₹ 3L"
                                //             : "₹ 10L",
                                //         style: AppTextStyles.wowId(),
                                //       )
                                //     ],
                                //   ),
                                // if (filterProvider.selectedTab! != 3)
                                //   SizedBox(
                                //     height: 25,
                                //   ),
                                // if (filterProvider.selectedTab! != 3)
                                //   Align(
                                //     alignment: Alignment.centerLeft,
                                //     child: Text(
                                //       "Suggestions",
                                //       style: GoogleFonts.nunito(
                                //         fontSize: 14,
                                //         fontWeight: FontWeight.w500,
                                //         color: Colors.black,
                                //       ),
                                //     ),
                                //   ),
                                // if (filterProvider.selectedTab! != 3)
                                //   SizedBox(
                                //     height: 6,
                                //   ),
                                // if (filterProvider.selectedTab! != 3)
                                //   SizedBox(
                                //     height: 35,
                                //     child: ListView.separated(
                                //       scrollDirection: Axis.horizontal,
                                //       itemCount: filterProvider.rentRanges!.keys.length,
                                //       itemBuilder: (context, index) {
                                //         final isSelected = filterProvider
                                //                 .rentRanges!.keys
                                //                 .elementAt(index) ==
                                //             filterProvider.selectedRange;
                                //         return InkWell(
                                //           onTap: () {
                                //             setState(() {
                                //               final selectedValue = filterProvider
                                //                   .rentRanges!.keys
                                //                   .elementAt(index);
                                //               if (selectedValue == "Under 7k") {
                                //                 filterProvider.setPriceRange(0, 7000);
                                //                 // _minPrice = 0;
                                //                 // _maxPrice = 7000;
                                //               } else if (selectedValue ==
                                //                   "From 7k - 12k") {
                                //                 filterProvider.setPriceRange(
                                //                     7000, 12000);
                                //                 // _minPrice = 7000;
                                //                 // _maxPrice = 12000;
                                //               } else if (selectedValue ==
                                //                   "From 12k - 20k") {
                                //                 filterProvider.setPriceRange(
                                //                     12000, 20000);
                                //                 // _minPrice = 12000;
                                //                 // _maxPrice = 20000;
                                //               }
                                //               filterProvider
                                //                   .setSelectedRange(selectedValue);
                                //               // selectedRange = selectedValue;
                                //             });
                                //           },
                                //           child: isSelected
                                //               ? FilledTabs(
                                //                   title: filterProvider.rentRanges!.keys
                                //                       .elementAt(index),
                                //                 )
                                //               : UnfilledTab(
                                //                   title: filterProvider.rentRanges!.keys
                                //                       .elementAt(index),
                                //                 ),
                                //         );
                                //       },
                                //       separatorBuilder:
                                //           (BuildContext context, int index) {
                                //         return SizedBox(
                                //           width: 13,
                                //         );
                                //       },
                                //     ),
                                //   ),
                                // if (filterProvider.selectedTab! != 3)
                                //   SizedBox(
                                //     height: 25,
                                //   ),
                                if (filterProvider.selectedTab! != 3)
                                  Text(
                                    'Move-In Availability',
                                    style: AppTextStyles.wowId(),
                                  ),
                              if (filterProvider.selectedTab! != 3)
                                SizedBox(
                                  height: 6,
                                ),
                              if (filterProvider.selectedTab! != 3)
                                SizedBox(
                                  height:
                                      33, // Adjust height as needed for your AvailabilityTab
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: availabilities.length,
                                    itemBuilder: (context, index) {
                                      final propertyTypeItem =
                                          availabilities[index];
                                      final isSelected = propertyTypeItem.id ==
                                          filterProvider.selectedAvailability;

                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8),
                                        child: InkWell(
                                          onTap: () {
                                            filterProvider.setAvailability(
                                              isSelected
                                                  ? null
                                                  : propertyTypeItem.id,
                                            );
                                          },
                                          child: AvailabilityTab(
                                            title: propertyTypeItem.name,
                                            isSelected: isSelected,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),

                              // if (filterProvider.selectedTab! != 3)
                              //   SizedBox(
                              //     height: 35,
                              //     child: ListView.separated(
                              //       scrollDirection: Axis.horizontal,
                              //       itemCount: availabilities.length,
                              //       itemBuilder: (context, index) {
                              //         final propertyTypeItem =
                              //             availabilities[index];
                              //         final isSelected = propertyTypeItem.id ==
                              //             filterProvider.selectedAvailability;
                              //         // final isSelected = index == selectedAvailability;
                              //         return InkWell(
                              //           onTap: () => filterProvider
                              //               .setAvailability(isSelected
                              //                   ? null
                              //                   : propertyTypeItem.id),
                              //           child: isSelected
                              //               ? FilledTabs(
                              //                   title:
                              //                       availabilities[index].name)
                              //               : UnfilledTab(
                              //                   title:
                              //                       availabilities[index].name,
                              //                 ),
                              //         );
                              //       },
                              //       separatorBuilder:
                              //           (BuildContext context, int index) {
                              //         return SizedBox(
                              //           width: 13,
                              //         );
                              //       },
                              //     ),
                              //   ),
                              if (filterProvider.selectedTab! != 3)
                                SizedBox(
                                  height: 25,
                                ),
                              if (filterProvider.selectedTab! == 1)
                                Text(
                                  'Property for',
                                  style: AppTextStyles.wowId(),
                                ),
                              if (filterProvider.selectedTab! == 1)
                                SizedBox(
                                  height: 6,
                                ),
                              if (filterProvider.selectedTab! == 1)
                                SizedBox(
                                  height: 35,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: tenantTypes.length,
                                    itemBuilder: (context, index) {
                                      final propertyTypeItem =
                                          tenantTypes[index];
                                      final isSelected = propertyTypeItem.id ==
                                          filterProvider.propertTenantType;
                                      // final isSelected = index == propertTenantType;
                                      return InkWell(
                                        onTap: () => filterProvider
                                            .setPropertyTenantType(isSelected
                                                ? null
                                                : propertyTypeItem.id),
                                        // onTap: () {
                                        //   setState(() {
                                        //     if (isSelected) {
                                        //       propertTenantType = null;
                                        //     } else {
                                        //       propertTenantType = propertyTypeItem.id;
                                        //     }
                                        //   });
                                        // },
                                        child: isSelected
                                            ? FilledTabs(
                                                title: tenantTypes[index].name,
                                              )
                                            : UnfilledTab(
                                                title: tenantTypes[index].name,
                                              ),
                                      );
                                    },
                                    separatorBuilder:
                                        (BuildContext context, int index) {
                                      return SizedBox(
                                        width: 13,
                                      );
                                    },
                                  ),
                                ),
                              if (filterProvider.selectedTab! == 1)
                                SizedBox(
                                  height: 25,
                                ),
                              if (filterProvider.selectedTab! != 3)
                                Text(
                                  'Furnishing Type ',
                                  style: AppTextStyles.wowId(),
                                ),
                              if (filterProvider.selectedTab! != 3)
                                SizedBox(
                                  height: 6,
                                ),
                              if (filterProvider.selectedTab! != 3)
                                SizedBox(
                                  height: 35,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: furnishingTypes.length,
                                    itemBuilder: (context, index) {
                                      final propertyTypeItem =
                                          furnishingTypes[index];
                                      final isSelected = propertyTypeItem.id ==
                                          filterProvider.propertFurnishing;
                                      // final isSelected = index == propertFurnishing;
                                      return InkWell(
                                        onTap: () => filterProvider
                                            .setPropertyFurnishing(isSelected
                                                ? null
                                                : propertyTypeItem.id),
                                        // onTap: () {
                                        //   setState(() {
                                        //     if (isSelected) {
                                        //       propertFurnishing = null;
                                        //     } else {
                                        //       propertFurnishing = propertyTypeItem.id;
                                        //     }
                                        //   });
                                        // },
                                        child: isSelected
                                            ? FilledTabs(
                                                title:
                                                    furnishingTypes[index].name)
                                            : UnfilledTab(
                                                title:
                                                    furnishingTypes[index].name,
                                              ),
                                      );
                                    },
                                    separatorBuilder:
                                        (BuildContext context, int index) {
                                      return SizedBox(
                                        width: 13,
                                      );
                                    },
                                  ),
                                ),
                              if (filterProvider.selectedTab! == 3)
                                SizedBox(
                                  height: 25,
                                ),
                              if (filterProvider.selectedTab! == 3)
                                Text(
                                  'Room Type',
                                  style: AppTextStyles.wowId(),
                                ),
                              if (filterProvider.selectedTab! == 3)
                                SizedBox(
                                  height: 6,
                                ),
                              if (filterProvider.selectedTab! == 3)
                                SizedBox(
                                  height: 35,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: roomCategoryTypes.length,
                                    itemBuilder: (context, index) {
                                      final propertyTypeItem =
                                          roomCategoryTypes[index];
                                      // Check if the current item is selected
                                      final isSelected = filterProvider
                                          .selectedRoomcategoriesTypes!
                                          .contains(propertyTypeItem.name);

                                      return InkWell(
                                        onTap: () =>
                                            filterProvider.roomcategoryHandle(
                                                isSelected,
                                                propertyTypeItem.name),
                                        // onTap: () {
                                        //   setState(() {
                                        //     if (isSelected) {
                                        //       // If it's already selected, remove it
                                        //       selectedRoomcategoriesTypes
                                        //           .remove(propertyTypeItem.name);
                                        //     } else {
                                        //       // If it's not selected, add it
                                        //       selectedRoomcategoriesTypes
                                        //           .add(propertyTypeItem.name);
                                        //     }
                                        //   });
                                        // },
                                        // Display the filled or unfilled tab based on selection
                                        child: isSelected
                                            ? FilledTabs(
                                                title: propertyTypeItem.name,
                                              )
                                            : UnfilledTab(
                                                title: propertyTypeItem.name,
                                              ),
                                      );
                                    },
                                    separatorBuilder:
                                        (BuildContext context, int index) {
                                      return SizedBox(
                                        width: 13,
                                      );
                                    },
                                  ),
                                ),
                              if (filterProvider.selectedTab! == 3)
                                SizedBox(
                                  height: 25,
                                ),
                              if (filterProvider.selectedTab! == 3)
                                Text(
                                  'PG For',
                                  style: AppTextStyles.wowId(),
                                ),
                              if (filterProvider.selectedTab! == 3)
                                SizedBox(
                                  height: 6,
                                ),
                              if (filterProvider.selectedTab! == 3)
                                SizedBox(
                                  height: 35,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: prefferedgenderTypes.length,
                                    itemBuilder: (context, index) {
                                      final propertyTypeItem =
                                          prefferedgenderTypes[index];
                                      final isSelected =
                                          propertyTypeItem.name ==
                                              filterProvider.selectedGender;
                                      // final isSelected = index == propertTenantType;
                                      return InkWell(
                                        onTap: () => filterProvider
                                            .selectGenderType(isSelected
                                                ? null
                                                : propertyTypeItem.name),
                                        // onTap: () {
                                        //   setState(() {
                                        //     if (isSelected) {
                                        //       selectedGender = null;
                                        //     } else {
                                        //       selectedGender = propertyTypeItem.name;
                                        //     }
                                        //   });
                                        // },
                                        child: isSelected
                                            ? FilledTabs(
                                                title:
                                                    prefferedgenderTypes[index]
                                                        .name,
                                              )
                                            : UnfilledTab(
                                                title:
                                                    prefferedgenderTypes[index]
                                                        .name,
                                              ),
                                      );
                                    },
                                    separatorBuilder:
                                        (BuildContext context, int index) {
                                      return SizedBox(
                                        width: 13,
                                      );
                                    },
                                  ),
                                ),
                              if (filterProvider.selectedTab! == 3)
                                SizedBox(
                                  height: 25,
                                ),
                              if (filterProvider.selectedTab! == 3)
                                Text(
                                  'Food Preference',
                                  style: AppTextStyles.wowId(),
                                ),
                              if (filterProvider.selectedTab! == 3)
                                SizedBox(
                                  height: 6,
                                ),
                              if (filterProvider.selectedTab! == 3)
                                SizedBox(
                                  height: 35,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: foodProvidedTypes.length,
                                    itemBuilder: (context, index) {
                                      final propertyTypeItem =
                                          foodProvidedTypes[index];
                                      final isSelected = propertyTypeItem
                                              .name ==
                                          filterProvider.selectedFoodProvider;
                                      // final isSelected = index == propertTenantType;
                                      return InkWell(
                                        onTap: () => filterProvider
                                            .selectFoodProvider(isSelected
                                                ? null
                                                : propertyTypeItem.name),
                                        // onTap: () {
                                        //   setState(() {
                                        //     if (isSelected) {
                                        //       selectedFoodProvider = null;
                                        //     } else {
                                        //       selectedFoodProvider =
                                        //           propertyTypeItem.name;
                                        //     }
                                        //   });
                                        // },
                                        child: isSelected
                                            ? FilledTabs(
                                                title: foodProvidedTypes[index]
                                                    .name,
                                              )
                                            : UnfilledTab(
                                                title: foodProvidedTypes[index]
                                                    .name,
                                              ),
                                      );
                                    },
                                    separatorBuilder:
                                        (BuildContext context, int index) {
                                      return SizedBox(
                                        width: 13,
                                      );
                                    },
                                  ),
                                ),
                              if (filterProvider.selectedTab! == 3)
                                SizedBox(
                                  height: 25,
                                ),
                              if (filterProvider.selectedTab! == 3)
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Price Range',
                                    style: AppTextStyles.wowId(),
                                  ),
                                ),
                              if (filterProvider.selectedTab! == 3)
                                SizedBox(
                                  height: 6,
                                ),
                              if (filterProvider.selectedTab! == 3)
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: SizedBox(
                                        height: 35,
                                        // width: MediaQuery.of(context)
                                        //         .size
                                        //         .width *
                                        //     0.25,
                                        child: KeyboardActions(
                                          disableScroll: true,
                                          config: KeyboardActionsUtils
                                              .getKeyboardActionsConfig(
                                                  filterProvider.minPGfocusNode,
                                                  TextInputType.number),
                                          child: TextFormField(
                                            focusNode:
                                                filterProvider.minPGfocusNode,
                                            textInputAction:
                                                TextInputAction.done,
                                            // initialValue: _minArea ?? "",
                                            // controller: TextEditingController(text: _minArea??""),
                                            controller: filterProvider
                                                .minPGPriceController,

                                            keyboardType:
                                                TextInputType.numberWithOptions(
                                                    decimal: false),
                                            onChanged:
                                                filterProvider.setPgminPrice,
                                            decoration: InputDecoration(
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                      vertical: 5,
                                                      horizontal: 5),
                                              hintText: "Min price",
                                              prefixText: "₹",
                                              hintStyle: TextStyle(
                                                  color: Color(0XFF6676B0)),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                borderSide: const BorderSide(
                                                    color: Color(0XFF6676B0)),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                borderSide: const BorderSide(
                                                    color: Color(0XFF6676B0)),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                borderSide: const BorderSide(
                                                    color: Color(0XFF6676B0),
                                                    width: 2),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    Expanded(
                                      child: SizedBox(
                                        height: 35,
                                        child: KeyboardActions(
                                          disableScroll: true,
                                          config: KeyboardActionsUtils
                                              .getKeyboardActionsConfig(
                                                  filterProvider.maxPGfocusNode,
                                                  TextInputType.number),
                                          child: TextFormField(
                                            focusNode:
                                                filterProvider.maxPGfocusNode,
                                            controller: filterProvider
                                                .maxPGPriceController,
                                            textInputAction:
                                                TextInputAction.done,
                                            keyboardType:
                                                TextInputType.numberWithOptions(
                                                    decimal: false),
                                            //  controller: TextEditingController(text: maxArea??""),
                                            onChanged:
                                                filterProvider.setPgmaxPrice,

                                            //  (value) {
                                            //   setState(() {
                                            //     pgMaxPrice = value;
                                            //   });
                                            // },
                                            decoration: InputDecoration(
                                              hintStyle: TextStyle(
                                                  color: Color(0XFF6676B0)),
                                              hintText: "Max Price",
                                              prefixText: "₹",
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                      vertical: 5,
                                                      horizontal: 5),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                borderSide: const BorderSide(
                                                    color: Color(0XFF6676B0)),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                borderSide: const BorderSide(
                                                    color: Color(0XFF6676B0)),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                borderSide: const BorderSide(
                                                    color: Color(0XFF6676B0),
                                                    width: 2),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              SizedBox(
                                height: 25,
                              ),
                              Text(
                                  'Show Properties with Accessibility Features',
                                  style: AppTextStyles.wowId()),
                              SizedBox(
                                height: 6,
                              ),
                              SizedBox(
                                height: 35,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: diaabledTypes.length,
                                  itemBuilder: (context, index) {
                                    final type = diaabledTypes[index];
                                    final isSelected =
                                        type == filterProvider.selectedDisables;
                                    return InkWell(
                                      onTap: () => filterProvider.setDisables(
                                          isSelected ? null : type),
                                      // onTap: () {
                                      //   setState(() {
                                      //     if (isSelected) {
                                      //       selectedDisables = null;
                                      //     } else {
                                      //       selectedDisables = type;
                                      //     }
                                      //     //  selectedDisables = type == selectedDisables ? null : type;
                                      //   });
                                      // },
                                      child: isSelected
                                          ? FilledTabs(title: type)
                                          : UnfilledTab(title: type),
                                    );
                                  },
                                  separatorBuilder:
                                      (BuildContext context, int index) {
                                    return SizedBox(
                                      width: 13,
                                    );
                                  },
                                ),
                              ),
                              if (widget.userType == 1)
                                SizedBox(
                                  height: 25,
                                ),
                              if (widget.userType == 1)
                                Text(
                                  'Search Property By Rating',
                                  style: AppTextStyles.wowId(),
                                ),
                              if (widget.userType == 1)
                                SizedBox(
                                  height: 6,
                                ),
                              if (widget.userType == 1)
                                SizedBox(
                                  width: double.infinity,
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        height: 35,
                                        child: RatingBar.builder(
                                          initialRating:
                                              filterProvider.rating == null
                                                  ? 0
                                                  : filterProvider.rating!
                                                      .toDouble(),
                                          minRating: 0,
                                          direction: Axis.horizontal,
                                          allowHalfRating: false,
                                          itemCount: 5,
                                          itemSize: 35,
                                          itemPadding: EdgeInsets.symmetric(
                                              horizontal: 4.0),
                                          unratedColor: Color(0XFF6676B0),
                                          //glowColor: Color(0XFF6676B0),
                                          itemBuilder: (context, _) => Icon(
                                            Icons.star,
                                            color: Colors.amber,
                                          ),
                                          onRatingUpdate: (_rating) {
                                            filterProvider
                                                .setRating(_rating.toInt());
                                            // setState(() {
                                            //   rating = _rating.toInt();
                                            // });
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              SizedBox(
                                height: 12,
                              ),
                              if (widget.userType == 1 &&
                                  filterProvider.selectedTab! != 3)
                                ExpansionTile(
                                  tilePadding:
                                      EdgeInsets.symmetric(horizontal: 8),
                                  backgroundColor: Color(0XFFE9EEFF),
                                  shape: RoundedRectangleBorder(
                                    side: BorderSide.none,
                                    borderRadius: BorderRadius.circular(0),
                                  ),
                                  collapsedShape: RoundedRectangleBorder(
                                    side: BorderSide.none,
                                    borderRadius: BorderRadius.circular(0),
                                  ),
                                  title: Padding(
                                    padding: const EdgeInsets.only(top: 20),
                                    child: Text(
                                      'Show Advanced Filters',
                                      style: GoogleFonts.nunito(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0XFF082693),
                                        //decoration: TextDecoration.underline
                                      ),
                                    ),
                                  ),
                                  subtitle: Text(
                                    '',
                                    style: AppTextStyles.stepTitle,
                                  ),
                                  onExpansionChanged: (expanded) {
                                    filterProvider.setExpanded(expanded);
                                    if (filterProvider.isExpanded) {
                                      filterProvider.scrollToBottom();
                                    }
                                  },
                                  // childrenPadding: EdgeInsets.symmetric(
                                  //     horizontal: 10, vertical: 10),
                                  children: <Widget>[
                                    Container(
                                      color: Color(0XFFE9EEFF),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // SizedBox(
                                          //   height: 10,
                                          // ),

                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              'Built-up Area',
                                              style: AppTextStyles
                                                  .heading14BlackMedium,
                                            ),
                                          ),
                                          SizedBox(
                                            height: 6,
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              SizedBox(
                                                height: 35,
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.25,
                                                child: TextFormField(
                                                  // initialValue: _minArea ?? "",
                                                  // controller: TextEditingController(text: _minArea??""),
                                                  controller: filterProvider
                                                      .minAreaController,
                                                  keyboardType: TextInputType
                                                      .numberWithOptions(
                                                          decimal: true),
                                                  onChanged:
                                                      filterProvider.setMinArea,

                                                  //  (value) {
                                                  //   setState(() {
                                                  //     minArea = value;
                                                  //   });
                                                  // },
                                                  decoration: InputDecoration(
                                                    fillColor: Colors.white,
                                                    filled: true,
                                                    contentPadding:
                                                        EdgeInsets.symmetric(
                                                            vertical: 5,
                                                            horizontal: 5),
                                                    hintText: "Min Area",
                                                    border: OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                      borderSide:
                                                          const BorderSide(
                                                              color: Color(
                                                                  0XFF6676B0)),
                                                    ),
                                                    enabledBorder:
                                                        OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                      borderSide:
                                                          const BorderSide(
                                                              color: Color(
                                                                  0XFF6676B0)),
                                                    ),
                                                    focusedBorder:
                                                        OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                      borderSide:
                                                          const BorderSide(
                                                              color: Color(
                                                                  0XFF6676B0),
                                                              width: 2),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 10,
                                              ),
                                              SizedBox(
                                                height: 35,
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.25,
                                                child: TextFormField(
                                                  controller: filterProvider
                                                      .maxAreaController,
                                                  keyboardType: TextInputType
                                                      .numberWithOptions(
                                                          decimal: true),
                                                  //  controller: TextEditingController(text: maxArea??""),
                                                  onChanged:
                                                      filterProvider.setMaxArea,
                                                  decoration: InputDecoration(
                                                    filled: true,
                                                    fillColor: Colors.white,
                                                    hintText: "Max Area",
                                                    contentPadding:
                                                        EdgeInsets.symmetric(
                                                            vertical: 5,
                                                            horizontal: 5),
                                                    border: OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                      borderSide:
                                                          const BorderSide(
                                                              color: Color(
                                                                  0XFF6676B0)),
                                                    ),
                                                    enabledBorder:
                                                        OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                      borderSide:
                                                          const BorderSide(
                                                              color: Color(
                                                                  0XFF6676B0)),
                                                    ),
                                                    focusedBorder:
                                                        OutlineInputBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                      borderSide:
                                                          const BorderSide(
                                                              color: Color(
                                                                  0XFF6676B0),
                                                              width: 2),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 10,
                                              ),
                                              Container(
                                                height: 35,
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 5),
                                                decoration: BoxDecoration(
                                                  color: Color(0XFF6676B0),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  border: Border.all(
                                                      color: Color(0XFF6676B0)),
                                                ),
                                                child: (filterProvider
                                                            .units.length >
                                                        1)
                                                    ? DropdownButton<String>(
                                                        value: filterProvider
                                                            .selectedUnit,
                                                        onChanged: filterProvider
                                                            .setSelectedUnit,
                                                        items: filterProvider
                                                            .units
                                                            .map<
                                                                DropdownMenuItem<
                                                                    String>>(
                                                              (String value) =>
                                                                  DropdownMenuItem<
                                                                      String>(
                                                                value: value,
                                                                child:
                                                                    Text(value),
                                                              ),
                                                            )
                                                            .toList(),
                                                        selectedItemBuilder:
                                                            (BuildContext
                                                                context) {
                                                          return filterProvider
                                                              .units
                                                              .map<Widget>(
                                                                  (String
                                                                      item) {
                                                            return Center(
                                                              child: Text(
                                                                item,
                                                                style: TextStyle(
                                                                    color: Colors
                                                                        .white),
                                                              ),
                                                            );
                                                          }).toList();
                                                        },
                                                        underline: Container(),
                                                        dropdownColor:
                                                            Colors.white,
                                                        iconEnabledColor:
                                                            Colors.white,
                                                      )
                                                    : Center(
                                                        child: Text(
                                                          filterProvider
                                                                  .selectedUnit ??
                                                              '',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500),
                                                        ),
                                                      ),
                                              )
                                            ],
                                          ),
                                          SizedBox(
                                            height: 15,
                                          ),
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text('Property Facing',
                                                style: AppTextStyles
                                                    .heading14BlackMedium),
                                          ),
                                          SizedBox(
                                            height: 6,
                                          ),
                                          SizedBox(
                                            height: 35,
                                            child: ListView.separated(
                                              scrollDirection: Axis.horizontal,
                                              itemCount: _faceType.length,
                                              itemBuilder: (context, index) {
                                                final type = _faceType[index];
                                                final isSelected = type ==
                                                    filterProvider
                                                        .selectedFaceType;
                                                return InkWell(
                                                  onTap: () => filterProvider
                                                      .setSelectedFace(
                                                          isSelected
                                                              ? null
                                                              : type),
                                                  // onTap: () {
                                                  //   setState(() {
                                                  //     if (isSelected) {
                                                  //       selectedFaceType = null;
                                                  //     } else {
                                                  //       selectedFaceType = type;
                                                  //     }
                                                  //     // selectedFaceType = type;
                                                  //   });
                                                  // },
                                                  child: isSelected
                                                      ? FilledTabs(title: type)
                                                      : UnfilledTab(
                                                          title: type),
                                                );
                                              },
                                              separatorBuilder:
                                                  (BuildContext context,
                                                      int index) {
                                                return SizedBox(
                                                  width: 13,
                                                );
                                              },
                                            ),
                                          ),
                                          // SizedBox(
                                          //     height: 25,
                                          //   ),
                                          //      Align(
                                          //     alignment: Alignment.centerLeft,
                                          //     child: Text(
                                          //       'Amenities',
                                          //       style: GoogleFonts.nunito(
                                          //         fontSize: 14,
                                          //         fontWeight: FontWeight.w500,
                                          //         color: Colors.black,
                                          //       ),
                                          //     ),
                                          //   ),
                                          //   SizedBox(
                                          //     height: 6,
                                          //   ),
                                          //   buildCheckboxes(),
                                          SizedBox(
                                            height: 25,
                                          ),
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text('Property Age',
                                                style: AppTextStyles
                                                    .heading14BlackMedium),
                                          ),
                                          SizedBox(
                                            height: 6,
                                          ),
                                          // SizedBox(
                                          //   height: 35,
                                          //   child: ListView.separated(
                                          //     scrollDirection: Axis.horizontal,
                                          //     itemCount: propertyAge.length,
                                          //     itemBuilder: (context, index) {
                                          //       final propertyTypeItem =
                                          //           propertyAge[index];
                                          //       final isSelected =
                                          //           propertyTypeItem.id ==
                                          //               filterProvider
                                          //                   .ageCurrentIndex;
                                          //       // final isSelected = index == propertFurnishing;
                                          //       return InkWell(
                                          //         onTap: () => filterProvider
                                          //             .setPropertyAge(isSelected
                                          //                 ? null
                                          //                 : propertyTypeItem
                                          //                     .id),
                                          //         // onTap: () {
                                          //         //   setState(() {
                                          //         //     if (isSelected) {
                                          //         //       ageCurrentIndex = null;
                                          //         //     } else {
                                          //         //       ageCurrentIndex =
                                          //         //           propertyTypeItem.id;
                                          //         //     }
                                          //         //   });
                                          //         // },
                                          //         child: isSelected
                                          //             ? FilledTabs(
                                          //                 title:
                                          //                     propertyAge[index]
                                          //                         .name)
                                          //             : UnfilledTab(
                                          //                 title:
                                          //                     propertyAge[index]
                                          //                         .name,
                                          //               ),
                                          //       );
                                          //     },
                                          //     separatorBuilder:
                                          //         (BuildContext context,
                                          //             int index) {
                                          //       return SizedBox(
                                          //         width: 13,
                                          //       );
                                          //     },
                                          //   ),
                                          // ),
                                          SizedBox(
                                            height:
                                                33, // Adjust height as needed
                                            child: ListView.builder(
                                              scrollDirection: Axis.horizontal,
                                              itemCount: propertyAge.length,
                                              itemBuilder: (context, index) {
                                                final propertyTypeItem =
                                                    propertyAge[index];
                                                final isSelected =
                                                    propertyTypeItem.id ==
                                                        filterProvider
                                                            .ageCurrentIndex;

                                                return Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          right: 12),
                                                  child: InkWell(
                                                    onTap: () {
                                                      filterProvider
                                                          .setPropertyAge(
                                                        isSelected
                                                            ? null
                                                            : propertyTypeItem
                                                                .id,
                                                      );
                                                    },
                                                    child: Container(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 10,
                                                              vertical: 8),
                                                      decoration: BoxDecoration(
                                                        color: isSelected
                                                            ? AppColors
                                                                .secondary_color
                                                                .withOpacity(
                                                                    0.1)
                                                            : Colors.white,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                        border: Border.all(
                                                          color: isSelected
                                                              ? AppColors
                                                                  .secondary_color
                                                              : Color(
                                                                  0XFF6676B0),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        propertyTypeItem.name,
                                                        style:
                                                            GoogleFonts.nunito(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: isSelected
                                                              ? AppColors
                                                                  .secondary_color
                                                              : Color(
                                                                  0XFF6676B0),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),

                                          SizedBox(
                                            height: 25,
                                          ),
                                          if (filterProvider.selectedTab == 1)
                                            Align(
                                              alignment: Alignment.centerLeft,
                                              child: Text('Community',
                                                  style: AppTextStyles
                                                      .heading14BlackMedium),
                                            ),
                                          if (filterProvider.selectedTab == 1)
                                            SizedBox(
                                              height: 6,
                                            ),
                                          if (filterProvider.selectedTab == 1)
                                            SizedBox(
                                              height: 35,
                                              child: ListView.separated(
                                                scrollDirection:
                                                    Axis.horizontal,
                                                itemCount: comunityTypes.length,
                                                itemBuilder: (context, index) {
                                                  final type =
                                                      comunityTypes[index];
                                                  final isSelected = type ==
                                                      filterProvider
                                                          .selectedCommunity;
                                                  return InkWell(
                                                    onTap: () => filterProvider
                                                        .setPropertyCommunity(
                                                            isSelected
                                                                ? null
                                                                : type),
                                                    // onTap: () {
                                                    //   setState(() {
                                                    //     if (isSelected) {
                                                    //       selectedCommunity = null;
                                                    //     } else {
                                                    //       selectedCommunity = type;
                                                    //     }
                                                    //   });
                                                    // },
                                                    child: isSelected
                                                        ? FilledTabs(
                                                            title: type)
                                                        : UnfilledTab(
                                                            title: type),
                                                  );
                                                },
                                                separatorBuilder:
                                                    (BuildContext context,
                                                        int index) {
                                                  return SizedBox(
                                                    width: 13,
                                                  );
                                                },
                                              ),
                                            ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String formatPrice(int value) {
    if (value >= 100000) {
      return '${(value / 100000).toStringAsFixed(value % 100000 == 0 ? 0 : 1)}L';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(value % 1000 == 0 ? 0 : 1)}k';
    } else {
      return value.toString();
    }
  }

  Future<void> _updateSimilarLocalities(double lat, double lng) async {
    final key =
        "${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}"; // rounding to avoid floating point noise
    print("Checking cache for key: $key");

    if (_locationCache.containsKey(key)) {
      print("Using cached data for: $key");
      setState(() {
        similarLocalities.addAll(_locationCache[key]!);
      });
      return;
    }

    print("Fetching new data for: $key");
    Logger().e("Fetching new data for: $key");
    try {
      List<Map<String, String>> nearbyPlaces =
          await WebService.fetchNearbySimilarPlaces(lat, lng);

      List<String> newLocalities = [];

      for (var place in nearbyPlaces) {
        String displayName = place['name'] ?? '';
        String vicinity = place['vicinity'] ?? '';

        if (!similarLocalities.contains(displayName)) {
          newLocalities.add(displayName);
        } else if (vicinity.isNotEmpty &&
            !similarLocalities.contains(vicinity)) {
          newLocalities.add(vicinity);
        }
      }

      setState(() {
        similarLocalities.addAll(newLocalities);
      });

      _locationCache[key] = newLocalities; // Save to cache
    } catch (e) {
      print("Error fetching places: $e");
    }
  }

  Future<void> _updateSelectedPopularArea(double lat, double lng) async {
    final currentKey = '${lat.toStringAsFixed(4)}_${lng.toStringAsFixed(4)}';
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // Skip if same location and recent update
    if (_lastLocationKey == currentKey &&
        DateTime.now().difference(_lastLocationUpdate!) <
            _locationCacheDuration) {
      return;
    }

    _lastLocationKey = currentKey;
    _lastLocationUpdate = DateTime.now();

    print("Reverse geocoding for $lat, $lng");
    Logger().e("Reverse geocoding for $lat, $lng");
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final place = placemarks[0];
        setState(() {
          selectedPopularAreas.clear();

          if (place.subLocality != null && place.subLocality!.isNotEmpty) {
            selectedPopularAreas.add(place.subLocality!);
          }
          if (place.locality != null && place.locality!.isNotEmpty) {
            selectedPopularAreas.add(place.locality!);
          }
          print(selectedPopularAreas);
          prefs.setStringList("selectedPopularAreas", selectedPopularAreas);
        });
      }
    } catch (e) {
      print('Error updating selected area: $e');
    }
  }

  Future<void> _loadSelectedPopularAreas() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? savedAreas = prefs.getStringList("selectedPopularAreas");

    if (savedAreas != null && savedAreas.isNotEmpty) {
      setState(() {
        selectedPopularAreas = savedAreas;
      });
    }
  }
}

class AvailabilityTab extends StatelessWidget {
  final String title;
  final bool isSelected;

  const AvailabilityTab({
    super.key,
    required this.title,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      //height: 40,
      //width: 98,
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.secondary_color.withOpacity(0.1)
            : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? AppColors.secondary_color : Color(0XFF6676B0),
        ),
      ),
      child: Center(
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected ? AppColors.secondary_color : Color(0XFF6676B0),
          ),
        ),
      ),
    );
  }
}
