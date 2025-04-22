import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newAddProp/new_addDisabledPerson.dart';
import 'package:who_we/view/newAddProp/new_addImage_details.dart';
import 'package:who_we/view/newAddProp/new_addLocation_details.dart';
import 'package:who_we/view/newAddProp/new_addProp_deatils.dart';
import 'package:who_we/view/newAddProp/new_addRentDetails.dart';
import 'package:who_we/view/newAddProp/util_addProperty_form.dart';
import 'package:who_we/view/newDashBoard.dart';

class AddPropHome extends StatefulWidget {
  AddPropHome(
      {super.key,
      required this.draftStep,
      this.propertyCategory,
      this.isresubmit,
      this.propertyId});

  final int draftStep;
  final int? propertyCategory;
  final bool? isresubmit;
  final int? propertyId;

  @override
  State<AddPropHome> createState() => _AddPropHomeState();
}

class _AddPropHomeState extends State<AddPropHome> {
  int currentWidget = 0;
  int currentIndex = 0;
  String? selectedCategory;

  late List<Widget> widgetsList;
  late GlobalKey<NewAddImageDetailsState> addImageKey;
  late GlobalKey<NewAddPropDetailsState> addPropDetailsKey;
  late GlobalKey<NewLocationDetailsState> locationDetailsKeys;
  late GlobalKey<NewAddRentDetailsState> rentDetailsKey;
  late GlobalKey<DisAbledPersonTabState> disAblesPersonKey;
  final List<Map<String, dynamic>> formData = List.generate(5, (index) => {});

  bool isLoading = false;
  bool isLoading1 = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    if (widget.draftStep < 6 && widget.draftStep > 0) {
      currentWidget = widget.draftStep - 1;
      currentIndex = widget.draftStep - 1;
    }

    addImageKey = GlobalKey<NewAddImageDetailsState>();
    addPropDetailsKey = GlobalKey<NewAddPropDetailsState>();
    locationDetailsKeys = GlobalKey<NewLocationDetailsState>();
    rentDetailsKey = GlobalKey<NewAddRentDetailsState>();
    disAblesPersonKey = GlobalKey<DisAbledPersonTabState>();
    widgetsList = [
      NewAddPropDetails(
        key: addPropDetailsKey,
        propertCategory: widget.propertyCategory ?? null,
        isresubmit: widget.isresubmit ?? false,
        propertyId: widget.propertyId ?? null,
        onCategorySelected: (category) {
          context.read<CategoryProvider>().updateCategory(category);
          // print("getting valuers of selected category==>${category}");
          //   setState(() {
          //   selectedCategory = category;  // Update selected category
          // });
          // selectedCategory =p0.toString();
        },

        // propertCategory: rememberPropertyDetail != null
        //     ? rememberPropertyDetail!.category
        //     : "ash",
      ),
      NewLocationDetails(
        key: locationDetailsKeys,
        isresubmit: widget.isresubmit ?? false,
        propertyId: widget.propertyId ?? null,
      ),
      NewAddRentDetails(
        key: rentDetailsKey,
        isresubmit: widget.isresubmit ?? false,
        propertyId: widget.propertyId ?? null,
        //  propertycategory:selectedCategory ?? "" ,
      ),
      DisAbledPersonTab(
        key: disAblesPersonKey,
        isresubmit: widget.isresubmit ?? false,
        propertyId: widget.propertyId ?? null,
      ),
      NewAddImageDetails(
        key: addImageKey,
        isresubmit: widget.isresubmit ?? false,
        propertyId: widget.propertyId ?? null,
      )
    ];

