import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl/intl.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:logger/logger.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/controllers/UserController.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_constance.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/custom_dialog_box.dart';
import 'package:who_we/utils/keyboardActionUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/utils/validators.dart';
import 'package:who_we/view/bottom_modals/register_modal.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/otpSubmit.dart';
import 'package:who_we/viewmodal/addAddress_view_modal.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';

import '../utils/custom_country_codes.dart';

class AccountSetUp extends StatefulWidget {
  OtpViewModal otpViewModal;
  int type;
  final bool? isGoogleLogin;
  final Map<String, dynamic>? userData;

  AccountSetUp(
      {super.key,
      required this.otpViewModal,
      required this.type,
      this.isGoogleLogin,
      this.userData});

  @override
  State<AccountSetUp> createState() => _AccountSetUpState();
}

class _AccountSetUpState extends State<AccountSetUp> {
  TextEditingController _controllerAddress1 = new TextEditingController();
  TextEditingController _controllerAddress2 = new TextEditingController();
  TextEditingController _controllerCity = new TextEditingController();
  TextEditingController _controllerState = new TextEditingController();
  TextEditingController _controllerCountry = new TextEditingController();
  TextEditingController _controllerPincode = new TextEditingController();
  TextEditingController controller = TextEditingController();
  TextEditingController _firstNamecontroller = TextEditingController();
  TextEditingController _secondNamecontroller = TextEditingController();
  TextEditingController _emailcontroller = TextEditingController();
  TextEditingController _dobcontroller = TextEditingController();
  TextEditingController _phcontroller = TextEditingController();
  TextEditingController _pincodecontroller = TextEditingController();
  int currentIndex = 1;

  double latitudeL = 0.0;
  double longitudeL = 0.0;
  Marker? marker;
  bool _isLoading = false;
  late GoogleMapController mapController;
  bool? agreeNote = false;
  int _selectedID = 0;
  FocusNode _focusNode = FocusNode();
  bool _isMapInteracting = false;
  double _mapHeight = 250.0;
  late List<TextInputFormatter> _inputFormatters;
  bool? googlenumberLoader = false;
  bool isnumberVerified = false;

  void _onMapCreated(GoogleMapController controller) {
    setState(() {
      mapController = controller;
    });

    if (latitudeL != 0.0 && longitudeL != 0.0) {
      mapController.animateCamera(
        CameraUpdate.newLatLng(LatLng(latitudeL, longitudeL)),
      );
      setState(() {
        marker = Marker(
          markerId: MarkerId('current-location'),
          position: LatLng(latitudeL, longitudeL),
          draggable: true,
          onDragEnd: _onMarkerDragEnd,
        );
      });
    }
  }

  void _onMarkerDragEnd(LatLng newPosition) async {
    setState(() {
      latitudeL = newPosition.latitude;
      longitudeL = newPosition.longitude;
    });

    await _updateLocationDetails(newPosition.latitude, newPosition.longitude);
  }

  double _zoomLevel = 14.0; // Initial zoom level

  void _zoomIn() {
    setState(() {
      _zoomLevel++;
      mapController.animateCamera(
        CameraUpdate.zoomTo(_zoomLevel),
      );
    });
  }

  void _zoomOut() {
    setState(() {
      _zoomLevel--;
      mapController.animateCamera(
        CameraUpdate.zoomTo(_zoomLevel),
      );
    });
  }

