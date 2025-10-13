import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/modal/propertyDetailModal.dart' as property;
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';

import 'package:who_we/utils/fileUploadBottomModal.dart';
import 'package:who_we/utils/new_textfield.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newAddProp/util_addProperty_form.dart';
import 'package:who_we/viewmodal/property_view_modal.dart';
import 'package:who_we/widgets/customLoader.dart';
import '../../constants/colorconstants.dart';
import '../../modal/RememberPropertyModel1.dart';
import '../../modal/remeberListModel.dart';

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

class NewAddPropDetails extends StatefulWidget {
  final int? propertCategory;
  final bool? isresubmit;
  final int? propertyId;
  final Function(String)? onCategorySelected;

  const NewAddPropDetails(
      {super.key,
      required this.propertCategory,
      this.isresubmit,
      this.propertyId,
      this.onCategorySelected});

  @override
  State<NewAddPropDetails> createState() => NewAddPropDetailsState();
}

class NewAddPropDetailsState extends State<NewAddPropDetails> {
  List<String> category = ["Home", "Commercial"];
  List<String> gatedCategory = ["Gated", "Non-gated"];
  int? returnValue = 0;
  String? selectedSize;

  List<PropertyCategory> propertyCategoryName = [
    PropertyCategory(id: 1, name: "PG"),
  ];

  List<Map<String, dynamic>> propertyFacingName = [
    {
      "id": 1,
      "name": "East",
    },
    {
      "id": 2,
      "name": "West",
    },
    {
      "id": 3,
      "name": "North",
    },
    {
      "id": 4,
      "name": "South",
    },
  ];

  double result = 0;
  int? propCurrentIndex;
  int? compropCurrentIndex;
  int propCategoryIndex = 0;
  int propTypeIndex = -1;
  int propAgeIndex = -1;
  int bhkIndex = -1;
  int propFacingIndex = -1;
  int furnishIndex = -1;
  int commercialPropTypeIndex = -1;
  int tenantTypeIndex = -1;

  //pg module
  int preferedGender = -1;
  List<Commercial> propertyTypes = [];
  List<Commercial> commercialpropertyTypes = [];

  List<BHK> bhkTypes = [];
  List<PropertyAge> propertyAge = [];
  PropertyAge? selectedAge;
  TenantType? selectedTenantType;
  PropertyCategory? selectedPropertyCategory;

  int? faceCurrentIndex;
  int? ageCurrentIndex;
  List<Furnishing> furnishingTypes = [];
  List<TenantType> tenantTypes = [];
  List<PropertyCategory> propertyCategory = [];
  List<PropertyCategory> gatedListCategory = [];
  List<PropertyCategory> propertyFacing = [];

  //pg module
  List<TenantType> prefferedgenderTypes = [];
  List<TenantType> roomCategoryTypes = [];
  List<TenantType> foodProvidedTypes = [];

  int? propertyType;
  int? commercialPropertyType;
  String? categoryName = "PG";

  int? userId;

  int? furnishCurrentIndex;
  int? tenantType;
  File? _pickedFile;
  String selectedUnit = 'Sq.ft';
  final List<String> units = ['Sq.ft'];

  RememberPropertyDetail1? rememberPropertyDetail;
  bool isLoading = false;

