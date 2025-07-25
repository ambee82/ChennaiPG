import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/modal/RememberPropertyModel3.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/keyboardActionUtils.dart';
import 'package:who_we/utils/new_textfield.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/view/newAddProp/addPropHome.dart';
import 'package:who_we/view/newAddProp/util_addProperty_form.dart';
import 'package:who_we/viewmodal/property_view_modal.dart';
import 'package:who_we/widgets/customLoader.dart';
import '../../modal/remeberListModel.dart';
import 'new_addProp_deatils.dart';

class PropertyCategory {
  final int id;
  final String name;

  PropertyCategory({
    required this.id,
    required this.name,
  });

  factory PropertyCategory.fromJson(Map<String, dynamic> json) {
    return PropertyCategory(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class NewAddRentDetails extends StatefulWidget {
  final bool? isresubmit;
  final int? propertyId;
  final String? propertycategory;
  const NewAddRentDetails(
      {super.key, this.isresubmit, this.propertyId, this.propertycategory});
  @override
  State<NewAddRentDetails> createState() => NewAddRentDetailsState();
}

class NewAddRentDetailsState extends State<NewAddRentDetails> {
  final TextEditingController roomCategoryController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final List<String> selectedRoomCategories = [];
  bool isOtherSelected = false;
  List<TextEditingController> rentControllers = [];
  List<TextEditingController> depositControllers = [];
  List<FocusNode> rentFocusNode = [];
  List<FocusNode> depositeFocusNode = [];
  List<int> counters = [];

  //pg modulue
  String? selectedCategory;
  bool? isSelectedFoodProvider;
  String? selectedMeals;

  FocusNode _focusNode = FocusNode();

  //rent
  TextEditingController rentController = TextEditingController();
  TextEditingController depositController = TextEditingController();
  TextEditingController maintenanceController = TextEditingController();
  TextEditingController availablityController = TextEditingController();
  TextEditingController propertyCategoryController = TextEditingController();
  int? propertyId;
  int? returnValue;
  List<Amenity> amenitiesTypes = [];
  List<Availability> availablilityTypes = [];
  List<TenantType> roomCategoryTypes = [];
  List<TenantType> foodProvidedTypes = [];

  Map<int, bool> selectedAmenities = {};
  List<PropertyCategory> propertyCategory = [];
  int? expectedRent;
  int? expectedDeposite;
  int? maintainance;
  int? availability;
  Availability? selectedAvailability;
  String? categoryName = "";
  int availabilityIndex = -1;
  int communityIndex = -1;
  bool isLoading = false;

  List<String> foodProvider = [];

  List<Map<String, dynamic>> propertyCommunity = [
    {
      "id": 1,
      "name": "Gated",
    },
    {
      "id": 2,
      "name": "Non-Gated",
    },
  ];

  RememberPropertyDetail3? rememberPropertyDetail;
  //  List<TextEditingController> rentControllers = [];
  // List<TextEditingController> depositControllers = [];

  // @override
  // void initState() {
  //   super.initState();
  //    getSource();
  //   // Initialize controllers for each category
  //   for (int i = 0; i < selectedCategories.length; i++) {
  //     rentControllers.add(TextEditingController());
  //     depositControllers.add(TextEditingController());
  //   }
  // }

  // @override
  // void dispose() {
  //   // Dispose controllers when the form is disposed
  //   rentControllers.forEach((controller) => controller.dispose());
  //   depositControllers.forEach((controller) => controller.dispose());
  //   super.dispose();
  // }

  // // Function to generate the payload
  Map<String, dynamic> generatePayload() {
    FoodSelection foodSelection =
        Provider.of<FoodSelection>(context, listen: false);
    List<String> roomCategory = selectedRoomCategories;
    List<String> pgExpectedDeposit = [];
    List<String> pgRent = [];

    for (int i = 0; i < roomCategory.length; i++) {
      pgExpectedDeposit.add(
          '${depositControllers[i].text}-${roomCategory[i]}-${counters[i]}'); //-${roomCategory[i]
      pgRent.add('${rentControllers[i].text}-${roomCategory[i]}');
    }

    return {
      //propertyId
      "property_id": propertyId,
      "pg_beds": rentController.text ?? "",

      "room_category": roomCategory,
      "pg_expected_deposit": pgExpectedDeposit,
      "pg_rent": pgRent,
      "amenities": constructAmenitiesSection(),
      "food_provided": foodProvider,

      "food_category": foodProvider.isNotEmpty ? selectedMeals : ""
    };
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getSource();

    // Future.delayed(Duration(seconds: 2), () {
    // showRememberList();
    // });
  }

  Future<void> getSource() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonString = await prefs.getString('amenities');
    String? jsonAvailability = await prefs.getString('availability');
    int? propertyid = await prefs.getInt('property_id');

    //pg ,module
    String? roomCategoryType = await prefs.getString('roomCategory');
    String? foodProvidedType = await prefs.getString('foodProvided');

    print("getting into rent getsource");
    if (jsonString != null &&
        propertyid != null &&
        jsonAvailability != null &&
        roomCategoryType != null &&
        foodProvidedType != null) {
      print("mmmmmmmmmmmmmmmmmmmmmmm ${jsonDecode(jsonString).length}");
      List<dynamic> amenitiesMaps = jsonDecode(jsonString);
      List<dynamic> availabilityMaps = jsonDecode(jsonAvailability);
      List<dynamic> roomCategoryMaps = jsonDecode(roomCategoryType);
      List<dynamic> foodProvidedMaps = jsonDecode(foodProvidedType);

      setState(() {
        propertyId = propertyid;
        propertyCategory = propertyCommunity
            .map((json) => PropertyCategory.fromJson(json))
            .toList();

        amenitiesTypes =
            amenitiesMaps.map((map) => Amenity.fromJson(map)).toList();
        availablilityTypes =
            availabilityMaps.map((map) => Availability.fromJson(map)).toList();
        //pg module
        roomCategoryTypes =
            roomCategoryMaps.map((map) => TenantType.fromJson(map)).toList();
        foodProvidedTypes =
            foodProvidedMaps.map((map) => TenantType.fromJson(map)).toList();
        //pg module
        selectedAmenities = Map.fromIterable(
          amenitiesMaps,
          key: (amenity) => Amenity.fromJson(amenity).id,
          value: (amenity) => false,
        );
      });
      if (widget.isresubmit!) await getResubmitProperty(widget.propertyId!);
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

  // Future<int> addPropertRent() {
  //   // if (rentController.text.isEmpty ||
  //   //     depositController.text.isEmpty ||
  //   //     maintenanceController.text.isEmpty ||
  //   //     availablityController.text.isEmpty) {
  //   //   SnackBarUtils.showErrorSnackBar(
  //   //       context, 'Please fill all the required fields.');
  //   //   return Future.value(-1);
  //   // }
  //   if (rentController.text.isEmpty) {
  //     SnackBarUtils.showErrorSnackBar(
  //         context, 'Please enter  the rent amount.');
  //     return Future.value(-1);
  //   } else if (depositController.text.isEmpty) {
  //     SnackBarUtils.showErrorSnackBar(
  //         context, 'Please enter  the deposit amount.');
  //     return Future.value(-1);
  //   } else if (availablityController.text.isEmpty) {
  //     SnackBarUtils.showErrorSnackBar(
  //         context, 'Please select your availablity.');
  //     return Future.value(-1);
  //   }

  //   return WebService.addPropertyRent(
  //       property_id: propertyId!,
  //       expected_rent: int.parse(rentController.text),
  //       expected_deposit: int.parse(depositController.text),
  //       maintenance: int.parse(maintenanceController.text),
  //       availability: int.parse(availablityController.text),
  //       amenities: constructAmenitiesSection(),
  //       context: context);
  // }

  Future<int> addPropertRent() {
    FoodSelection foodSelection =
        Provider.of<FoodSelection>(context, listen: false);

    if (selectedCategory != "PG") {
      if (rentController.text.isEmpty) {
        SnackBarUtils.showErrorSnackBar(
            context, 'Please enter the property rent.');
        return Future.value(-1);
      } else if (depositController.text.isEmpty) {
        SnackBarUtils.showErrorSnackBar(
            context, 'Please enter the deposit amount');
        return Future.value(-1);
      } else if (availablityController.text.isEmpty) {
        SnackBarUtils.showErrorSnackBar(
            context, 'Please select the availability.');
        return Future.value(-1);
      } else if (selectedCategory != "Commercial") {
        if (categoryName!.isEmpty || categoryName == null) {
          SnackBarUtils.showErrorSnackBar(
              context, 'Please select the community.');
          return Future.value(-1);
        }
      }

      // Parse maintenance if it's not empty
      int? maintenance;
      if (maintenanceController.text.isNotEmpty) {
        maintenance = int.parse(maintenanceController.text);
      }

      return WebService.addPropertyRent(
        property_id: propertyId!,
        expected_rent: int.parse(rentController.text),
        expected_deposit: int.parse(depositController.text),
        maintenance: maintenance,
        availability: int.parse(availablityController.text),
        amenities: constructAmenitiesSection(),
        context: context,
        community: categoryName ?? "",
      );
    } else {
      print("getting food provider==>${foodProvider.isEmpty}");
      print("getting food1223 provider==>${isSelectedFoodProvider}");
      isOtherSelected = selectedRoomCategories.contains('Others');
      if (selectedRoomCategories.isEmpty) {
        SnackBarUtils.showErrorSnackBar(
            context, 'Please select the room categories.');
        return Future.value(-1);
      } else if (isOtherSelected && rentController.text.isEmpty) {
        SnackBarUtils.showErrorSnackBar(context, 'Please enter bed count.');
        return Future.value(-1);
      } else if (selectedRoomCategories.isNotEmpty) {
        for (int i = 0; i < selectedRoomCategories.length; i++) {
          if (rentControllers[i].text.isEmpty) {
            SnackBarUtils.showErrorSnackBar(
                context, 'Please enter the PG rent.');
            return Future.value(-1);
          } else if (depositControllers[i].text.isEmpty) {
            SnackBarUtils.showErrorSnackBar(
                context, 'Please enter the deposit amount.');
            return Future.value(-1);
          } else if (counters[i] == 0) {
            SnackBarUtils.showErrorSnackBar(
                context, 'Please add the room count.');
            return Future.value(-1);
          }
        }
      }

      if (isSelectedFoodProvider == true && (foodProvider.isEmpty)) {
        print('gettin bvaluye rae ');
        SnackBarUtils.showErrorSnackBar(
            context, 'Please select the Food Type check box.');
        return Future.value(-1);
      } else if (isOtherSelected && rentController.text.isEmpty) {
        SnackBarUtils.showErrorSnackBar(
            context, 'Please enter the other categories bed count.');
        return Future.value(-1);
      } else if (isSelectedFoodProvider == true && selectedMeals == null) {
        SnackBarUtils.showErrorSnackBar(
            context, 'Please select the Food Type.');
        return Future.value(-1);
      }
      // print("getting pauload for the opg moidule==>${generatePayload()}");
      return WebService.addPGrent(generatePayload());
    }
  }

  @override
  Widget build(BuildContext context) {
    // print("getting the value of ${selectedCategory}");
    selectedCategory = context.watch<CategoryProvider>().selectedCategory;
    foodProvider = context.watch<FoodSelection>().selectedMeals;
    selectedMeals = context.watch<FoodSelection>().selectedFoodProvider;
    isSelectedFoodProvider = context.watch<FoodSelection>().isFoodProvided;

    //  FoodSelection foodSelection = Provider.of<FoodSelection>(context, listen: false);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: isLoading
          ? CustomLoader()
          : SingleChildScrollView(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [Colors.white, Color(0XFFE9EEFF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                ),
                child: Column(
                  children: [
                    SaveLaterContainer(
                      onTapped: showRememberList,
                    ),
                    if (selectedCategory == "PG")
                      PGPropertyForm<TenantType>(
                        title: 'Room Types',
                        list: roomCategoryTypes,
                        controller: roomCategoryController,
                        nameController: nameController,
                        displayValue: (TenantType propertyAge) =>
                            propertyAge.name,
                        getId: (TenantType furnish) => furnish.id,
                        onValuesUpdated: (values) {
                          setState(() {
                            selectedRoomCategories.clear();
                            selectedRoomCategories.addAll(values);
                            isOtherSelected =
                                selectedRoomCategories.contains('Others');
                            for (int i = 0;
                                i < selectedRoomCategories.length;
                                i++) {
                              rentControllers.add(TextEditingController());
                              depositControllers.add(TextEditingController());
                              rentFocusNode.add(FocusNode());
                              depositeFocusNode.add(FocusNode());
                            }
                          });
                          print(
                              "geTTING ARRAU BVALUES==>${selectedRoomCategories.length}");
                        },
                      ),

                    if (isOtherSelected)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 5),
                        child: Row(
                          children: [
                            Text(
                              'No. of beds(Others)',
                              style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                            Text(
                              '*',
                              style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.red,
                              ),
                            )
                          ],
                        ),
                      ),
                    if (isOtherSelected)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: InputTextField(
                          // prefixtext: '₹',
                          hintText: 'No.of beds',
                          surfixText: "",
                          keyboardType: TextInputType.number,
                          controller: rentController,
                          prefix: true,
                          onlyNumbers: true,
                        ),
                      ),

                    Visibility(
                        visible: selectedCategory == "PG",
                        child: customTextField()),

                    Visibility(
                        visible: selectedCategory == "PG",
                        child: FoodProvidedForm(
                          // foodSelection: foodSelection,
                          foodProviderdata: foodProvidedTypes,
                          foodChoic: (bool value) {
                            setState(() {
                              isSelectedFoodProvider = value;
                            });
                          },
                        )),

                    if (selectedCategory != "PG")
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: Row(
                          children: [
                            Text('Monthly Rent(₹)',
                                style: AppTextStyles.inputForm),
                            Text(
                              '*',
                              style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.red,
                              ),
                            )
                          ],
                        ),
                      ),
                    if (selectedCategory != "PG")
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: InputTextField(
                          prefixtext: '₹',
                          hintText: '',
                          surfixText: "/Month",
                          keyboardType: TextInputType.number,
                          controller: rentController,
                          prefix: true,
                          onlyNumbers: true,
                        ),
                      ),
                    if (selectedCategory != "PG")
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Text('Security Deposit(₹)',
                                style: AppTextStyles.inputForm),
                            Text(
                              '*',
                              style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.red,
                              ),
                            )
                          ],
                        ),
                      ),
                    if (selectedCategory != "PG")
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: InputTextField(
                          prefixtext: '₹',
                          hintText: '',
                          keyboardType: TextInputType.number,
                          controller: depositController,
                          prefix: true,
                          onlyNumbers: true,
                          surfixText: "/-",
                        ),
                      ),

                    // PropertyForm(
                    //     title: 'BHK type', list: bhkList, controller: bhkController),
                    // PropertyForm(
                    //     title: 'Property age',
                    //     list: ageList,
                    //     controller: ageController),
                    if (selectedCategory != "PG")
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Text('Maintenance Charges(₹)',
                                style: AppTextStyles.inputForm),
                          ],
                        ),
                      ),
                    if (selectedCategory != "PG")
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                        ),
                        child: InputTextField(
                          prefixtext: '₹',
                          hintText: '',
                          keyboardType: TextInputType.number,
                          controller: maintenanceController,
                          prefix: true,
                          surfixText: "/Month",
                          onlyNumbers: true,
                        ),
                      ),
                    if (selectedCategory != "PG")
                      PropertyForm<Availability>(
                        title: 'Move-In Availability',
                        list: availablilityTypes,
                        controller: availablityController,
                        initialValue: availablilityTypes.length > 0 &&
                                availabilityIndex != -1
                            ? availablilityTypes[availabilityIndex]
                            : null,
                        displayValue: (Availability propertyage) {
                          print("property age====>${propertyage.name}");
                          return (propertyage.name);
                        },
                        getId: (Availability furnish) => furnish.id,
                      ),
                    if (selectedCategory != "PG" &&
                        selectedCategory != "Commercial")
                      PropertyForm<PropertyCategory>(
                        title: 'Community',
                        list: propertyCategory,
                        controller: TextEditingController(),
                        initialValue:
                            propertyCategory.length > 0 && communityIndex != -1
                                ? propertyCategory[communityIndex]
                                : null,
                        nameController: propertyCategoryController,
                        onvalueUpdate: (String value) {
                          print("values===>${value}");
                          setState(() {
                            categoryName = value;
                          });
                        },
                        displayValue: (PropertyCategory bhk) {
                          propertyCategoryController.text = bhk.name;

                          return bhk.name;
                        },
                        getId: (PropertyCategory furnish) => furnish.id,
                      ),
                    // PropertyForm(
                    //     title: 'Available  from',
                    //     list: availablityList,
                    //     controller: availablityController),
                    // Padding(
                    //   padding:
                    //       const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
                    //   child: Aminities(),
                    // ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child:
                            Text('Amenities', style: AppTextStyles.inputForm),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: buildCheckboxes(),
                    ),
                    SizedBox(
                      height: 75,
                    )
                    // SvgPicture.asset('assets/login_bg1.svg'),
                  ],
                ),
              ),
            ),
    );
  }

  Widget buildCheckboxes() {
    final filteredAmenities = amenitiesTypes.where((amenity) {
      return amenity.category == selectedCategory;
    }).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: filteredAmenities.map((amenity) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: Color(0xFFD3DBF9),
                width: 1.5,
              ),
              gradient: LinearGradient(
                colors: [
                  Colors.white,
                  Color(0xFFD3DBF9),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 10,
              children: [
                // Row(
                //   children: [

                //     SizedBox(
                //       width: 5,
                //     ),
                // Text(
                //   amenity.name,
                //   style: AppTextStyles.stepTitle
                // ),
                //   ],
                // ),
                Checkbox(
                  value: selectedAmenities[amenity.id] ?? false,
                  onChanged: (bool? value) {
                    toggleAmenity(amenity.id, value ?? false);
                  },

                  side: WidgetStateBorderSide.resolveWith(
                    (Set<WidgetState> states) {
                      if (states.contains(WidgetState.selected)) {
                        return BorderSide(color: AppColors.secondary_color);
                      }
                      return BorderSide(
                          width: 1.5, color: Colors.grey.withOpacity(0.8));
                    },
                  ),
                  activeColor:
                      Colors.white, // Change the box color when checked
                  checkColor: Color(0xFF444F74), // Change the check color
                  // hoverColor: Colors.green, // Change the color when hovering
                ),
                SvgPicture.network(
                  amenity.icon,
                  height: 25,
                  width: 22,
                ),
                Text(amenity.name, style: AppTextStyles.stepTitle),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget customTextField() {
    if (selectedRoomCategories.isEmpty) {
      return SizedBox
          .shrink(); // Return an empty widget if no categories are selected
    }
    return ListView.builder(
      itemCount: selectedRoomCategories.length,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        String category = selectedRoomCategories[index];
        if (counters.length < selectedRoomCategories.length) {
          counters.add(0); // Initialize counter for each category
        }
        String rentLabel;
        if (category == "Single") {
          rentLabel = "Rent";
        } else if (category == "Double" ||
            category == "Triple" ||
            category == "Others") {
          rentLabel = "Rent per bed";
        } else {
          rentLabel = "Rent"; // Default label in case of unexpected category
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Text(
              //   category, // Title for each category
              //   style: TextStyle(fontWeight: FontWeight.bold),
              // ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        category,
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        '*',
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.red,
                        ),
                      )
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.remove_circle_outline),
                        onPressed: () {
                          setState(() {
                            if (counters[index] > 0) {
                              counters[index]--; // Decrement the counter
                            }
                          });
                        },
                      ),
                      SizedBox(width: 5),
                      Container(
                        decoration: BoxDecoration(
                            color: AppColors.secondary_color,
                            borderRadius: BorderRadius.circular(8)),
                        padding:
                            EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        child: Center(
                          child: Text(
                            counters[index]
                                .toString(), // Display the counter value
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),
                      SizedBox(width: 5),
                      IconButton(
                        icon: Icon(Icons.add_circle_outline),
                        onPressed: () {
                          setState(() {
                            counters[index]++; // Increment the counter
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Row(
                  children: [
                    // Expected Rent TextField
                    Expanded(
                      child: KeyboardActions(
                        disableScroll: true,
                        config: KeyboardActionsUtils.getKeyboardActionsConfig(
                            rentFocusNode[index], TextInputType.number),
                        child: TextField(
                          controller: rentControllers[index],
                          textInputAction: TextInputAction.done,
                          focusNode: rentFocusNode[index],
                          decoration: InputDecoration(
                            labelText: '$rentLabel',
                            labelStyle: GoogleFonts.nunito(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w500),
                            filled: true,
                            prefixText: '₹',
                            suffixText: "/M",
                            fillColor: Color.fromRGBO(217, 217, 217, 0.2),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14.0),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    // Expected Deposit TextField
                    Expanded(
                      child: KeyboardActions(
                        disableScroll: true,
                        config: KeyboardActionsUtils.getKeyboardActionsConfig(
                            depositeFocusNode[index], TextInputType.number),
                        child: TextField(
                          focusNode: depositeFocusNode[index],
                          textInputAction: TextInputAction.done,
                          controller: depositControllers[index],
                          decoration: InputDecoration(
                            labelText: 'Deposit',
                            labelStyle: GoogleFonts.nunito(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w500),
                            filled: true,
                            prefixText: '₹',
                            suffixText: "/-",
                            fillColor: Color.fromRGBO(217, 217, 217, 0.2),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14.0),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> showRememberList() async {
    //showListOfTenantsBottomSheet([]);

    // setState(() {
    //   isLoading = true;
    // });
    await WebService.getRememberList().then((value) {
      List<RememberListDetail>? rememberListDetail = value.details;

      print("qqqqqqqqqqqq value ${value.toString()}");

      //if (rememberListDetail!.length > 0)
      showRememberListBottomSheet(rememberListDetail);

      //   Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //       builder: (context) => AddPropHome(
      //         draftStep: 1,
      //       ),
      //     ),
      //   );
    });
  }

  Availability? findObjectByIds(int id, List<Availability> list) {
    try {
      return list.firstWhere((availability) => availability.id == id,
          orElse: () => Availability(id: 0, name: ""));
    } catch (e) {
      print("Error finding object by ID: $e");
      return null; // Return null if not found
    }
  }

  T? findObjectById<T>(int id, List<T> list) {
    print('Searching for Object by ID: $id');
    return list.firstWhere((item) => (item as dynamic).id == id,
        orElse: () => null as T);
  }

  int findObjectIndexByName(String name, List<dynamic> list) {
    return list.indexWhere((item) => item.name == name);
  }

  int findObjectIndexById(int id, List<dynamic> list) {
    print('Searching for ID: $id in List: ${list.map((e) => e.id).toList()}');
    return list.indexWhere((item) => item.id == id);
  }

  T? findObjectByName<T>(String name, List<T> list) {
    return list.firstWhere((item) => (item as dynamic).name == name,
        orElse: () => null as T);
  }

//   T? findObjectByNames<T>(String name, List<T> list) {
//   try {
//     return list.firstWhere(
//       (item) => (item as dynamic).name == name,
//       orElse: () => null as T,
//     );
//   } catch (e) {
//     print('Error in findObjectByName: $e');
//     return null;
//   }
// }
  PropertyCategory? findObjectByNames<T>(String name, List<T> list) {
    try {
      return list.cast<PropertyCategory>().firstWhere(
            (item) => item.name == name,
            // ignore: cast_from_null_always_fails
            orElse: () => null as PropertyCategory,
          );
    } catch (e) {
      print('Error in findObjectByName: $e');
      return null;
    }
  }

  String removeCommas(String value) {
    return value.replaceAll(',', '');
  }

  Future<void> showRememberListBottomSheet(
      List<RememberListDetail> list) async {
    final result = await showModalBottomSheet(
      backgroundColor: Colors.transparent,
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    padding: EdgeInsets.only(top: 35),
                    height: MediaQuery.of(context).size.height * 0.5,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: Colors.white,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            height: 24,
                          ),
                          // Container(
                          //   height: 6,
                          //   width: 30,
                          //   decoration: BoxDecoration(
                          //     color: Colors.grey,
                          //     borderRadius: BorderRadius.circular(2),
                          //   ),
                          // ),
                          SizedBox(
                            height: 6,
                          ),
                          list.length == 0
                              ? Container()
                              : Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 8, horizontal: 10.0),
                                  child: Text(
                                    'Select from below property list',
                                    style: GoogleFonts.nunito(
                                        fontSize: 18,
                                        color: Colors.black.withOpacity(0.75),
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                          Expanded(
                            child: list.length == 0
                                ? buildEmptyPropertyState(
                                    context,
                                    "assets/logo/No_Property_Found_Image_1x.png",
                                    "No listing found",
                                    () {
                                      Navigator.of(context).pop();
                                    },
                                  )
                                : ListView(
                                    children: List.generate(
                                      list.length,
                                      (index) => GestureDetector(
                                        onTap: () {
                                          // Navigator.push(
                                          //   context,
                                          //   MaterialPageRoute(
                                          //     builder: (context) => TenantRatingsScreen(
                                          //       tenant_id: list[index].tenantId!,
                                          //       property_id: list[index].propertyId!,
                                          //     ),
                                          //   ),
                                          // );
                                          getRememberProperty(list[index].id);
                                        },
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 8),
                                          height: 98,
                                          decoration: BoxDecoration(
                                            color:
                                                Colors.grey.withOpacity(0.25),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          margin: EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 12),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Container(
                                                  height: double.infinity,
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceAround,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Container(
                                                        child: Text(
                                                          '${list[index].propertyName}',
                                                          //'aaaaaaaaaaaaaa',
                                                          style: GoogleFonts.nunito(
                                                              fontSize: 15,
                                                              color: Colors
                                                                  .black
                                                                  .withOpacity(
                                                                      0.85),
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700),
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        height: 4,
                                                      ),
                                                      Text(
                                                        '${list[index].location.address}, ${list[index].location.street}, ${list[index].location.area}\n${list[index].location.city}, ${list[index].location.state}, ${list[index].location.country}\n${list[index].location.pincode}',
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        maxLines: 3,
                                                        style:
                                                            GoogleFonts.nunito(
                                                                fontSize: 12,
                                                                color: Colors
                                                                    .black
                                                                    .withOpacity(
                                                                        0.85),
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500),
                                                      ),
                                                      //      CircleAvatar(
                                                      //   backgroundColor: Colors.grey[40],
                                                      //   // foregroundColor:Colors.white ,

                                                      //   radius: 50,
                                                      //   backgroundImage: _ profileImage.isNotEmpty
                                                      //           ? CachedNetworkImageProvider(profileImage)
                                                      //           : null,
                                                      //   child: (_image == null && profileImage.isEmpty)
                                                      //       ? Icon(Icons.person)
                                                      //       : null,
                                                      // ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 8,
                                              ),
                                              Container(
                                                height: double.infinity,
                                                child: Center(
                                                  child: Icon(
                                                    Icons.arrow_forward_ios,
                                                    color: Colors.black
                                                        .withOpacity(0.7),
                                                  ),
                                                ),
                                              ),
                                            ],
                                            // child: Center(
                                            //   child: Text(
                                            //     // 'Item index ${list[index].firstName}',
                                            //     'Item index',
                                            //     style: TextStyle(color: Colors.white, fontSize: 18),
                                            //   ),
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
                  // Positioned(
                  //   top: -40,
                  //   left: MediaQuery.sizeOf(context).width * 0.35,
                  //   child: CircleAvatar(
                  //     radius: 40,
                  //     backgroundColor: Colors.white,
                  //     child: InkWell(
                  //       onTap: () {
                  //         Navigator.pop(context);
                  //       },
                  //       child: CircleAvatar(
                  //         radius: 30,
                  //         backgroundColor:
                  //             Color.fromRGBO(0, 36, 165, 0.17),
                  //         child: Icon(
                  //           Icons.close,
                  //           color: Colors.black,
                  //         ),
                  //         foregroundColor: Colors.white,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  Positioned(
                    top: 0,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Material(
                        color: Colors.transparent,
                        child: Card(
                          shape: StadiumBorder(),
                          elevation: 10.0,
                          child: CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.white,
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor:
                                  AppColors.secondary_color.withOpacity(0.5),
                              child: Icon(
                                Icons.close,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    /*showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Stack(
          alignment: Alignment.bottomCenter,
          children: [
            
            // Container(
            //   padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            //   color: Colors.white,
            //   child: InkWell(
            //     onTap: () {
            //       // Navigator.push(
            //       //   context,
            //       //   MaterialPageRoute(
            //       //     builder: (context) => AddPropHome(
            //       //       draftStep: 1,
            //       //     ),
            //       //   ),
            //       // );
            //     },
            //     child: Container(
            //       padding: EdgeInsets.symmetric(
            //         horizontal: 16,
            //       ),
            //       height: 60,
            //       decoration: BoxDecoration(
            //         borderRadius: BorderRadius.circular(4),
            //         color: AppColors.secondary_color,
            //       ),
            //       child: Row(
            //         children: [
            //           Expanded(
            //             child: Container(
            //               child: Center(
            //                 child: Text(
            //                   'Proceed with new address',
            //                   //'aaaaaaaaaaaaaa',
            //                   style: GoogleFonts.nunito(
            //                     fontSize: 17,
            //                     color: Colors.white,
            //                     fontWeight: FontWeight.w700,
            //                   ),
            //                 ),
            //               ),
            //             ),
            //           ),
            //           SizedBox(
            //             width: 8,
            //           ),
            //           Container(
            //             height: double.infinity,
            //             child: Center(
            //               child: Icon(
            //                 Icons.arrow_forward_ios,
            //                 color: Colors.white,
            //               ),
            //             ),
            //           ),
            //         ],
            //       ),
            //     ),
            //   ),
            // ),
          ],
        );
      },
    );*/
  }

  Future<void> getResubmitProperty(int propId) async {
    setState(() {
      isLoading = true;
    });

    try {
      await Provider.of<PropertyProvider>(context, listen: false)
          .fetchPropertyDetails(widget.propertyId!);
      var value =
          Provider.of<PropertyProvider>(context, listen: false).property;
      // var value = await WebService.propertyDetail(widget.propertyId!) ;

      rentController.text = removeCommas(value!.expectedRent!);

      depositController.text = removeCommas(value.expectedDeposit!);

      maintenanceController.text = removeCommas(value.maintenance!);
      if (value.availability != null) {
        availabilityIndex =
            findObjectIndexById(value.availability!, availablilityTypes);

        // Availability? availability =
        //     findObjectByIds(value.availability!, availablilityTypes);
        //        print("getting availability ==>${availability!.name}");
        setState(() {
          availablityController.text = value.availability!.toString();
          // if (availability != null) {
          //   print("getting availability ==>${availability.name}");

          // }
        });
      }

      communityIndex =
          findObjectIndexByName(value.community ?? "", propertyCategory);

      // PropertyCategory? singlePropertyCategory =
      //     findObjectByNames(value!.community!, propertyCategory);

      setState(() {
        categoryName = value.community ?? "";
      });

      // if (singlePropertyCategory != null) {
      //   // availablityController.text = singlePropertyCategory.name;
      //   categoryName = value.community ?? "";
      // }

      setState(() {
        // Reset the selectedAmenities map
        selectedAmenities.clear();

        for (var entry in value.selectedamenities!) {
          // Update selectedAmenities map with amenity_id and is_active
          selectedAmenities[entry.amenityId!] = entry.isActive == 1;
        }

        isLoading = false;
      });
    } catch (e) {
      print("getting error in properfty rent==>${e}");
      setState(() {
        isLoading = false;
      });
      print(e);
    } finally {
      setState(() {
        isLoading = false;
      });
    }

//     await WebService.propertyDetail(widget.propertyId!).then((value) {

//       rentController.text = value.expectedRent;

//       depositController.text = value.expectedDeposit;

//       maintenanceController.text = value.maintenance;

//       if(value.availability != null){
//           availabilityIndex =
//           findObjectIndexById(value!.availability!, availablilityTypes);
//           print("gertting availability values==>${value.availability}");

//       Availability? availability =
//           findObjectById(value.availability!, availablilityTypes);
//           setState(() {
//               if (availability != null) {
//         // print("getting availability ==>${availability.name}");
//         availablityController.text = availability.name;
//       }
//           });
//       }

//       communityIndex =
//  findObjectIndexByName(value.community ?? "", propertyCategory);

//       PropertyCategory? singlePropertyCategory =
//           findObjectByName(value!.community!, propertyCategory);

//       if (singlePropertyCategory != null) {
//         // availablityController.text = singlePropertyCategory.name;
//         categoryName = singlePropertyCategory.name;
//       }

// setState(() {
//   // Reset the selectedAmenities map
//   selectedAmenities.clear();

//   for (var entry in value.selectedamenities!) {
//     // Update selectedAmenities map with amenity_id and is_active
//     selectedAmenities[entry.amenityId!] = entry.isActive == 1;
//   }

//   isLoading = false;
// });

//       // setState(() {
//       //   for (var entry in selectedAmenities.entries) {
//       //     bool newValueUpdated = false;
//       //     for (var entry1 in value.selectedamenities!) {
//       //       print("getting amenity==>${entry.key == entry1.amenityId}");
//       //       if (entry.key == entry1.amenityId) {
//       //         selectedAmenities[entry.key] =
//       //             entry1.isActive == 1 ? true : false;
//       //         newValueUpdated = true;
//       //         break;
//       //       }
//       //     }
//       //     if (!newValueUpdated) {
//       //       selectedAmenities[entry.key] = false;
//       //     }
//       //   }

//       //   // for (int i = 0; i < selectedAmenities.length; i++) {
//       //   //   for (int j = 0; j < rememberPropertyDetail!.amenities.length; j++)
//       //   //     if (i == rememberPropertyDetail!.amenities[j].amenityId) {
//       //   //       selectedAmenities[rememberPropertyDetail!.amenities[j].id] =
//       //   //           rememberPropertyDetail!.amenities[j].isActive == 1
//       //   //               ? true
//       //   //               : false;
//       //   //     }
//       //   // }
//       //    isLoading = false;
//       // });
//          for (var entry in selectedAmenities.entries) {
//         print('Key: ${entry.key}, Value: ${entry.value}');
//       }
//     }).catchError((e){
//       print("getting error in add rent==>${e.toString()}");
//       setState(() {
//          isLoading = false;
//       });
//     });
  }

  Future<void> getRememberProperty(propId) async {
    //showListOfTenantsBottomSheet([]);

    await WebService.getRememberProperty3(propId, 3).then((value) {
      RememberPropertyResponse3 rememberPropertyResponse = value;

      rememberPropertyDetail = rememberPropertyResponse.details;
      //saveStateOfAddProp("");
      print("qqqqqqqqqqqq value ${rememberPropertyDetail!.expectedRent}");

      rentController.text = removeCommas(rememberPropertyDetail!.expectedRent);

      //  rememberPropertyDetail!.expectedRent;

      depositController.text =
          removeCommas(rememberPropertyDetail!.expectedDeposit);

      maintenanceController.text =
          removeCommas(rememberPropertyDetail!.maintenance);

      //availablityController.text = rememberPropertyDetail!.availability;

      //propertyCategoryController.text = rememberPropertyDetail!.category;

      //categoryName = rememberPropertyDetail!.category;

      //nameController.text = rememberPropertyDetail!.propertyName;

      availabilityIndex = findObjectIndexById(
          rememberPropertyDetail!.availability, availablilityTypes);

      Availability? availability = findObjectById(
          rememberPropertyDetail!.availability, availablilityTypes);

      if (availability != null) {
        availablityController.text = availability.name;
      }

      communityIndex = findObjectIndexByName(
          rememberPropertyDetail!.community, propertyCategory);

      PropertyCategory? singlePropertyCategory =
          findObjectByName(rememberPropertyDetail!.community, propertyCategory);

      if (singlePropertyCategory != null) {
        availablityController.text = singlePropertyCategory.name;
        categoryName = singlePropertyCategory.name;
      }

      // for (int i = 0; i < selectedAmenities.length; i++) {
      //   print("&&&&&&&&&&&&&&&&&&&& $i ${selectedAmenities[i]}");
      // }
      for (var entry in selectedAmenities.entries) {
        print('Key: ${entry.key}, Value: ${entry.value}');
      }

      setState(() {
        for (var entry in selectedAmenities.entries) {
          bool newValueUpdated = false;
          for (var entry1 in rememberPropertyDetail!.amenities) {
            if (entry.key == entry1.amenityId) {
              selectedAmenities[entry.key] =
                  entry1.isActive == 1 ? true : false;
              newValueUpdated = true;
              break;
            }
          }
          if (!newValueUpdated) {
            selectedAmenities[entry.key] = false;
          }
        }

        // for (int i = 0; i < selectedAmenities.length; i++) {
        //   for (int j = 0; j < rememberPropertyDetail!.amenities.length; j++)
        //     if (i == rememberPropertyDetail!.amenities[j].amenityId) {
        //       selectedAmenities[rememberPropertyDetail!.amenities[j].id] =
        //           rememberPropertyDetail!.amenities[j].isActive == 1
        //               ? true
        //               : false;
        //     }
        // }
      });

      // for (int i = 0; i < selectedAmenities.length; i++) {
      //   print("&&&&&&&&&&&&&&&&&&&& $i ${selectedAmenities[i]}");
      // }
      for (var entry in selectedAmenities.entries) {
        print('Key: ${entry.key}, Value: ${entry.value}');
      }

      Navigator.pop(context);

      //_bindSavedValues();

      // if (rememberListModel.details.length > 0)
      //   showRememberListBottomSheet(
      //       rememberListModel.details);
      // else
      //   Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //       builder: (context) => AddPropHome(
      //         draftStep: 1,
      //       ),
      //     ),
      //   );
    });
  }
}

class FoodProvidedForm extends StatefulWidget {
  // final FoodSelection foodSelection;
  final List<TenantType> foodProviderdata;
  final Function(bool) foodChoic;

  FoodProvidedForm({required this.foodProviderdata, required this.foodChoic});

  @override
  _FoodProvidedFormState createState() => _FoodProvidedFormState();
}

class _FoodProvidedFormState extends State<FoodProvidedForm> {
  bool isFoodProvided = false;

  Map<String, bool> meals = {
    'Breakfast': false,
    'Lunch': false,
    'Dinner': false,
  };

  String? foodSelectionQ;

  @override
  Widget build(BuildContext context) {
    FoodSelection foodSelection =
        Provider.of<FoodSelection>(context, listen: false);
    //  print("getting keys===>${meals.keys}");
    // //  print("getting values==>${foodSelection.selectedFoodProvider}");
    //  print("getting values from dta==>${widget.foodProviderdata.first.name}");
    return Padding(
      padding: const EdgeInsets.only(
          left: 16.0, right: 10.0, top: 16.0, bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Meals Provided',
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              Transform.scale(
                scale: 0.6,
                child: Switch(
                  value: isFoodProvided,
                  activeColor: AppColors.secondary_color,
                  onChanged: (value) {
                    setState(() {
                      isFoodProvided = value;

                      widget.foodChoic(value);
                      foodSelection.setisFoodProvided(value);
                    });
                  },
                ),
              ),
            ],
          ),
          if (isFoodProvided)
            Container(
              // color: Colors.amber,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    // Checkboxes list
                    ...meals.keys.map(
                      (meal) => SizedBox(
                        height: 30,
                        child: CheckboxListTile(
                          checkColor: Colors.white,
                          contentPadding: EdgeInsets.zero,
                          activeColor: AppColors.secondary_color,
                          side: WidgetStateBorderSide.resolveWith(
                            (Set<WidgetState> states) {
                              if (states.contains(WidgetState.selected)) {
                                return BorderSide(
                                    color: AppColors.secondary_color);
                              }
                              return BorderSide(
                                width: 1.5,
                                color: Colors.grey.withOpacity(0.8),
                              );
                            },
                          ),
                          title: Text(
                            meal,
                            style: GoogleFonts.nunito(fontSize: 16.0),
                          ),
                          value: meals[meal],
                          onChanged: (bool? value) {
                            setState(() {
                              meals[meal] = value!;
                              if (value) {
                                foodSelection.addMeal(meal);
                              } else {
                                foodSelection.removeMeal(meal);
                              }
                            });
                          },
                        ),
                      ),
                    ),

                    // Dropdown row
                    Padding(
                      padding: const EdgeInsets.only(top: 15),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Food Offered:',
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          //const SizedBox(width: 100),
                          SizedBox(
                            width: 99,
                            height: 40,
                            child: Align(
                                alignment: Alignment.topRight,
                                child: DropdownButtonFormField<String>(
                                  isDense: true,
                                  value: foodSelection.selectedFoodProvider,
                                  decoration: InputDecoration(
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  dropdownColor: Colors.white,
                                  items:
                                      widget.foodProviderdata.map((foodType) {
                                    return DropdownMenuItem<String>(
                                      value: foodType.name,
                                      child: SizedBox(
                                        height:
                                            24, // 👈 Reduce to 24 or 28 if you want tighter spacing
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            foodType.name,
                                            style: GoogleFonts.nunito(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      foodSelectionQ = value!;
                                      foodSelection.setFoodProvider(value);
                                    });
                                  },
                                )),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