  Future<void> _updateLocationDetails(double lat, double lng) async {
    try {
      List<Placemark>? placemarks = await placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];

        setState(() {
          _controllerAddress1.text = place.subThoroughfare ?? "";
          _controllerAddress2.text =
              place.thoroughfare ?? "" + "" + place.subLocality! ?? "";

          _controllerCity.text = place.locality ?? "";
          _controllerState.text = place.administrativeArea ?? "";
          _controllerCountry.text = place.country ?? "";
          _controllerPincode.text = place.postalCode ?? "";
        });
      } else {
        setState(() {
          _controllerAddress1.clear();
          _controllerAddress2.clear();
          _controllerCity.clear();
          _controllerState.clear();
          _controllerCountry.clear();
          _controllerPincode.clear();
        });
      }
    } catch (e) {
      setState(() {
        _controllerAddress1.clear();
        _controllerAddress2.clear();
        _controllerCity.clear();
        _controllerState.clear();
        _controllerCountry.clear();
        _controllerPincode.clear();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.isGoogleLogin!) {
      _firstNamecontroller.text = widget.userData!["first_name"] ?? "";
      _secondNamecontroller.text = widget.userData!["last_name"] ?? "";
      _emailcontroller.text = widget.userData!["email"] ?? "";
    } else {
      _getPreference();
    }
   
  }

  Future<void> _getPreference() async {
    setState(() {
      _firstNamecontroller.text =
          widget.otpViewModal.otpResponse!.data.userDetails.firstName;
      _secondNamecontroller.text =
          widget.otpViewModal.otpResponse!.data.userDetails.lastName;
      _emailcontroller.text =
          widget.otpViewModal.otpResponse!.data.userDetails.email;
      _selectedID =
          widget.otpViewModal.otpResponse!.data.userDetails.governmentProof;
      _phcontroller.text =
          widget.otpViewModal.otpResponse!.data.userDetails.mobileNo;
    });
  }

  Future<void> _getLocation() async {
    setState(() {
      _isLoading = true;
    });
    try {
      Position position = await _determinePosition();
      double latitude = position.latitude;
      double longitude = position.longitude;

      setState(() {
        latitudeL = latitude;
        longitudeL = longitude;
      });

      mapController.animateCamera(
        CameraUpdate.newLatLng(LatLng(latitudeL, longitudeL)),
      );

      setState(() {
        marker = Marker(
          markerId: MarkerId('current-location'),
          position: LatLng(latitudeL, longitudeL),
          draggable: true,
          onDragEnd: _onMarkerDragEnd,
        );
      });

      _updateLocationDetails(latitudeL, longitudeL);
    } catch (e) {
      setState(() {});
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }


  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      bool locationServiceRequest = await Geolocator.openLocationSettings();
      if (!locationServiceRequest) {
        throw 'Location services are disabled.';
      }
      // Wait for the user to enable location services
      await Future.delayed(Duration(seconds: 1));
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Location permissions are denied';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw 'Location permissions are permanently denied, we cannot request permissions.';
    }

    return await Geolocator.getCurrentPosition();
  }

  final CameraPosition _initialPosition = CameraPosition(
    target: LatLng(0.0, 0.0),
    zoom: 14.0,
  );

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _controllerAddress1.dispose();
    _controllerAddress2.dispose();
    _controllerCity.dispose();
    _controllerState.dispose();
    _controllerCountry.dispose();
    _controllerPincode.dispose();
    _phcontroller.dispose();
    _focusNode.dispose();
  }

  Future<bool> _onWillPop() async {
    return (await showModalBottomSheet(
            isDismissible: false,
            enableDrag: false,
            context: context,
            backgroundColor: Colors.transparent,
            builder: (context) {
              return CustomDialogBox(
                isRegister: false,
                  title1: 'Confirm Exit',
                  title2: '\nDo you really want to leave this page?',
                  subtitle: 'subtitle',
                  btnName: 'Stay',
                  btnName2: 'Exit',
                  onTap: () => Navigator.of(context).pop(false),
                  onTap2: () => Navigator.of(context).pop(true),
                  icon: Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                  color: Colors.red,
                  singleBtn: false);
            })) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          automaticallyImplyLeading: false,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 40,
               // width: 110,
                padding: EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(
                       'assets/appBar_log.svg',
                       height: 60,
                      width: 97,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: GestureDetector(
          onVerticalDragUpdate: (details) {
            // Detect dragging on the map

            if (details.localPosition.dy <= _mapHeight) {
              setState(() {
                _isMapInteracting = true;
              });
            }
          },
          onVerticalDragEnd: (details) {
            // Reset the interaction flag when the drag ends
            setState(() {
              _isMapInteracting = false;
            });
          },
          child: SingleChildScrollView(
            physics: _isMapInteracting
                ? NeverScrollableScrollPhysics()
                : AlwaysScrollableScrollPhysics(),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
               // mainAxisAlignment: M.center,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: TabBarUtils1(
                      onTabSelected: (int index) {
                        setState(() {
                          currentIndex = index;
                          _phcontroller.text = _phcontroller.text;
                          _getLocation();
                        });
                      },
                      title_01: 'Personal Info',
                      title_02: 'Address',
                      icon_01: 'assets/icons/hovee_rent_profile_info.svg',
                      icon_02: 'assets/icons/hovee_rent_address.svg',
                      currentIndex: currentIndex,
                    ),
                  ),
                  if (currentIndex == 1)
                    Column(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            customSetUpField1(
                              "First name",
                              
                              setUpField(
                                'John',
                                false,
                                MediaQuery.sizeOf(context).width,
                                "chandru",
                                _firstNamecontroller,
                                false,
                                TextInputType.name,
                                null,
                                null,
                                false,
                                false,
                                false,
                              ),
                             
                            ),
                             customSetUpField1(
                            "Last name",
                             setUpField(
                                'Cena',
                                false,
                                MediaQuery.sizeOf(context).width,
                                "chandru",
                                _secondNamecontroller,
                                false,
                                TextInputType.name,
                                null,
                                null,
                                false,
                                false,
                                false,
                              ),
                             ),
                            customSetUpField1(
                              'Email ID',
                              MyNewTextField(
                                 forceLowerCase: true,
                            isMobile: false,
                            placeholder: "you@example.com",
                            textEditingController: _emailcontroller,
                            doNotAllowSpecialChars: false,
                           //validator: Validators.emailValidator,
                            texttype: TextInputType.emailAddress,
                            showSurfix: false,
                            logintype: TextInputType.number,
                          ),
                            ),
                            SizedBox(
                              child: Column(
                                children: [
                                  Container(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Phone number",
                                             style: AppTextStyles.inputForm,
                                            ),
                                            Text(
                                              "*",
                                              style: GoogleFonts.nunito(
                                                  fontWeight: FontWeight.w400,
                                                  fontSize: 15.px,
                                                  color: Colors.red),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 10),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Container(
                                              width:
                                                  70, // Ensure the Container has a width
                                              height:
                                                  46, // Make the height same as the parent SizedBox
                                              decoration: BoxDecoration(
                                                color:
                                                    Colors.black.withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(8.0),
                                              ),
                                            ),
                                            CountryCodePicker(
                                              onChanged: print,
                                              countryList: country_codes,
                                              initialSelection:
                                                  'IN', // Changed to 'IN' for India
                                              favorite: [
                                                '+91'
                                              ], // Added '+91' for India as favorite
                                              showCountryOnly: false,
                                              showOnlyCountryWhenClosed: false,
                                              alignLeft: false,
                                              showFlag: false,
                                              padding: EdgeInsets.all(
                                                  0), // Add padding if needed
                                              textStyle: TextStyle(
                                                  color: Colors
                                                      .black), // Adjust text style if needed
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          width: 4,
                                        ),
                                        Expanded(
                                      
                        
                                          child: customSetUpField1(
                                            '',
                                            setUpField(
                                                '000',
                                                googlenumberLoader ?? false,
                                                MediaQuery.sizeOf(context).width,
                                                "00000",
                                                _phcontroller,
                                                false,
                                                TextInputType.number,
                                                10,
                                                Validators.phoneValidator,
                                                false,
                                                true,
                                                false,
                                                verticalPadding: 0,
                                                isGoogleSignin:
                                                    widget.isGoogleLogin ?? false),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                      
                        
                            const SizedBox(height: 18),
                        
                            InkWell(
                              onTap: () {
                                _validatePersonal(context);
                              },
                              child: Container(
                                width: MediaQuery.of(context).size.width,
                                height: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: AppColors.secondary_color,
                                ),
                                child: Center(
                                    child: Text(
                                  'Next',
                                  style:AppTextStyles.buttonWhite16Bold
                                )),
                              ),
                            ),
                            SizedBox(
                              height: 7,
                            ),
                           
                          ],
                        ),
                           Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: GestureDetector(
          onTap: () {
            if (widget.type == 1) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => NewDashBoard(
                    isRegistered: true,
                    isTenant: true,
                    isOwner: false,
                  )));
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => NewDashBoard(
                    isRegistered: true,
                    isTenant: false,
                    isOwner: true,
                  )));
            }
          },
          child: Container(
            padding: EdgeInsets.all(10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Skip',
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  Icons.skip_next_outlined,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
                           
                      ],
                    ),
                  if (currentIndex == 2)
                    Column(
                      children: [
                          Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 7),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          InkWell(
                            onTap: () {
                              _getLocation();
                            },
                            child: Text("Use my current location",
                                style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    decoration: TextDecoration.underline,
                                    
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.secondary_color)),
                          ),
                        ],
                      ),
                    ),
                        placesAutoCompleteTextField(),
                        SizedBox(
                          height: 10,
                        ),
                        Stack(
                          children: [
                            Container(
                              height: MediaQuery.sizeOf(context).height * 0.25,
                              width: MediaQuery.of(context).size.width,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: AppColors.secondary_color
                                      .withOpacity(0.3),
                                  width: 1,
                                ),
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8.0)),
                              ),
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8.0)),
                                child: GoogleMap(
                                  initialCameraPosition: _initialPosition,
                                  mapType: MapType.normal,
                                  onMapCreated: _onMapCreated,
                                  zoomGesturesEnabled: true,
                                  scrollGesturesEnabled: true,
                                  compassEnabled: true,
                                  rotateGesturesEnabled: true,
                                  mapToolbarEnabled: true,
                                  tiltGesturesEnabled: true,
                                  gestureRecognizers:
                                      <Factory<OneSequenceGestureRecognizer>>[
                                    new Factory<OneSequenceGestureRecognizer>(
                                      () => new EagerGestureRecognizer(),
                                    ),
                                  ].toSet(),
                                  zoomControlsEnabled:
                                      false, // Disable default zoom controls
                                  markers: marker != null ? {marker!} : {},
                                  onTap: (LatLng position) {
                                    setState(() {
                                      marker = Marker(
                                        markerId: MarkerId('selected-location'),
                                        position: position,
                                        draggable: true,
                                        onDragEnd: _onMarkerDragEnd,
                                      );
                                      _updateLocationDetails(position.latitude,
                                          position.longitude);
                                    });
                                  },
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Column(
                                children: [
                                  FloatingActionButton(
                                    backgroundColor: AppColors.secondary_color,
                                    onPressed: () {
                                      _zoomIn();
                                    },
                                    child: Icon(
                                      Icons.zoom_in,
                                      color: Colors.white,
                                    ),
                                    mini: true,
                                  ),
                                  SizedBox(height: 10),
                                  FloatingActionButton(
                                    backgroundColor: AppColors.secondary_color,
                                    onPressed: () {
                                      _zoomOut();
                                    },
                                    child: Icon(
                                      Icons.zoom_out,
                                      color: Colors.white,
                                    ),
                                    mini: true,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        customSetUpField1(
                          'Door no',
                          setUpField(
                            'enter permanent address',
                            false,
                            MediaQuery.sizeOf(context).width,
                            "chandru",
                            _controllerAddress1,
                            false,
                            TextInputType.streetAddress,
                            10,
                            null,
                            false,
                            false,
                            false,
                          ),
                        ),
                        customSetUpField1(
                          'Street',
                          setUpField(
                            'enter work address',
                            false,
                            MediaQuery.sizeOf(context).width,
                            "chandru",
                            _controllerAddress2,
                            false,
                            TextInputType.streetAddress,
                            null,
                            null,
                            false,
                            false,
                            true,
                          ),
                        ),
                        customSetUpField1(
                          'City',
                          setUpField(
                              'enter city',
                              false,
                              MediaQuery.sizeOf(context).width,
                              "chandru",
                              _controllerCity,
                              false,
                              TextInputType.streetAddress,
                              null,
                              null,
                              true,
                              false,
                              false),
                        ),
                        customSetUpField1(
                            'State',
                            CustomField(
                              title: 'enter state',
                              readOnly: false,
                              width: MediaQuery.sizeOf(context).width,
                              initialValue: "",
                              controller: _controllerState,
                              isSuffix: false,
                              textType: TextInputType.streetAddress,
                              maxLength: 80,
                              validator: (String? value) {
                                return null;
                              },
                              doNotAllowSpecialChars: true,
                            )
                            ),
                        customSetUpField1(
                            'Country',
                            CustomField(
                              title: 'enter country',
                              readOnly: false,
                              width: MediaQuery.sizeOf(context).width,
                              initialValue: "",
                              controller: _controllerCountry,
                              isSuffix: false,
                              textType: TextInputType.streetAddress,
                              maxLength: 80,
                              validator: (String? value) {
                                return null;
                              },
                              doNotAllowSpecialChars: true,
                            )
                            ),
                        customSetUpField1(
                            'Pincode',
                            CustomField(
                              title: 'enter pincode',
                              readOnly: false,
                              width: MediaQuery.sizeOf(context).width,
                              initialValue: "",
                              controller: _controllerPincode,
                              isSuffix: false,
                              textType: TextInputType.number,
                              maxLength: 20,
                              validator: (String? value) {
                                return null;
                              },
                              isMobile: true,
                            )
                            ),
                      
                        SizedBox(
                          height: 10,
                        ),
                        CustomButtons(
                          title: 'Submit',
                          buttonTypeOutline: false,
                          borderPriColor: false,
                          onPress: () {
                            _validate(context);
                          },
                          buttonfullwidth: true,
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        SizedBox(
                          width: MediaQuery.sizeOf(context).width,
                          child: Text(
                            'Note: Please provide your address to receive exclusive offers, gifts, and services accurately',
                            textAlign: TextAlign.left,
                           style: AppTextStyles.notes,
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                      ],
                    ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  _validatePersonal(BuildContext context) async {
    final firstNameIsValid = _firstNamecontroller.text.isNotEmpty;
    final lastNameIsValid = _secondNamecontroller.text.isNotEmpty;
    final dobIsValid = _dobcontroller.text.isNotEmpty;
    final mobileIsValid = _phcontroller.text.isNotEmpty;
    final emailIsValid = _emailcontroller.text.isNotEmpty;
    final pincodeIsValid = _controllerPincode.text.isNotEmpty &&
        _controllerPincode.text.length == 6;

    if (!firstNameIsValid &&
        !lastNameIsValid &&
        !dobIsValid &&
        !mobileIsValid &&
        !emailIsValid &&
        !pincodeIsValid) {
      SnackBarUtils.showErrorSnackBar(
          context, "Please complete all required fields");
    } else if (!firstNameIsValid) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter the first name");
    } else if (!lastNameIsValid) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter the last name");
    } 
    else if (!mobileIsValid) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter the phone no");
    } else if (mobileIsValid && await checkPhone(_phcontroller.text)) {
      SnackBarUtils.showErrorSnackBar(
          context, "Please enter a valid phone number");
    } else if (!emailIsValid) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter the email ID");
    } else if (emailIsValid && await checkEmail(_emailcontroller.text)) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter a valid email");
    } 
    else if (widget.isGoogleLogin! &&
       !isnumberVerified) {
      SnackBarUtils.showErrorSnackBar(
          context, "Please verify the phone number");
    }
    else {
      // setState(() {
      setState(() {
        currentIndex = currentIndex == 1 ? 2 : 1;
      });
      // });
    }
  }

  String? _dummyFunction(String? value) {
    return null;
  }

  _validate(BuildContext context) {
    if (_controllerAddress1.text.isEmpty &&
        _controllerAddress2.text.isEmpty &&
        _controllerCity.text.isEmpty &&
        _controllerCountry.text.isEmpty &&
        _controllerState.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(
          context, "Please complete all required fields");
    } else if (_controllerAddress1.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter the door no ");
    } else if (_controllerAddress2.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter the street ");
    } else if (_controllerCity.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter the City ");
    } else if (_controllerCountry.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter the Country ");
    } else if (_controllerState.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter the State ");
    } else if (_controllerPincode.text.isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, "Please enter the pincode");
    } else if (_controllerPincode.text.length != 6) {
      SnackBarUtils.showErrorSnackBar(
          context, "Please enter the valid pincode"); //phoneValidator
    } 
    else {
      _updateAddress(context);
    }
  }

  _updateAddress(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await Provider.of<AddressViewModal>(context, listen: false)
        .addAddress(
            _controllerAddress1.text,
            _controllerAddress2.text,
            _controllerCity.text,
            _controllerState.text,
            _controllerCountry.text,
            widget.isGoogleLogin!
                ? widget.userData!["user_id"]
                : widget.otpViewModal.otpResponse!.data.userDetails.id!,
            _firstNamecontroller.text,
            _secondNamecontroller.text,
            _dobcontroller.text,
            _phcontroller.text,
            _emailcontroller.text,
            _pincodecontroller.text,
            _selectedID,
            context,
            _controllerPincode.text)
        .then((value) {
      if (value.statusCode == 200) {
       // SnackBarUtils.showSuccessSnackBar(context, "Added Successfully!");
        if (widget.type == 1) {
          showModalBottomSheet(
              backgroundColor: Colors.transparent,
              isDismissible: false,
              enableDrag: false,
              context: context,
              builder: (context) {
                return CustomDialogBox(
                   isRegister: false,
                    title1: 'Your profile has been completed.',
                    title2: '',
                    subtitle: 'subtitle',
                    btnName: 'Ok!',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => NewDashBoard(
                                    isRegistered: true,
                                    isTenant: true,
                                    isOwner: false,
                                  )));
                      // _switchTenantOrOwner(true);
                    },
                    icon: Icon(
                      Icons.check,
                      color: Colors.white,
                    ),
                    color: Colors.green,
                    singleBtn: true);
              });
        } else {
          showModalBottomSheet(
              backgroundColor: Colors.transparent,
              isDismissible: false,
              enableDrag: false,
              context: context,
              builder: (context) {
                return CustomDialogBox(
                   isRegister: false,
                    title1: 'Your profile is',
                    title2: 'now complete',
                    subtitle: 'subtitle',
                    btnName: 'Ok!',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => NewDashBoard(
                                    isRegistered: true,
                                    isTenant: false,
                                    isOwner: true,
                                  )));
                    },
                    icon: Icon(
                      Icons.check,
                      color: Colors.white,
                    ),
                    color: Colors.green,
                    singleBtn: true);
              });
        }
      } else {
        SnackBarUtils.showErrorSnackBar(context, value.message);
      }
    });
  }

  Widget placesAutoCompleteTextField() {
    return Container(
      height: 60,
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 1),
      child: GooglePlaceAutoCompleteTextField(
        textEditingController: controller,
        googleAPIKey: AppConstants().googleMapApk,
        inputDecoration: InputDecoration(
          hintText: "Search your location",
          filled: true,
          fillColor: Color.fromRGBO(217, 217, 217, 0.2),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.0),
            borderSide: BorderSide(color: Color.fromRGBO(217, 217, 217, 0.2)),
          ),
          suffixIcon: Icon(Icons.search),
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
              vertical: MediaQuery.sizeOf(context).height * 0.022,
              horizontal: MediaQuery.sizeOf(context).width * 0.03),
        ),
        debounceTime: 800,
        countries: ["in", "QA"],
        isLatLngRequired: true,
        getPlaceDetailWithLatLng: (Prediction prediction) async {
          setState(() {
            latitudeL = double.parse(prediction.lat!);
            longitudeL = double.parse(prediction.lng!);
          });
          mapController.animateCamera(
              CameraUpdate.newLatLng(LatLng(latitudeL, longitudeL)));
          setState(() {
            marker = Marker(
              markerId: MarkerId('selected-location'),
              position: LatLng(latitudeL, longitudeL),
              draggable: true,
              onDragEnd: _onMarkerDragEnd,
            );
          });
          await _updateLocationDetails(
              double.parse(prediction.lat!), double.parse(prediction.lng!));

          // Unfocus the text field after selection
        },
        itemClick: (Prediction prediction) {
          controller.text = prediction.description!;
          controller.selection = TextSelection.fromPosition(
            TextPosition(offset: prediction.description!.length),
          );

          // Unfocus the text field after item click
          _focusNode.unfocus();
          // KeyboardUtil.hideKeyboard(context);
        },
        focusNode: _focusNode,
         showError: true,
        containerHorizontalPadding: 0,
        itemBuilder: (context, index, Prediction prediction) {
          return Container(
            padding: EdgeInsets.only(left: 10, top: 5, bottom: 5),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(prediction.description ?? "",
                    style: GoogleFonts.nunito(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                // Text(city!, style:GoogleFonts.nunito(color: Colors.grey,fontSize: 14,fontWeight: FontWeight.w400)),
                Divider(color: Colors.grey.shade300, thickness: 0.5),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget setUpField(
      String title,
      bool readOnly,
      double width,
      String initialValue,
      TextEditingController? _controller,
      bool isSuffix,
      TextInputType texttype,
      int? maxLength,
      String? Function(String?)? validator,
      bool? doNotAllowSpecialChars,
      bool? isMobile,
      bool? isAddress,
      {double? verticalPadding,
      bool? isGoogleSignin = false,
      }) {
    bool _isValid = true;
    return Container(
      padding: EdgeInsets.symmetric(vertical: verticalPadding ?? 10),
      width: width,
      child: TextFormField(
        textInputAction: TextInputAction.done,
        keyboardType: texttype,
        controller: _controller,
        maxLength: maxLength != null ? maxLength : null,
        inputFormatters: [
          if (isSuffix)
            MaskTextInputFormatter(
              mask: '## | ## | ####',
              type: MaskAutoCompletionType.eager,
              filter: {"#": RegExp(r'[0-9]')},
            ),
       if (doNotAllowSpecialChars ?? false)
            FilteringTextInputFormatter.allow(
                RegExp(r"[a-zA-Z0-9\s@&_,-\.']")),
          if (isMobile ?? false) FilteringTextInputFormatter.digitsOnly,
          if (isAddress ?? false)
            FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z0-9\s@&_,-\.']")),
            if (doNotAllowSpecialChars ?? false)
            FilteringTextInputFormatter.allow(
                RegExp(r"[a-zA-Z0-9\s@&_,-\.']")),
        ],
        readOnly: readOnly ? readOnly : false,
        onChanged: (value) {
          setState(() {
            _isValid = validator == null || validator(value) == null;
          });
         // controller.text = value;
        },
        
        decoration: InputDecoration(
          // errorText: validator != null ? validator(controller.text) : null,
          errorText: _isValid
              ? null
              // ignore: dead_code
              : validator!(controller.text),
          counterText: '',
          suffixIcon: isSuffix
              ? IconButton(
                  icon: const Icon(Icons.calendar_month_rounded),
                  onPressed: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (pickedDate != null) {
                      setState(() {
                        controller.text =
                            DateFormat('dd | MM | yyyy').format(pickedDate);
                      });
                    }
                  },
                )
              : isGoogleSignin == true
                  ? IconButton(
                      icon: !googlenumberLoader!
                          ? const Icon(Icons.arrow_circle_right_sharp)
                          : const Icon(
                              Icons.check_circle,
                              color: AppColors.primary_color,
                            ),
                      onPressed: () async {
                        Logger().d("controller.text ${controller.text}");
                        if (_phcontroller.text.isNotEmpty) {
                          var result = await WebService.googleLogin(
                              _phcontroller.text,
                              context,
                              widget.userData!["user_id"].toString() ?? "");
                          if (result.statuscode == 200) {
                            // setState(() {
                            //   googlenumberLoader = true;
                            // });
                            UserController userController =
                                Get.find<UserController>();
                            userController
                                .setUserOtp(result.data!.otp!.otp.toString());

                            Get.to(
                              OtpInputScreen(
                                userId: result.data!.userId,
                                otp: result.data!.otp!.otp,
                                isLogin: false,
                                isGoogleUpdateNo: () {
                                  setState(() {
                                    googlenumberLoader = true;
                                    isnumberVerified = true;
                                  });
                                  SnackBarUtils.showSuccessSnackBar(
                                      context, "Verified successfully");
                                },
                              ),
                              transition: Transition
                                  .rightToLeft, // Choose from various transition options
                              duration: Duration(milliseconds: 500),
                            );
                          } else {
                            Logger().d("$result");
                          }
                        } else {
                          SnackBarUtils.showErrorSnackBar(
                              context, "Please enter mobile number");
                        }
                      },
                    )
                  : null,
          filled: true,
          fillColor: Colors.black.withOpacity(0.1),
          contentPadding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).width * 0.04,
            vertical: 12,
          ),
          hintText: "Enter here...",
          hintStyle: GoogleFonts.nunito(color: Colors.black),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide:
                  BorderSide(color: AppColors.primary_color, width: 2.0)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget customSetUpField1(
    String title,
    Widget widget1,
  ) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title == ""
              ? SizedBox()
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                     style: AppTextStyles.inputForm,
                    ),
                    Text(
                      "*",
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w400,
                          fontSize: 15.px,
                          color: Colors.red),
                    ),
                  ],
                ),
          widget1,
        ],
      ),
    );
  }

  Widget customSetUpField2(
    String title,
    String title1,
    Widget widget1,
    Widget widget2,
  ) {
    return SizedBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                       style: AppTextStyles.inputForm,
                      ),
                      Text(
                        "*",
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w400,
                            fontSize: 15.px,
                            color: Colors.red),
                      ),
                    ],
                  ),
                  widget1,
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title1,
                       style: AppTextStyles.inputForm,
                      ),
                      Text(
                        "*",
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w400,
                            fontSize: 15.px,
                            color: Colors.red),
                      ),
                    ],
                  ),
                  widget2,
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  Future<bool> checkEmail(String text) async {
    String? val = await Validators.emailValidator(text);
    if (val != null) return true;
    return false;
  }

  Future<bool> checkPhone(String text) async {
    String? val = await Validators.phoneValidator(text);
    if (val != null) return true;
    return false;
  }
}