    // Future.delayed(Duration(seconds: 2), () {
    //   showRememberList();
    // });
  }

  String getButtonText() {
    if (currentIndex == 4) {
      return "Add";
    } else {
      return "Next";
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  //static var add_prop_payload = {};

  // saveStateOfAddProp(value) {
  //   if(addPropDetailsKey.currentState != null)
  //    addPropDetailsKey.currentState!.getSavedAddres();
  // }

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        // Call the _onWillPop function and await its result
        bool shouldPop = await _onWillPop();

        if (shouldPop) Navigator.of(context).pop();

        // Return the result to determine whether to allow back navigation
        return shouldPop;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: SingleButton(
            title: getButtonText(),
            onPress: () async {
              if (currentIndex == 0) {
                if (addPropDetailsKey.currentState != null) {
                  addPropDetailsKey.currentState!.validate().then((value) {
                    if (value == 200) {
                      // print('=============OK');
                      print('Tapped${currentIndex}===%%%%%%%%====');
                      setState(() {
                        currentWidget = 1;
                        currentIndex = 1;
                      });
                      // print('incremented=-=-=-=-=-=-=-=-=-');
                      // print('Tapped${currentIndex}===%%%%%%%%====');
                    }
                  });
                }
              } else if (currentIndex == 1) {
                if (locationDetailsKeys.currentState != null) {
                  locationDetailsKeys.currentState!
                      .uploadLocation()
                      .then((value) {
                    if (value == 200) {
                      print('Tapped${currentIndex}===%%%%%%%%====');
                      setState(() {
                        currentWidget = 2;
                        currentIndex = 2;
                      });
                      if (rentDetailsKey.currentState != null) {
                        rentDetailsKey.currentState!.getSource();
                      }
                      // print('incremented=-=-=-=-=-=-=-=-=-');
                      // print('Tapped${currentIndex}===%%%%%%%%====');
                    }
                  });
                }
              } else if (currentIndex == 2) {
                if (rentDetailsKey.currentState != null) {
                  rentDetailsKey.currentState!.addPropertRent().then((value) {
                    if (value == 200) {
                      print('Tapped${currentIndex}===%%%%%%%%====');
                      setState(() {
                        currentWidget = 3;
                        currentIndex = 3;
                      });
                      // print('incremented=-=-=-=-=-=-=-=-=-');
                      // print('Tapped${currentIndex}===%%%%%%%%====');
                    }
                  });
                }
              } else if (currentIndex == 3) {
                print('Tapped${currentIndex}===%%%%%%%%====');
                if (disAblesPersonKey.currentState != null) {
                  print("\n\nwwwwwwwwwwwwww");
                  // addImageKey.currentState!.uploadImage().then((value) {
                  //   if (value == 200) {
                  //     _addImageSuccessfully();
                  //   }
                  // });

                  disAblesPersonKey.currentState!.uploadImage().then(
                    (value) {
                      print('ivalueeee${value}=-=-=-=-=-=-=-=-=-');
                      if (value == 200 || value == 1) {
                        setState(() {
                          currentWidget = 4;
                          currentIndex = 4;
                        });
                        // print('incremented=-=-=-=-=-=-=-=-=-');
                        // print('Tapped${currentIndex}===%%%%%%%%====');
                      }
                    },
                  );
                } else {
                  setState(() {
                    currentWidget = 4;
                    currentIndex = 4;
                  });
                }
              } else if (currentIndex == 4) {
                print('Tapped index ${currentIndex}');

                if (addImageKey.currentState != null) {
                  addImageKey.currentState!.uploadImage().then((value) {
                    if (value == 200) {
                      _addImageSuccessfully();
                    }
                  });
                }
              }
            },
          ),
        ),
        appBar: CustomAddProperty(
          currentStep: currentWidget,
          onBackPressed: () async {
            bool shouldPop = await _onWillPop();

            if (shouldPop) Navigator.of(context).pop();

            // Return the result to determine whether to allow back navigation
            return shouldPop;
          },
        ),
        body: /*isLoading
            ? CircularProgressIndicator()
            :*/
            IndexedStack(
          index: currentWidget,
          children: widgetsList,
        ),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    // print("aaaaaaaaaaaaaaaaaaaaaaaaaaaa1");
    // print("current index===>${currentIndex}");
    // print("widget.draftStep ===>${widget.draftStep}");
    // print("aaaaaaaaaaaaaaaaaaaaaaaaaaaa2");
    if (currentIndex == 0) {
      return true; // If it's the first tab, navigate back
    } else {
      if ((widget.draftStep - 1) < currentIndex) {
        setState(() {
          currentWidget--;
          currentIndex--;
        });
        return false; // Stay in the current widget
      } else
        return true;
    }
  }

  void _addImageSuccessfully() {
    showModalBottomSheet(
        context: context,
        isDismissible: false,
        enableDrag: false,
        builder: (context) {
          return SubmittedModel();
        });
  }
}

