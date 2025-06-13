import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/imageconstants.dart';
import 'package:who_we/controllers/propertyMaps.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/nearByfacilityModal.dart';
import 'package:who_we/modal/propertyListModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/chipsUtils.dart';
import 'package:who_we/utils/keyboardUtils.dart';
import 'package:who_we/utils/newListPropContainer.dart';
import 'package:who_we/utils/responsiveUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/filter_screen.dart';
import 'package:who_we/view/listPropertyMapScreen.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/propertydetails.dart';
import 'package:who_we/viewmodal/searchFilter_view_modal.dart';
import 'package:who_we/widgets/customLoader.dart';
import 'package:who_we/widgets/new_search_screen.dart';
import 'package:who_we/widgets/placeSearchContainer.dart';
import 'package:dropdown_search/dropdown_search.dart';

class PropertyListing extends StatefulWidget {
  dynamic propertyType;
  dynamic bhkType;
  dynamic propertyFurnishing;
  dynamic propertyTenantType;
  dynamic selectedAvailability;
  // int selectedTab;
  // final List<String>? selectedLocalities;
  String? minPrice;
  String? maxPrice;
  final int userType;
  String? category;
  final String currentlocation;
  dynamic disabledPerson;
  int? rating;
  final int? selectedtab;
  // dynamic? propertyAge;
  // String? community;
  bool? isFilter;
  PropertyListing({
    Key? key,
    this.propertyType,
    this.bhkType,
    this.propertyFurnishing,
    this.propertyTenantType,
    this.selectedAvailability,
    this.minPrice,
    this.maxPrice,
    required this.userType,
    this.category,
    required this.currentlocation,
    this.disabledPerson,
    this.rating,
    this.selectedtab,
    this.isFilter,
  }) : super(key: key);

  @override
  State<PropertyListing> createState() => _PropertyListingState();
}

