import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/keyboardActionUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/tabBarUtils.dart';
import 'package:who_we/view/property_listing.dart';
import 'package:who_we/viewmodal/searchFilter_view_modal.dart';

class FilterScreen extends StatefulWidget {
  final int userType;
  final List<String> selectedAreas;
  final String currentLocation;
  FilterScreen({
    Key? key,
    required this.userType,
    required this.selectedAreas,
    required this.currentLocation,
  }) : super(key: key);

  @override
  State<FilterScreen> createState() => FilterScreenState();
}

class FilterScreenState extends State<FilterScreen> {
  // final FilterService filterService = FilterService();
  final List<String> units = ['sqft', 'sqm', 'acre', "cent", "ground"];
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FilterProvider>(context, listen: false).init();
    });
    getSource();
    //  getPrefSource();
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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBarHeader(),
      bottomNavigationBar: Card(
        elevation: 15,
        shadowColor: Colors.grey,
        surfaceTintColor: Colors.white,
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: filterProvider.clearAllFilter,
                child: Text('Clear All',
                    style: AppTextStyles.rentLabel,),
              ),
              InkWell(
                onTap: () async {
                  await filterProvider.saveFilter();

                  // Optionally, you can close the filter sheet
                  Navigator.pop(context);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PropertyListing(
                        selectedtab: filterProvider.selectedTab,

                        userType: widget.userType,
                        currentlocation: widget
                            .currentLocation, // Replace with your user type logic
                      ),
                    ),
                  );
                },
                child: Container(
                  height: 40,
                  width: 160,
                  decoration: BoxDecoration(
                      color: AppColors.primary_color,
                      borderRadius: BorderRadius.circular(8)),
                  child: Center(
                      child: Text(
                    "Apply",
                    style: AppTextStyles.buttonWhite16Bold,
                  )),
                ),
              )
            ],
          ),
        ),
      ),
      body: Stack(children: [
        Column(
          children: [
            Container(
              height: 160,
              decoration: BoxDecoration(
                  image: DecorationImage(
                      fit: BoxFit.cover,
                      image: AssetImage(
                        'assets/decorationImage/Login background.png',
                      ))),
            )
          ],
        ),
        SizedBox(
          height: 30,
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Card(
              surfaceTintColor: Colors.white,
              color: Colors.white,
              elevation: 10,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
                child: SizedBox(
                  // height: MediaQuery.sizeOf(context).height * 0.68,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TabBarUtils(
                          onTabSelected: (int index) {
                             filterProvider.setSelectedTab(index);
                          }
                             ,
                          title_01: "Home",
                          title_02: "Commercial",
                          title_03: "PG",
                          currentIndex: filterProvider.selectedTab!,
                        ),
                        if (filterProvider.selectedTab! != 3)
                          SizedBox(
                            height: 20,
                          ),
                        if (filterProvider.selectedTab! != 3)
                          Text('Properties type',
                                                                    style: AppTextStyles. heading14BlackMedium
),
                        if (filterProvider.selectedTab! != 3)
                          SizedBox(
                            height: 6,
                          ),
                        if (filterProvider.selectedTab! != 3)
                          if (filterProvider.selectedTab! == 1)
                            SizedBox(
                              height: 35,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: propertyTypes.length,
                                itemBuilder: (context, index) {
                                  final propertyTypeItem = propertyTypes[index];
                                  // final isSelected =
                                  //     propertyTypeItem.id == propertyType;
                                  final isSelected =
                                      filterProvider.propertyType ==
                                          propertyTypeItem.id;
                                  return InkWell(
                                    onTap: () => filterProvider.setPropertyType(
                                        isSelected
                                            ? null
                                            : propertyTypeItem.id),
                                    child: isSelected
                                        ? FilledTabs(
                                            title: propertyTypeItem.type!)
                                        : UnfilledTab(
                                            title: propertyTypeItem.type!),
                                  );
                                  //  final propertyTypeItem = propertyTypes[index];
                                  //   final isSelected = propertyTypeItem.id == propertyType;
                                  // return InkWell(
                                  //   onTap: () {
                                  //     setState(() {
                                  //       propertyType = index;
                                  //     });
                                  //   },
                                  //   child: isSelected
                                  //       ? FilledTabs(
                                  //           title: propertyTypes[index].type!)
                                  //       : UnfilledTab(
                                  //           title: propertyTypes[index].type!,
                                  //         ),
                                  // );
                                },
                                separatorBuilder:
                                    (BuildContext context, int index) {
                                  return SizedBox(
                                    width: 13,
                                  );
                                },
                              ),
                            )
                          else
                            SizedBox(
                              height: 35,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: commercialpropertyTypes.length,
                                itemBuilder: (context, index) {
                                  final propertyTypeItem =
                                      commercialpropertyTypes[index];
                                  // final isSelected =
                                  //     propertyTypeItem.id == propertyType;
                                  final isSelected =
                                      filterProvider.propertyType ==
                                          propertyTypeItem.id;
                                  // final isSelected = index == propertyType;
                                  return InkWell(
                                    onTap: () => filterProvider.setPropertyType(
                                        isSelected
                                            ? null
                                            : propertyTypeItem.id),
                                    child: isSelected
                                        ? FilledTabs(
                                            title:
                                                commercialpropertyTypes[index]
                                                    .type!)
                                        : UnfilledTab(
                                            title:
                                                commercialpropertyTypes[index]
                                                    .type!,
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
                        if (filterProvider.selectedTab! != 3)
                          SizedBox(
                            height: 25,
                          ),
                        if (filterProvider.selectedTab! == 1)
                          Text('BHK Type',
                             style: AppTextStyles.wowId(),),
                        if (filterProvider.selectedTab! == 1)
                          SizedBox(
                            height: 6,
                          ),
                        if (filterProvider.selectedTab! == 1)
                          SizedBox(
                            height: 35,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: bhkTypes.length,
                              itemBuilder: (context, index) {
                                final propertyTypeItem = bhkTypes[index];
                                // final isSelected =
                                //     propertyTypeItem.id == bhkType;
                                final isSelected = propertyTypeItem.id ==
                                    filterProvider.bhkType;

                                // final isSelected = index == bhkType;
                                return InkWell(
                                  // onTap: () {
                                  //   setState(() {
                                  //     if (isSelected) {
                                  //       bhkType =
                                  //           null; // Deselect if the same tab is clicked
                                  //     } else {
                                  //       bhkType = propertyTypeItem.id;
                                  //     }
                                  //   });
                                  // },
                                  onTap: () => filterProvider.setBhkType(
                                      isSelected ? null : propertyTypeItem.id),
                                  child: isSelected
                                      ? FilledTabs(title: bhkTypes[index].name)
                                      : UnfilledTab(
                                          title: bhkTypes[index].name,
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
                          Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Text(
      "Price range",
      style: AppTextStyles.wowId(),
    ),
    Text(
      "₹${formatPrice(filterProvider.minPrice ?? 0)} - ₹${formatPrice(filterProvider.maxPrice ?? 1000000)} /month",
      style: AppTextStyles.wowId(),
    )
  ],
),

                        if (filterProvider.selectedTab! != 3)
                          SizedBox(
                            height: 10,
                          ),
                        if (filterProvider.selectedTab! != 3)
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 1,
                              thumbColor: Colors.white,
                              activeTrackColor: AppColors.secondary_color,
                              inactiveTrackColor: Color(0xFFDADADA),
                              overlayColor: Colors.blue.withOpacity(0.1),
                              thumbShape:
                                  RoundSliderThumbShape(enabledThumbRadius: 8),
                              overlayShape:
                                  RoundSliderOverlayShape(overlayRadius: 14),
                            ),
                            child: RangeSlider(
                                values: filterProvider.currentRangeValues!,
                                min: 0,
                                max: 1000000,
                                divisions: 2000,
                                // activeColor: AppColors.secondary_color,inactiveColor: Colors.white,
                                labels: RangeLabels(
                                  "₹${filterProvider.currentRangeValues!.start.round().toString()}",
                                  filterProvider.currentRangeValues!.end ==
                                          1000000
                                      ? '1000000'
                                      : "₹${filterProvider.currentRangeValues!.end.round().toString()}",
                                ),
                                onChanged: (RangeValues values) =>
                                    filterProvider
                                        .setCurrentRangeValues(values)),
                          ),
                        if (filterProvider.selectedTab! != 3)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "0",
                                style: AppTextStyles.wowId(),
                              ),
                              Text(
                                "10L",
                                 style: AppTextStyles.wowId(),
                              )
                            ],
                          ),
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
                        if (filterProvider.selectedTab! != 3)
                          SizedBox(
                            height: 25,
                          ),
                        if (filterProvider.selectedTab! != 3)
                          Text('Availability',
                              style: AppTextStyles.wowId(),),
                        if (filterProvider.selectedTab! != 3)
                          SizedBox(
                            height: 6,
                          ),
                        if (filterProvider.selectedTab! != 3)
                          SizedBox(
                            height: 35,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: availabilities.length,
                              itemBuilder: (context, index) {
                                final propertyTypeItem = availabilities[index];
                                final isSelected = propertyTypeItem.id ==
                                    filterProvider.selectedAvailability;
                                // final isSelected = index == selectedAvailability;
                                return InkWell(
                                  onTap: () => filterProvider.setAvailability(
                                      isSelected ? null : propertyTypeItem.id),
                                  // onTap: () {
                                  //   setState(() {
                                  //     if (isSelected) {
                                  //       selectedAvailability = null;
                                  //     } else {
                                  //       selectedAvailability =
                                  //           propertyTypeItem.id;
                                  //     }
                                  //   });
                                  // },
                                  child: isSelected
                                      ? FilledTabs(
                                          title: availabilities[index].name)
                                      : UnfilledTab(
                                          title: availabilities[index].name,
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
                        if (filterProvider.selectedTab! != 3)
                          SizedBox(
                            height: 25,
                          ),
                        if (filterProvider.selectedTab! == 1)
                          Text('Tenants Type',
                               style: AppTextStyles.wowId(),),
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
                                final propertyTypeItem = tenantTypes[index];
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
                          Text('Furnishing type ',
                              style: AppTextStyles.wowId(),),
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
                                final propertyTypeItem = furnishingTypes[index];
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
                                          title: furnishingTypes[index].name)
                                      : UnfilledTab(
                                          title: furnishingTypes[index].name,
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
                          Text('Room type',
                              style: AppTextStyles.wowId(),),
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
                                          isSelected, propertyTypeItem.name),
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
                          Text('PG type',
                              style: AppTextStyles.wowId(),),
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
                                final isSelected = propertyTypeItem.name ==
                                    filterProvider.selectedGender;
                                // final isSelected = index == propertTenantType;
                                return InkWell(
                                  onTap: () => filterProvider.selectGenderType(
                                      isSelected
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
                                              prefferedgenderTypes[index].name,
                                        )
                                      : UnfilledTab(
                                          title:
                                              prefferedgenderTypes[index].name,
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
                          Text('Food preference',
                                style: AppTextStyles.wowId(),),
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
                                final isSelected = propertyTypeItem.name ==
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
                                          title: foodProvidedTypes[index].name,
                                        )
                                      : UnfilledTab(
                                          title: foodProvidedTypes[index].name,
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
                              'Price range',
                               style: AppTextStyles.wowId(),
                            ),
                          ),
                        if (filterProvider.selectedTab! == 3)
                          SizedBox(
                            height: 6,
                          ),
                        if (filterProvider.selectedTab! == 3)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                      focusNode: filterProvider.minPGfocusNode,
                                      textInputAction: TextInputAction.done,
                                      // initialValue: _minArea ?? "",
                                      // controller: TextEditingController(text: _minArea??""),
                                      controller:
                                          filterProvider.minPGPriceController,

                                      keyboardType:
                                          TextInputType.numberWithOptions(
                                              decimal: false),
                                      onChanged: filterProvider.setPgminPrice,

                                      //  (value) {
                                      //   setState(() {
                                      //     pgMinPrice = value;
                                      //   });
                                      // },
                                      decoration: InputDecoration(
                                          contentPadding: EdgeInsets.symmetric(
                                              vertical: 5, horizontal: 5),
                                          hintText: "Min price",
                                          prefixText: "₹",
                                          border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                  color: Colors.grey))),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Expanded(
                                child: SizedBox(
                                  // width: MediaQuery.of(context)
                                  //         .size
                                  //         .width *
                                  //     0.25,
                                  height: 35,
                                  child: KeyboardActions(
                                    disableScroll: true,
                                    config: KeyboardActionsUtils
                                        .getKeyboardActionsConfig(
                                            filterProvider.maxPGfocusNode,
                                            TextInputType.number),
                                    child: TextFormField(
                                      focusNode: filterProvider.maxPGfocusNode,
                                      controller:
                                          filterProvider.maxPGPriceController,
                                      textInputAction: TextInputAction.done,
                                      keyboardType:
                                          TextInputType.numberWithOptions(
                                              decimal: false),
                                      //  controller: TextEditingController(text: maxArea??""),
                                      onChanged: filterProvider.setPgmaxPrice,

                                      //  (value) {
                                      //   setState(() {
                                      //     pgMaxPrice = value;
                                      //   });
                                      // },
                                      decoration: InputDecoration(
                                          hintText: "Max Price",
                                          prefixText: "₹",
                                          contentPadding: EdgeInsets.symmetric(
                                              vertical: 5, horizontal: 5),
                                          border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              borderSide: BorderSide(
                                                  color: Colors.grey))),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        // SizedBox(
                        //   height: 25,
                        // ),
                        // Text(
                        //   'Is physical accessibility available?',
                        //   style: GoogleFonts.nunito(
                        //     fontSize: 14,
                        //     fontWeight: FontWeight.w500,
                        //     color: Colors.black,
                        //   ),
                        // ),
                        // SizedBox(
                        //   height: 6,
                        // ),
                        // SizedBox(
                        //   height: 35,
                        //   child: ListView.separated(
                        //     scrollDirection: Axis.horizontal,
                        //     itemCount: diaabledTypes.length,
                        //     itemBuilder: (context, index) {
                        //       final type = diaabledTypes[index];
                        //       final isSelected =
                        //           type == filterProvider.selectedDisables;
                        //       return InkWell(
                        //         onTap: () => filterProvider
                        //             .setDisables(isSelected ? null : type),
                        //         // onTap: () {
                        //         //   setState(() {
                        //         //     if (isSelected) {
                        //         //       selectedDisables = null;
                        //         //     } else {
                        //         //       selectedDisables = type;
                        //         //     }
                        //         //     //  selectedDisables = type == selectedDisables ? null : type;
                        //         //   });
                        //         // },
                        //         child: isSelected
                        //             ? FilledTabs(title: type)
                        //             : UnfilledTab(title: type),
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
                        if (widget.userType == 1)
                          SizedBox(
                            height: 25,
                          ),
                        if (widget.userType == 1)
                          Text(
                            'Search property by rating?',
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
                                    initialRating: filterProvider.rating == null
                                        ? 0
                                        : filterProvider.rating!.toDouble(),
                                    minRating: 0,
                                    direction: Axis.horizontal,
                                    allowHalfRating: false,
                                    itemCount: 5,
                                    itemSize: 30,
                                    itemPadding:
                                        EdgeInsets.symmetric(horizontal: 4.0),
                                    itemBuilder: (context, _) => Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                    ),
                                    onRatingUpdate: (_rating) {
                                      filterProvider.setRating(_rating.toInt());
                                      // setState(() {
                                      //   rating = _rating.toInt();
                                      // });
                                    },
                                  ),
                                ),

                                // SizedBox(
                                //     width:
                                //         10), // Add some spacing between the RatingBar and Text if needed

                                // Container(
                                //   alignment: Alignment.centerLeft,
                                //   child: Text(
                                //     '$rating & above',
                                //     textAlign: TextAlign.start,
                                //     style: GoogleFonts.nunito(
                                //       fontSize: 15,
                                //       fontWeight: FontWeight.w500,
                                //       color: Colors.black,
                                //     ),
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                        SizedBox(
                          height: 12,
                        ),
                        if (widget.userType == 1 &&
                            filterProvider.selectedTab! != 3)
                          ExpansionTile(
                            tilePadding: EdgeInsets.symmetric(horizontal: 10),
                            backgroundColor: Colors.white,
                            collapsedBackgroundColor:
                                AppColors.secondary_color.withOpacity(0.3),
                            title: Text(
                              'Premium filter',
                             style: AppTextStyles.stepTitle,
                            ),
                            subtitle: Text(
                              'Get premium to use this filter',
                             style: AppTextStyles.stepTitle,
                            ),
                            onExpansionChanged: (expanded) {
                              filterProvider.setExpanded(expanded);
                              if (filterProvider.isExpanded) {
                                filterProvider.scrollToBottom();
                              }

                              // setState(() {
                              //   _isExpanded = expanded;
                              //   if (_isExpanded) {
                              //     _scrollToBottom(); // Scroll to the top when expanded
                              //   }
                              // });
                            },
                            childrenPadding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                            children: <Widget>[
                              Container(
                                color: Colors.white,
                                child: Column(
                                  children: [
                                    SizedBox(
                                      height: 10,
                                    ),

                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Built-up area',
                                        style: AppTextStyles.heading14BlackMedium,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 6,
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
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
                                            keyboardType:
                                                TextInputType.numberWithOptions(
                                                    decimal: true),
                                            onChanged:
                                                filterProvider.setMinArea,

                                            //  (value) {
                                            //   setState(() {
                                            //     minArea = value;
                                            //   });
                                            // },
                                            decoration: InputDecoration(
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                        vertical: 5,
                                                        horizontal: 5),
                                                hintText: "Min Area",
                                                border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                    borderSide: BorderSide(
                                                        color: Colors.grey))),
                                          ),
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
                                            keyboardType:
                                                TextInputType.numberWithOptions(
                                                    decimal: true),
                                            //  controller: TextEditingController(text: maxArea??""),
                                            onChanged:
                                                filterProvider.setMaxArea,

                                            //  (value) {
                                            //   setState(() {
                                            //     maxArea = value;
                                            //   });
                                            // },
                                            decoration: InputDecoration(
                                                hintText: "Max Area",
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                        vertical: 5,
                                                        horizontal: 5),
                                                border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                    borderSide: BorderSide(
                                                        color: Colors.grey))),
                                          ),
                                        ),
                                        Container(
                                          height: 35,
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 5),
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                  color: Colors.black
                                                      .withOpacity(0.5))),
                                          child: DropdownButton<String>(
                                            value: filterProvider.selectedUnit,
                                            onChanged:
                                                filterProvider.setSelectedUnit,

                                            //  (String? newUnit) {
                                            //   setState(() {
                                            //     selectedUnit = newUnit!;
                                            //   });
                                            // },
                                            items: filterProvider.units
                                                .map<DropdownMenuItem<String>>(
                                                  (String value) =>
                                                      DropdownMenuItem<String>(
                                                    value: value,
                                                    child: Text(value),
                                                  ),
                                                )
                                                .toList(),
                                            underline:
                                                Container(), // Remove the underline
                                          ),
                                        )
                                      ],
                                    ),
                                    SizedBox(
                                      height: 25,
                                    ),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Facing',
                                      style: AppTextStyles. heading14BlackMedium
                                      ),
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
                                              filterProvider.selectedFaceType;
                                          return InkWell(
                                            onTap: () =>
                                                filterProvider.setSelectedFace(
                                                    isSelected ? null : type),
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
                                      child: Text(
                                        'Property age',
                                                                             style: AppTextStyles. heading14BlackMedium

                                      ),
                                    ),
                                    SizedBox(
                                      height: 6,
                                    ),
                                    SizedBox(
                                      height: 35,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: propertyAge.length,
                                        itemBuilder: (context, index) {
                                          final propertyTypeItem =
                                              propertyAge[index];
                                          final isSelected = propertyTypeItem
                                                  .id ==
                                              filterProvider.ageCurrentIndex;
                                          // final isSelected = index == propertFurnishing;
                                          return InkWell(
                                            onTap: () => filterProvider
                                                .setPropertyAge(isSelected
                                                    ? null
                                                    : propertyTypeItem.id),
                                            // onTap: () {
                                            //   setState(() {
                                            //     if (isSelected) {
                                            //       ageCurrentIndex = null;
                                            //     } else {
                                            //       ageCurrentIndex =
                                            //           propertyTypeItem.id;
                                            //     }
                                            //   });
                                            // },
                                            child: isSelected
                                                ? FilledTabs(
                                                    title:
                                                        propertyAge[index].name)
                                                : UnfilledTab(
                                                    title:
                                                        propertyAge[index].name,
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
                                    SizedBox(
                                      height: 25,
                                    ),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Community',
                                                                             style: AppTextStyles. heading14BlackMedium

                                      ),
                                    ),
                                    SizedBox(
                                      height: 6,
                                    ),
                                    SizedBox(
                                      height: 35,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: comunityTypes.length,
                                        itemBuilder: (context, index) {
                                          final type = comunityTypes[index];
                                          final isSelected = type ==
                                              filterProvider.selectedCommunity;
                                          return InkWell(
                                            onTap: () => filterProvider
                                                .setPropertyCommunity(
                                                    isSelected ? null : type),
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
      ]),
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

}
