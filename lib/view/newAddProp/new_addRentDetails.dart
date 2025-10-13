import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:provider/provider.dart' as provider;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/modal/RememberPropertyModel3.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/keyboardActionUtils.dart';
import 'package:who_we/utils/new_textfield.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/view/multi_select_dropdown.dart';
import 'package:who_we/view/newAddProp/addPropHome.dart';
import 'package:who_we/view/newAddProp/meals_provided_widget.dart';
import 'package:who_we/view/newAddProp/util_addProperty_form.dart';
import 'package:who_we/viewmodal/property_view_modal.dart';
import 'package:who_we/widgets/customLoader.dart';
import '../../modal/remeberListModel.dart';
import 'food_selection_state.dart';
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

class NewAddRentDetails extends ConsumerStatefulWidget {
  final bool? isresubmit;
  final int? propertyId;
  final String? propertycategory;

  const NewAddRentDetails(
      {super.key, this.isresubmit, this.propertyId, this.propertycategory});

  @override
  ConsumerState<NewAddRentDetails> createState() => NewAddRentDetailsState();
}

class NewAddRentDetailsState extends ConsumerState<NewAddRentDetails> {
  final TextEditingController roomCategoryController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  List<String> selectedRoomCategories = [];
  bool isOtherSelected = false;
  List<TextEditingController> rentControllers = [];
  List<TextEditingController> depositControllers = [];
  List<FocusNode> rentFocusNode = [];
  List<FocusNode> depositeFocusNode = [];
  List<int> counters = [];

  //pg modulue
  String? selectedCategory;
  bool guestAllowed = false;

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

  List<String> bathroomTypes = ['Attached', 'Common'];

  List<String> bills = ['Electricity', 'Water'];

  List<String> selectedBathroomTypes = [];
  List<String> selectedBills = [];

  RememberPropertyDetail3? rememberPropertyDetail;

