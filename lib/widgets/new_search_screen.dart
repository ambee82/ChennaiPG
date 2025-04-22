import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/service/filterService.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/keyboardActionUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/tabBarUtils.dart';
import 'package:who_we/view/property_listing.dart';



class NewSearch extends StatefulWidget {
  final int userType;
  final List<String> selectedAreas;
  final String currentLocation;
  NewSearch({
    Key? key,
    required this.userType,
    required this.selectedAreas,
    required this.currentLocation,
  }): super(key: key);

  @override
  State<NewSearch> createState() => NewSearchState();
}

class NewSearchState extends State<NewSearch> {
  final FilterService filterService = FilterService();
  final PageController _pageController = PageController();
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
  TextEditingController _minAreaController = TextEditingController();
  TextEditingController _maxAreaController = TextEditingController();
  TextEditingController _minPGPriceController = TextEditingController();
  TextEditingController _maxPGPriceController = TextEditingController();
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

  RangeValues _currentRangeValues = RangeValues(0.0, 1000000.0);
  int? _minPrice;
  int? _maxPrice;

  String selectedRange = "";
  bool _customTileExpanded = false;

  //premiumfilter
  String? _minArea = "";
  String? maxArea = "";
  String? pgMinPrice = "";
  String? pgMaxPrice = "";

  List<TenantType> roomCategoryTypes = [];
  List<TenantType> foodProvidedTypes = [];
  List<TenantType> prefferedgenderTypes = [];

