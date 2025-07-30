import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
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
  // static GlobalKey<NewAddPropDetailsState> propertyKey = GlobalKey();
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

  // final TextEditingController _textController = TextEditingController();
  // String _selectedUnit = 'sq.ft';
  // List<String> _sizeType = ['sq.ft', 'cent', 'acre', 'ground',"ground"];
  // late SharedPreferences prefs;

  List<Map<String, dynamic>> propertyCategoryName = [
    {
      "id": 1,
      "name": "Home",
    },
    {
      "id": 2,
      "name": "Commercial",
    },
    {
      "id": 3,
      "name": "PG",
    },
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
  int propCategoryIndex = -1;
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

  final List<String> _faceType = ['East', 'West', "North", "South"];

  //pg module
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

  int? propertyType;
  int? commercialPropertyType;
  String? categoryName = "";

  int? userId;

  int? furnishCurrentIndex;
  int? tenantType;
  List<String> bhkList = [];
  List<String> furnishLis = [];
  File? _pickedFile;
  String selectedUnit = 'Sq.ft';
  final List<String> units = ['Sq.ft'];

  RememberPropertyDetail1? rememberPropertyDetail;
  bool isLoading = false;

  late PropertyProvider propertyProvider;

  // List<RememberListDetail>? rememberListDetail;

  // PropertyCategory? singlePropertyCategory;

  @override
  void initState() {
    // TODO: implement initState

    super.initState();

    // getSource();

    // prefs = getSharedPref();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getSource();

      // print("getting widget.propertCategory ==>  ${widget.propertCategory}");
      // print("xxxxxxxxxxxxxxxxxx $propertyCategoryController");

      // Future.delayed(Duration(seconds: 2), () {
      //   showRememberList();
      // });
      if (widget.propertCategory != null) {
        if (widget.propertCategory == 0) {
          propCategoryIndex = 0;
          propertyCategoryController.text = "Home";
          categoryName = "Home";
        } else if (widget.propertCategory == 1) {
          propCategoryIndex = 1;
          propertyCategoryController.text = "Commercial";
          categoryName = "Commercial";
        } else {
          propCategoryIndex = 2;
          propertyCategoryController.text = "PG";
          categoryName = "PG";
        }

        if (widget.isresubmit != null && widget.isresubmit!)
          //  Future.microtask(() => Provider.of<PropertyProvider>(context, listen: false)
          //     .fetchPropertyDetails(widget.propertyId!));

          getResubmitProperty(widget.propertyId);
      }
    });
  }

  void getSource() async {
    //  prefs = await SharedPreferences.getInstance();
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? jsonString = await prefs.getString('propertyTypes');
    String? jsonCommercialPropertyType =
        await prefs.getString('commercialpropertyTypes');
    String? jsonBhk = await prefs.getString('bhk');
    String? jsonPropertAge = await prefs.getString('propertyAge');
    String? jsonFurnishing = await prefs.getString('furnishing');
    String? jsonTenant = await prefs.getString('tenantType');
    String? user_details = await prefs.getString('user_details');

    //pg module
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
      // List<dynamic> tenanttype = jsonDecode(jsonTenant);

      //pg module
      List<dynamic> genderMaps = jsonDecode(prefferedgenderType);

      setState(() {
        gatedListCategory = propertyCommunity
            .map((json) => PropertyCategory.fromJson(json))
            .toList();
        propertyCategory = propertyCategoryName
            .map((json) => PropertyCategory.fromJson(json))
            .toList();
        //propertyFacing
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

        //pg module
        prefferedgenderTypes =
            genderMaps.map((map) => TenantType.fromJson(map)).toList();

        // singlePropertyCategory = propertyCategory[0];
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
      TextEditingController(); //for pg module also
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

  // void getSavedAddres() async {
  //   //propertyCategoryController.text = value;

  //   setState(() {
  //     propertyCategoryController.text = widget.propertCategory;
  //     categoryName = widget.propertCategory;
  //     print(
  //         "propertyCategoryController.text====>${propertyCategoryController.text}");
  //     print("categoryName====>${categoryName}");
  //   });
  // }

  Future<int> validate() async {
    if (categoryName == null || categoryName!.isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, 'Please select the  category.');
      return Future.value(-1);
    } else if (propertyTypeController.text.isEmpty &&
        (categoryName == "Commercial" || categoryName == "Home")) {
      SnackBarUtils.showErrorSnackBar(
          context, 'Please select the property type.');
      return Future.value(-1);
    } else if (otherNameControllers.text == "Others" &&
        otherNameControllers.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(
          context, 'Please enter the other property type name.');
      return Future.value(-1);
    } else if (nameController.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(
          context, 'Please enter the property name.');
      return Future.value(-1);
    } else if (shortNameController.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, 'Please enter the short name.');
      return Future.value(-1);
    } else if (categoryName == "Home" && bhkController.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, 'Please select the BHK type.');
      return Future.value(-1);
    } else if (ageController.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(
          context, 'Please select the property age.');
      return Future.value(-1);
    } else if (sizeController.text.isEmpty &&
        (categoryName == "Home" || categoryName == "Commercial")) {
      SnackBarUtils.showErrorSnackBar(
          context, 'Please enter the Built up area.');
      return Future.value(-1);
    } else if (propertyFacingController.text.isEmpty &&
        (categoryName == "Home" || categoryName == "Commercial")) {
      SnackBarUtils.showErrorSnackBar(context, 'Please select the facing .');
      return Future.value(-1);
    } else if (furnishController.text.isEmpty &&
        (categoryName == "Home" || categoryName == "Commercial")) {
      SnackBarUtils.showErrorSnackBar(
          context, 'Please select the furnish type.');
      return Future.value(-1);
    } else if (categoryName == "Home" && tenantTypeController.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(
          context, 'Please select the tenant type.');
      return Future.value(-1);
    } else if (categoryName == "PG" && preferredGenderController.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(
          context, 'Please select the preferred gender.');
      return Future.value(-1);
    } else if ((communityName!.isEmpty || communityName == null) &&
        !(categoryName == "Commercial" || categoryName == "Home")) {
      SnackBarUtils.showErrorSnackBar(context, 'Please select the community.');
      return Future.value(-1);
    } else if (_pickedFile == null) {
      SnackBarUtils.showErrorSnackBar(context, 'Please select the id type.');
    }
    //  else if (propertyDisscriptionController.text.isEmpty) {
    //   SnackBarUtils.showErrorSnackBar(
    //       context, 'Please enter the property description.');
    //   return Future.value(-1);
    // }
    else {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var propertyId = await prefs.getInt('property_id') == null
          ? ""
          : "${await prefs.getInt('property_id')}";
      widget.onCategorySelected!(categoryName!);

      print("\n\n\nrrrrrrr ${propertyId}");

      if (categoryName == "Home") {
        print("getting===>${propertyTypeController.text}");
        final payload = HomePropertyPayload(
          category: categoryName!,
          propertyType: int.parse(propertyTypeController.text),
          userId: userId!, // replace with actual user id
          subscriptionPlanId: 3, // replace with actual subscription plan id
          propertyName: nameController.text,
          shortName: shortNameController.text,
          bedrooms: int.parse(bhkController.text),
          size: sizeController.text + " " + selectedUnit,
          facing: propertyFacingController.text,
          furnishing: int.parse(furnishController.text),
          age: int.parse(ageController.text),
          tenantsType: int.parse(tenantTypeController.text),
          description: propertyDisscriptionController.text,
          idProof: _pickedFile!,
          property_id: widget.propertyId != null
              ? widget.propertyId.toString()
              : propertyId,
        );
        if (widget.onCategorySelected != null) {
          widget.onCategorySelected!(categoryName!);
        }
        final res = await WebService.addProperty(
          propertyPayload: payload,
          context: context,
        );

        // if(res == 200)
        // add_prop_payload

        return res;
      } else if (categoryName == "Commercial") {
        print("getting payload==>${otherNameController.text}");

        final payload = CommercialPropertyPayload(
          category: categoryName!,
          propertyType: int.parse(propertyTypeController.text),
          userId: userId!, // replace with actual user id
          subscriptionPlanId: 3, // replace with actual subscription plan id
          propertyName: nameController.text,
          shortName: shortNameController.text,
          size: sizeController.text + " " + selectedUnit,
          facing: propertyFacingController.text,
          furnishing: int.parse(furnishController.text),
          description: propertyDisscriptionController.text,
          age: int.parse(ageController.text),
          idProof: _pickedFile!,
          property_id: widget.propertyId != null
              ? widget.propertyId.toString()
              : propertyId,
          other_property_commercial: otherNameController.text,
        );
        return await WebService.addProperty(
          propertyPayload: payload,
          context: context,
        );
      } else if (categoryName == "PG") {
        final payload = PgPropertyPayload(
            category: categoryName!,
            userId: userId!,
            subscriptionPlanId: 3,
            propertyName: nameController.text,
            shortName: shortNameController.text,
            genderType: int.parse(preferredGenderController.text),
            age: int.parse(ageController.text),
            community: communityName ?? "",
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
          ? CustomLoader()
          : Consumer<PropertyProvider>(
              builder: (BuildContext context, propertyProvider, Widget? child) {
                //   if (propertyProvider! != null && widget.isresubmit!) {
                //   // Call the function to bind values to controllers
                //   bindPropertyDetails(propertyProvider.propertyDetail!);
                // }
                return
                    //  propertyProvider.isLoading
                    //       ? Center(child: CircularProgressIndicator())
                    //       :
                    SingleChildScrollView(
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
                        // Padding(
                        //   padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                        //   child: Text(
                        //                     "Note: If you've listed a property before, saved details like the address, facilities, and images will appear here. You can reuse them to create a new listing quickly and easily.",
                        //                     style: GoogleFonts.nunito(
                        //                         fontSize: 12,
                        //                         fontWeight: FontWeight.w400,
                        //                         color: Colors.black),
                        //                   ),
                        // ),
                        //commercialpropertyTypes
                        PropertyForm<PropertyCategory>(
                          title: 'Property Category',
                          list: propertyCategory,
                          initialValue: propertyCategory.length > 0 &&
                                  propCategoryIndex != -1
                              ? propertyCategory[propCategoryIndex]
                              : null, //singlePropertyCategory,
                          controller: TextEditingController(),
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

                        Visibility(
                          visible: categoryName == "Commercial",
                          child: PropertyForm<Commercial>(
                            title: 'Property Type',
                            list: commercialpropertyTypes,
                            controller: propertyTypeController,
                            initialValue: commercialpropertyTypes.length > 0 &&
                                    commercialPropTypeIndex != -1
                                ? commercialpropertyTypes[
                                    commercialPropTypeIndex]
                                : null,
                            forOthers: otherNameControllers,
                            onvalueUpdate: (String value) {
                              setState(() {
                                otherNameControllers.text = value;
                              });
                            },
                            // nameController: otherNameControllers,
                            displayValue: (Commercial bhk) {
                              print("12345=== ${bhk.id}");
                              // setState(() {
                              // otherNameControllers.text = bhk.type!;
                              // });
                              print(
                                  "categorucontrollercommer=== ${otherNameControllers.text}");
                              return bhk.type!;
                            },
                            getId: (Commercial furnish) => furnish.id!,
                          ),
                        ),
                        Visibility(
                          visible: categoryName == "Home",
                          child: PropertyForm<Commercial>(
                            title: 'Property Type',
                            list: propertyTypes,
                            controller: propertyTypeController,
                            initialValue:
                                propertyTypes.length > 0 && propTypeIndex != -1
                                    ? propertyTypes[propTypeIndex]
                                    : null,
                            displayValue: (Commercial bhk) {
                              print(
                                  "categorucontrollehoemr===${propertyCategoryController.text}");
                              return bhk.type!;
                            },
                            getId: (Commercial furnish) => furnish.id!,
                          ),
                        ),

                        //other
                        Visibility(
                          visible: otherNameControllers.text == "Others",
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16.0),
                            child: InputTextField(
                              hintText: 'Short name',
                              keyboardType: TextInputType.name,
                              controller: otherNameController,
                              prefix: false,
                              doNotAllowSpecialChars: true,
                            ),
                          ),
                        ),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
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
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: InputTextField(
                            hintText: 'Property name',
                            keyboardType: TextInputType.name,
                            controller: nameController,
                            doNotAllowSpecialChars: true,
                            prefix: false,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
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
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: InputTextField(
                            hintText: 'Short name',
                            keyboardType: TextInputType.name,
                            controller: shortNameController,
                            prefix: false,
                            doNotAllowSpecialChars: true,
                          ),
                        ),

                        //propertyTypes
                        Visibility(
                          visible: categoryName == "Home",
                          child: PropertyForm<BHK>(
                            title: 'BHK Type',
                            list: bhkTypes,
                            initialValue: bhkTypes.length > 0 && bhkIndex != -1
                                ? bhkTypes[bhkIndex]
                                : null,
                            controller: bhkController,
                            displayValue: (BHK bhk) {
                              return bhk.name;
                            },
                            getId: (BHK furnish) => furnish.id,
                          ),
                        ),
                        PropertyForm<PropertyAge>(
                          title: 'Property Age',
                          list: propertyAge,
                          initialValue:
                              propertyAge.length > 0 && propAgeIndex != -1
                                  ? propertyAge[propAgeIndex]
                                  : null,
                          controller: ageController,
                          displayValue: (PropertyAge propertyage) {
                            return (propertyage.name);
                          },
                          getId: (PropertyAge furnish) => furnish.id,
                        ),
                        Visibility(
                          visible: categoryName == "Home" ||
                              categoryName == "Commercial",
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 3),
                            child: Row(
                              children: [
                                Text('Built-up Area',
                                    style: GoogleFonts.nunito(
                                      fontSize: 16.0,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0XFF333333),
                                    )),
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
                        ),
                        Visibility(
                          visible: categoryName == "Home" ||
                              categoryName == "Commercial",
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                            ),
                            child: InputTextField(
                              hintText: 'Property size',
                              keyboardType: TextInputType.number,
                              controller: sizeController,
                              prefix: false,
                              units: units,
                              numberWithFullStop: true,
                              selectedUnit: selectedUnit,
                              onUnitChanged: (String? newUnit) {
                                setState(() {
                                  selectedUnit = newUnit!;
                                });
                              },
                            ),
                          ),
                        ),

                        //propertyFacing
                        Visibility(
                          visible: categoryName == "Home" ||
                              categoryName == "Commercial",
                          child: PropertyForm<PropertyCategory>(
                            title: 'Property Facing',
                            list: propertyFacing,
                            controller: TextEditingController(),
                            nameController: propertyFacingController,
                            initialValue: propertyFacing.length > 0 &&
                                    propFacingIndex != -1
                                ? propertyFacing[propFacingIndex]
                                : null,
                            onvalueUpdate: (String value) {
                              setState(() {
                                propertyFacingController.text = value;
                              });
                            },
                            getId: (PropertyCategory furnish) => furnish.id,
                            displayValue: (PropertyCategory furnish) =>
                                furnish.name,
                          ),
                        ),

                        Visibility(
                          visible: categoryName == "Home" ||
                              categoryName == "Commercial",
                          child: PropertyForm<Furnishing>(
                              title: 'Furnishing Type',
                              list: furnishingTypes,
                              controller: furnishController,
                              initialValue: furnishingTypes.length > 0 &&
                                      furnishIndex != -1
                                  ? furnishingTypes[furnishIndex]
                                  : null,
                              getId: (Furnishing furnish) => furnish.id,
                              displayValue: (Furnishing furnish) =>
                                  furnish.name),
                        ),
                        Visibility(
                          visible: categoryName == "PG",
                          child: PropertyForm<TenantType>(
                              title: 'PG For',
                              list: prefferedgenderTypes,
                              initialValue: prefferedgenderTypes.length > 0 &&
                                      preferedGender != -1
                                  ? prefferedgenderTypes[preferedGender]
                                  : null,
                              getId: (TenantType furnish) => furnish.id,
                              controller: preferredGenderController,
                              displayValue: (TenantType furnish) =>
                                  furnish.name),
                        ),
                        Visibility(
                          visible: categoryName == "PG",
                          child: PropertyForm<PropertyCategory>(
                            title: 'Community',
                            list: gatedListCategory,
                            controller: TextEditingController(),
                            initialValue: gatedListCategory.length > 0 &&
                                    communityIndex != -1
                                ? gatedListCategory[communityIndex]
                                : null,
                            nameController: communityController,
                            onvalueUpdate: (String value) {
                              print("values===>${value}");
                              setState(() {
                                communityName = value;
                              });
                            },
                            displayValue: (PropertyCategory bhk) {
                              communityController.text = bhk.name;

                              return bhk.name;
                            },
                            getId: (PropertyCategory furnish) => furnish.id,
                          ),
                        ),
                        Visibility(
                          visible: categoryName == "Home",
                          child: PropertyForm<TenantType>(
                              title: 'Preferred Tenant',
                              list: tenantTypes,
                              initialValue: tenantTypes.length > 0 &&
                                      tenantTypeIndex != -1
                                  ? tenantTypes[tenantTypeIndex]
                                  : null,
                              getId: (TenantType furnish) => furnish.id,
                              controller: tenantTypeController,
                              displayValue: (TenantType furnish) =>
                                  furnish.name),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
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
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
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
  padding: const EdgeInsets.symmetric(horizontal: 16),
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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                backgroundColor: Colors.white,
                builder: (BuildContext context) {
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                          color: Colors.white,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    height: 5.59,
                                  ),
                    
                                  Container(
                                    width: 54,
                                    height: 10,
                                    decoration: BoxDecoration(
                      color: AppColors.textfield_color,
                      border: Border(),
                      borderRadius: BorderRadius.circular(25)),
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                   Text('Please note',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.bold,
                        fontSize: 20.px,
                        color: Colors.black)),
                                  SizedBox(
                                    height: 8,
                                  ),
                                  Text('Any information you enter here will be shown publicly under then Owner Notes section of your listing. Add only relevant property information.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500,
                        fontSize: 12.px,
                        color: Colors.black)),
                                  SizedBox(
                                    height: 15,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      Navigator.pop(context);
                                    },
                                    child: Container(
                                      width: 110,
                                      padding:
                                     EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                      decoration: BoxDecoration(
                                     color: AppColors.secondary_color,
                                     borderRadius: BorderRadius.circular(12.0)),
                                      child: Center(
                                   child: Text(
                                     'Got it',
                                     style: GoogleFonts.nunito(
                       fontWeight: FontWeight.w500,
                       fontSize: 20.px,
                       color: Colors.white),
                                   ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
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
            child: Icon(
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

                        //  Padding(
                        //   padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                        //   child: Text(
                        //                     "Note: Any information you enter here will be shown publicly under then Owner Notes section of your listing. Add only relevant property information.",
                                            // style: GoogleFonts.nunito(
                                            //     fontSize: 12,
                                            //     fontWeight: FontWeight.w400,
                                            //     color: Colors.black),
                        //                   ),
                        // ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: InputTextField(
                            maxlines: 3,
                            hintText: 'Enter here...',
                            keyboardType: TextInputType.text,
                            controller: propertyDisscriptionController,
                            doNotAllowSpecialChars: true,
                            prefix: false,
                          ),
                        ),
                        //SizedBox(height: 10),

                        SizedBox(height: 30),
                        //SvgPicture.asset('assets/login_bg1.svg'),
                      ],
                    ),
                  ),
                );
              },
            ),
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
                                    'Pick a Saved Listing',
                                    style: GoogleFonts.nunito(
                                      fontSize: 18,
                                      color: Colors.black.withOpacity(0.75),
                                      fontWeight: FontWeight.w500,
                                    ),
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

  Future<void> getResubmitProperty(propId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    debugPrint("getting resubmit property==>${propId}");

    setState(() {
      isLoading = true;
    });
    await Provider.of<PropertyProvider>(context, listen: false)
        .fetchPropertyDetails(propId);
    var value = Provider.of<PropertyProvider>(context, listen: false).property;
    if (value != null) {
      print("getting values not null in getsingle property");
    }
    nameController.text = value!.propertyName;
    shortNameController.text = value.shortName!;
    propertyDisscriptionController.text = value.description!;
    // List<String> room =value.roomCategory!.map((e) => e).toList();
    // prefs.setString('roomCategory', jsonEncode(room));
    final index = gatedListCategory.indexWhere(
      (item) =>
          item.name.toLowerCase().trim() ==
          (value.community ?? "").toLowerCase().trim(),
    );

    if (index != -1) {
      setState(() {
        communityIndex = index;
        communityController.text = gatedListCategory[index].name;
        communityName = communityController.text;
      });
    }
    String? prefferedgenderTypeStr = await prefs.getString('prefferedgender');
    if (prefferedgenderTypeStr != null) {
      List<dynamic> genderMaps = jsonDecode(prefferedgenderTypeStr);
      prefferedgenderTypes =
          genderMaps.map((e) => TenantType.fromJson(e)).toList();

      // Get saved gender name (e.g., from API or previously selected)
      String savedGender = value.preferredGender ?? "";

// Match using ID instead of name
      final matchedIndex = prefferedgenderTypes.indexWhere(
        (item) => item.id.toString() == savedGender,
      );

      if (matchedIndex != -1) {
        setState(() {
          preferedGender = matchedIndex;
          preferredGenderController.text =
              prefferedgenderTypes[preferedGender].name;
        });
      }
    }

    print("getting value for idproof==>?${value.isProof}");
    File? pickedFile = await WebService.downloadImageAsFile(value.isProof!);
    if (pickedFile != null) {
      print("picked file==>${pickedFile}");
      _pickedFile = pickedFile;
      idProofController.text = pickedFile.path.split('/').last;
    }
    // print("getting the build up area==>${value.}");
    // SplitResult? splitResult = splitNumberAndText(value.size);
    // if (splitResult != null) {
    //   sizeController.text = splitResult.number.toString();
    //   selectedUnit = splitResult.text;
    // }
    SplitResult? splitResult = splitNumberAndText(value.size ?? "");

// Initialize the text controller and selected unit based on the API response
    if (splitResult != null) {
      sizeController.text = splitResult.number.toString();

      // Ensure the unit is one of the available units
      if (units.contains(splitResult.text)) {
        selectedUnit = splitResult.text; // Set the unit if it's valid
      } else {
        // Handle the case when the unit is not in the dropdown, set a default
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

    if (value.category != "Commercial") {
      bhkIndex = findObjectIndexById(
          value.bedroom != null ? value.bedroom!.id : 0, bhkTypes);
    }

    BHK? bhk = value.category != "Commercial"
        ? findObjectById(
            value.bedroom != null ? value.bedroom!.id : 0, bhkTypes)
        : BHK(id: 0, name: "");

    if (bhk != null) {
      bhkController.text = bhk.name;
    }

    propFacingIndex = findObjectIndexByName(value.facing!, propertyFacing);

    PropertyCategory? propertyCategory2 =
        findObjectByName(value.facing!, propertyFacing);
    if (propertyCategory2 != null) {
      propertyFacingController.text = propertyCategory2.name;
    }

    // Furnishing Handling
    if (value.furnishing != null) {
      print("getting Furnishing type ==>${value.furnishing}");
      furnishIndex = findObjectIndexById(value.furnishing!, furnishingTypes);

      Furnishing? furnishing =
          findObjectById(value.furnishing!, furnishingTypes);
      if (furnishing != null) {
        print("getting furnishing value==>${furnishing.name}");
        furnishController.text = furnishing.name;
      }
    }

    if (value.category != "Commercial") if (value.tenantsType != null &&
        value.tenantsType != -1) {
      tenantTypeIndex = findObjectIndexById(value.tenantsType!, tenantTypes);

      TenantType? tenantType = findObjectById(value.tenantsType!, tenantTypes);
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
      isLoading = false;
    });

//     await WebService.propertyDetail(widget.propertyId!).then((value) async {
//       print("gettimng values from the property details==>${value.toString()}");
//       nameController.text = value.propertyName;
//       shortNameController.text = value.shortName!;
//       propertyDisscriptionController.text = value.description!;
//       print("getting value for idproof==>?${value.isProof}");
//       File? pickedFile = await WebService.downloadImageAsFile(value.isProof!);
//       if(pickedFile != null){
//         print("picked file==>${pickedFile}");
//         _pickedFile = pickedFile;
//           idProofController.text = pickedFile!.path.split('/').last;
//       }
//       // print("getting the build up area==>${value.}");
//       // SplitResult? splitResult = splitNumberAndText(value.size);
//       // if (splitResult != null) {
//       //   sizeController.text = splitResult.number.toString();
//       //   selectedUnit = splitResult.text;
//       // }
//       SplitResult? splitResult = splitNumberAndText(value.size);

// // Initialize the text controller and selected unit based on the API response
//       if (splitResult != null) {
//         sizeController.text = splitResult.number.toString();

//         // Ensure the unit is one of the available units
//         if (units.contains(splitResult.text)) {
//           selectedUnit = splitResult.text; // Set the unit if it's valid
//         } else {
//           // Handle the case when the unit is not in the dropdown, set a default
//           selectedUnit = units.first; // Default to the first unit in the list
//         }
//       }
//       propAgeIndex = findObjectIndexById(value!.age, propertyAge);
//       print("getting property age===>${propAgeIndex}");
//       if (propAgeIndex != -1) {
//         setState(() {
//              PropertyAge singlePropertyAge = propertyAge[propAgeIndex];
//         print('Found PropertyAge: ${singlePropertyAge.name}');
//         ageController.text = singlePropertyAge.name;
//         });

//       }

//       if (value.category != "Commercial") {
//         bhkIndex = findObjectIndexById(value.bedroom.id, bhkTypes);
//       }

//       BHK? bhk = value.category != "Commercial"
//           ? findObjectById(value.bedroom.id, bhkTypes)
//           : BHK(id: 0, name: "");

//       if (bhk != null) {
//         bhkController.text = bhk.name;
//       }

//       propFacingIndex = findObjectIndexByName(value.facing, propertyFacing);

//       PropertyCategory? propertyCategory2 =
//           findObjectByName(value.facing, propertyFacing);
//       if (propertyCategory2 != null) {
//         propertyFacingController.text = propertyCategory2.name;
//       }

//       // Furnishing Handling
//       if (value!.furnishing != null ) {
//         print("getting Furnishing type ==>${value.furnishing}");
//         furnishIndex = findObjectIndexById(value!.furnishing, furnishingTypes);

//         Furnishing? furnishing =
//             findObjectById(value!.furnishing, furnishingTypes);
//         if (furnishing != null) {
//           print("getting furnishing value==>${furnishing.name}");
//           furnishController.text = furnishing.name;
//         }
//       }

//         if (value.category != "Commercial")
//       if (value!.tenantsType != null && value!.tenantsType != -1) {
//         tenantTypeIndex = findObjectIndexById(value!.tenantsType, tenantTypes);

//         TenantType? tenantType =
//             findObjectById(value!.tenantsType, tenantTypes);
//         if (tenantType != null) {
//           tenantTypeController.text = tenantType.name;
//         }
//       }

//       setState(() {
//         propCategoryIndex =
//             findObjectIndexByName(value.category, propertyCategory);
//         propertyCategoryController.text = value.category;
//         categoryName = value.category;

//         if (categoryName == "Commercial") {
//           print("getting commercial");
//           commercialPropTypeIndex = findObjectIndexById(
//               value.propertyType.id, commercialpropertyTypes);

//           Commercial? commercial =
//               findObjectById(value.propertyType.id, commercialpropertyTypes);
//           if (commercial != null) {
//             propertyTypeController.text = commercial.id.toString()!;
//           }
//         } else {
//              print("getting home");
//           propTypeIndex =
//               findObjectIndexById(value.propertyType.id, propertyTypes);

//           Commercial? commercial =
//               findObjectById(value.propertyType.id, propertyTypes);
//           if (commercial != null) {
//             propertyTypeController.text = commercial.id.toString();
//           }
//         }
//         isLoading = false;
//       });
//     }).catchError((e) {
//       debugPrint("gettin g error==>${e}");
//          setState(() {
//       isLoading = false;
//     });
//     });
  }

  Future<void> getRememberProperty(propId) async {
    await WebService.getRememberProperty1(propId, 1).then((value) async {
      RememberPropertyResponse1 rememberPropertyResponse = value;
      rememberPropertyDetail = rememberPropertyResponse.details;

      // Populate the text fields with the property details
      nameController.text = rememberPropertyDetail!.propertyName;
      shortNameController.text = rememberPropertyDetail!.shortName;
      propertyDisscriptionController.text = rememberPropertyDetail!.description;

      // SplitResult? splitResult =
      //     splitNumberAndText(rememberPropertyDetail!.size);
      // if (splitResult != null) {
      //   sizeController.text = splitResult.number.toString();
      //   selectedUnit = splitResult.text;
      // }

      SplitResult? splitResult =
          splitNumberAndText(rememberPropertyDetail!.size);

// Initialize the text controller and selected unit based on the API response
      if (splitResult != null) {
        sizeController.text = splitResult.number.toString();

        // Ensure the unit is one of the available units
        if (units.contains(splitResult.text)) {
          selectedUnit = splitResult.text; // Set the unit if it's valid
        } else {
          // Handle the case when the unit is not in the dropdown, set a default
          selectedUnit = units.first; // Default to the first unit in the list
        }
      }

      // Property Age Handling
      // int propAgeIndex = findObjectIndexById(rememberPropertyDetail!.age, propertyAge);
      // if (propAgeIndex != -1) {
      //   PropertyAge singlePropertyAge = propertyAge[propAgeIndex];
      //   ageController.text = singlePropertyAge.name;
      // } else {
      //   // Handle the case where the PropertyAge was not found
      //   ageController.text = 'Not Found';
      // }
      propAgeIndex =
          findObjectIndexById(rememberPropertyDetail!.age, propertyAge);
      print("getting property age===>${propAgeIndex}");
      if (propAgeIndex != -1) {
        PropertyAge singlePropertyAge = propertyAge[propAgeIndex];
        print('Found PropertyAge: ${singlePropertyAge.name}');
        ageController.text = singlePropertyAge.name;
      }

      // BHK Handling
      if (rememberPropertyResponse.details.category != "Commercial") {
        bhkIndex =
            findObjectIndexById(rememberPropertyDetail!.bedrooms, bhkTypes);
      }

      BHK? bhk = rememberPropertyResponse.details.category != "Commercial"
          ? findObjectById(rememberPropertyDetail!.bedrooms, bhkTypes)
          : BHK(id: 0, name: "");

      if (bhk != null) {
        bhkController.text = bhk.name;
      }

      // Property Facing Handling
      propFacingIndex =
          findObjectIndexByName(rememberPropertyDetail!.facing, propertyFacing);

      PropertyCategory? propertyCategory2 =
          findObjectByName(rememberPropertyDetail!.facing, propertyFacing);
      if (propertyCategory2 != null) {
        propertyFacingController.text = propertyCategory2.name;
      }

      // Furnishing Handling
      if (rememberPropertyDetail!.furnishing != -1) {
        furnishIndex = findObjectIndexById(
            rememberPropertyDetail!.furnishing, furnishingTypes);

        Furnishing? furnishing =
            findObjectById(rememberPropertyDetail!.furnishing, furnishingTypes);
        if (furnishing != null) {
          furnishController.text = furnishing.name;
        }
      }

      // Tenant Type Handling
      if (rememberPropertyDetail!.tenantsType != -1) {
        tenantTypeIndex = findObjectIndexById(
            rememberPropertyDetail!.tenantsType, tenantTypes);

        TenantType? tenantType =
            findObjectById(rememberPropertyDetail!.tenantsType, tenantTypes);
        if (tenantType != null) {
          tenantTypeController.text = tenantType.name;
        }
      }

      // Property Category and Type Handling
      setState(() {
        propCategoryIndex = findObjectIndexByName(
            rememberPropertyResponse.details.category, propertyCategory);
        propertyCategoryController.text = rememberPropertyDetail!.category;
        categoryName = rememberPropertyDetail!.category;

        if (categoryName == "Commercial") {
          commercialPropTypeIndex = findObjectIndexById(
              rememberPropertyResponse.details.propertyType,
              commercialpropertyTypes);

          Commercial? commercial = findObjectById(
              rememberPropertyResponse.details.propertyType,
              commercialpropertyTypes);
          if (commercial != null) {
            propertyTypeController.text = commercial.type!;
          }
        } else {
          propTypeIndex = findObjectIndexById(
              rememberPropertyResponse.details.propertyType, propertyTypes);

          Commercial? commercial = findObjectById(
              rememberPropertyResponse.details.propertyType, propertyTypes);
          if (commercial != null) {
            propertyTypeController.text = commercial.type!;
          }
        }
      });

      Navigator.pop(context);
    });
  }

// getSharedPref() async {
//   SharedPreferences obj = await SharedPreferences.getInstance();
//   return obj;
// }

  void bindPropertyDetails(property.PropertyDetail property) async {
    nameController.text = property.propertyName;
    shortNameController.text = property.shortName ?? '';
    propertyDisscriptionController.text = property.description ?? '';
    File? pickedFile = await WebService.downloadImageAsFile(property.isProof!);
    if (pickedFile != null) {
      print("picked file==>${pickedFile}");
      _pickedFile = pickedFile;
      idProofController.text = pickedFile.path.split('/').last;
    }

    SplitResult? splitResult = splitNumberAndText(property.size!);
    if (splitResult != null) {
      sizeController.text = splitResult.number.toString();
      // Ensure the unit is one of the available units
      selectedUnit =
          units.contains(splitResult.text) ? splitResult.text : units.first;
    }

    propAgeIndex = findObjectIndexById(property.age, propertyAge);
    if (propAgeIndex != -1) {
      PropertyAge singlePropertyAge = propertyAge[propAgeIndex];
      ageController.text = singlePropertyAge.name;
    }

    if (property.category != "Commercial") {
      bhkIndex = findObjectIndexById(property.bedroom!.id, bhkTypes);
      bhkController.text =
          findObjectById(property.bedroom!.id, bhkTypes)?.name ?? '';
    }

    propFacingIndex = findObjectIndexByName(property.facing!, propertyFacing);
    propertyFacingController.text = property.facing!;

    if (property.furnishing != null) {
      furnishIndex = findObjectIndexById(property.furnishing!, furnishingTypes);
      Furnishing? furnishing =
          findObjectById(property.furnishing!, furnishingTypes);
      if (furnishing != null) {
        print("getting furnishing value==>${furnishing.name}");
        furnishController.text = furnishing.name;
      }
    }

    if (property.tenantsType != null && property.tenantsType != -1) {
      tenantTypeIndex = findObjectIndexById(property.tenantsType!, tenantTypes);

      TenantType? tenantType =
          findObjectById(property.tenantsType!, tenantTypes);
      if (tenantType != null) {
        tenantTypeController.text = tenantType.name;
      }
    }

    propertyCategoryController.text = property.category;
    if (property.category == "Commercial") {
      commercialPropTypeIndex = findObjectIndexById(
          property.propertyType!.id, commercialpropertyTypes);

      Commercial? commercial =
          findObjectById(property.propertyType!.id, commercialpropertyTypes);
      if (commercial != null) {
        propertyTypeController.text = commercial.type!;
      }
    } else {
      propTypeIndex =
          findObjectIndexById(property.propertyType!.id, propertyTypes);

      Commercial? commercial =
          findObjectById(property.propertyType!.id, propertyTypes);
      if (commercial != null) {
        propertyTypeController.text = commercial.type!;
      }
    }
  }
}