  Map<String, dynamic> generatePayload() {
    List<String> roomCategory = selectedRoomCategories;
    List<String> pgExpectedDeposit = [];
    List<String> pgRent = [];
    List<int> counter = [];
    for (int i = 0; i < roomCategory.length; i++) {
      pgExpectedDeposit.add(
          '${depositControllers[i].text}-${roomCategory[i]}-${counters[i]}'); //-${roomCategory[i]
      pgRent.add('${rentControllers[i].text}-${roomCategory[i]}');
      counter.add(counters[i]);
    }

    final foodProvider = ref.watch(foodSelectionProvider);
    print('kiiiiiiii');
    print({
      "food_provided": foodProvider.selectedMeals,
      "food_category": foodProvider.foodType,
      "food_provideds":
          foodProvider.isFoodProvided && foodProvider.selectedMeals.isNotEmpty
              ? foodProvider.selectedMeals
              : [],
      "food_categorys":
          foodProvider.isFoodProvided ? foodProvider.foodType : null,
      "property_id": propertyId,
      "pg_beds": counter,
      "room_category": roomCategory,
      "pg_expected_deposit": pgExpectedDeposit,
      "pg_rent": pgRent,
      "amenities": constructAmenitiesSection(),
      'bathroom': selectedBathroomTypes.join(','),
      'bills': selectedBills.join(','),
      'guestAllowed': guestAllowed ? 1 : 0,
    });
    return {
      //propertyId
      "property_id": propertyId,
      "pg_beds": counter,
      "room_category": roomCategory,
      "pg_expected_deposit": pgExpectedDeposit,
      "pg_rent": pgRent,
      "amenities": constructAmenitiesSection(),
      "food_provided":
          foodProvider.isFoodProvided && foodProvider.selectedMeals.isNotEmpty
              ? foodProvider.selectedMeals
              : [],
      "food_category":
          foodProvider.isFoodProvided ? foodProvider.foodType : null,
      'bathroom': selectedBathroomTypes.join(','),
      'bills': selectedBills.join(','),
      'guestAllowed': guestAllowed ? 1 : 0,
    };
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getSource();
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
      if (widget.isresubmit!) {
        await getResubmitProperty(widget.propertyId!);
      } else {
        await Future.delayed(Duration.zero);
        ref.read(foodSelectionProvider.notifier).reset();
      }
      ;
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

  Future<int> addPropertRent() {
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
          SnackBarUtils.showErrorSnackBar(context, 'Please enter the PG rent.');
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

    final foodNotifier = ref.watch(foodSelectionProvider);

    if (foodNotifier.isFoodProvided && (foodNotifier.selectedMeals.isEmpty)) {
      SnackBarUtils.showErrorSnackBar(context, 'Please select the meals.');
      return Future.value(-1);
    } else if (isOtherSelected && rentController.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(
          context, 'Please enter the other categories bed count.');
      return Future.value(-1);
    }
    return WebService.addPGrent(generatePayload());
  }

  @override
  Widget build(BuildContext context) {
    selectedCategory = context.watch<CategoryProvider>().selectedCategory;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: isLoading
          ? const CustomLoader()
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
                    const SizedBox(
                      height: 15,
                    ),
                    if (selectedCategory == "PG")
                      MultiSelectDropdown<TenantType>(
                        title: "Room Types",
                        values: roomCategoryTypes,
                        padding: 15,
                        initialSelected: roomCategoryTypes
                            .where((type) =>
                                selectedRoomCategories.contains(type.name))
                            .toList(),
                        onChanged: (values) {
                          setState(() {
                            selectedRoomCategories.clear();
                            selectedRoomCategories
                                .addAll(values.map((e) => e.name).toList());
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
                        },
                        itemLabel: (value) => value.name,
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
                        child: MealsProvidedWidget(
                          foodProviderdata: foodProvidedTypes,
                        )),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child:
                            Text('Amenities', style: AppTextStyles.inputForm),
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: buildCheckboxes(),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text('Bathroom Types',
                            style: AppTextStyles.inputForm),
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: buildBathroomTypes(),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text('Bills', style: AppTextStyles.inputForm),
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: buildBills(),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Guest Allowed', style: AppTextStyles.inputForm),
                          Transform.scale(
                            scale: 0.8,
                            child: Switch(
                              value: guestAllowed,
                              activeColor: AppColors.app_primary_color,
                              inactiveTrackColor: Colors.grey[300],
                              onChanged: (value) {
                                setState(() {
                                  guestAllowed = value;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 50,
                    )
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
                color: const Color(0xFFD3DBF9),
                width: 1.5,
              ),
              gradient: LinearGradient(
                colors: [
                  Colors.white,
                  AppColors.app_primary_color.withOpacity(0.5),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Row(
              spacing: 10,
              children: [
                Checkbox(
                  value: selectedAmenities[amenity.id] ?? false,
                  onChanged: (bool? value) {
                    toggleAmenity(amenity.id, value ?? false);
                  },

                  side: WidgetStateBorderSide.resolveWith(
                    (Set<WidgetState> states) {
                      if (states.contains(WidgetState.selected)) {
                        return const BorderSide(
                            color: AppColors.secondary_color);
                      }
                      return BorderSide(
                          width: 1.5, color: Colors.grey.withOpacity(0.8));
                    },
                  ),
                  activeColor: Colors.white,
                  // Change the box color when checked
                  checkColor:
                      AppColors.app_primary_color, // Change the check color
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

  Widget buildBathroomTypes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: bathroomTypes.map((bathroom) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: const Color(0xFFD3DBF9),
                width: 1.5,
              ),
              gradient: LinearGradient(
                colors: [
                  Colors.white,
                  AppColors.app_primary_color.withOpacity(0.5),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Row(
              spacing: 10,
              children: [
                Checkbox(
                  value: selectedBathroomTypes.contains(bathroom),
                  onChanged: (bool? value) {
                    if (value == true) {
                      setState(() {
                        selectedBathroomTypes.add(bathroom);
                      });
                    } else {
                      setState(() {
                        selectedBathroomTypes.remove(bathroom);
                      });
                    }
                  },
                  side: WidgetStateBorderSide.resolveWith(
                    (Set<WidgetState> states) {
                      if (states.contains(WidgetState.selected)) {
                        return const BorderSide(
                            color: AppColors.secondary_color);
                      }
                      return BorderSide(
                          width: 1.5, color: Colors.grey.withOpacity(0.8));
                    },
                  ),
                  activeColor: Colors.white,
                  checkColor: AppColors.app_primary_color,
                ),
                Icon(
                  bathroom == 'Attached'
                      ? Icons.bathtub_outlined
                      : Icons.bathroom,
                  color: AppColors.app_primary_color,
                ),
                Text(bathroom, style: AppTextStyles.stepTitle),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget buildBills() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: bills.map((bill) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: const Color(0xFFD3DBF9),
                width: 1.5,
              ),
              gradient: LinearGradient(
                colors: [
                  Colors.white,
                  AppColors.app_primary_color.withOpacity(0.5),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Row(
              spacing: 10,
              children: [
                Checkbox(
                  value: selectedBills.contains(bill),
                  onChanged: (bool? value) {
                    if (value == true) {
                      setState(() {
                        selectedBills.add(bill);
                      });
                    } else {
                      setState(() {
                        selectedBills.remove(bill);
                      });
                    }
                  },
                  side: WidgetStateBorderSide.resolveWith(
                    (Set<WidgetState> states) {
                      if (states.contains(WidgetState.selected)) {
                        return const BorderSide(
                            color: AppColors.secondary_color);
                      }
                      return BorderSide(
                          width: 1.5, color: Colors.grey.withOpacity(0.8));
                    },
                  ),
                  activeColor: Colors.white,
                  checkColor: AppColors.app_primary_color,
                ),
                Icon(
                  bill == 'Electricity'
                      ? Icons.electric_bolt_outlined
                      : Icons.water_drop_rounded,
                  color: AppColors.app_primary_color,
                ),
                Text(bill, style: AppTextStyles.stepTitle),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget customTextField() {
    if (selectedRoomCategories.isEmpty) {
      return const SizedBox
          .shrink(); // Return an empty widget if no categories are selected
    }
    return ListView.builder(
      itemCount: selectedRoomCategories.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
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
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () {
                          setState(() {
                            if (counters[index] > 0) {
                              counters[index]--; // Decrement the counter
                            }
                          });
                        },
                      ),
                      const SizedBox(width: 5),
                      Container(
                        decoration: BoxDecoration(
                            color: AppColors.app_primary_color,
                            borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        child: Center(
                          child: Text(
                            counters[index]
                                .toString(), // Display the counter value
                            style: const TextStyle(
                                fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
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
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6)
                          ],
                          decoration: InputDecoration(
                            labelText: '$rentLabel',
                            labelStyle: GoogleFonts.nunito(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w500),
                            filled: true,
                            prefixText: '₹',
                            suffixText: "/M",
                            fillColor: const Color.fromRGBO(217, 217, 217, 0.2),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14.0),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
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
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6)
                          ],
                          decoration: InputDecoration(
                            labelText: 'Deposit',
                            labelStyle: GoogleFonts.nunito(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w500),
                            filled: true,
                            prefixText: '₹',
                            suffixText: "/-",
                            fillColor: const Color.fromRGBO(217, 217, 217, 0.2),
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
    await WebService.getRememberList().then((value) {
      List<RememberListDetail>? rememberListDetail = value.details;

      print("qqqqqqqqqqqq value ${value.toString()}");

      //if (rememberListDetail!.length > 0)
      showRememberListBottomSheet(rememberListDetail);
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

    return list.indexWhere((item) => item.id == id);
  }

  T? findObjectByName<T>(String name, List<T> list) {
    return list.firstWhere((item) => (item as dynamic).name == name,
        orElse: () => null as T);
  }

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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    padding: const EdgeInsets.only(top: 35),
                    height: MediaQuery.of(context).size.height * 0.5,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: Colors.white,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(
                            height: 24,
                          ),
                          const SizedBox(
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
                                          getRememberProperty(list[index].id);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 8),
                                          height: 98,
                                          decoration: BoxDecoration(
                                            color:
                                                Colors.grey.withOpacity(0.25),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          margin: const EdgeInsets.symmetric(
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
                                                      const SizedBox(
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
                                              const SizedBox(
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
                          shape: const StadiumBorder(),
                          elevation: 10.0,
                          child: CircleAvatar(
                            radius: 30,
                            backgroundColor: Colors.white,
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor:
                                  AppColors.secondary_color.withOpacity(0.5),
                              child: const Icon(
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
  }

  Future<void> getResubmitProperty(int propId) async {
    setState(() {
      isLoading = true;
    });

    try {
      // Future.microtask(() async {
      await provider.Provider.of<PropertyProvider>(context, listen: false)
          .fetchPropertyDetails(widget.propertyId!);
      var value = provider.Provider.of<PropertyProvider>(context, listen: false)
          .property;

      if (value == null) {
        return;
      }
      selectedRoomCategories = [...?value.roomCategory];

      roomCategoryController.text = selectedRoomCategories.join(", ");
      print('Juiiii');
      print(value.foodProvided);
      print(value.foodCategory);
      if (value.foodProvided != null && value.foodProvided!.isNotEmpty) {
        await Future.delayed(Duration.zero);
        ref.read(foodSelectionProvider.notifier).initState(
            isFoodProvided: true,
            foodType: (value.foodCategory != null &&
                    value.foodCategory!.contains('Veg') &&
                    value.foodCategory!.contains('Non-Veg'))
                ? 'Both'
                : value.foodCategory,
            selectedMeals: value.foodProvided ?? []);
      } else {
        await Future.delayed(Duration.zero);
        ref.read(foodSelectionProvider.notifier).reset();
      }

      selectedBathroomTypes = value.bathroomTypes;
      selectedBills = value.bills;
      guestAllowed = value.guestAllowed == 1 ? true : false;

      for (int i = 0; i < selectedRoomCategories.length; i++) {
        String depositData =
            (value.pgDeposit != null && value.pgDeposit!.length > i)
                ? value.pgDeposit![i]
                : "0-${selectedRoomCategories[i]}"; // fallback value

        String rentData = (value.pgRent != null && value.pgRent!.length > i)
            ? value.pgRent![i]
            : "0-${selectedRoomCategories[i]}"; // fallback value

        String rentAmount = rentData.split('-').first;
        String deposit = depositData.split('-').first;
        final romCount = depositData.split('-').last;

        // Ensure counters is long enough
        if (counters.length <= i) {
          counters.add(int.parse(romCount));
        } else {
          counters[i] = int.parse(romCount);
        }

        rentControllers.add(TextEditingController(text: rentAmount));
        depositControllers.add(TextEditingController(text: deposit));

        rentFocusNode.add(FocusNode());
        depositeFocusNode.add(FocusNode());
      }

      if (value.availability != null) {
        availabilityIndex =
            findObjectIndexById(value.availability!, availablilityTypes);
        availablityController.text = value.availability!.toString();
      }

      communityIndex =
          findObjectIndexByName(value.community ?? "", propertyCategory);
      categoryName = value.community ?? "";

      selectedAmenities.clear();
      for (var entry in value.selectedamenities!) {
        selectedAmenities[entry.amenityId!] = entry.isActive == 1;
      }
      // });
    } catch (e) {
      print("Error loading property: $e");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> getRememberProperty(propId) async {
    await WebService.getRememberProperty3(propId, 3).then((value) {
      RememberPropertyResponse3 rememberPropertyResponse = value;

      rememberPropertyDetail = rememberPropertyResponse.details;
      rentController.text = removeCommas(rememberPropertyDetail!.expectedRent);

      depositController.text =
          removeCommas(rememberPropertyDetail!.expectedDeposit);

      maintenanceController.text =
          removeCommas(rememberPropertyDetail!.maintenance);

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
      });

      // for (int i = 0; i < selectedAmenities.length; i++) {
      //   print("&&&&&&&&&&&&&&&&&&&& $i ${selectedAmenities[i]}");
      // }
      for (var entry in selectedAmenities.entries) {
        print('Key: ${entry.key}, Value: ${entry.value}');
      }

      Navigator.pop(context);
    });
  }
}