class _PropertyListingState extends State<PropertyListing>
    with AutomaticKeepAliveClientMixin {
  //NewSearchState
  final GlobalKey<NewSearchState> filterScreenKey = GlobalKey<NewSearchState>();
  final GlobalKey<SearchContainerState> searchContainerKey =
      GlobalKey<SearchContainerState>();
  List<String> selectedPopularAreas = [];
  List<String> similarLocalities = [];
  bool? _isLoading;
  String? locality;
  List<BHK> bhkTypes = [];

  int property_type = 0;
  int bedrooms = 0;
  int tenants_type = 0;
  String min_rent = "", max_rent = "";
  int furnishing = 0;
  int availability = 0;
  // int? _selectedTab = widget.selectedTab;
  List<PropertyListView> homeList = [];
  List<PropertyListView> commercialList = [];
  List<PropertyListView> pgList = [];
  Set<PropertyListView> selectedList = {};
  Future<List<PropertyListView>>? propertyListData;
  late TextEditingController controller;
  //TextEditingController controller = TextEditingController();
  TextEditingController controllerPropertyName = TextEditingController();
  int? userId;
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> propertyLocations = [];
  bool addedLocation = false;

  bool isLocation = true;
  bool isSuggestionHome = false;
  bool isSuggestionCommercial = false;
  bool isSuggestionPG = false;
  List<Commercial> propertyTypes = [];
  List<PlaceInfo> nearbyPlaces = [];
  String? nearByPlaceName;

  String? _lastLocationKey = '';
  final _locationCacheDuration = Duration(minutes: 5);
  DateTime? _lastLocationUpdate;
  Map<String, List<String>> _locationCache = {};

//   save filter
//   int? propertyType;
//   int? bhkType;
//   int? propertFurnishing;
//   int? propertTenantType;
//   int? selectedAvailability;
//   int? minPrice;
//   int? maxPrice;
//   String? category;
//   String? selectedDisables;
//   int? rating;
//   ///
  Future<int> fetchPostFav(int propertyId) async {
    final value = await WebService.postFavourite(propertyId);

    return value;
  }

  int _selectedTab = 1;

  bool intToBool(int value) {
    return value == 1;
  }

  @override
  void initState() {
    super.initState();
    controller = TextEditingController();
    Logger().d("propertyType==>${widget.category}");

    loadBHKData();
  }

  Future<List<PropertyListView>> getSearchedPropertyGuest() async {
    print("getting calling guest==>");
    setState(() {
      _isLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();

    widget.propertyType = await prefs.getInt('selectedPropertyType');
    widget.bhkType = await prefs.getInt('selectedBhkType');
    widget.propertyFurnishing = await prefs.getInt('selectedFurnishing');
    widget.propertyTenantType = await prefs.getInt('selectedTenantType');
    widget.selectedAvailability = prefs.getInt('selectedAvailability');
    widget.minPrice = await prefs.getInt('selectedMinPrice') == null
        ? "0"
        : await prefs.getInt('selectedMinPrice').toString();
        widget.category == 'Home' ?
    widget.maxPrice = await prefs.getInt('selectedMaxPrice') == null
        ? "0"
        : await prefs.getInt('selectedMaxPrice').toString()
        : widget.maxPrice = await prefs.getInt('selectedMaxPrice1') == null
        ? "0"
        : await prefs.getInt('selectedMaxPrice1').toString();
    widget.category = await prefs.getString('selectedCategory');
    //selectedRange = prefs.getString('selectedRange') ?? "";
    widget.rating = await prefs.getInt('selectedRating') ?? 0;
    widget.disabledPerson = await prefs.getString('selectedDisabled') ?? "";
    var propertyAge = await prefs.getInt('selectedPropertyAge');
    var community = await prefs.getString("selectedCommunity");
    List<String>? selectedRoomcategoriesTypes =
        await prefs.getStringList("selectedRoomcategoriesTypes");
    var pgMaxPrice = await prefs.getString("selectedPGMiaxPrice");
    var pgMinPrice = await prefs.getString("selectedPGMinPrice");
    var selectedGender = await prefs.getString("selectedGender");
    var selectedFoodProvider = await prefs.getString("selectedFoodProvider");
    String? latitute = prefs.getString("Lat") ?? "0.0";
    String? longitute = prefs.getString("Long") ?? "0.0";
    if (widget.isFilter == true) {
      selectedPopularAreas =
          await prefs.getStringList('selectedPopularAreas') ?? [];
    }

    var headers = {
      'Content-Type': 'application/json',
    };
    // setState(() {
    //    selectedPopularAreas = [controller.text];
    // });

    //  Logger().d("selectedPopularAreas==>${selectedPopularAreas}");
    var data = await json.encode({
      // "locality": selectedPopularAreas,
      // "property_type":
      //     widget.propertyType == -1 ? "" : widget.propertyType ?? "",
      // "bedrooms": widget.bhkType == -1 ? "" : widget.bhkType ?? "",
      // "tenants_type": widget.propertyTenantType == -1
      //     ? ""
      //     : widget.propertyTenantType ?? "",
      // "min_rent": widget.minPrice ?? "",
      // "max_rent": widget.maxPrice ?? "",
      // "furnishing": widget.propertyFurnishing == -1
      //     ? ""
      //     : widget.propertyFurnishing ?? "",
      // "availability": widget.selectedAvailability == -1
      //     ? ""
      //     : widget.selectedAvailability ?? "",
      // "category": widget.category ?? "",
      // "displed_person":
      //     "${widget.disabledPerson == "Yes" ? "true" : widget.disabledPerson == "No" ? "false" : ""}",
      // "rating": widget.rating == 0 ? "" : "${widget.rating}",

      "locality": selectedPopularAreas,
      "property_type":
          widget.propertyType == -1 ? "" : widget.propertyType ?? "",
      "bedrooms": widget.bhkType == -1 ? "" : widget.bhkType ?? "",
      "tenants_type": widget.propertyTenantType == -1
          ? ""
          : widget.propertyTenantType ?? "",
      "min_rent": int.parse(widget.minPrice!) != 0 ? widget.minPrice : "",
      "max_rent": int.parse(widget.maxPrice!) != 1000000 ? widget.maxPrice : "",
      "furnishing": widget.propertyFurnishing == -1
          ? ""
          : widget.propertyFurnishing ?? "",
      "availability": widget.selectedAvailability == -1
          ? ""
          : widget.selectedAvailability ?? "",
      "category": widget.category ?? "",
      "displed_person":
          "${widget.disabledPerson == "Yes" ? "true" : widget.disabledPerson == "No" ? "false" : ""}",
      "rating": widget.rating == 0 ? "" : "${widget.rating}",

      "propertyage":
          propertyAge != -1 && propertyAge != null ? propertyAge : "",
      "amenities": {"1": false, "3": false},
      // "amenities":amenitiesMap ?? "",
      "community": community ?? "",
      "room_category": selectedRoomcategoriesTypes ?? [],
      "preferred_gender": selectedGender ?? "",
      "food_provided": selectedFoodProvider ?? "",

      "min_pg_rent": pgMinPrice ?? "",

      "max_pg_rent": pgMaxPrice ?? "",
      "property_name": controllerPropertyName.text,
      "latitude": latitute,
      "longitude": longitute,
    });

    print('payload data=====>${data}');
    print('zzzzzzzzzzzzz11=====>${data}');
    print('zzzzzzzzzzzzz22=====>${headers}');

    final response = await http.post(
        Uri.parse('${WebService.baseUrl}properties/guestsearch'),
        body: data,
        headers: headers);

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = json.decode(response.body);
      print('zzzzzzzzzzzzz33=====>${responseData}');

      var data = PropertyListModal.fromJson(responseData);
      setState(() {
        isSuggestionHome = data.homesuggestion ?? false;
        isSuggestionCommercial = data.commercialsuggestion ?? false;
        isSuggestionPG = data.pgsuggestion ?? false;
        _isLoading = false;
      });
      return data.data;
    } else {
      final Map<String, dynamic> responseData = json.decode(response.body);
      setState(() {
        _isLoading = false;
      });
      throw Exception('Failed to sendOtp: ${response.body}');
    }
  }

  Future<List<PropertyListView>> getSearchedProperty() async {
    print("calling tenant serach");
    setState(() {
      _isLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();

    widget.propertyType = await prefs.getInt('selectedPropertyType');
    print("selectedPropertyType===>${widget.propertyType}");
    widget.bhkType = await prefs.getInt('selectedBhkType');
    widget.propertyFurnishing = await prefs.getInt('selectedFurnishing');
    widget.propertyTenantType = await prefs.getInt('selectedTenantType');
    widget.selectedAvailability = prefs.getInt('selectedAvailability');
    widget.minPrice = await prefs.getInt('selectedMinPrice') == null
        ? ""
        : await prefs.getInt('selectedMinPrice').toString();
         widget.category == 'Home' ?
    widget.maxPrice = await prefs.getInt('selectedMaxPrice') == null
        ? ""
        : await prefs.getInt('selectedMaxPrice').toString()
        :  widget.maxPrice = await prefs.getInt('selectedMaxPrice1') == null
        ? ""
        : await prefs.getInt('selectedMaxPrice1').toString();
    widget.category = await prefs.getString('selectedCategory');
    //selectedRange = prefs.getString('selectedRange') ?? "";
    widget.rating = await prefs.getInt('selectedRating') ?? 0;
    widget.disabledPerson = await prefs.getString('selectedDisabled') ?? "";
    //premium filter
    var minArea = await prefs.getString("selectedMinArea");
    var maxArea = await prefs.getString("selectedMaxArea");
    var facing = await prefs.getString("selectedFacing");

    var propertyAge = await prefs.getInt('selectedPropertyAge');
    var community = await prefs.getString("selectedCommunity");
    List<String>? selectedRoomcategoriesTypes =
        await prefs.getStringList("selectedRoomcategoriesTypes");
    var pgMaxPrice = await prefs.getString("selectedPGMiaxPrice");
    var pgMinPrice = await prefs.getString("selectedPGMinPrice");
    var selectedGender = await prefs.getString("selectedGender");
    var selectedFoodProvider = await prefs.getString("selectedFoodProvider");
    // if (widget.isFilter == true) {
    //   selectedPopularAreas =
    //       await prefs.getStringList('selectedPopularAreas') ?? [];
    // }
    print("selectedPopularArea===>${selectedPopularAreas}");
    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${await prefs.getString('user_token')}'
    };
    print("getting values of==>${widget.minPrice!}");

    var data = await json.encode({
      "locality": selectedPopularAreas,
      //"locality": ["Chennai"],
      "property_type":
          widget.propertyType == -1 ? "" : widget.propertyType ?? "",
      "bedrooms": widget.bhkType == -1 ? "" : widget.bhkType ?? "",
      "tenants_type": widget.propertyTenantType == -1
          ? ""
          : widget.propertyTenantType ?? "",
      "min_rent": int.tryParse(widget.minPrice!) != 0 &&
              int.tryParse(widget.minPrice!) != null
          ? widget.minPrice
          : "",
      "max_rent": int.tryParse(widget.maxPrice!) != 1000000 &&
              int.tryParse(widget.maxPrice!) != null
          ? widget.maxPrice
          : "",
      "furnishing": widget.propertyFurnishing == -1
          ? ""
          : widget.propertyFurnishing ?? "",
      "availability": widget.selectedAvailability == -1
          ? ""
          : widget.selectedAvailability ?? "",
      "category": widget.category ?? "",
      "displed_person":
          "${widget.disabledPerson == "Yes" ? "true" : widget.disabledPerson == "No" ? "false" : ""}",
      "rating": widget.rating == 0 ? "" : "${widget.rating}",
      "min_squarefit": minArea ?? "",
      "max_squarefit": maxArea ?? "",
      "facing": facing ?? "",
      "propertyage":
          propertyAge != -1 && propertyAge != null ? propertyAge : "",
      "amenities": {"1": false, "3": false},
      // "amenities":amenitiesMap ?? "",
      "community": community ?? "",
      "room_category": selectedRoomcategoriesTypes ?? [],
      "preferred_gender": selectedGender ?? "",
      "food_category": selectedFoodProvider ?? "",

      "min_pg_rent": pgMinPrice ?? "",

      "max_pg_rent": pgMaxPrice ?? "",
      "property_name": controllerPropertyName.text
    });
    Logger().d(data);

    try {
      final response = await http.post(
        Uri.parse('${WebService.baseUrl}properties/search'),
        body: data,
        headers: headers,
      );
      print('zzzzzzzzzzzzz123456=====>${data}');
      print("headers==>${headers}");
      Logger().d(await prefs.getString('user_token'));
      Logger().d(response.body);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        // print("zzzzzzzzzzzz3====>${responseData["data"][13]["is_favorite"]}");
        // for(var res in responseData["data"]){
        //   print("getting from api 1234567890=${res["is_favorite"]}==>${res["id"]}");
        // }
        var data = PropertyListModal.fromJson(responseData);
        setState(() {
          isSuggestionHome = data.homesuggestion ?? false;
          isSuggestionCommercial = data.commercialsuggestion ?? false;
          isSuggestionPG = data.pgsuggestion ?? false;
          _isLoading = false;
        });

        return data.data;
      } else {
        final Map<String, dynamic> responseData = json.decode(response.body);
        await prefs.setBool('isLoggedIn', false);
        setState(() {
          _isLoading = false;
        });
        throw Exception('Failed to sendOtp: ${response.body}');
      }
    } catch (e) {
      print(e);
      throw Exception('Failed to sendOtp: $e');
    }
  }

  bool isLogggedin = false;

  void loadBHKData() async {
    setState(() {
      _selectedTab = widget.selectedtab ?? 1;
      // isFilter = Filter;
    });
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isLogggedin = prefs.getBool('isLoggedIn') ?? false;
    });

    print("gettinglogin===>${isLogggedin}");
    String? jsonBhk = await prefs.getString('bhk');
    // isLogggedin = prefs.getBool('isLoggedIn') ?? false;

    if (jsonBhk != null) {
      List<dynamic> bhkTypeMaps = jsonDecode(jsonBhk);
      setState(() {
        bhkTypes = bhkTypeMaps.map((map) => BHK.fromJson(map)).toList();
      });
    }
    Logger().d("propertyType==>${widget.userType == 1 && isLogggedin}");
    propertyListData = widget.userType == 1 && isLogggedin
        ? getSearchedProperty()
        : getSearchedPropertyGuest();

    String? jsonString = await prefs.getString('propertyTypes');
    List<dynamic> propertyTypeMaps = jsonDecode(jsonString!);
    propertyTypes =
        propertyTypeMaps.map((map) => Commercial.fromJson(map)).toList();
  }

  String? getBHKName(int bhkId) {
    print("BHKID====${bhkId}");
    for (var bhk in bhkTypes) {
      print("BHKID12345====${bhk.id}");
      if (bhk.id == bhkId) {
        print("BHK namesdafghj1234567890==>${bhk.name}");
        return bhk.name;
      }
    }
    return null;
  }