// int findObjectIndexByName(String name, list) {
//   return list.indexWhere((item) => item.name == name);
// }

// int findObjectIndexById(int id, list) {
//   return list.indexWhere(
//     (item) => item.id == id,
//   );
// }

// findObjectById(int id, list) {
//   return list.firstWhere((item) => item.id == id, orElse: () => null);
// }

// findObjectByName(String name, list) {
//   return list.firstWhere((item) => item.name == name, orElse: () => null);
// }

int findObjectIndexByName(String name, List<dynamic> list) {
  return list.indexWhere((item) => item.name == name);
}

int findObjectIndexById(int id, List<dynamic> list) {
  print('Searching for ID: $id in List: ${list.map((e) => e.id).toList()}');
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
        SizedBox(height: 10),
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

class SaveLaterContainer extends StatefulWidget {
  SaveLaterContainer({super.key, this.onTapped, this.padding});

  final onTapped;
  final double? padding;

  @override
  State<SaveLaterContainer> createState() => _SaveLaterContainerState();
}

class _SaveLaterContainerState extends State<SaveLaterContainer> {
  bool _isButtonDisabled = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:widget.padding != null?
       EdgeInsets.all(widget.padding!)
       :EdgeInsets.only(left: 35, right: 35, bottom: 16, top: 16),
      child: InkWell(
        onTap: () {
          if (_isButtonDisabled) return;

          setState(() {
            _isButtonDisabled = true;
          });

          // Handle your tap logic here
          widget.onTapped();

          // Re-enable the button after a delay
          Future.delayed(Duration(seconds: 2), () {
            setState(() {
              _isButtonDisabled = false;
            });
          });
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 48,
                  width: MediaQuery.of(context).size.width * 0.6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: _isButtonDisabled ? Colors.grey : Colors.white,
                    border: Border.all(
                      width: 1.5,
                      color: Color(0XFF082693),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Import from Previous Listing',
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            color: Color(0XFF082693),
                            fontWeight: FontWeight.w500,
                          )),
                      SizedBox(width: 5),
                      // Tooltip(
                      //   message:
                      //       "Note: If you've listed a property before, saved details like the address, facilities, and images will appear here. You can reuse them to create a new listing quickly and easily.",
                      //   child: Icon(
                      //     Icons.info_outline,
                      //     size: 18,
                      //     color: AppColors.secondary_color,
                      //   ),
                      // ),
                    ],
                  ),
                ),
                Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: GestureDetector(
                onTap: () {
                                 showModalBottomSheet(
                context: context,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                backgroundColor: Colors.white,
                builder: (BuildContext context) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8, left: 12, right: 12,bottom: 8),
                    child: Container(
                          color: Colors.white,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    height: 5.59,
                                  ),
                    
                                  Container(
                                    width: 54,
                                    height: 10,
                                    decoration: BoxDecoration(
                      color: AppColors.textfield_color,
                      border: Border(),
                      borderRadius: BorderRadius.circular(25)),
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                   Text('Please note',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.bold,
                        fontSize: 20.px,
                        color: Colors.black)),
                                  SizedBox(
                                    height: 8,
                                  ),
                                  Text("If you've listed a property before, saved details like the address, facilities, and images will appear here. You can reuse them to create a new listing quickly and easily.",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500,
                        fontSize: 14.px,
                        color: Colors.black)),
                                  SizedBox(
                                    height: 15,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      Navigator.pop(context);
                                    },
                                    child: Container(
                                      width: 110,
                                      padding:
                                     EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                      decoration: BoxDecoration(
                                     color: AppColors.secondary_color,
                                     borderRadius: BorderRadius.circular(7.0)),
                                      child: Center(
                                   child: Text(
                                     'Got it',
                                     style: GoogleFonts.nunito(
                       fontWeight: FontWeight.w500,
                       fontSize: 20.px,
                       color: Colors.white),
                                   ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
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
                child: Icon(
                  Icons.info_outline,
                  size: 27,
                  color: AppColors.secondary_color,
                ),
              ),
            )
              ],
            ),
            
          ],
        ),
      ),
    );
  }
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
