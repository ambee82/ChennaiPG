import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FilterProvider with ChangeNotifier {
  int _selectedTab = 3;
  bool? _isFilter = false;

  int? _propertyType;
  int? _bhkType;
  int? _propertFurnishing;
  int? _propertTenantType;
  int? _selectedAvailability;
  String? _selectedRange;
  String? _category;
  String? _selectedDisables;
  int? _rating;
  int? _minPrice;
  int? _maxPrice, _maxPrice1;
  String? _minArea;
  String? _maxArea;
  String? _selectedFaceType;
  int? _ageCurrentIndex;
  String? _selectedCommunity;
  String? _selectedFoodProvider;
  String? _selectedGender;
  String? _homeMinPrice;
  String? _homeMaxPrice;
  String? _comMinPrice;
  String? _comMaxPrice;
  String? _pgMinPrice;
  String? _pgMaxPrice;
  String? _selectedUnit = 'Sq.ft';
  List<String>? _selectedRoomcategoriesTypes;
  RangeValues? _currentRangeValues, _currentRangeValues1;
  Map<int, bool> _selectedAmenities = {};
  Map<String, bool>? _rentRanges = {
    'Under 7k': false,
    'From 7k - 12k': false,
    'From 12k - 20k': false,
  };
  final ScrollController _scrollController = ScrollController();
  TextEditingController minAreaController = TextEditingController();
  TextEditingController maxAreaController = TextEditingController();
  TextEditingController minHomePriceController = TextEditingController();
  TextEditingController maxHomePriceController = TextEditingController();
  TextEditingController minCommercialPriceController = TextEditingController();
  TextEditingController maxCommercialPriceController = TextEditingController();
  TextEditingController minPGPriceController = TextEditingController();
  TextEditingController maxPGPriceController = TextEditingController();
  FocusNode minHomefocusNode = FocusNode();
  FocusNode maxHomefocusNode = FocusNode();
  FocusNode minCommercialfocusNode = FocusNode();
  FocusNode maxCommercialfocusNode = FocusNode();
  FocusNode minPGfocusNode = FocusNode();
  FocusNode maxPGfocusNode = FocusNode();
  bool _isExpanded = false;
  final List<String> units = ['Sq.ft'];

  int? get selectedTab => _selectedTab;
  int? get propertyType => _propertyType;
  int? get bhkType => _bhkType;
  int? get propertFurnishing => _propertFurnishing;
  int? get propertTenantType => _propertTenantType;
  int? get selectedAvailability => _selectedAvailability;
  String? get selectedRange => _selectedRange;
  String? get category => _category;
  String? get selectedDisables => _selectedDisables;
  int? get rating => _rating;
  int? get minPrice => _minPrice;
  int? get maxPrice => _maxPrice;
  int? get maxPrice1 => _maxPrice1;
  String? get minArea => _minArea;
  String? get maxArea => _maxArea;
  String? get selectedFaceType => _selectedFaceType;
  int? get ageCurrentIndex => _ageCurrentIndex;
  String? get selectedCommunity => _selectedCommunity;
  String? get selectedFoodProvider => _selectedFoodProvider;
  String? get selectedGender => _selectedGender;
  String? get homeMinPrice => _homeMinPrice;
  String? get homeMaxPrice => _homeMaxPrice;
  String? get comMinPrice => _comMinPrice;
  String? get comMaxPrice => _comMaxPrice;
  String? get pgMinPrice => _pgMinPrice;
  String? get pgMaxPrice => _pgMaxPrice;
  String? get selectedUnit => _selectedUnit;
  List<String>? get selectedRoomcategoriesTypes => _selectedRoomcategoriesTypes;
  RangeValues? get currentRangeValues => _currentRangeValues;
  RangeValues? get currentRangeValues1 => _currentRangeValues1;
  Map<String, bool>? get rentRanges => _rentRanges;
  bool get isExpanded => _isExpanded;
  ScrollController? get scrollController => _scrollController;
  Map<int, bool> get selectedAmenities => _selectedAmenities;
  List<String>? _selectedPopularAreas;
  List<String>? get selectedPopularAreas => _selectedPopularAreas;
  bool? get isFilter => _isFilter;
  Future<void> init() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _propertyType = prefs.getInt('selectedPropertyType');
    _bhkType = prefs.getInt('selectedBhkType');
    _propertFurnishing = prefs.getInt('selectedFurnishing');
    _propertTenantType = prefs.getInt('selectedTenantType');
    _selectedAvailability = prefs.getInt('selectedAvailability');
    // _minPrice = prefs.getInt('selectedMinPrice');
    // _maxPrice = prefs.getInt('selectedMaxPrice');
    //  _maxPrice1 = prefs.getInt('selectedMaxPrice1');
    _minPrice = prefs.getInt('selectedMinPrice')?.clamp(5000, 1000000);
    _maxPrice = prefs.getInt('selectedMaxPrice')?.clamp(5000, 300000);
    _maxPrice1 = prefs.getInt('selectedMaxPrice1')?.clamp(5000, 1000000);
    _category = prefs.getString('selectedCategory');
    _selectedRange = prefs.getString('selectedRange') ?? "";
    _rating = prefs.getInt('selectedRating') ?? 0;
    _selectedDisables = prefs.getString('selectedDisabled') ?? "";

    _selectedTab = _category == "Home"
        ? 1
        : _category == "Commercial"
            ? 2
            : _category == "PG"
                ? 3
                : 1;
    String? minAreaString = prefs.getString("selectedMinArea");
    String? maxAreaString = prefs.getString("selectedMaxArea");
    if (minAreaString != null) {
      final RegExp regex = RegExp(r'(\d+)\s*(\w+)');
      final match = regex.firstMatch(minAreaString);
      if (match != null) {
        // setState(() {
        minAreaController.text = match.group(1)!;
        // });

        _minArea = match.group(1); // The number part
        String? extractedUnit = match.group(2); // The unit part
        // Ensure the extracted unit is valid
        if (units.contains(extractedUnit)) {
          _selectedUnit = extractedUnit;
          notifyListeners();
        } else {
          _selectedUnit = units.first;

          notifyListeners();
          // Set a default unit if invalid
        }
      }
    }

    if (maxAreaString != null) {
      final RegExp regex = RegExp(r'(\d+)\s*(\w+)');
      final match = regex.firstMatch(maxAreaString);
      if (match != null) {
        // setState(() {
        maxAreaController.text = match.group(1)!;
        // });

        _maxArea = match.group(1); // The number part
        String? extractedUnit = match.group(2); // The unit part
        // Ensure the extracted unit is valid
        if (units.contains(extractedUnit)) {
          _selectedUnit = extractedUnit;
          notifyListeners();
        } else {
          _selectedUnit = units.first;

          notifyListeners();
          // Set a default unit if invalid
        }
      }
    }

    _selectedFaceType = prefs.getString("selectedFacing");

    _ageCurrentIndex = prefs.getInt('selectedPropertyAge');
    _selectedCommunity = prefs.getString("selectedCommunity");

    _selectedRoomcategoriesTypes =
        prefs.getStringList("selectedRoomcategoriesTypes") ?? [];
    _homeMinPrice = prefs.getString("selectedHomeMinPrice");
    _homeMaxPrice = prefs.getString("selectedHomeMinPrice");
    _comMinPrice = prefs.getString("selectedCommercialMinPrice");
    _comMaxPrice = prefs.getString("selectedCommercialMaxPrice");
    _pgMaxPrice = prefs.getString("selectedPGMiaxPrice");
    _pgMinPrice = prefs.getString("selectedPGMinPrice");
    minHomePriceController.text = prefs.getString("selectedHomeMinPrice") ?? "";
    maxHomePriceController.text = prefs.getString("selectedHomeMaxPrice") ?? "";
    minCommercialPriceController.text =
        prefs.getString("selectedCommercialMinPrice") ?? "";
    maxCommercialPriceController.text =
        prefs.getString("selectedCommercialMaxPrice") ?? "";
    minPGPriceController.text = prefs.getString("selectedPGMinPrice") ?? "";
    maxPGPriceController.text = prefs.getString("selectedPGMiaxPrice") ?? "";

    _selectedGender = prefs.getString("selectedGender");
    _selectedFoodProvider = prefs.getString("selectedFoodProvider");

    // _currentRangeValues = RangeValues(
    //   _minPrice?.toDouble() ?? 5000.0,
    //  300000.0
    //   ,
    // );
    // _currentRangeValues1 =RangeValues(
    //   _minPrice?.toDouble() ?? 5000.0,
    //  1000000.0
    //   ,
    // );
    _currentRangeValues = RangeValues(
      (_minPrice?.toDouble() ?? 5000.0).clamp(5000, 300000),
      (_maxPrice?.toDouble() ?? 300000.0).clamp(5000, 300000),
    );
    _currentRangeValues1 = RangeValues(
      (_minPrice?.toDouble() ?? 5000.0).clamp(5000, 1000000),
      (_maxPrice1?.toDouble() ?? 1000000.0).clamp(5000, 1000000),
    );
    _selectedPopularAreas = prefs.getStringList("selectedPopularAreas") ?? [];
  }

  void setSelectedTab(int tab) {
    _selectedTab = tab;
    notifyListeners();
    _category = tab == 1
        ? "Home"
        : tab == 2
            ? "Commercial"
            : tab == 3
                ? "PG"
                : "";
    // clearFilters(); // Clear filters when switching tabs
    notifyListeners();
  }

  void setIsFilter(bool? isFilter) {
    _isFilter = isFilter;
    notifyListeners();
  }

  void setPropertyType(int? type) {
    _propertyType = type;
    notifyListeners();
  }

  void setBhkType(int? type) {
    _bhkType = type;
    notifyListeners();
  }

  void setCurrentRangeValues(RangeValues values) {
    _currentRangeValues = RangeValues(
      values.start.clamp(5000, 300000),
      values.end.clamp(5000, 300000),
    );
    _minPrice = _currentRangeValues!.start.round();
    _maxPrice = _currentRangeValues!.end.round();
    notifyListeners();
  }

  void setCurrentRangeValues1(RangeValues values) {
    _currentRangeValues1 = RangeValues(
      values.start.clamp(5000, 1000000),
      values.end.clamp(5000, 1000000),
    );
    _minPrice = _currentRangeValues1!.start.round();
    _maxPrice1 = _currentRangeValues1!.end.round();
    notifyListeners();
  }

  // void setCurrentRangeValues(RangeValues values) {
  //   _currentRangeValues = values;
  //   _minPrice = values.start.round();
  //   _maxPrice = values.end.round();
  //   notifyListeners();
  // }

  //  void setCurrentRangeValues1(RangeValues values) {
  //   _currentRangeValues1 = values;
  //   _minPrice = values.start.round();
  //   _maxPrice1 = values.end.round();
  //   notifyListeners();
  // }

  void setPriceRange(int min, int max) {
    _minPrice = min;
    _maxPrice = max;
    notifyListeners();
  }

  void setSelectedRange(String range) {
    _selectedRange = range;
    notifyListeners();
  }

  void setAvailability(int? type) {
    _selectedAvailability = type;
    notifyListeners();
  }

  void setPropertyTenantType(int? type) {
    _propertTenantType = type;
    notifyListeners();
  }

  void setPropertyFurnishing(int? type) {
    _propertFurnishing = type;
    notifyListeners();
  }

  void roomcategoryHandle(bool? isSelected, String? propertyTypeItem) {
    if (isSelected!) {
      _selectedRoomcategoriesTypes!.remove(propertyTypeItem);
    } else {
      _selectedRoomcategoriesTypes!.add(propertyTypeItem!);
    }
    notifyListeners();
  }

  void selectGenderType(String? name) {
    _selectedGender = name;
    notifyListeners();
  }

  void selectFoodProvider(String? name) {
    _selectedFoodProvider = name;
    notifyListeners();
  }

  void setHomeminPrice(String price) {
    _homeMinPrice = price;
    notifyListeners();
  }

  void setHomemaxPrice(String price) {
    _homeMaxPrice = price;
    notifyListeners();
  }

  void setCommercialminPrice(String price) {
    _comMinPrice = price;
    notifyListeners();
  }

  void setCommercialmaxPrice(String price) {
    _comMaxPrice = price;
    notifyListeners();
  }

  void setPgminPrice(String price) {
    _pgMinPrice = price;
    notifyListeners();
  }

  void setPgmaxPrice(String price) {
    _pgMaxPrice = price;
    notifyListeners();
  }

  void setDisables(String? type) {
    _selectedDisables = type;
    notifyListeners();
  }

  void setRating(int ratings) {
    _rating = ratings;
    notifyListeners();
  }

  void setExpanded(bool expanded) {
    _isExpanded = expanded;
    notifyListeners();
  }

  void scrollToBottom() {
    // Use different scroll physics for iOS and Android
    final scrollDuration = Platform.isIOS
        ? const Duration(milliseconds: 300) // Slightly faster for iOS
        : const Duration(milliseconds: 500); // Standard for Android

    // Add a delay to ensure the ExpansionTile has completed expanding
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent, // Scroll to the bottom
          duration: scrollDuration,
          curve: Curves.easeInOut,
        );
      }
    });
    notifyListeners();
  }

  void setMinArea(String value) {
    _minArea = value;
    notifyListeners();
  }

  void setMaxArea(String value) {
    _maxArea = value;
    notifyListeners();
  }

  void setSelectedUnit(String? newUnit) {
    _selectedUnit = newUnit;
    notifyListeners();
  }

  void setSelectedFace(String? type) {
    _selectedFaceType = type;
    notifyListeners();
  }

  void setPropertyAge(int? id) {
    _ageCurrentIndex = id;
    notifyListeners();
  }

  void setPropertyCommunity(String? community) {
    _selectedCommunity = community;
    notifyListeners();
  }

  void toggleAmenity(int amenityId, bool value) {
    _selectedAmenities[amenityId] = value;
    notifyListeners();
  }

  Map<String, dynamic> constructAmenitiesSection() {
    Map<String, dynamic> amenitiesSection = {};
    _selectedAmenities.forEach((amenityId, isSelected) {
      amenitiesSection[amenityId.toString()] = isSelected;
    });
    return amenitiesSection;
  }

  Future<void> clearAllFilter() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _propertyType = null;

    _bhkType = null;
    _propertFurnishing = null;
    _propertTenantType = null;
    _selectedAvailability = null;
    _selectedRange = "";
    _category = "";
    _selectedDisables = "";
    _rating = 0;
    _minPrice = 5000;
    _maxPrice = 300000;
    _maxPrice1 = 1000000;
    _minArea = "";
    _maxArea = "";
    maxAreaController.clear();
    minAreaController.clear();
    _selectedFaceType = "";
    _selectedCommunity = "";
    _ageCurrentIndex = null;
    _selectedFoodProvider = "";
    _selectedGender = "";
    _selectedRoomcategoriesTypes != null
        ? _selectedRoomcategoriesTypes!.clear()
        : '';
    _homeMinPrice = "";
    _homeMaxPrice = "";
    _comMinPrice = "";
    _comMaxPrice = "";
    _pgMinPrice = "";
    _pgMaxPrice = "";
    minHomePriceController.clear();
    maxHomePriceController.clear();
    minCommercialPriceController.clear();
    maxCommercialPriceController.clear();
    maxPGPriceController.clear();
    minPGPriceController.clear();
    _selectedPopularAreas != null ? _selectedPopularAreas!.clear() : '';
    _currentRangeValues = const RangeValues(5000, 300000);
    _currentRangeValues1 = const RangeValues(5000, 1000000);
    notifyListeners();

    notifyListeners();
    prefs.setStringList("selectedPopularAreas", []);

    await saveFilter();
  }

  Future<void> saveFilter() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> amenitiesSection = constructAmenitiesSection();
    String amenitiesJson = jsonEncode(amenitiesSection);
    await prefs.setInt('selectedPropertyType', _propertyType ?? -1);
    await prefs.setInt('selectedBhkType', _bhkType ?? -1);
    await prefs.setInt('selectedFurnishing', _propertFurnishing ?? -1);
    await prefs.setInt('selectedTenantType', _propertTenantType ?? -1);
    await prefs.setInt('selectedAvailability', _selectedAvailability ?? -1);
    await prefs.setInt('selectedMinPrice', _minPrice ?? 5000);
    await prefs.setInt('selectedMaxPrice', _maxPrice ?? 300000);
    await prefs.setInt('selectedMaxPrice1', _maxPrice1 ?? 1000000);
    await prefs.setString('selectedCategory', _category ?? "");
    await prefs.setString('selectedRange', _selectedRange!);
    await prefs.setString('selectedDisabled', _selectedDisables ?? "");
    await prefs.setInt('selectedRating', _rating ?? 0);
    await prefs.setString(
      'selectedMinArea',
      _minArea != null && _minArea!.isNotEmpty
          ? "$_minArea $_selectedUnit"
          : "", // Fallback to "0" if empty or null
    );
    await prefs.setString(
      'selectedMaxArea',
      _maxArea != null && _maxArea!.isNotEmpty
          ? "$maxArea $_selectedUnit"
          : "", // Fallback to "10000000" if empty or null
    );
    await prefs.setString('selectedFacing', _selectedFaceType ?? "");
    await prefs.setString('amenities', amenitiesJson);
    await prefs.setInt('selectedPropertyAge', _ageCurrentIndex ?? -1);
    await prefs.setString('selectedCommunity', _selectedCommunity ?? "");
    await prefs.setString('selectedFoodProvider', _selectedFoodProvider ?? "");
    await prefs.setString('selectedGender', _selectedGender ?? "");
    await prefs.setString('selectedHomeMinPrice', _homeMinPrice ?? "");
    await prefs.setString('selectedHomeMaxPrice', _homeMaxPrice ?? "");
    await prefs.setString('selectedCommercialMinPrice', _comMinPrice ?? "");
    await prefs.setString('selectedCommercialMaxPrice', _comMaxPrice ?? "");
    await prefs.setString('selectedPGMinPrice', _pgMinPrice ?? "");
    await prefs.setString('selectedPGMiaxPrice', _pgMaxPrice ?? "");
    await prefs.setStringList(
        "selectedRoomcategoriesTypes", _selectedRoomcategoriesTypes ?? []);
    // await prefs.setStringList(
    //     "selectedPopularAreas", _selectedPopularAreas ?? []);

    // await Future.delayed(Duration(milliseconds: 100));
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _scrollController.dispose();
    super.dispose();
  }
}
