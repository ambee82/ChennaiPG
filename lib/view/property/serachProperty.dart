import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/imageconstants.dart';
import 'package:who_we/controllers/propertyMaps.dart';
import 'package:who_we/modal/propertyListModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/chipsUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/listPropertyMapScreen.dart';
import 'package:who_we/widgets/new_search_screen.dart';
import 'package:who_we/widgets/placeSearchContainer.dart';

class SearchProperty extends StatefulWidget {
  final int userType;
  final String currentlocation;
   final int? selectedtab;
  const SearchProperty(
      {super.key, required this.userType, required this.currentlocation, this.selectedtab});

  @override
  State<SearchProperty> createState() => _SearchPropertyState();
}

class _SearchPropertyState extends State<SearchProperty> {
  //location variables
  List<String> selectedPopularAreas = [];
  List<String> similarLocalities = [];
  List<Map<String, dynamic>> propertyLocations = [];
  bool addedLocation = false;

  //local variables
 bool _isLoading = false;
  int _selectedTab = 1;
  TextEditingController controller = TextEditingController();
  late Future<List<PropertyListView>> propertyListData;



  // Future<List<PropertyListView>> getProperty() async {
   
  //  setState(() {
  //    _isLoading = true;
     
  //  });

   
  // }


Future<Map<String, dynamic>> getPayloadUser() async {
   SharedPreferences prefs = await SharedPreferences.getInstance();


    var propertyType = await prefs.getInt('selectedPropertyType');
  var bhkType = await prefs.getInt('selectedBhkType');
  var propertyFurnishing = await prefs.getInt('selectedFurnishing');
  var propertyTenantType = await prefs.getInt('selectedTenantType');
  var selectedAvailability = prefs.getInt('selectedAvailability');
  var minPrice = await prefs.getInt('selectedMinPrice')?.toString() ?? "0";
  var maxPrice = await prefs.getInt('selectedMaxPrice')?.toString() ?? "0";
  var category = await prefs.getString('selectedCategory');
  var rating = await prefs.getInt('selectedRating') ?? 0;
  var disabledPerson = await prefs.getString('selectedDisabled') ?? "";
  var propertyAge = await prefs.getInt('selectedPropertyAge');
  var community = await prefs.getString("selectedCommunity");
  List<String>? selectedRoomcategoriesTypes = await prefs.getStringList("selectedRoomcategoriesTypes");
  var pgMaxPrice = await prefs.getString("selectedPGMiaxPrice");
  var pgMinPrice = await prefs.getString("selectedPGMinPrice");
  var selectedGender = await prefs.getString("selectedGender");
  var selectedFoodProvider = await prefs.getString("selectedFoodProvider");
      var minArea = await prefs.getString("selectedMinArea");
    var maxArea = await prefs.getString("selectedMaxArea");
    var facing = await prefs.getString("selectedFacing");

     return {
    "locality": selectedPopularAreas,
    "property_type": propertyType ?? "",
    "bedrooms": bhkType ?? "",
    "tenants_type": propertyTenantType ?? "",
    "min_rent": minPrice,
    "max_rent": maxPrice,
    "furnishing": propertyFurnishing ?? "",
    "availability": selectedAvailability ?? "",
    "category": category ?? "",
    "displed_person": disabledPerson == "Yes" ? "true" : "false",
    "rating": rating == 0 ? "" : "$rating",
    "propertyage": propertyAge ?? "",
    "amenities": {"1": false, "3": false},
    "community": community ?? "",
    "room_category": selectedRoomcategoriesTypes ?? [],
    "preferred_gender": selectedGender ?? "",
    "food_provided": selectedFoodProvider ?? "",
    "min_pg_rent": pgMinPrice ?? "",
    "max_pg_rent": pgMaxPrice ?? "",
       "min_squarefit": minArea ?? "",
      "max_squarefit": maxArea ?? "",
      "facing": facing ?? "",

  };

}


    

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CustomAppBarHeader(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            TabBarUtils(
              onTabSelected: (int index) {
                setState(() {
                  _selectedTab = index;
                });
              },
              title_01: "Home",
              title_02: "Commercial",
              title_03: "PG",
              currentIndex: _selectedTab,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SearchContainer(
                  controller: controller,
                  width: MediaQuery.of(context).size.width * 0.70,
                  onLocationLatLng: (p0, p1) {
                    _updateSelectedPopularArea(p0, p1);
                    _updateSimilarLocalities(p0, p1);
                  },
                ),
                GestureDetector(
                  onTap: () {
                    // widget.userType == 1
                    //     ? getSearchedProperty()
                    //     : getSearchedPropertyGuest();
                    Get.to(
                      NewSearch(
                        userType: widget.userType,
                        selectedAreas: selectedPopularAreas,
                        currentLocation: widget.currentlocation,
                      ),
                      transition: Transition
                          .rightToLeft, // Choose from various transition options
                      duration: Duration(milliseconds: 500),
                    );
                  },
                  child: Image.asset(
                    AppImages().filterIcon,
                    height: 35,
                    width: 30,
                  ),
                ),
                GestureDetector(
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
                    child: Icon(
                      Icons.location_pin,
                      color: AppColors.primary_color,
                      size: 35,
                    )),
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
                                onTap: () {
                                  setState(() {
                                    selectedPopularAreas.removeAt(index);
                                    // propertyListData =
                                        // widget.userType == 1 && isLogggedin
                                        //     ? getSearchedProperty()
                                        //     : getSearchedPropertyGuest();
                                    if (index == 0) {
                                      similarLocalities.clear();
                                    }
                                  });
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
                spacing: 8,
                children: similarLocalities.map((area) {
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
          ],
        ),
      ),
    );
  }

  Future<void> _updateSimilarLocalities(double lat, double lng) async {
    print("getting into updatesimilar ${lat}-----${lng}");
    try {
      List<Map<String, String>> nearbyPlaces =
          await WebService.fetchNearbySimilarPlaces(lat, lng);
      setState(() {
        for (var place in nearbyPlaces) {
          print(
              "getting near by places===1234>${place['name']}${place['vicinity']}");
          String displayName = place['name'] ?? '';
          String vicinity = place['vicinity'] ?? '';

          // Check for duplicates
          if (!similarLocalities.contains(displayName)) {
            similarLocalities.add(displayName);
          } else if (vicinity.isNotEmpty &&
              !similarLocalities.contains(vicinity)) {
            similarLocalities.add(vicinity);
          }
        }
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> _updateSelectedPopularArea(double lat, double lng) async {
    try {
      List<Placemark>? placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          String? city = place.locality;
          String? subLocality = place.subLocality;

          // If city is searched, prioritize adding the city
          if (city != null && city.isNotEmpty) {
            selectedPopularAreas.add(city);
            print("City added: $city");
          }
          // If a sublocality is searched, add it as a fallback
          if (subLocality != null && subLocality.isNotEmpty) {
            selectedPopularAreas.add(subLocality);
            // similarLocalities.add(subLocality);
            print("SubLocality added: $subLocality");
          } else {
            print("No valid city or sublocality found.");
          }
        });
      }
      // propertyListData = widget.userType == 1 && isLogggedin
      //     ? getSearchedProperty()
      //     : getSearchedPropertyGuest();
    } catch (e) {
      print(e);
    }
  }
}