class SubmittedModel extends StatelessWidget {
  const SubmittedModel({super.key});

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        // Return false to prevent closing the modal
        return false;
      },
      child: SafeArea(
        child: Container(
          height: MediaQuery.of(context).size.height * .65,
          width: MediaQuery.of(context).size.width,
          padding: EdgeInsets.only(bottom: 10),
          color: Colors.white,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                children: [
                  SizedBox(
                    height: 5.59,
                  ),
                  // Container(
                  //   width: 54,
                  //   height: 10,
                  //   decoration: BoxDecoration(
                  //     color: AppColors.textfield_color,
                  //     border: Border(),
                  //     borderRadius: BorderRadius.circular(25),
                  //   ),
                  // ),
                  // SizedBox(
                  //   height: 30,
                  // ),
                  Image.asset(
                    'assets/sampleUse/submit.png',
                    height: 200,
                    width: 200,
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    'Thanks for submitting your details.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500,
                      fontSize: 20.px,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    'Your Property Is Live for Review!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500,
                      fontSize: 20.px,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  // Text('Thank You',
                  //     style: GoogleFonts.nunito(
                  //         fontWeight: FontWeight.w500,
                  //         fontSize: 20.px,
                  //         color: Colors.black)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Text('Note :',
                      //     style: GoogleFonts.nunito(
                      //         fontWeight: FontWeight.w400,
                      //         fontSize: 14.px,
                      //         color: Colors.red)),
                      Text(' Note :  We’ll notify you once the property is verified.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w400,
                              fontSize: 14.px,
                              color: Colors.black)),
                    ],
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  CustomButtons(
                      title: "Finish",
                      buttonTypeOutline: false,
                      borderPriColor: false,
                      onPress: () {
                        // Navigator.pop(context);
                        // _verifyFormBottomModel(context);
                        // ToastUtil.show(
                        //     "Property details has been added successfully", 1);
                        // SnackBarUtils.showSuccessSnackBar(context,
                        //     "Property details has been added successfully");
                        // ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        //     content: Text(
                        //         'Property details has been added successfully')));
                        Get.to(
                          NewDashBoard(
                            isRegistered: true,
                            isOwner: true,
                            isTenant: false,
                          ),
                          transition: Transition
                              .rightToLeft, // Choose from various transition options
                          duration: Duration(milliseconds: 500),
                        );
                        // Navigator.push(
                        //     context,
                        //     MaterialPageRoute(
                        //         builder: (context) => NewDashBoard(
                        //               isRegistered: true,
                        //               isOwner: true,
                        //               isTenant: false,
                        //             )));
                      },
                      buttonfullwidth: false),
                  SizedBox(
                    height: 10,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryProvider with ChangeNotifier {
  String? _selectedCategory;

  String? get selectedCategory => _selectedCategory;

  void updateCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
}

class FoodSelection with ChangeNotifier {
  List<String> _selectedMeals = [];
  String? _selectedFoodProvider;
  bool? _isFoodProvided;

  List<String> get selectedMeals => _selectedMeals;
  String? get selectedFoodProvider => _selectedFoodProvider;
  bool? get isFoodProvided => _isFoodProvided;

  // Add selected meal
  void addMeal(String meal) {
    if (!_selectedMeals.contains(meal)) {
      _selectedMeals.add(meal);
      notifyListeners();
    }
  }

  // Remove unselected meal
  void removeMeal(String meal) {
    _selectedMeals.remove(meal);
    notifyListeners();
  }

  // Set the food provider type
  void setFoodProvider(String provider) {
    _selectedFoodProvider = provider;
    notifyListeners();
  }

  void setisFoodProvided(bool value) {
    _isFoodProvided = value;
    notifyListeners();
  }
}