//   int findObjectIndexById(int id, List<dynamic> list) {
//   print('Searching for ID: $id in List: ${list.map((e) => e.id).toList()}');
//   return list.indexWhere((item) => item.id == id);
// }

  String? findObjectNameById(int id, List<Commercial> list) {
    print('Searching for ID: $id in List: ${list.map((e) => e.id).toList()}');

    var foundItem = list.cast<Commercial?>().firstWhere(
          (item) => item?.id == id,
          orElse: () => null,
        );

    return foundItem?.type;
  }

  void storePropertyLocation(PropertyListView property) async {
    // setState(() {
    propertyLocations.add({
      "id": property.id,
      "lat": double.parse(property.location?.latitude ?? "0.0"),
      "long": double.parse(property.location?.longitude ?? "0.0"),
      "name": property.propertyName ?? "Unknown Property",
      "type": "${property.category}",
      "img": property.media.isNotEmpty ? property.media[0].filePath! : "",
      "sqft": _selectedTab == 3
          ? property.roomCategory!.join(', ')
          : property.size!,
      "rent":
          _selectedTab == 3 ? property.pgRent!.first : property.expectedRent!,
      "verificationId": property.propertyVerifications.isNotEmpty
          ? property.propertyVerifications.first.id
          : 0
    });

    Logger().d(propertyLocations);
    //        _fetchNearbyPlaces(
    //     double.parse(
    //           "${property.location!.latitude!.isNotEmpty ? propertyLocations[0]["lat"] : 13.0466764}"),
    //       double.parse(
    //           "${property.location!.longitude!.isNotEmpty ? propertyLocations[0]["long"] : 80.2134936}"),
    // );
    // setState(() {
    //   addedLocation = true;
    // });
    // });
  }

  void clearFilter() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('selectedPropertyType', -1);
    await prefs.setInt('selectedBhkType', -1);
    await prefs.setInt('selectedFurnishing', -1);
    await prefs.setInt('selectedTenantType', -1);
    await prefs.setInt('selectedAvailability', -1);
    await prefs.setInt('selectedMinPrice', 0);
    await prefs.setInt('selectedMaxPrice', 1000000);
    await prefs.setInt('selectedMaxPrice1', 1000000);
    await prefs.setString('selectedCategory', "");
    // await prefs.setString('selectedRange', selectedRange);
    await prefs.setString('selectedDisabled', "");
    await prefs.setInt('selectedRating', 0);
    await prefs.setString(
      'selectedMinArea',
      "", // Fallback to "0" if empty or null
    );

    await prefs.setString(
      'selectedMaxArea',
      "", // Fallback to "10000000" if empty or null
    );
    await prefs.setString('selectedFacing', "");
    await prefs.setString('amenities', "");
    await prefs.setInt('selectedPropertyAge', -1);
    await prefs.setString('selectedCommunity', "");
    await prefs.setString('selectedFoodProvider', "");
    await prefs.setString('selectedGender', "");
    await prefs.setString('selectedPGMinPrice', "");
    await prefs.setString('selectedPGMiaxPrice', "");
    await prefs.setStringList("selectedRoomcategoriesTypes", []);
  }

  String _selectedDistrict = 'Chennai'; // Default to current locality
  bool isFilter = false;
  final List<String> _tamilNaduDistricts = [
    "Ariyalur",
    "Chengalpattu",
    "Chennai",
    "Coimbatore",
    "Cuddalore",
    "Dharmapuri",
    "Dindigul",
    "Erode",
    "Kallakurichi",
    "Kanchipuram",
    "Kanyakumari",
    "Karur",
    "Krishnagiri",
    "Madurai",
    "Mayiladuthurai",
    "Nagapattinam",
    "Namakkal",
    "Nilgiris",
    "Perambalur",
    "Pudukkottai",
    "Ramanathapuram",
    "Ranipet",
    "Salem",
    "Sivaganga",
    "Tenkasi",
    "Thanjavur",
    "Theni",
    "Thoothukudi",
    "Tiruchirappalli",
    "Tirunelveli",
    "Tirupathur",
    "Tiruppur",
    "Tiruvallur",
    "Tiruvannamalai",
    "Tiruvarur",
    "Vellore",
    "Viluppuram",
    "Virudhunagar"
  ];

  @override
  Widget build(BuildContext context) {
    // final PropertyMapController lcontroller =
    //     Get.put(PropertyMapController(propertyLocations));
    final List<Map<String, dynamic>> properties = [
      {"id": 1, "name": "Property 1", "lat": 37.7749, "long": -122.4194},
      {"id": 2, "name": "Property 2", "lat": 40.7128, "long": -74.0060},
      {"id": 3, "name": "Property 3", "lat": 34.0522, "long": -118.2437},
    ];

    @override
    void dispose() {
      controller.dispose();
      super.dispose();
    }

    final filterProvider = Provider.of<FilterProvider>(context);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBarHeader(
        showLocation: true,
        onLocation: () async {
          KeyboardUtil.hideKeyboard(context);
          await filterProvider.clearAllFilter();
          similarLocalities.clear();
          selectedPopularAreas.clear();

          // Reset location cache
          _lastLocationKey = null;
          _lastLocationUpdate = null;

          setState(() {
            controller.clear();
            propertyListData = widget.userType == 1
                ? getSearchedProperty()
                : getSearchedPropertyGuest();
            isFilter = false;
            filterProvider.setIsFilter(false);
          });
          // if (propertyLocations.isNotEmpty) {
          //   Get.delete<PropertyMapController>(); // Remove the old controller
          //   Get.to(() => PropertyMapScreen(properties: propertyLocations));
          // } else {
          //   SnackBarUtils.showErrorSnackBar(context, "No properties available");
          // }
        },
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 5),
            Row(
              children: [
                Text(
                  'Choose localities in ',
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
                Container(
                  width: 150, // Adjust width to fit your layout
                  child: DropdownSearch<String>(
                    popupProps: PopupProps.menu(
                      showSearchBox: true,
                      menuProps: MenuProps(
                        backgroundColor:
                            Color(0XFFF4F6FF), // 👈 Set your desired color
                      ),
                      itemBuilder: (context, item, isDisabled, isSelected) =>
                          Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            //color: Color(0XFFEEF1FF),
                            height: 40,
                            child: Center(
                              child: Text(
                                item,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isSelected
                                      ? AppColors.secondary_color
                                      : Colors.black,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: Colors.grey.shade300,
                          ),
                        ],
                      ),
                      constraints: BoxConstraints(
                          maxHeight: 300), // Moved constraints here
                      searchFieldProps: TextFieldProps(
                        decoration: InputDecoration(
                          hintText: 'Search districts...',
                          hintStyle: GoogleFonts.nunito(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          border: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: AppColors.secondary_color),
                              borderRadius: BorderRadius.circular(7)),
                        ),
                      ),
                      fit: FlexFit.tight,
                      showSelectedItems: true,
                    ),
                    decoratorProps: DropDownDecoratorProps(
                      decoration: InputDecoration(
                          border: InputBorder.none,
                          fillColor: Colors.white,
                          filled: true),
                      textAlign: TextAlign.center,
                      textAlignVertical: TextAlignVertical.center,
                    ),
                    items: (f, cs) => _tamilNaduDistricts,
                    selectedItem: _selectedDistrict,
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedDistrict = newValue;
                          controller
                              .clear(); // Clear search when district changes
                          similarLocalities.clear();
                          selectedPopularAreas.clear();
                          selectedPopularAreas.add(_selectedDistrict);
                          propertyListData = widget.userType == 1
                              ? getSearchedProperty()
                              : getSearchedPropertyGuest();
                        });
                      }
                    },
                    dropdownBuilder: (context, String? selectedItem) {
                      return Text(
                        selectedItem ?? 'Select a district',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.secondary_color,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            // Text.rich(
            //   TextSpan(
            //     children: [
            //       TextSpan(
            //         text: 'Choose localities in ',
            //         style: TextStyle(fontSize: 12, color: Colors.black87),
            //       ),
            //       TextSpan(
            //         text: 'Chennai ',
            //         style: TextStyle(
            //           fontSize: 12,
            //           color: AppColors.secondary_color,
            //           fontWeight: FontWeight.bold,
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                TabBarUtils(
                  onTabSelected: (int index) {
                    setState(() {
                      _selectedTab = index;
                      print("getting value for selected tab==>${index}");
                      filterProvider.setSelectedTab(index);
                    });
                  },
                  title_01: "Home",
                  title_02: "Commercial",
                  title_03: "PG",
                  currentIndex: _selectedTab,
                  isFilter: filterProvider.isFilter,
                ),
                InkWell(
                  onTap: () {
                    if (propertyLocations.isNotEmpty) {
                      Get.delete<
                          PropertyMapController>(); // Remove the old controller
                      Get.to(() =>
                          PropertyMapScreen(properties: propertyLocations));
                    } else {
                      SnackBarUtils.showErrorSnackBar(
                          context, "No properties available");
                    }
                  },
                  child: Container(
                      height: 40,
                      width: 48,
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: AppColors.secondary_color,
                          width: 1,
                        ),
                      ),
                      child: Column(children: [
                        SvgPicture.asset(
                          "assets/propertyLocation.svg",
                          height: 20,
                        ),
                        Text("Map view",
                            style: GoogleFonts.nunito(
                                fontSize: 7, color: AppColors.secondary_color)),
                      ])),
                ),
                // Expanded(
                //   child: IconButton(
                // onPressed: () async {
                //   await filterProvider.clearAllFilter();
                //   //searchContainerKey.currentState?.clearSearch();
                //   similarLocalities.clear();
                //   selectedPopularAreas.clear();
                //   setState(() {
                //     propertyListData = widget.userType == 1
                //         ? getSearchedProperty()
                //         : getSearchedPropertyGuest();
                //   });
                // },
                //       icon: Icon(
                //         Icons.refresh_outlined,
                //         color: AppColors.secondary_color,
                //       )),
                // )
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Container(
                  width: 40,

                  // color: Colors.amber,
                  child: PopupMenuButton<String>(
                    icon: Icon(
                      Icons.filter_alt,
                      color: AppColors.secondary_color,
                      size: 30,
                    ),
                    position: PopupMenuPosition.under,
                    padding: EdgeInsets.all(0),
                    surfaceTintColor: Colors.white,
                    color: Color(0xFFAEACCC),
                    onSelected: (value) async {
                      if (value == 'Location') {
                        setState(() {
                          controller.text = "";
                          isLocation = !isLocation;
                        });
                      }
                    },
                    itemBuilder: (BuildContext context) {
                      return <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                          value: 'Location',
                          height: 30,
                          child: Container(
                            padding: EdgeInsets.only(left: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.remove_red_eye,
                                  color: AppColors.secondary_color,
                                ),
                                SizedBox(
                                  width: 5,
                                ),
                                if (isLocation)
                                  Text(
                                    'Search by property name',
                                    style: GoogleFonts.nunito(
                                        fontSize: 14,
                                        color: AppColors.secondary_color,
                                        fontWeight: FontWeight.w400),
                                  )
                                else
                                  Text(
                                    'Search by location',
                                    style: GoogleFonts.nunito(
                                        fontSize: 14,
                                        color: AppColors.secondary_color,
                                        fontWeight: FontWeight.w400),
                                  ),
                              ],
                            ),
                          ),
                          padding: EdgeInsets.all(0),
                        ),
                      ];
                    },
                  ),
                ),
                // SizedBox(width: 3),
                if (isLocation)
                  SearchContainer(
                    key: searchContainerKey,
                    controller: controller,
                    width: MediaQuery.of(context).size.width * 0.69,
                    selectedDistrict: _selectedDistrict,
                    onLocationLatLng: (p0, p1) {
                      _updateSelectedPopularArea(p0, p1);
                      _updateSimilarLocalities(p0, p1);
                    },
                  )
                // Container(
                //   width: MediaQuery.of(context).size.width * 0.65,
                //   height: ScreenUtils.calculateHeightPercentage(context, 380),
                //   padding: EdgeInsets.symmetric(horizontal: 5),
                //   child: TextFormField(
                //     controller: controller,
                //     textInputAction: TextInputAction.done,
                //     decoration: InputDecoration(
                //       hintText: "Search by City, Location, landmark",
                //       border: OutlineInputBorder(
                //         borderRadius: BorderRadius.circular(10.0),
                //         borderSide: BorderSide(color: Colors.grey[100]!),
                //       ),
                //       suffixIcon: Container(
                //         decoration: BoxDecoration(
                //           borderRadius: BorderRadius.circular(4),
                //         ),
                //         margin: EdgeInsets.only(right: 15),
                //         padding: EdgeInsets.all(3),
                //         child: Transform.scale(
                //           scale: 0.65,
                //           child: SvgPicture.asset(
                //             'assets/sidemenu/Search icon.svg',
                //             color: Colors.grey[600],
                //           ),
                //         ),
                //       ),
                //     ),

                //     /// ✅ Listen to changes as user types or clears
                //     onChanged: (value) {
                //       if (value.trim().isEmpty) {
                //         // When input is cleared, show default property list
                //         setState(() {
                //           selectedPopularAreas.clear();
                //           similarLocalities.clear();
                //           propertyListData =
                //               widget.userType == 1 && isLogggedin
                //                   ? getSearchedProperty()
                //                   : getSearchedPropertyGuest();
                //         });
                //       }
                //     },

                //     /// ✅ When editing is complete (user submits search)
                //     onEditingComplete: () {
                //       KeyboardUtil.hideKeyboard(context);
                //       setState(() {
                //         selectedPopularAreas = [controller.text];
                //         propertyListData = widget.userType == 1 && isLogggedin
                //             ? getSearchedProperty()
                //             : getSearchedPropertyGuest();
                //       });
                //     },
                //     onFieldSubmitted: (value) {
                //       if (value.trim().isEmpty) {
                //         // When input is cleared, show default property list
                //         setState(() {
                //           selectedPopularAreas.clear();
                //           similarLocalities.clear();
                //           propertyListData =
                //               widget.userType == 1 && isLogggedin
                //                   ? getSearchedProperty()
                //                   : getSearchedPropertyGuest();
                //         });
                //       }
                //     },
                //   ),
                // )