  late PropertyProvider propertyProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getSource();
      print('Jiila');
      propCategoryIndex = 0;
      propertyCategoryController.text = "PG";
      categoryName = "PG";
      if (widget.isresubmit != null && widget.isresubmit!)
        getResubmitProperty(widget.propertyId);
    });
  }

  void getSource() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? jsonString = await prefs.getString('propertyTypes');
    String? jsonCommercialPropertyType =
        await prefs.getString('commercialpropertyTypes');
    String? jsonBhk = await prefs.getString('bhk');
    String? jsonPropertAge = await prefs.getString('propertyAge');
    String? jsonFurnishing = await prefs.getString('furnishing');
    String? jsonTenant = await prefs.getString('tenantType');
    String? user_details = await prefs.getString('user_details');

    String? prefferedgenderType = await prefs.getString('prefferedgender');

    if (jsonString != null &&
        jsonBhk != null &&
        jsonPropertAge != null &&
        jsonFurnishing != null &&
        jsonTenant != null &&
        user_details != null &&
        prefferedgenderType != null &&
        jsonCommercialPropertyType != null) {
      List<dynamic> propertyTypeMaps = jsonDecode(jsonString);
      List<dynamic> commercialpropertyTypeMaps =
          jsonDecode(jsonCommercialPropertyType);

      UserData userDetails = UserData.fromJson(jsonDecode(user_details));

      List<dynamic> bhkTypeMaps = jsonDecode(jsonBhk);
      List<dynamic> propertyAgeMaps = jsonDecode(jsonPropertAge);
      List<dynamic> furnishingMaps = jsonDecode(jsonFurnishing);
      List<dynamic> tenantMaps = jsonDecode(jsonTenant);

      List<dynamic> genderMaps = jsonDecode(prefferedgenderType);

      setState(() {
        propertyCategory = propertyCategoryName;
        propertyFacing = propertyFacingName
            .map((json) => PropertyCategory.fromJson(json))
            .toList();

        propertyTypes =
            propertyTypeMaps.map((map) => Commercial.fromJson(map)).toList();
        commercialpropertyTypes = commercialpropertyTypeMaps
            .map((map) => Commercial.fromJson(map))
            .toList();
        bhkTypes = bhkTypeMaps.map((map) => BHK.fromJson(map)).toList();

        furnishingTypes =
            furnishingMaps.map((map) => Furnishing.fromJson(map)).toList();
        propertyAge =
            propertyAgeMaps.map((map) => PropertyAge.fromJson(map)).toList();

        tenantTypes =
            tenantMaps.map((map) => TenantType.fromJson(map)).toList();
        userId = userDetails.userDetails.id;

        prefferedgenderTypes =
            genderMaps.map((map) => TenantType.fromJson(map)).toList();
      });
    } else {
      print('No property types found in SharedPreferences');
    }
  }

  @override
  void dispose() {
    //_textController.dispose();
    super.dispose();
  }

  double calculateResult(double value, String selectedUnit) {
    print('values getted ===>$value=====$selectedSize');
    switch (selectedUnit) {
      case 'sqft':
        return value;
      case 'cent':
        return value; // * 0.00107639;
      case 'acre':
        return value; // * 2.29568e-5;
      case 'ground':
        return value; // * 3.025e-5;
      default:
        return 0;
    }
  }

  TextEditingController ageController =
      TextEditingController(); // for pg module also
  TextEditingController typeController = TextEditingController();
  TextEditingController nameController =
      TextEditingController(); //for pg module also
  TextEditingController shortNameController =
      TextEditingController(); //for pg module also
  TextEditingController sizeController = TextEditingController();
  TextEditingController bhkController = TextEditingController();
  TextEditingController facingController = TextEditingController();
  TextEditingController furnishController = TextEditingController();
  TextEditingController tenantTypeController = TextEditingController();
  TextEditingController propertyTypeController = TextEditingController();
  TextEditingController commercialTypeController = TextEditingController();
  TextEditingController propertyCategoryController =
      TextEditingController(text: 'PG'); //for pg module also
  TextEditingController propertyFacingController = TextEditingController();
  TextEditingController propertyDisscriptionController =
      TextEditingController(); //for pg module also
  TextEditingController idProofController =
      TextEditingController(); //for pg module also

  //pg module
  TextEditingController preferredGenderController = TextEditingController();
  TextEditingController communityController = TextEditingController();
  TextEditingController otherNameController = TextEditingController();
  TextEditingController otherNameControllers = TextEditingController();

  String? communityName = "";
  int communityIndex = -1;

  Future<int> validate() async {
    if (nameController.text.trim().isEmpty) {
      SnackBarUtils.showErrorSnackBar(
          context, 'Please enter the property name.');
      return Future.value(-1);
    } else if (shortNameController.text.trim().isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, 'Please enter the short name.');
      return Future.value(-1);
    } else if (ageController.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(
          context, 'Please select the property age.');
      return Future.value(-1);
    } else if (categoryName == "PG" && preferredGenderController.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(
          context, 'Please select the preferred gender.');
      return Future.value(-1);
    } else if (_pickedFile == null) {
      SnackBarUtils.showErrorSnackBar(context, 'Please select the id type.');
    } else {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var propertyId = await prefs.getInt('property_id') == null
          ? ""
          : "${await prefs.getInt('property_id')}";
      widget.onCategorySelected!(categoryName!);

      print("\n\n\nrrrrrrr ${propertyId}");

      if (categoryName == "PG") {
        final payload = PgPropertyPayload(
            category: categoryName!,
            userId: userId!,
            subscriptionPlanId: 3,
            propertyName: nameController.text,
            shortName: shortNameController.text,
            genderType: selectedTenantType?.id ?? 1,
            age: selectedAge?.id ?? 1,
            community: '',
            description: propertyDisscriptionController.text,
            idProof: _pickedFile!,
            property_id: widget.propertyId != null
                ? widget.propertyId.toString()
                : propertyId);
        return await WebService.addProperty(
          propertyPayload: payload,
          context: context,
        );
      }
    }
    // SnackBarUtils.showErrorSnackBar(context, 'Invalid category.');
    return Future.value(-1);
  }

  List<String> ageList = ['0-5 years', '6-10 years', '10+ years'];

  // List<String> bhkList = ['1BHK', '2BHK', '3BHK'];
  List<String> facingList = ['East', 'West', 'North', 'South'];
  List<String> furnishingList = ['Furnished', 'Semi-furnished', 'Unfurnished'];
  List<String> tenantTypeList = ['Family', 'Bachelor', 'Spinster'];
  List<String> typeList = [
    'Apartment',
    'Independant/Villa',
    'Gated Community Villa'
  ];

  void _fileUploadBottomModal(BuildContext context) {
    showModalBottomSheet(
        // useRootNavigator: true,
        barrierColor: Colors.black.withOpacity(0.8),
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(0.0),
          ), // Set border radius
        ),
        builder: (BuildContext context) {
          return FileUpload(
            onFilePicked: (file) {
              setState(() {
                _pickedFile = file;
                idProofController.text = file!.path.split('/').last;
              });
            },
            title:
                'Upload your property document for verification', //'Upload the ID proof you have selected \nduring registration process'
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    print("Building ParentWidget");
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: isLoading
          ? const CustomLoader()
          : Consumer<PropertyProvider>(
              builder: (BuildContext context, propertyProvider, Widget? child) {
                return Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        colors: [Colors.white, Color(0XFFE9EEFF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
                  ),
                  child: SafeArea(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          children: [
                            const SizedBox(
                              height: 10,
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  Text('Property Name',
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
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16.0),
                              child: InputTextField(
                                hintText: 'Property name',
                                keyboardType: TextInputType.name,
                                controller: nameController,
                                doNotAllowSpecialChars: true,
                                prefix: false,
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  Text('Short Name',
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
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16.0),
                              child: InputTextField(
                                hintText: 'Short name',
                                keyboardType: TextInputType.name,
                                controller: shortNameController,
                                prefix: false,
                                doNotAllowSpecialChars: true,
                              ),
                            ),
                            CustomDropdownField<PropertyAge>(
                              title: 'Property Age',
                              isMandatory: true,
                              padding: 16,
                              isFilled: true,
                              width: 33,
                              fontSize: 16,
                              isTextField: true,
                              selectedValue: selectedAge,
                              controller: ageController,
                              onChanged: (value) {
                                setState(() {
                                  selectedAge = value;
                                });
                              },
                              itemLabel: (value) => value.name,
                              items: propertyAge,
                            ),
                            CustomDropdownField<TenantType>(
                              title: 'PG For',
                              isMandatory: true,
                              padding: 16,
                              fontSize: 16,
                              width: 33,
                              isFilled: true,
                              isTextField: true,
                              selectedValue: selectedTenantType,
                              controller: preferredGenderController,
                              onChanged: (value) {
                                setState(() {
                                  selectedTenantType = value;
                                });
                              },
                              itemLabel: (value) => value.name,
                              items: prefferedgenderTypes,
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Row(
                                children: [
                                  Text('Property Ownership Document',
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
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16.0),
                              child: InputTextField(
                                onTap: () => _fileUploadBottomModal(context),
                                readOnly: true,
                                hintText: 'Tap here for attach id type',
                                keyboardType: TextInputType.text,
                                controller: idProofController,
                                prefix: false,
                                placeholder: "Click to upload",
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  children: [
                                    Text(
                                      'Other Information (If any)',
                                      style: AppTextStyles.inputForm,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(5.0),
                                      child: InkWell(
                                        onTap: () {
                                          showModalBottomSheet(
                                            context: context,
                                            shape: const RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.vertical(
                                                      top: Radius.circular(20)),
                                            ),
                                            backgroundColor: Colors.white,
                                            builder: (BuildContext context) {
                                              return Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Container(
                                                  color: Colors.white,
                                                  child: Stack(
                                                    alignment: Alignment.center,
                                                    children: [
                                                      Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          const SizedBox(
                                                            height: 5.59,
                                                          ),
                                                          Container(
                                                            width: 54,
                                                            height: 10,
                                                            decoration: BoxDecoration(
                                                                color: AppColors
                                                                    .textfield_color,
                                                                border:
                                                                    const Border(),
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            25)),
                                                          ),
                                                          const SizedBox(
                                                            height: 20,
                                                          ),
                                                          Text('Please note',
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: GoogleFonts.nunito(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize:
                                                                      20.px,
                                                                  color: Colors
                                                                      .black)),
                                                          const SizedBox(
                                                            height: 8,
                                                          ),
                                                          Text(
                                                              'Any information you enter here will be shown publicly under then Owner Notes section of your listing. Add only relevant property information.',
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: GoogleFonts.nunito(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  fontSize:
                                                                      12.px,
                                                                  color: Colors
                                                                      .black)),
                                                          const SizedBox(
                                                            height: 15,
                                                          ),
                                                          InkWell(
                                                            onTap: () {
                                                              Navigator.pop(
                                                                  context);
                                                            },
                                                            child: Container(
                                                              width: 110,
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          20,
                                                                      vertical:
                                                                          8),
                                                              decoration: BoxDecoration(
                                                                  color: AppColors
                                                                      .secondary_color,
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              12.0)),
                                                              child: Center(
                                                                child: Text(
                                                                  'Got it',
                                                                  style: GoogleFonts.nunito(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                      fontSize:
                                                                          20.px,
                                                                      color: Colors
                                                                          .white),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 20,
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                          );
                                        },
                                        child: const Icon(
                                          Icons.info_outline,
                                          size: 18,
                                          color: AppColors.secondary_color,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16.0),
                              child: InputTextField(
                                maxlines: 3,
                                hintText: 'Enter here...',
                                keyboardType: TextInputType.text,
                                controller: propertyDisscriptionController,
                                doNotAllowSpecialChars: true,
                                prefix: false,
                              ),
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> getResubmitProperty(propId) async {
    setState(() {
      isLoading = true;
    });
    Future.microtask(() async {
      await Provider.of<PropertyProvider>(context, listen: false)
          .fetchPropertyDetails(propId);
      var value =
          Provider.of<PropertyProvider>(context, listen: false).property;
      print('Loooooo');
      print(value?.propertyName);
      print(value?.id);
      print(value?.preferredGender);
      if (value != null) {
        nameController.text = value.propertyName;
        shortNameController.text = value.shortName!;

        String savedGender = value.preferredGender ?? "";
        print(savedGender);
        final gender = prefferedgenderTypes.firstWhereOrNull(
          (item) => (item.name.toString() == savedGender ||
              item.id.toString() == savedGender),
        );

        setState(() {
          selectedTenantType = gender;
          preferredGenderController.text = gender?.name ?? '';
        });

        File? pickedFile = await WebService.downloadImageAsFile(value.isProof!);
        if (pickedFile != null) {
          _pickedFile = pickedFile;
          idProofController.text = pickedFile.path.split('/').last;
        }

        SplitResult? splitResult = splitNumberAndText(value.size ?? "");

        if (splitResult != null) {
          sizeController.text = splitResult.number.toString();

          if (units.contains(splitResult.text)) {
            selectedUnit = splitResult.text; // Set the unit if it's valid
          } else {
            selectedUnit = units.first; // Default to the first unit in the list
          }
        }
        propAgeIndex = findObjectIndexById(value.age, propertyAge);
        print("getting property age===>${propAgeIndex}");
        if (propAgeIndex != -1) {
          setState(() {
            PropertyAge singlePropertyAge = propertyAge[propAgeIndex];
            print('Found PropertyAge: ${singlePropertyAge.name}');
            ageController.text = singlePropertyAge.name;
          });
        }

        PropertyCategory? propertyCategory2 =
            findObjectByName(value.facing!, propertyFacing);
        if (propertyCategory2 != null) {
          propertyFacingController.text = propertyCategory2.name;
        }

        // Furnishing Handling
        if (value.furnishing != null) {
          print("getting Furnishing type ==>${value.furnishing}");
          furnishIndex =
              findObjectIndexById(value.furnishing!, furnishingTypes);

          Furnishing? furnishing =
              findObjectById(value.furnishing!, furnishingTypes);
          if (furnishing != null) {
            print("getting furnishing value==>${furnishing.name}");
            furnishController.text = furnishing.name;
          }
        }

        if (value.category != "Commercial") if (value.tenantsType != null &&
            value.tenantsType != -1) {
          tenantTypeIndex =
              findObjectIndexById(value.tenantsType!, tenantTypes);

          TenantType? tenantType =
              findObjectById(value.tenantsType!, tenantTypes);
          if (tenantType != null) {
            tenantTypeController.text = tenantType.name;
          }
        }

        setState(() {
          propCategoryIndex =
              findObjectIndexByName(value.category, propertyCategory);
          propertyCategoryController.text = value.category;
          categoryName = value.category;

          if (categoryName == "Commercial") {
            print("getting commercial");
            commercialPropTypeIndex = findObjectIndexById(
                value.propertyType!.id, commercialpropertyTypes);

            Commercial? commercial =
                findObjectById(value.propertyType!.id, commercialpropertyTypes);
            if (commercial != null) {
              propertyTypeController.text = commercial.id.toString();
            }
          } else {
            print("getting home");
            propTypeIndex = findObjectIndexById(
                value.propertyType != null ? value.propertyType!.id : 0,
                propertyTypes);

            Commercial? commercial = findObjectById(
                value.propertyType != null ? value.propertyType!.id : 0,
                propertyTypes);
            if (commercial != null) {
              propertyTypeController.text = commercial.id.toString();
            }
          }
        });
      }
      setState(() {
        isLoading = false;
      });
    });
  }
}

int findObjectIndexByName(String name, List<dynamic> list) {
  return list.indexWhere((item) => item.name == name);
}

int findObjectIndexById(int id, List<dynamic> list) {

  return list.indexWhere((item) => item.id == id);
}

T? findObjectById<T>(int id, List<T> list) {
  print('Searching for Object by ID: $id');
  for (var item in list) {
    final dynamic dynItem = item;
    if (dynItem.id == id) {
      return item;
    }
  }
  return null;
}

T? findObjectByName<T>(String name, List<T> list) {
  return list.cast<dynamic>().firstWhere(
        (item) => item.name == name,
        orElse: () => null,
      );
}

Widget buildEmptyPropertyState(BuildContext context, String imagePath,
    String message, VoidCallback onAddProperty) {
  return Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          imagePath,
          height: 150,
          width: 150,
        ),
        Text(
          message,
          style: GoogleFonts.nunito(color: Colors.black, fontSize: 20),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: onAddProperty,
          child: Container(
            width: 120,
            height: 36,
            //padding: EdgeInsets.symmetric(horizontal: 55, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.secondary_color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                'Close',
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

splitNumberAndText(String input) {
  // String input = "1000acres";

  // Define a regular expression to separate numbers from text
  RegExp regExp = RegExp(r'(\d+)(\D*)');

  // Find matches
  RegExpMatch? match = regExp.firstMatch(input);

  if (match != null) {
    // Extract numeric and text parts
    int numberPart = int.parse(match.group(1)!);
    String textPart = match.group(2)!;

    // Return result as an instance of SplitResult
    return SplitResult(numberPart, textPart); // Outputs: Text: acres
  } else {
    return null;
  }
}

class SplitResult {
  final int number;
  final String text;

  SplitResult(this.number, this.text);

  @override
  String toString() {
    return 'Number: $number, Text: $text';
  }
}