class CustomField extends StatefulWidget {
  final String title;
  final bool readOnly;
  final double width;
  final String initialValue;
  final TextEditingController? controller;
  final bool isSuffix;
  final TextInputType textType;
  final int? maxLength;
  final String? Function(String?)? validator;
  final bool? doNotAllowSpecialChars;
  final bool? isMobile;

  CustomField(
      {required this.title,
      required this.readOnly,
      required this.width,
      required this.initialValue,
      required this.controller,
      required this.isSuffix,
      required this.textType,
      required this.maxLength,
      required this.validator,
      this.doNotAllowSpecialChars,
      this.isMobile});

  @override
  _CustomFieldState createState() => _CustomFieldState();
}

class _CustomFieldState extends State<CustomField> {
  bool _isValid = true;

  String? _errorMessage;
  FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    widget.controller?.text = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10),
      width: widget.width,
      child: KeyboardActions(
        disableScroll: true,
        config: KeyboardActionsUtils.getKeyboardActionsConfig(
            _focusNode, widget.textType),
        child: TextFormField(
          textInputAction: TextInputAction.done,
          keyboardType: widget.textType,
          controller: widget.controller,
          maxLength: widget.maxLength,
          inputFormatters: [
            if (widget.isSuffix)
              MaskTextInputFormatter(
                mask: '## | ## | ####',
                filter: {"#": RegExp(r'[0-9]')},
              ),
            if (widget.doNotAllowSpecialChars ?? false)
              FilteringTextInputFormatter.allow(
                  RegExp(r"[a-zA-Z0-9\s@&_,-\.']")),
            if (widget.isMobile ?? false)
              FilteringTextInputFormatter.digitsOnly,
          ],
          readOnly: widget.readOnly,
          onChanged: (value) {
            setState(() {
              if (widget.validator != null) {
                _errorMessage = widget.validator!(value);
                _isValid = _errorMessage == null;
              }
            });
          },
          decoration: InputDecoration(
            errorText: _isValid ? null : _errorMessage,
            counterText: '',
            suffixIcon: widget.isSuffix
                ? IconButton(
                    icon: const Icon(Icons.calendar_month_rounded),
                    onPressed: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (pickedDate != null) {
                        setState(() {
                          widget.controller!.text =
                              DateFormat('dd | MM | yyyy').format(pickedDate);
                        });
                      }
                      if (widget.validator != null) {
                        _errorMessage =
                            widget.validator!(widget.controller!.text);
                        _isValid = _errorMessage == null;
                      }
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.black.withOpacity(0.1),
            contentPadding: EdgeInsets.symmetric(
              horizontal: MediaQuery.of(context).size.width * 0.04,
              vertical: 12,
            ),
            hintText: "Enter here...",
            hintStyle: GoogleFonts.nunito(color: Colors.black),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(color: Colors.blue, width: 2.0),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }
}


class MyNewTextField extends StatefulWidget {
  final TextEditingController textEditingController;
  final bool isMobile;
  final String placeholder;
  final TextInputType texttype;
  final Function(dynamic)? toChanged;
  final bool showSurfix;
  final int? maxLength;
  final String? Function(String?)? validator;
  final bool? readOnly;
  final bool? showFuture;
  final bool? showPast;
  final bool? doNotAllowSpecialChars;
  final FocusNode? focusNode;
  final Color? fillcolor;
  final double? borderRadius;
  final TextInputType? logintype;
  final int? maxlines;
  final bool forceLowerCase;

  const MyNewTextField({
    super.key,
    required this.isMobile,
    this.toChanged,
    required this.placeholder,
    required this.textEditingController,
    required this.texttype,
    required this.showSurfix,
    this.maxLength,
    this.validator,
    this.readOnly,
    this.showFuture,
    this.showPast,
    this.doNotAllowSpecialChars,
    this.focusNode,
    this.fillcolor,
    this.borderRadius,
    this.logintype, 
    this.maxlines,
     this.forceLowerCase = false,
  });

  @override
  State<MyNewTextField> createState() => _MyNewTextFieldState();
}

class _MyNewTextFieldState extends State<MyNewTextField> {
  late FocusNode _focusNode;
  bool _isValid = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    // Remove this line - we should use the passed controller
    // widget.textEditingController = TextEditingController();
  }

  @override
  void dispose() {
    // Only dispose the focus node if we created it
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: KeyboardActions(
        disableScroll: true,
        config: KeyboardActionsUtils.getKeyboardActionsConfig(
          _focusNode,
          widget.logintype ?? widget.texttype,
        ),
        child: TextFormField(
          maxLines: widget.maxlines,
          textInputAction: TextInputAction.done,
          focusNode: _focusNode,
          controller: widget.textEditingController, // Use the passed controller
          inputFormatters: [
            if (widget.isMobile) FilteringTextInputFormatter.digitsOnly,
            if (widget.showSurfix)
              MaskTextInputFormatter(
                mask: '## | ## | ####',
                type: MaskAutoCompletionType.eager,
                filter: {"#": RegExp(r'[0-9]')},
              ),
            if (widget.doNotAllowSpecialChars ?? false)
              FilteringTextInputFormatter.allow(
                RegExp(r"[a-zA-Z0-9\s@&_,-\.']"),
              ),
               if (widget.forceLowerCase)
              TextInputFormatter.withFunction(
                (oldValue, newValue) => TextEditingValue(
                  text: newValue.text.toLowerCase(),
                  selection: newValue.selection,
                ),
              ),
          ],
          maxLength: widget.maxLength,
          keyboardType: widget.texttype,
          readOnly: widget.readOnly ?? false,
          decoration: InputDecoration(
            contentPadding: EdgeInsets.symmetric(
              vertical: 12, 
              horizontal: 15,
            ),
            isCollapsed: false,
            filled: true,
            fillColor: widget.fillcolor ?? Colors.black.withOpacity(0.1),
            errorText: _isValid ? null : _errorMessage,
            suffixIcon: widget.showSurfix
                ? IconButton(
                    icon: const Icon(
                      Icons.calendar_month_rounded,
                      color: AppColors.secondary_color,
                    ),
                    onPressed: () async {
                      final pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (pickedDate != null) {
                        setState(() {
                          widget.textEditingController.text =
                              DateFormat('dd | MM | yyyy').format(pickedDate);
                        });
                      }
                      if (widget.toChanged != null) {
                        widget.toChanged!(widget.textEditingController.text);
                      }
                      if (widget.validator != null) {
                        _errorMessage = widget
                            .validator!(widget.textEditingController.text);
                        _isValid = _errorMessage == null;
                      }
                    },
                  )
                : null,
            hintText: widget.placeholder,
            hintStyle: GoogleFonts.nunito(color: Colors.black),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                widget.borderRadius ?? 8.0,
              ),
              borderSide: BorderSide(
                color: AppColors.primary_color, 
                width: 2.0,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                widget.borderRadius ?? 8.0,
              ),
              borderSide: BorderSide.none,
            ),
            counterText: '',
          ),
          onChanged: (value) {
            setState(() {
              if (widget.validator != null) {
                _errorMessage = widget.validator!(value);
                _isValid = _errorMessage == null;
              }
            });
            if (widget.toChanged != null) {
              widget.toChanged!(value);
            }
          },
        ),
      ),
    );
  }
}