//                   Container(

//   width: MediaQuery.of(context).size.width * 0.65,
//   padding: EdgeInsets.symmetric(horizontal: 5),
//   child: TextField(
//     controller: controller,
//     onChanged: (value) {
//       setState(() {
//         selectedPopularAreas = value.split(',').map((area) => area.trim()).toList();
//         propertyListData = widget.userType == 1 && isLogggedin
//             ? getSearchedProperty()
//             : getSearchedPropertyGuest();
//       });
//     },
//     textAlign: TextAlign.start,
//     decoration: InputDecoration(
//       hintText: "Search by City, Location, landmark",
//       border: InputBorder.none,
//       enabledBorder: InputBorder.none,
//       suffixIcon: Container(
//         margin: EdgeInsets.symmetric(horizontal: 0, vertical: 8),
//         padding: EdgeInsets.all(3),
//         child: Transform.scale(
//           scale: 0.8,
//           child: SvgPicture.asset(
//             'assets/sidemenu/Search icon.svg',
//             height: 20,
//             width: 20,
//             color: Colors.grey[600],
//           ),
//         ),
//       ),
//     ),
//   ),
// )

                //       InkWell(
                //   onTap: (){
                //           // _updateSelectedPopularArea(p0, p1);
                //           // _updateSimilarLocalities(p0, p1);
                //   },
                //   child: Container(
                //     height: 60,
                //     padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                //     decoration: BoxDecoration(
                //       borderRadius: BorderRadius.circular(8),
                //       color: Colors.white,
                //       boxShadow: [
                //         BoxShadow(
                //           color: Colors.grey.withOpacity(0.5),
                //           spreadRadius: 5,
                //           blurRadius: 7,
                //           offset: Offset(0, 3), // changes position of shadow
                //         ),
                //       ],
                //     ),
                //     child: Row(
                //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //       children: [
                //         AnimatedTextKit(
                //           pause: Duration(milliseconds: 500),
                //           repeatForever: true,
                //           isRepeatingAnimation: true,
                //           animatedTexts: [
                //             TypewriterAnimatedText(
                //               'Search by City, Location, landmark',
                //               speed: Duration(milliseconds: 300),
                //             ),
                //           ],
                //           onTap: () {
                //             print("Tap Event");
                //           },
                //         ),
                //         // RichText(
                //         //   text: TextSpan(
                //         //     children: [
                //         //       // TextSpan(
                //         //       //   text: 'Search ',
                //         //       //   style: GoogleFonts.nunito(
                //         //       //       fontWeight: FontWeight.w600,
                //         //       //       fontSize: 18,
                //         //       //       color: Colors.blueGrey),
                //         //       // ),
                //         //       TextSpan(
                //         //         text: 'Search by City, Location, landmark',
                //         //         style: GoogleFonts.nunito(
                //         //             fontWeight: FontWeight.w500,
                //         //             fontSize: 16,
                //         //             color: Colors.grey),
                //         //       ),
                //         //     ],
                //         //   ),
                //         // ),
                //         Container(
                //           //
                //           decoration: BoxDecoration(
                //             color: AppColors.primary_color,
                //             borderRadius: BorderRadius.circular(4),
                //           ),
                //           padding: EdgeInsets.all(5),
                //           child: Transform.scale(
                //             scale: 1,
                //             child: SvgPicture.asset(
                //               'assets/sidemenu/Search icon.svg',
                //               height: 24,
                //               width: 24,
                //               color: Colors.white,
                //               // You can use this to color the SVG, if needed
                //             ),
                //           ),
                //         )
                //         // Image.asset(
                //         //   'assets/Vector (7).png',
                //         //   color: AppColors.secondary_color,
                //         // ),
                //       ],
                //     ),
                //   ),
                // )
                else
                  Container(
                    width: MediaQuery.of(context).size.width * 0.69,
                    height: ScreenUtils.calculateHeightPercentage(context, 380),
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
                    child: TextFormField(
                      controller: controllerPropertyName,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        hintText: "Search by property name, address ",
                        hintStyle: GoogleFonts.nunito(
                            color: Colors.black,
                            fontSize: 15,
                            fontWeight: FontWeight.w400),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide(color: Colors.amber),
                        ),
                        suffixIcon: GestureDetector(
                          onTap: () {
                            KeyboardUtil.hideKeyboard(context);
                            propertyListData =
                                widget.userType == 1 && isLogggedin
                                    ? getSearchedProperty()
                                    : getSearchedPropertyGuest();
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              // color: Colors.transparent, // Replace with your color
                              borderRadius: BorderRadius.circular(4),
                            ),
                            margin: EdgeInsets.only(right: 15),
                            padding: EdgeInsets.all(3),
                            child: Transform.scale(
                              scale: 0.65,
                              child: SvgPicture.asset(
                                'assets/sidemenu/Search icon.svg',
                                // height: 24,
                                // width: 24,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ),
                      ),
                      onEditingComplete: () {
                        print("Editing is complete!");
                        KeyboardUtil.hideKeyboard(context);
                        propertyListData = widget.userType == 1 && isLogggedin
                            ? getSearchedProperty()
                            : getSearchedPropertyGuest();
                      },
                    ),
                  ),
                // SizedBox(width: MediaQuery.of(context).size.width * 0.002),
                GestureDetector(
                  onTap: () {
                    widget.userType == 1
                        ? getSearchedProperty()
                        : getSearchedPropertyGuest();
                    Get.to(
                      FilterScreen(
                        // key: filterScreenKey,
                        userType: widget.userType,
                        selectedAreas: selectedPopularAreas,
                        currentLocation: widget.currentlocation,
                        selectedTab: _selectedTab,
                      ),
                      transition: Transition
                          .rightToLeft, // Choose from various transition options
                      duration: Duration(milliseconds: 500),
                    );
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (context) => NewSearch(
                    //       userType: widget.userType,
                    //       selectedAreas: selectedPopularAreas,
                    //       currentLocation: widget.currentlocation,
                    //     ),
                    //   ),
                    // );
                  },
                  child: Container(
                    padding: EdgeInsets.all(5),
                    width: 48,
                    height: ScreenUtils.calculateHeightPercentage(context, 355),
                    decoration: BoxDecoration(
                      //color:  AppColors.secondary_color,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.secondary_color.withOpacity(.5),
                        width: 1,
                      ),
                    ),
                    child:
                        //Icon(Icons.tune, color: AppColors.secondary_color,size: 30,),
                        SvgPicture.asset(
                      'assets/filter.svg',
                      // height: 30,
                      width: 30,
                    ),
                  ),
                ),
                // GestureDetector(
                //     onTap: () {

                // if (propertyLocations.isNotEmpty) {
                //   Get.delete<
                //       PropertyMapController>(); // Remove the old controller
                //   Get.to(() =>
                //       PropertyMapScreen(properties: propertyLocations));
                // } else {
                //   SnackBarUtils.showErrorSnackBar(
                //       context, "No properties available");
                // }
                //     },
                //     child: Icon(
                //       Icons.location_pin,
                //       color: AppColors.primary_color,
                //       size: 30,
                //     )),
              ],
            ),
            if (selectedPopularAreas.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Container(
                  child: Wrap(
                    spacing: 10, // Space between items in the main axis
                    runSpacing: 10, // Space between rows (wraps)
                    children: selectedPopularAreas.map(
                      (area) {
                        int index = selectedPopularAreas.indexOf(area);
                        return Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.secondary_color.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text("$area"),
                              SizedBox(
                                width: 5,
                              ),
                              InkWell(
  onTap: () async {
    // Remove the tapped item and update the state
    setState(() {
      selectedPopularAreas.removeAt(index); // ✅ Remove only the selected index

      // Optionally clear similarLocalities only if first item is removed
      if (index == 0) {
        similarLocalities.clear();
      }

      // Refresh property list data based on user type
      propertyListData = widget.userType == 1 && isLogggedin
          ? getSearchedProperty()
          : getSearchedPropertyGuest();
    });

    // Optionally update SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList("selectedPopularAreas", selectedPopularAreas);
  },
  child: Icon(
    Icons.close,
    size: 18,
  ),
)

                            ],
                          ),
                        );
                      },
                    ).toList(),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            if (similarLocalities.isNotEmpty && selectedPopularAreas.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  "Similar localities",
                  style: GoogleFonts.nunito(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                      fontSize: 14),
                ),
              ),
            if (similarLocalities.isNotEmpty && selectedPopularAreas.isNotEmpty)
              Wrap(
                spacing: 2,
                runSpacing: 2,
                children: similarLocalities
                    .take(2) // Show only the first 6 items
                    .map((area) {
                  return CustomChips(
                    title: area,
                    onRemove: () {
                      setState(() {
                        selectedPopularAreas.add(area);
                        similarLocalities.remove(area);
                      });
                    },
                  );
                }).toList(),
              ),
            Expanded(
              child: FutureBuilder<List<PropertyListView>>(
                future: propertyListData,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return CustomLoader();
                  } else if (snapshot.hasError) {
                    print('Error: ${snapshot.error}');

                    return Center(
                      child: Text('Something went wrong'),
                    );
                  } else if (snapshot.hasData) {
                    var propertyListItems = snapshot.data!;
                    homeList.clear();
                    commercialList.clear();
                    pgList.clear();
                    // propertyLocations.clear();
                    print(
                        "overall property list of item==>${propertyListItems.length}");
                    for (var property in propertyListItems) {
                      print("12233334445671234567890==>${property.category}");
                      if (property.category == 'Home') {
                        if (!homeList.contains(property))
                          homeList.add(property);
                      } else if (property.category == 'Commercial') {
                        if (!commercialList.contains(property))
                          commercialList.add(property);
                      } else if (property.category == 'PG') {
                        if (!pgList.contains(property)) pgList.add(property);
                        print(
                            "overall property list====> of item==>${property.category}");
                      }
                      //  storePropertyLocation(property);
                    }
                    print(
                        "getting pg value after asiuning==>?${pgList.length}");
                    selectedList = _selectedTab == 1
                        ? Set.from(homeList)
                        : _selectedTab == 2
                            ? Set.from(commercialList)
                            : _selectedTab == 3
                                ? Set.from(pgList)
                                : {};
                    propertyLocations.clear();
                    for (var property in selectedList) {
                      storePropertyLocation(property);
                    }

                    List<PropertyListView> mainList = selectedList.toList();

                    return mainList.isEmpty
                        ? Center(
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 30,
                                ),
                                Image.asset(
                                  'assets/logo/No_Property_Found_Image_1x.png',
                                  height: 200,
                                ),
                                SizedBox(
                                  height: 30,
                                ),
                                Center(
                                  child: Text(
                                    "Oops, nothing found. Try adjusting your filters!",
                                    style: GoogleFonts.nunito(
                                        color: Colors.black,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isSuggestionHome &&
                                  mainList.isNotEmpty &&
                                  _selectedTab == 1)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "No matching properties found",
                                      style: GoogleFonts.nunito(
                                          color: Colors.black54,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500),
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      "Suggestion based on search",
                                      style: GoogleFonts.nunito(
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600),
                                    ),
                                    SizedBox(height: 15),
                                  ],
                                )
                              else if (isSuggestionCommercial &&
                                  mainList.isNotEmpty &&
                                  _selectedTab == 2)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "No matching properties found",
                                      style: GoogleFonts.nunito(
                                          color: Colors.black54,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500),
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      "Suggestion based on search",
                                      style: GoogleFonts.nunito(
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600),
                                    ),
                                    SizedBox(height: 15),
                                  ],
                                )
                              else if (isSuggestionPG &&
                                  mainList.isNotEmpty &&
                                  _selectedTab == 3)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "No matching properties found",
                                      style: GoogleFonts.nunito(
                                          color: Colors.black54,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500),
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      "Suggestion based on search",
                                      style: GoogleFonts.nunito(
                                          color: Colors.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600),
                                    ),
                                    SizedBox(height: 15),
                                  ],
                                ),
                              Expanded(
                                child: ListView.separated(
                                  controller: _scrollController,
                                  separatorBuilder: (context, int index) {
                                    // if(isSuggestion && mainList.isNotEmpty){
                                    //   return Column(
                                    //     children: [
                                    //       Text("No listing found"),
                                    //       SizedBox(height: 10,),
                                    //       Text("Suggestion list based on location"),
                                    //     ],
                                    //   );
                                    // }

                                    return SizedBox(height: 15);
                                  },
                                  shrinkWrap: true,
                                  itemCount: mainList.length,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    var property = mainList[index];
                                    String? matchingBhk =
                                        getBHKName(property.bedrooms!);
                                    String? name = findObjectNameById(
                                        property.propertyType!, propertyTypes);
                                    // propertyLocations.clear();
                                    // setState(() {

                                    // });

                                    // storePropertyLocation(mainList[index]);

                                    // propertyLocations.add({
                                    //   "id": property.id,
                                    //   "lat": double.parse(
                                    //       property.location?.latitude ?? "0.0"),
                                    //   "long": double.parse(
                                    //       property.location?.longitude ??
                                    //           "0.0"),
                                    //   "name": property.propertyName ??
                                    //       "Unknown Property",
                                    //   "type": "${property.category}",
                                    //   "img": property.media.isNotEmpty
                                    //       ? property.media[0].filePath!
                                    //       : "",
                                    //   "sqft": _selectedTab == 3
                                    //       ? property.roomCategory!.join(', ')
                                    //       : property.size!,
                                    //   "rent": _selectedTab == 3
                                    //       ? property.pgRent!.first
                                    //       : property.expectedRent!,
                                    //   "verificationId": property
                                    //           .propertyVerifications.isNotEmpty
                                    //       ? property
                                    //           .propertyVerifications.first.id
                                    //       : 0
                                    // });
                                    // if (propertyLocations.isEmpty) {
                                    //   lcontroller.isPropertyList.value = false;
                                    // } else {
                                    //   lcontroller.isPropertyList.value = true;
                                    // }

                                    // print(
                                    //     "getting locations===>${propertyLocations.length}====>$addedLocation");

                                    String? buttonValue;
                                    if (property.verificationStatus == 0) {
                                      buttonValue = "Show contacts";
                                    } else if (property.verificationStatus ==
                                        1) {
                                      buttonValue = "Verified";
                                    }

                                    return InkWell(
                                      onTap: () async {
                                        SharedPreferences prefs =
                                            await SharedPreferences
                                                .getInstance();
                                        isLogggedin =
                                            prefs.getBool('isLoggedIn') ??
                                                false;

                                        if (isLogggedin) {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => PropertyDetails(
                                                  propertyId: property.id!,
                                                  userType: 1,
                                                  verificationId: property
                                                          .propertyVerifications
                                                          .isNotEmpty
                                                      ? property
                                                          .propertyVerifications
                                                          .first
                                                          .id
                                                      : 0,
                                                  rating:
                                                      property.overallrating!),
                                            ),
                                          );
                                          // Get.to(
                                          //   PropertyDetails(
                                          //       propertyId: property.id!,
                                          //       userType: 1,
                                          //       verificationId: property
                                          //               .propertyVerifications
                                          //               .isNotEmpty
                                          //           ? property
                                          //               .propertyVerifications
                                          //               .first
                                          //               .id
                                          //           : 0,
                                          //       rating:
                                          //           property.overallrating!),
                                          //   transition: Transition
                                          //       .rightToLeft, // Choose from various transition options
                                          //   duration:
                                          //       Duration(milliseconds: 500),
                                          // );
                                          // Navigator.push(
                                          //   context,
                                          //   MaterialPageRoute(
                                          //     builder: (context) => PropertyDetails(
                                          //       propertyId: property.id!,
                                          //       userType: 1,
                                          //       verificationId: property
                                          //               .propertyVerifications
                                          //               .isNotEmpty
                                          //           ? property.propertyVerifications
                                          //               .first.id
                                          //           : 0,
                                          //     ),
                                          //   ),
                                          // );
                                        } else {
                                          Get.to(
                                            LoginSignup(),
                                            transition: Transition
                                                .rightToLeft, // Choose from various transition options
                                            duration:
                                                Duration(milliseconds: 500),
                                          );
                                          // Navigator.push(
                                          //   context,
                                          //   MaterialPageRoute(
                                          //     builder: (context) => LoginSignup(),
                                          //   ),
                                          // );
                                          // _loginBottomModal(context);
                                        }

                                        // }
                                      },
                                      child: NewListPropContainer(
                                        nearByPlaceName: nearByPlaceName,
                                        city: '${property.location!.city!}.',
                                        verification: () {
                                          // _verifyBottomModal(context, property.id!,
                                          //     property.category!);
                                        },
                                        isFavourite: intToBool(
                                            mainList[index].isFavorite!),
                                        tapToFav: () async {
                                          SharedPreferences prefs =
                                              await SharedPreferences
                                                  .getInstance();
                                          isLogggedin =
                                              prefs.getBool('isLoggedIn') ??
                                                  false;
                                          if (isLogggedin) {
                                            //isFav = !isFav;
                                            if (mainList[index].isFavorite! ==
                                                1)
                                              mainList[index].isFavorite = 0;
                                            else
                                              mainList[index].isFavorite = 1;

                                            final value = await fetchPostFav(
                                                property.id!);

                                            if (value != 200) {
                                              if (mainList[index].isFavorite ==
                                                  1)
                                                mainList[index].isFavorite = 0;
                                              else
                                                mainList[index].isFavorite = 1;
                                            }

                                            setState(() {});
                                          } else {
                                            Get.to(
                                              LoginSignup(),
                                              transition: Transition
                                                  .rightToLeft, // Choose from various transition options
                                              duration:
                                                  Duration(milliseconds: 500),
                                            );
                                            // Navigator.push(
                                            //     context,
                                            //     MaterialPageRoute(
                                            //         builder: (context) =>
                                            //             LoginSignup()));
                                          }
                                        },
                                        isEnroll: false,
                                        rent: _selectedTab == 3
                                            ? property.pgRent!.first
                                            : property.expectedRent!,
                                        shortNmae: property.propertyName!,
                                        fullAddress:
                                            //"${property.location!.street},
                                            "${property.location!.area}, ${property.location!.city}",
                                        propertyImage: property.media.isNotEmpty
                                            ? property.media[0].filePath!
                                            : "",
                                        propertySize: _selectedTab == 3
                                            ? property.roomCategory!.join(', ')
                                            : property.size!,
                                        buttonValue: buttonValue!,
                                        verificationStatus: property
                                                .propertyVerifications
                                                .isNotEmpty
                                            ? property.propertyVerifications
                                                .first.status!
                                            : 0,
                                        bhkType: "${matchingBhk ?? ""}",
                                        maintainanceAmt:
                                            '${property.overallrating}',
                                        userrCount: property.userCount ?? 0,
                                        selectedTab: _selectedTab,
                                        propertyName: name ?? '',
                                        bedrooms: property.bedrooms!.toString(),
                                        bathrooms: property.bathrooms ?? '0',
                                        rating:
                                            property.overallrating.toString(),
                                        furinishing: property.furnishing ?? 0,
                                        category: '${property.category}',
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                  } else {
                    return Center(
                      child: Text(
                          'Oops, nothing found. Try adjusting your filters!'),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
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

    // Skip if same location and recent update
    if (_lastLocationKey == currentKey &&
        _lastLocationUpdate != null &&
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
        });
      }
      selectedPopularAreas;
      propertyListData = widget.userType == 1 && isLogggedin
          ? getSearchedProperty()
          : getSearchedPropertyGuest();
      Logger().d("propertyType==>${selectedPopularAreas}");
    } catch (e) {
      print('Error updating selected area: $e');
    }
  }

  @override
  // TODO: implement wantKeepAlive
  bool get wantKeepAlive => true;
}