  bool _isExpanded = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    getSource();
    //  getPrefSource();
  }

  Future<void> getPrefSource() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    const keys = [
      'propertyTypes',
      'bhk',
      'furnishing',
      'tenantType',
      'availability',
      'commercialpropertyTypes',
      'amenities',
      'propertyAge',
      'roomCategory',
      'foodProvided',
      'prefferedgender',
    ];

    // Fetch all the required JSON strings in a single operation
    final data = Map<String, String?>.fromIterable(keys,
        key: (key) => key as String,
        value: (key) => prefs.getString(key as String));

    setState(() {
      propertyTypes =
          decodeList<Commercial>(data['propertyTypes'], Commercial.fromJson);
      bhkTypes = decodeList<BHK>(data['bhk'], BHK.fromJson);
      furnishingTypes =
          decodeList<Furnishing>(data['furnishing'], Furnishing.fromJson);
      tenantTypes =
          decodeList<TenantType>(data['tenantType'], TenantType.fromJson);
      availabilities =
          decodeList<Availability>(data['availability'], Availability.fromJson);
      propertyAge =
          decodeList<PropertyAge>(data['propertyAge'], PropertyAge.fromJson);
      roomCategoryTypes =
          decodeList<TenantType>(data['roomCategory'], TenantType.fromJson);
      foodProvidedTypes =
          decodeList<TenantType>(data['foodProvided'], TenantType.fromJson);
      prefferedgenderTypes =
          decodeList<TenantType>(data['prefferedgender'], TenantType.fromJson);

      // Fetch additional values
      propertyType = prefs.getInt('selectedPropertyType');
      bhkType = prefs.getInt('selectedBhkType');
      selectedFaceType = prefs.getString('selectedFacing');
      _minPGPriceController.text = prefs.getString("selectedPGMinPrice") ?? "";
      _maxPGPriceController.text = prefs.getString("selectedPGMiaxPrice") ?? "";
      category = prefs.getString('selectedCategory');
      _currentRangeValues = RangeValues(
        prefs.getInt('selectedMinPrice')?.toDouble() ?? 0.0,
        prefs.getInt('selectedMaxPrice')?.toDouble() ?? 1000000.0,
      );

      // Parse area strings
      parseArea(prefs.getString('selectedMinArea'), _minAreaController,
          (value) => _minArea = value);
      parseArea(prefs.getString('selectedMaxArea'), _maxAreaController,
          (value) => maxArea = value);
    });
  }

  List<T> decodeList<T>(
      String? jsonString, T Function(Map<String, dynamic>) fromJson) {
    if (jsonString == null) return [];
    return (jsonDecode(jsonString) as List<dynamic>)
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // Helper to parse area strings and extract the unit
  void parseArea(String? areaString, TextEditingController controller,
      Function(String?) onUpdate) {
    if (areaString != null) {
      final match = RegExp(r'(\d+)\s*(\w+)').firstMatch(areaString);
      if (match != null) {
        controller.text = match.group(1)!;
        onUpdate(match.group(1));
        selectedUnit =
            units.contains(match.group(2)) ? match.group(2) : units.first;
      }
    }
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

      setState(() {
        propertyType = prefs.getInt('selectedPropertyType');
        bhkType = prefs.getInt('selectedBhkType');
        propertFurnishing = prefs.getInt('selectedFurnishing');
        propertTenantType = prefs.getInt('selectedTenantType');
        selectedAvailability = prefs.getInt('selectedAvailability');
        _minPrice = prefs.getInt('selectedMinPrice');
        _maxPrice = prefs.getInt('selectedMaxPrice');
        category = prefs.getString('selectedCategory');
        selectedRange = prefs.getString('selectedRange') ?? "";
        rating = prefs.getInt('selectedRating') ?? 0;
        selectedDisables = prefs.getString('selectedDisabled') ?? "";

        //       _minArea =  prefs.getString("selectedMinArea");
        // maxArea =  prefs.getString("selectedMaxArea");
        // print("getting maxarea==>${maxArea}");

        _selectedTab = category == "Home"
            ? 1
            : category == "Commercial"
                ? 2
                : category == "PG"
                    ? 3
                    : 1;

        String? minAreaString = prefs.getString("selectedMinArea");
        String? maxAreaString = prefs.getString("selectedMaxArea");
        if (minAreaString != null) {
          final RegExp regex = RegExp(r'(\d+)\s*(\w+)');
          final match = regex.firstMatch(minAreaString);
          if (match != null) {
            setState(() {
              _minAreaController.text = match.group(1)!;
            });

            _minArea = match.group(1); // The number part
            String? extractedUnit = match.group(2); // The unit part
            // Ensure the extracted unit is valid
            if (units.contains(extractedUnit)) {
              selectedUnit = extractedUnit;
            } else {
              selectedUnit = units.first; // Set a default unit if invalid
            }
          }
        }

        if (maxAreaString != null) {
          final RegExp regex = RegExp(r'(\d+)\s*(\w+)');
          final match = regex.firstMatch(maxAreaString);
          if (match != null) {
            setState(() {
              _maxAreaController.text = match.group(1)!;
            });

            maxArea = match.group(1); // The number part
            String? extractedUnit = match.group(2); // The unit part
            // Ensure the extracted unit is valid
            if (units.contains(extractedUnit)) {
              selectedUnit = extractedUnit;
            } else {
              selectedUnit = units.first; // Set a default unit if invalid
            }
          }
        }

        // // Separate the number and the unit
        // if (minAreaString != null) {
        //   final RegExp regex = RegExp(r'(\d+)\s*(\w+)');
        //   final match = regex.firstMatch(minAreaString);
        //   if (match != null) {
        //     _minArea = match.group(1); // The number part
        //     selectedUnit = match.group(2); // The unit part
        //   }
        // }

        // if (maxAreaString != null) {
        //   final RegExp regex = RegExp(r'(\d+)\s*(\w+)');
        //   final match = regex.firstMatch(maxAreaString);
        //   if (match != null) {
        //     maxArea = match.group(1); // The number part
        //     selectedUnit = match.group(2); // The unit part (same as above)
        //   }
        // }
        selectedFaceType = prefs.getString("selectedFacing");

        ageCurrentIndex = prefs.getInt('selectedPropertyAge');
        selectedCommunity = prefs.getString("selectedCommunity");

        selectedRoomcategoriesTypes =
            prefs.getStringList("selectedRoomcategoriesTypes")!;
        pgMaxPrice = prefs.getString("selectedPGMiaxPrice");
        pgMinPrice = prefs.getString("selectedPGMinPrice");
        _minPGPriceController.text =
            prefs.getString("selectedPGMinPrice") ?? "";
        _maxPGPriceController.text =
            prefs.getString("selectedPGMiaxPrice") ?? "";

        selectedGender = prefs.getString("selectedGender");
        selectedFoodProvider = prefs.getString("selectedFoodProvider");
      });

      _currentRangeValues = RangeValues(
        _minPrice?.toDouble() ?? 0.0,
        _maxPrice?.toDouble() ?? 1000000.0,
      );
    } else {
      print('No data found in SharedPreferences');
    }
  }

  void toggleAmenity(int amenityId, bool value) {
    setState(() {
      selectedAmenities[amenityId] = value;
    });
  }

  Map<String, dynamic> constructAmenitiesSection() {
    Map<String, dynamic> amenitiesSection = {};
    selectedAmenities.forEach((amenityId, isSelected) {
      amenitiesSection[amenityId.toString()] = isSelected;
    });
    return amenitiesSection;
  }

  Map<String, bool> rentRanges = {
    'Under 7k': false,
    'From 7k - 12k': false,
    'From 12k - 20k': false,
  };

  void clearAllFilters() async {
    // print("minarea===>${maxArea}");
    setState(() {
      propertyType = null;
      bhkType = null;
      propertFurnishing = null;
      propertTenantType = null;
      selectedAvailability = null;

      // minPrice = null;
      // maxPrice = null;
      selectedRange = "";
      category = null;
      selectedDisables = "";
      rating = 0;
      _minPrice = 0;
      _maxPrice = 1000000;
      _minArea = "";
      maxArea = ""; //1000000
      _maxAreaController.clear();
      _minAreaController.clear();
      selectedFaceType = "";
      selectedCommunity = "";
      ageCurrentIndex = null;
      selectedFoodProvider = "";
      selectedGender = "";

      selectedRoomcategoriesTypes.clear();
      pgMaxPrice = "";
      pgMinPrice = "";
      _maxPGPriceController.clear();
      _minPGPriceController.clear();
    });
    await saveFilters();
    // filterService.clearAllFilters();
  }

  Future<void> saveFilters() async {
    Logger().d("saveFilters called==>$category");
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> amenitiesSection = constructAmenitiesSection();
    String amenitiesJson = jsonEncode(amenitiesSection);

    await prefs.setInt('selectedPropertyType', propertyType ?? -1);
    await prefs.setInt('selectedBhkType', bhkType ?? -1);
    await prefs.setInt('selectedFurnishing', propertFurnishing ?? -1);
    await prefs.setInt('selectedTenantType', propertTenantType ?? -1);
    await prefs.setInt('selectedAvailability', selectedAvailability ?? -1);
    await prefs.setInt('selectedMinPrice', _minPrice ?? 0);
    await prefs.setInt('selectedMaxPrice', _maxPrice ?? 1000000);
    await prefs.setString('selectedCategory', category ?? "");
    await prefs.setString('selectedRange', selectedRange);
    await prefs.setString('selectedDisabled', selectedDisables ?? "");
    await prefs.setInt('selectedRating', rating ?? 0);

    //premium filter
    // if(_minArea != "0")
    await prefs.setString(
      'selectedMinArea',
      _minArea != null && _minArea!.isNotEmpty
          ? "$_minArea $selectedUnit"
          : "", // Fallback to "0" if empty or null
    );

    await prefs.setString(
      'selectedMaxArea',
      maxArea != null && maxArea!.isNotEmpty
          ? "$maxArea $selectedUnit"
          : "", // Fallback to "10000000" if empty or null
    );
    //    await prefs.setString('selectedMinArea', "${_minArea ?? "0"} ${_minArea!.isNotEmpty ?  selectedUnit : ""}" );// _minArea ?? "" + "" + selectedUnit!
    // await prefs.setString('selectedMaxArea',  "${maxArea ?? "10000000"} ${maxArea!.isNotEmpty ? selectedUnit : ""}");
    await prefs.setString('selectedFacing', selectedFaceType ?? "");
    await prefs.setString('amenities', amenitiesJson);
    await prefs.setInt('selectedPropertyAge', ageCurrentIndex ?? -1);
    await prefs.setString('selectedCommunity', selectedCommunity ?? "");
    await prefs.setString('selectedFoodProvider', selectedFoodProvider ?? "");
    await prefs.setString('selectedGender', selectedGender ?? "");
    await prefs.setString('selectedPGMinPrice', pgMinPrice ?? "");
    await prefs.setString('selectedPGMiaxPrice', pgMaxPrice ?? "");
    await prefs.setStringList(
        "selectedRoomcategoriesTypes", selectedRoomcategoriesTypes ?? []);

    await Future.delayed(Duration(milliseconds: 100));
  }

  void applyFilters() async {
     Logger().d("saveFilters123 called==>$category");

    // Map<String, dynamic> amenitiesSection = constructAmenitiesSection();
    // String amenitiesJson = jsonEncode(amenitiesSection);
    // Map<String, dynamic> filters = {
    //   // Your filter logic to construct the payload
    //   'selectedPropertyType': propertyType,
    //   'selectedBhkType': bhkType,
    //   'selectedFurnishing': propertFurnishing,
    //   'selectedTenantType': propertTenantType,
    //   'selectedAvailability': selectedAvailability,
    //   'selectedMinPrice': _minPrice,
    //   'selectedMaxPrice': _maxPrice,
    //   'selectedCategory': category,
    //   'selectedRange': selectedRange,
    //   'selectedDisabled': selectedDisables,
    //   'selectedRating': rating,
    //   'selectedMinArea': _minArea != null && _minArea!.isNotEmpty
    //       ? "$_minArea $selectedUnit"
    //       : "",
    //   'selectedMaxArea': maxArea != null && maxArea!.isNotEmpty
    //       ? "$maxArea $selectedUnit"
    //       : "",
    //   'selectedFacing': selectedFaceType,
    //   'selectedPropertyAge': ageCurrentIndex,
    //   'selectedCommunity': selectedCommunity,
    //   'selectedFoodProvider': selectedFoodProvider,
    //   'selectedGender': selectedGender,
    //   'selectedPGMinPrice': pgMinPrice,
    //   'selectedPGMiaxPrice': pgMaxPrice,
    //   'selectedRoomcategoriesTypes': selectedRoomcategoriesTypes,
    //   'amenities' : amenitiesJson
    // };
    // await FilterService().saveFilters(filters);

    // Print or use payload as needed
    //print("eeeeeeeeeeeeee: ${payload}");
    await saveFilters();

    // Optionally, you can close the filter sheet
    Navigator.pop(context);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PropertyListing(
          selectedtab: _selectedTab,
          // propertyType:
          //     payload['property_type'] == -1 ? "" : payload['property_type'],
          // bhkType: payload['bedrooms'] == -1 ? "" : payload['bedrooms'],
          // propertyFurnishing:
          //     payload['furnishing'] == -1 ? "" : payload['furnishing'],
          // propertyTenantType:
          //     payload['tenants_type'] == -1 ? "" : payload['tenants_type'],
          // selectedAvailability:
          //     payload['availability'] == -1 ? "" : payload['availability'],
          // minPrice: payload['min_rent'] ?? "",
          // maxPrice: payload['max_rent'] ?? "",
          // category: payload["category"] ?? "",
          // rating: payload["rating"] ?? 0,
          // //disabledPerson: selectedDisables == null ? null : selectedDisables == "Yes" ? true : false,
          // disabledPerson: payload["disables"] ?? "",

          userType: widget.userType,
          currentlocation:
              widget.currentLocation, // Replace with your user type logic
        ),
      ),
    );
  }

  FocusNode _minPGfocusNode = FocusNode();
  FocusNode _maxPGfocusNode = FocusNode();

  /* Map<String, dynamic> _constructPayload() {
    Map<String, dynamic> payload = {
      "property_type": propertyType ?? "",
      "bedrooms": bhkType ?? "",
      "tenants_type": propertTenantType ?? "",
      "min_rent": _minPrice?.toString() ?? "",
      "max_rent": _maxPrice?.toString() ?? "",
      "availability": selectedAvailability ?? "",
      "furnishing": propertFurnishing ?? "",
      "category": category ?? "",
      "disables": selectedDisables ?? "",
      "rating": rating ?? 0,
    };
    return payload;
  } */

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  int _selectedTab = 1;
  void _scrollToBottom() {
    // Use different scroll physics for iOS and Android
    final scrollDuration = Platform.isIOS
        ? Duration(milliseconds: 300) // Slightly faster for iOS
        : Duration(milliseconds: 500); // Standard for Android

    // Add a delay to ensure the ExpansionTile has completed expanding
    Future.delayed(Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent, // Scroll to the bottom
          duration: scrollDuration,
          curve: Curves.easeInOut,
        );
      }
    });
  }

  Widget buildCheckboxes() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: amenitiesTypes.map((amenity) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  amenity.name,
                  style: GoogleFonts.nunito(
                    fontSize: 16.0,
                  ),
                ),
              ],
            ),
            Checkbox(
              value: selectedAmenities[amenity.id] ?? false,
              onChanged: (bool? value) {
                toggleAmenity(amenity.id, value ?? false);
              },
              activeColor: AppColors
                  .secondary_color, // Change the box color when checked
              checkColor: Colors.white, // Change the check color
              // hoverColor: Colors.green, // Change the color when hovering
            ),
          ],
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                onPressed: clearAllFilters,
                child: Text('Clear All',
                    style: GoogleFonts.nunito(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w600)),
              ),
              InkWell(
                onTap: applyFilters,
                child: Container(
                  height: 40,
                  width: 160,
                  decoration: BoxDecoration(
                      color: AppColors.primary_color,
                      borderRadius: BorderRadius.circular(8)),
                  child: Center(
                      child: Text(
                    "Apply",
                    style: GoogleFonts.nunito(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600),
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
                            setState(() {
                              print("getting index==>${index}");
                              _selectedTab = index;
                              category = index == 1
                                  ? "Home"
                                  : index == 2
                                      ? "Commercial"
                                      : index == 3
                                          ? "PG"
                                          : "";
                              // clearAllFilters();
                              // await saveFilters();
                            });
                          },
                          title_01: "Home",
                          title_02: "Commercial",
                          title_03: "PG",
                          currentIndex: _selectedTab,
                        ),
                        if (_selectedTab != 3)
                          SizedBox(
                            height: 20,
                          ),
                        if (_selectedTab != 3)
                          Text('Properties type',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              )),
                        if (_selectedTab != 3)
                          SizedBox(
                            height: 6,
                          ),
                        if (_selectedTab != 3)
                          if (_selectedTab == 1)
                            SizedBox(
                              height: 35,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: propertyTypes.length,
                                itemBuilder: (context, index) {
                                  final propertyTypeItem = propertyTypes[index];
                                  final isSelected =
                                      propertyTypeItem.id == propertyType;
                                  return InkWell(
                                    onTap: () {
                                      setState(() {
                                        if (isSelected) {
                                          propertyType = null;
                                        } else {
                                          propertyType = propertyTypeItem.id;
                                        }
                                        // Store the selected index ID
                                      });
                                    },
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
                                  final isSelected =
                                      propertyTypeItem.id == propertyType;
                                  // final isSelected = index == propertyType;
                                  return InkWell(
                                    onTap: () {
                                      setState(() {
                                        if (isSelected) {
                                          propertyType =
                                              null; // Deselect if the same tab is clicked
                                        } else {
                                          propertyType = propertyTypeItem
                                              .id; // Select the new tab
                                        }
                                        // propertyType = propertyTypeItem.id;
                                      });
                                    },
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
                        if (_selectedTab != 3)
                          SizedBox(
                            height: 25,
                          ),
                        if (_selectedTab == 1)
                          Text('BHK Type',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              )),
                        if (_selectedTab == 1)
                          SizedBox(
                            height: 6,
                          ),
                        if (_selectedTab == 1)
                          SizedBox(
                            height: 35,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: bhkTypes.length,
                              itemBuilder: (context, index) {
                                final propertyTypeItem = bhkTypes[index];
                                final isSelected =
                                    propertyTypeItem.id == bhkType;

                                // final isSelected = index == bhkType;
                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      if (isSelected) {
                                        bhkType =
                                            null; // Deselect if the same tab is clicked
                                      } else {
                                        bhkType = propertyTypeItem.id;
                                      }
                                    });
                                  },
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
                        if (_selectedTab == 1)
                          SizedBox(
                            height: 25,
                          ),
                        if (_selectedTab != 3)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Price range",
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  )),
                              Text(
                                  "₹${_minPrice ?? 0}-${_maxPrice ?? '1000000'} /month",
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ))
                            ],
                          ),
                        if (_selectedTab != 3)
                          SizedBox(
                            height: 10,
                          ),
                        if (_selectedTab != 3)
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
                              values: _currentRangeValues,
                              min: 0,
                              max: 1000000,
                              divisions: 2000,
                              // activeColor: AppColors.secondary_color,inactiveColor: Colors.white,
                              labels: RangeLabels(
                                "₹${_currentRangeValues.start.round().toString()}",
                                _currentRangeValues.end == 1000000
                                    ? '1000000'
                                    : "₹${_currentRangeValues.end.round().toString()}",
                              ),
                              onChanged: (RangeValues values) {
                                setState(() {
                                  _currentRangeValues = values;
                                  _minPrice = values.start.round();
                                  _maxPrice = values.end.round() == 1000000
                                      ? 1000000
                                      : values.end.round();
                                });
                              },
                            ),
                          ),
                        if (_selectedTab != 3)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "0",
                                style: GoogleFonts.nunito(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                "10L",
                                style: GoogleFonts.nunito(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              )
                            ],
                          ),
                        if (_selectedTab != 3)
                          SizedBox(
                            height: 25,
                          ),
                        if (_selectedTab != 3)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Suggestions",
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        if (_selectedTab != 3)
                          SizedBox(
                            height: 6,
                          ),
                        if (_selectedTab != 3)
                          SizedBox(
                            height: 35,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: rentRanges.keys.length,
                              itemBuilder: (context, index) {
                                final isSelected =
                                    rentRanges.keys.elementAt(index) ==
                                        selectedRange;
                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      final selectedValue =
                                          rentRanges.keys.elementAt(index);
                                      if (selectedValue == "Under 7k") {
                                        _minPrice = 0;
                                        _maxPrice = 7000;
                                      } else if (selectedValue ==
                                          "From 7k - 12k") {
                                        _minPrice = 7000;
                                        _maxPrice = 12000;
                                      } else if (selectedValue ==
                                          "From 12k - 20k") {
                                        _minPrice = 12000;
                                        _maxPrice = 20000;
                                      }
                                      selectedRange = selectedValue;
                                    });
                                  },
                                  child: isSelected
                                      ? FilledTabs(
                                          title:
                                              rentRanges.keys.elementAt(index),
                                        )
                                      : UnfilledTab(
                                          title:
                                              rentRanges.keys.elementAt(index),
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
                        if (_selectedTab != 3)
                          SizedBox(
                            height: 25,
                          ),
                        if (_selectedTab != 3)
                          Text('Availability',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              )),
                        if (_selectedTab != 3)
                          SizedBox(
                            height: 6,
                          ),
                        if (_selectedTab != 3)
                          SizedBox(
                            height: 35,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: availabilities.length,
                              itemBuilder: (context, index) {
                                final propertyTypeItem = availabilities[index];
                                final isSelected =
                                    propertyTypeItem.id == selectedAvailability;
                                // final isSelected = index == selectedAvailability;
                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      if (isSelected) {
                                        selectedAvailability = null;
                                      } else {
                                        selectedAvailability =
                                            propertyTypeItem.id;
                                      }
                                    });
                                  },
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
                        if (_selectedTab != 3)
                          SizedBox(
                            height: 25,
                          ),
                        if (_selectedTab == 1)
                          Text('Tenants Type',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              )),
                        if (_selectedTab == 1)
                          SizedBox(
                            height: 6,
                          ),
                        if (_selectedTab == 1)
                          SizedBox(
                            height: 35,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: tenantTypes.length,
                              itemBuilder: (context, index) {
                                final propertyTypeItem = tenantTypes[index];
                                final isSelected =
                                    propertyTypeItem.id == propertTenantType;
                                // final isSelected = index == propertTenantType;
                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      if (isSelected) {
                                        propertTenantType = null;
                                      } else {
                                        propertTenantType = propertyTypeItem.id;
                                      }
                                    });
                                  },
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
                        if (_selectedTab == 1)
                          SizedBox(
                            height: 25,
                          ),
                        if (_selectedTab != 3)
                          Text('Furnishing type ',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              )),
                        if (_selectedTab != 3)
                          SizedBox(
                            height: 6,
                          ),
                        if (_selectedTab != 3)
                          SizedBox(
                            height: 35,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: furnishingTypes.length,
                              itemBuilder: (context, index) {
                                final propertyTypeItem = furnishingTypes[index];
                                final isSelected =
                                    propertyTypeItem.id == propertFurnishing;
                                // final isSelected = index == propertFurnishing;
                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      if (isSelected) {
                                        propertFurnishing = null;
                                      } else {
                                        propertFurnishing = propertyTypeItem.id;
                                      }
                                    });
                                  },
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
                        if (_selectedTab == 3)
                          SizedBox(
                            height: 25,
                          ),
                        if (_selectedTab == 3)
                          Text('Room type',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              )),
                        if (_selectedTab == 3)
                          SizedBox(
                            height: 6,
                          ),
                        if (_selectedTab == 3)
                          SizedBox(
                            height: 35,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: roomCategoryTypes.length,
                              itemBuilder: (context, index) {
                                final propertyTypeItem =
                                    roomCategoryTypes[index];
                                // Check if the current item is selected
                                final isSelected = selectedRoomcategoriesTypes
                                    .contains(propertyTypeItem.name);

                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      if (isSelected) {
                                        // If it's already selected, remove it
                                        selectedRoomcategoriesTypes
                                            .remove(propertyTypeItem.name);
                                      } else {
                                        // If it's not selected, add it
                                        selectedRoomcategoriesTypes
                                            .add(propertyTypeItem.name);
                                      }
                                    });
                                  },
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
                        if (_selectedTab == 3)
                          SizedBox(
                            height: 25,
                          ),
                        if (_selectedTab == 3)
                          Text('PG type',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              )),
                        if (_selectedTab == 3)
                          SizedBox(
                            height: 6,
                          ),
                        if (_selectedTab == 3)
                          SizedBox(
                            height: 35,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: prefferedgenderTypes.length,
                              itemBuilder: (context, index) {
                                final propertyTypeItem =
                                    prefferedgenderTypes[index];
                                final isSelected =
                                    propertyTypeItem.name == selectedGender;
                                // final isSelected = index == propertTenantType;
                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      if (isSelected) {
                                        selectedGender = null;
                                      } else {
                                        selectedGender = propertyTypeItem.name;
                                      }
                                    });
                                  },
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
                        if (_selectedTab == 3)
                          SizedBox(
                            height: 25,
                          ),
                        if (_selectedTab == 3)
                          Text('Food preference',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              )),
                        if (_selectedTab == 3)
                          SizedBox(
                            height: 6,
                          ),
                        if (_selectedTab == 3)
                          SizedBox(
                            height: 35,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: foodProvidedTypes.length,
                              itemBuilder: (context, index) {
                                final propertyTypeItem =
                                    foodProvidedTypes[index];
                                final isSelected = propertyTypeItem.name ==
                                    selectedFoodProvider;
                                // final isSelected = index == propertTenantType;
                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      if (isSelected) {
                                        selectedFoodProvider = null;
                                      } else {
                                        selectedFoodProvider =
                                            propertyTypeItem.name;
                                      }
                                    });
                                  },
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
                        if (_selectedTab == 3)
                          SizedBox(
                            height: 25,
                          ),
                        if (_selectedTab == 3)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Price range',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        if (_selectedTab == 3)
                          SizedBox(
                            height: 6,
                          ),
                        if (_selectedTab == 3)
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
                                            _minPGfocusNode,
                                            TextInputType.number),
                                    child: TextFormField(
                                      focusNode: _minPGfocusNode,
                                      textInputAction: TextInputAction.done,
                                      // initialValue: _minArea ?? "",
                                      // controller: TextEditingController(text: _minArea??""),
                                      controller: _minPGPriceController,

                                      keyboardType:
                                          TextInputType.numberWithOptions(
                                              decimal: false),
                                      onChanged: (value) {
                                        setState(() {
                                          pgMinPrice = value;
                                        });
                                      },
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
                                            _maxPGfocusNode,
                                            TextInputType.number),
                                    child: TextFormField(
                                      focusNode: _maxPGfocusNode,
                                      controller: _maxPGPriceController,
                                      textInputAction: TextInputAction.done,
                                      keyboardType:
                                          TextInputType.numberWithOptions(
                                              decimal: false),
                                      //  controller: TextEditingController(text: maxArea??""),
                                      onChanged: (value) {
                                        setState(() {
                                          pgMaxPrice = value;
                                        });
                                      },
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
                        SizedBox(
                          height: 25,
                        ),
                        Text(
                          'Is physical accessibility available?',
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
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
                              final isSelected = type == selectedDisables;
                              return InkWell(
                                onTap: () {
                                  setState(() {
                                    if (isSelected) {
                                      selectedDisables = null;
                                    } else {
                                      selectedDisables = type;
                                    }
                                    //  selectedDisables = type == selectedDisables ? null : type;
                                  });
                                },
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
                            'Filter by your preferred rating?',
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.black,
                            ),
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
                                        rating == null ? 0 : rating!.toDouble(),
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
                                      setState(() {
                                        rating = _rating.toInt();
                                      });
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
                        if (widget.userType == 1 && _selectedTab != 3)
                          ExpansionTile(
                            tilePadding: EdgeInsets.symmetric(horizontal: 10),
                            backgroundColor: Colors.white,
                            collapsedBackgroundColor:
                                AppColors.secondary_color.withOpacity(0.3),
                            title: Text(
                              'Premium filter',
                              style: GoogleFonts.nunito(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                            subtitle: Text(
                              'Subscribe to see premium filter',
                              style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w200,
                                color: Colors.black,
                              ),
                            ),
                            onExpansionChanged: (expanded) {
                              setState(() {
                                _isExpanded = expanded;
                                if (_isExpanded) {
                                  _scrollToBottom(); // Scroll to the top when expanded
                                }
                              });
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
                                        style: GoogleFonts.nunito(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                        ),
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
                                            controller: _minAreaController,
                                            keyboardType:
                                                TextInputType.numberWithOptions(
                                                    decimal: true),
                                            onChanged: (value) {
                                              setState(() {
                                                _minArea = value;
                                              });
                                            },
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
                                            controller: _maxAreaController,
                                            keyboardType:
                                                TextInputType.numberWithOptions(
                                                    decimal: true),
                                            //  controller: TextEditingController(text: maxArea??""),
                                            onChanged: (value) {
                                              setState(() {
                                                maxArea = value;
                                              });
                                            },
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
                                            value: selectedUnit,
                                            onChanged: (String? newUnit) {
                                              setState(() {
                                                selectedUnit = newUnit!;
                                              });
                                            },
                                            items: units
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
                                        style: GoogleFonts.nunito(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                        ),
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
                                          final isSelected =
                                              type == selectedFaceType;
                                          return InkWell(
                                            onTap: () {
                                              setState(() {
                                                if (isSelected) {
                                                  selectedFaceType = null;
                                                } else {
                                                  selectedFaceType = type;
                                                }
                                                // selectedFaceType = type;
                                              });
                                            },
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
                                        style: GoogleFonts.nunito(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                        ),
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
                                          final isSelected =
                                              propertyTypeItem.id ==
                                                  ageCurrentIndex;
                                          // final isSelected = index == propertFurnishing;
                                          return InkWell(
                                            onTap: () {
                                              setState(() {
                                                if (isSelected) {
                                                  ageCurrentIndex = null;
                                                } else {
                                                  ageCurrentIndex =
                                                      propertyTypeItem.id;
                                                }
                                              });
                                            },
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
                                        style: GoogleFonts.nunito(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                        ),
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
                                          final isSelected =
                                              type == selectedCommunity;
                                          return InkWell(
                                            onTap: () {
                                              setState(() {
                                                if (isSelected) {
                                                  selectedCommunity = null;
                                                } else {
                                                  selectedCommunity = type;
                                                }
                                              });
                                            },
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
}
