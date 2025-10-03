import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl/intl.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:image_picker/image_picker.dart';
import 'package:who_we/controllers/UserController.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_constance.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/custom_dialog_box.dart';
import 'package:who_we/utils/fileUploadBottomModal.dart';
import 'package:who_we/utils/keyboardActionUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/textFieldUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/otpSubmit.dart';
import 'package:who_we/view/pg/model/profile_model.dart';
import 'package:who_we/view/pg/state_management/pg_detail_state.dart';
import 'package:who_we/viewmodal/viewProfile_view_modal.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:who_we/widgets/customLoader.dart';
import '../utils/validators.dart';

class CustomCacheManager {
  static final instance = CacheManager(
    Config(
      'customCacheKey',
      stalePeriod: const Duration(days: 1),
      maxNrOfCacheObjects: 20,
    ),
  );
}

class Profile extends ConsumerStatefulWidget {
  final String role;
  final int? tabValue;
  final bool? isAccount;

  Profile({super.key, required this.role, this.tabValue, this.isAccount});

  @override
  ConsumerState<Profile> createState() => _ProfileState();
}

class _ProfileState extends ConsumerState<Profile>
    with SingleTickerProviderStateMixin {
  File? _image;

  bool isLoading = false;
  int? _selectedTab = 1;
  ViewProfileResponse? viewprofile;
  bool isEdit = false;
  bool isAddressEdit = false;
  bool _isLoading = false;

  TextEditingController _emailController = TextEditingController();
  String _mobile = "";
  TextEditingController _address1Controller = TextEditingController();
  TextEditingController _address2Controller = TextEditingController();
  TextEditingController _cityController = TextEditingController();
  TextEditingController _stateController = TextEditingController();
  TextEditingController _countryController = TextEditingController();
  TextEditingController _pincodeAController = TextEditingController();
  TextEditingController controller = TextEditingController();
  String? profileImage;
  bool _isNonEdit = true;
  String governmentProof = "";
  File? _pickedFile;
  int? userId;
  String? _wowId;
  TextEditingController _phoneNumberController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  double latitudeL = 0.0;
  double longitudeL = 0.0;
  Marker? marker;
  late GoogleMapController mapController;
  bool _isMapInteracting = false;
  double _mapHeight = 250.0;
  FocusNode _focusNode = FocusNode();
  int? selectedId;

  bool _visible = true;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _getProfileData();
  }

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
          markerId: const MarkerId('current-location'),
          position: LatLng(latitudeL, longitudeL),
          draggable: true,
          onDragEnd: _onMarkerDragEnd,
        );
      });
    }
  }

  void _onMarkerDragEnd(LatLng newPosition) async {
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
      print('Latitude: $lat, Longitude: $lng');
      List<Placemark>? placemarks = await placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];

        setState(() {
          latitudeL = lat;
          longitudeL = lng;
          _address1Controller.text = place.subThoroughfare ?? "";
          _address2Controller.text =
              place.thoroughfare ?? "" + "" + place.subLocality! ?? "";

          _cityController.text = place.locality ?? "";
          _stateController.text = place.administrativeArea ?? "";
          _countryController.text = place.country ?? "";
          _pincodeAController.text = place.postalCode ?? "";
        });
        ref.read(pgDetailProvider.notifier).validateProfile(
              place.subThoroughfare ?? "",
              place.thoroughfare ?? "" + "" + place.subLocality! ?? "",
              place.locality ?? "",
              place.administrativeArea ?? "",
              place.postalCode ?? "",
              place.country ?? "",
              _firstNameController.text,
              _lastNameController.text,
              _emailController.text,
            );
      } else {
        setState(() {
          _address1Controller.clear();
          _address2Controller.clear();
          _cityController.clear();
          _stateController.clear();
          _countryController.clear();
          _pincodeAController.clear();
        });
      }
    } catch (e) {
      setState(() {
        _address1Controller.clear();
        _address2Controller.clear();
        _cityController.clear();
        _stateController.clear();
        _countryController.clear();
        _pincodeAController.clear();
      });
    }
  }

  @override
  void dispose() {
    if (_wowId == null) {
      _timer.cancel();
    }
    super.dispose();
  }

  Future<void> _getLocation({bool isLoading = true}) async {
    setState(() {
      _isLoading = isLoading;
    });
    try {
      Position position = await _determinePosition();
      double latitude = position.latitude;
      double longitude = position.longitude;

      mapController.animateCamera(
        CameraUpdate.newLatLng(LatLng(latitude, longitude)),
      );

      setState(() {
        marker = Marker(
          markerId: const MarkerId('current-location'),
          position: LatLng(latitude, longitude),
          draggable: true,
          onDragEnd: _onMarkerDragEnd,
        );
      });

      _updateLocationDetails(latitude, longitude);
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
      await Future.delayed(const Duration(seconds: 1));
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

  final CameraPosition _initialPosition = const CameraPosition(
    target: LatLng(0.0, 0.0),
    zoom: 14.0,
  );

  _getProfileData({bool isLoading = true}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _isLoading = isLoading;
      if (widget.tabValue != null) {
        _selectedTab = widget.tabValue;
      }
    });

    await WebService.viewProfile(context).then((value) {
      setState(() {
        viewprofile = value;
        _onDataBindUserDetails(value);
        CustomCacheManager.instance.emptyCache();
      });
      setState(() {
        prefs.setInt(
            "subcription_id", value.data!.userdetails!.subscriptionPlanId ?? 0);
        _isLoading = false;
      });
    });
  }

  Future<void> _onDataBindUserDetails(ViewProfileResponse value) async {
    final userdetails = value.data!.userdetails;
    final addressDetails = value.data!.locationdetails;
    setState(() {
      userId = userdetails!.id!;
      profileImage = (userdetails.profileImages != null &&
              userdetails.profileImages!.isNotEmpty)
          ? userdetails.profileImages
          : null;
      userdetails.email != null
          ? _emailController.text = "${userdetails.email}"
          : '';
      _firstNameController.text = userdetails.firstName ?? "";
      _lastNameController.text = userdetails.lastName ?? "";
      _wowId = '${userdetails.whoweId ?? ""}';
      addressDetails!.address1 != null
          ? _address1Controller.text = "${addressDetails.address1}"
          : '';
      addressDetails.address2 != null
          ? _address2Controller.text = "${addressDetails.address2}"
          : '';
      addressDetails.city != null
          ? _cityController.text = "${addressDetails.city}"
          : '';
      addressDetails.state != null
          ? _stateController.text = "${addressDetails.state}"
          : '';
      addressDetails.country != null
          ? _countryController.text = "${addressDetails.country}"
          : '';
      latitudeL = double.tryParse(addressDetails.latitude.toString()) ?? 0.0;
      longitudeL = double.tryParse(addressDetails.longitude.toString()) ?? 0.0;
      userdetails.mobileNo != null ? _mobile = "${userdetails.mobileNo}" : '';
      addressDetails.pincodeL != null
          ? _pincodeAController.text = "${addressDetails.pincodeL}"
          : '';
      // saveUserDetails(userdetails);
    });
    await Future.delayed(Duration.zero);
    ref.read(pgDetailProvider.notifier).setProfile(ProfileModel(
          doorNo: addressDetails?.address1 ?? '',
          street: addressDetails?.address2 ?? '',
          city: addressDetails?.city ?? '',
          state: addressDetails?.state ?? '',
          country: addressDetails?.country ?? '',
          pincode: addressDetails?.pincodeL ?? '',
          firstName: userdetails?.firstName ?? '',
          lastName: userdetails?.lastName ?? '',
          email: userdetails?.email ?? '',
        ));
    if (_wowId == null) {
      _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
        setState(() {
          _visible = !_visible;
        });
      });
    }
  }

  Future<void> saveUserDetails(Userdetails newUserDetails) async {
    final prefs = await SharedPreferences.getInstance();
    String? existingData = prefs.getString('user_details');

    Map<String, dynamic> fullData = {};

    if (existingData != null) {
      fullData = jsonDecode(existingData);
    }

    fullData['userdetails'] = newUserDetails;

    await prefs.setString('user_details', jsonEncode(fullData));
    print(jsonDecode(prefs.getString('user_details') ?? ''));
  }

  Future<void> _getImage(ImageSource source) async {
    XFile? pickedFile = await _picker.pickImage(source: source);

    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
        profileImage = null;
        CustomCacheManager.instance.emptyCache();
      }
    });
  }

  _getImageSource(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  _getImage(ImageSource.gallery);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: () {
                  _getImage(ImageSource.camera);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('Remove Profile Picture'),
                onTap: () {
                  _removeProfilePicture();
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  _removeProfilePicture() async {
    setState(() {
      _image = null;
      profileImage = viewprofile?.data?.userdetails?.profileImages != null &&
              viewprofile!.data!.userdetails!.profileImages!.isNotEmpty
          ? ''
          : null;
    });
  }

  void _fileUploadBottomModal(BuildContext context) {
    showModalBottomSheet(
        // useRootNavigator: true,
        barrierColor: Colors.black.withOpacity(0.8),
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(0.0)), // Set border radius
        ),
        builder: (BuildContext context) {
          return FileUpload1(
            onFilePicked: (file) {
              _getLocation();
              setState(() {
                _pickedFile = file;

                _isNonEdit = false;
              });
            },
            onIdSelected: (id) {
              // Store the selected ID when it changes
              // selectedId = id;
              // You can also store it in your state if needed
              setState(() {
                selectedId =
                    id; // Uncomment if you have this variable in your state
              });
            },
            isProfile: true,
            title: 'Upload Your ID Proof',
            title1: '',
          );
        });
  }

  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    final screen_height = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text(
              'My Profile',
              style: TextStyle(fontSize: 20),
            ),
            Text(
              "  (${widget.role})",
              style: AppTextStyles.userName(),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        leading: IconButton(
            onPressed: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return NewDashBoard(
                          isRegistered: true,
                          isTenant: widget.role.toLowerCase() == 'tenant',
                          isOwner: widget.role.toLowerCase() == 'owner');
                    },
                  ),
                  (route) => false,
                ),
            icon: const Icon(Icons.arrow_back_ios)),
      ),
      body: _isLoading
          ? const CustomLoader()
          : GestureDetector(
              onVerticalDragUpdate: (details) {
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
                    ? const NeverScrollableScrollPhysics()
                    : const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: AppColors.app_primary_color)),
                        child: Column(
                          children: [
                            const SizedBox(
                              height: 20,
                            ),
                            Container(
                              color: Colors.white,
                              height: screen_height * 0.13,
                              child: Center(
                                child: Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 55,
                                      backgroundColor:
                                          Colors.grey.withOpacity(0.75),
                                      child: CircleAvatar(
                                        radius: 50,
                                        child: _buildProfileImage(),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: GestureDetector(
                                        onTap: () {
                                          _getImageSource(context);
                                        },
                                        child: Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: AppColors.primary_color,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: const Icon(
                                            Icons.add_a_photo,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 15,
                            ),
                            TabBarUtils1(
                              onTabSelected: (int index) {
                                setState(() {
                                  _selectedTab = index;
                                  _getProfileData(isLoading: false);
                                });
                              },
                              title_01: "Profile info",
                              title_02: "Address details",
                              icon_01:
                                  'assets/icons/hovee_rent_profile_info.svg',
                              icon_02: 'assets/icons/hovee_rent_address.svg',
                              currentIndex: _selectedTab!,
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Card(
                              elevation: 0,
                              shadowColor: Colors.white,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 14),
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0XFF000000)
                                            .withOpacity(0.4),
                                        spreadRadius: 0,
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]),
                                child: _selectedTab == 1
                                    ? Column(
                                        children: [
                                          UnderlineTextField(
                                            isEmail: true,
                                            initialValue:
                                                _firstNameController.text,
                                            doNotAllowSpecialChars: true,
                                            isEdit: false,
                                            textEditingController:
                                                _firstNameController,
                                            labelText: 'First Name',
                                            fillColor: Colors.white,
                                            onchanged: (p0) {
                                              ref
                                                  .read(
                                                      pgDetailProvider.notifier)
                                                  .validateProfile(
                                                    _address1Controller.text,
                                                    _address2Controller.text,
                                                    _cityController.text,
                                                    _stateController.text,
                                                    _pincodeAController.text,
                                                    _countryController.text,
                                                    _firstNameController.text,
                                                    _lastNameController.text,
                                                    _emailController.text,
                                                  );
                                            },
                                            texttype: TextInputType.name,
                                            showSurfix: false,
                                          ),
                                          const SizedBox(
                                            height: 10,
                                          ),
                                          UnderlineTextField(
                                            isEmail: true,
                                            initialValue:
                                                _lastNameController.text,
                                            showSurfix: false,
                                            doNotAllowSpecialChars: true,
                                            isEdit: false,
                                            textEditingController:
                                                _lastNameController,
                                            fillColor: Colors.white,
                                            labelText: 'Last Name',
                                            texttype: TextInputType.name,
                                            onchanged: (p0) {
                                              ref
                                                  .read(
                                                      pgDetailProvider.notifier)
                                                  .validateProfile(
                                                    _address1Controller.text,
                                                    _address2Controller.text,
                                                    _cityController.text,
                                                    _stateController.text,
                                                    _pincodeAController.text,
                                                    _countryController.text,
                                                    _firstNameController.text,
                                                    _lastNameController.text,
                                                    _emailController.text,
                                                  );
                                            },
                                          ),
                                          const SizedBox(
                                            height: 10,
                                          ),
                                          UnderlineTextField(
                                            isEmail: true,
                                            initialValue: _emailController.text,
                                            showSurfix: false,
                                            isEdit: false,
                                            doNotAllowSpecialChars: true,
                                            fillColor: Colors.white,
                                            labelText: 'Email ID',
                                            textEditingController:
                                                _emailController,
                                            texttype:
                                                TextInputType.emailAddress,
                                            onchanged: (p0) {
                                              ref
                                                  .read(
                                                      pgDetailProvider.notifier)
                                                  .validateProfile(
                                                    _address1Controller.text,
                                                    _address2Controller.text,
                                                    _cityController.text,
                                                    _stateController.text,
                                                    _pincodeAController.text,
                                                    _countryController.text,
                                                    _firstNameController.text,
                                                    _lastNameController.text,
                                                    _emailController.text,
                                                  );
                                            },
                                          ),
                                          const SizedBox(
                                            height: 10,
                                          ),
                                          UnderlineTextField(
                                            isEmail: false,
                                            initialValue: _mobile,
                                            isEdit: true,
                                            showSurfix: true,
                                            labelText: 'Phone Number',
                                            fillColor: !_isNonEdit
                                                ? Colors.white
                                                : const Color(0XFFE3E5EB),
                                            onchanged: (String value) {},
                                            texttype: TextInputType.phone,
                                            onMobileEdit: _triggerOtp,
                                            // onDatePick:  _triggerOtp() ,
                                          ),
                                          const SizedBox(
                                            height: 10,
                                          ),
                                        ],
                                      )
                                    : _selectedTab == 2
                                        ? Column(
                                            children: [
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  GestureDetector(
                                                    onTap: () {
                                                      _getLocation(
                                                          isLoading: false);
                                                    },
                                                    child: Text(
                                                      "Use my current location",
                                                      style: GoogleFonts.nunito(
                                                        fontSize: 14,
                                                        decoration:
                                                            TextDecoration
                                                                .underline,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: AppColors
                                                            .app_primary_color,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    height: 10,
                                                  ),
                                                  placesAutoCompleteTextField(),
                                                  const SizedBox(
                                                    height: 10,
                                                  ),
                                                  Stack(
                                                    children: [
                                                      Container(
                                                        height:
                                                            MediaQuery.sizeOf(
                                                                        context)
                                                                    .height *
                                                                0.20,
                                                        width: MediaQuery.of(
                                                                context)
                                                            .size
                                                            .width,
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          border: Border.all(
                                                            color: AppColors
                                                                .secondary_color
                                                                .withOpacity(
                                                                    0.3),
                                                            width: 1,
                                                          ),
                                                          borderRadius:
                                                              const BorderRadius
                                                                  .all(Radius
                                                                      .circular(
                                                                          8.0)),
                                                        ),
                                                        child: ClipRRect(
                                                          borderRadius:
                                                              const BorderRadius
                                                                  .all(Radius
                                                                      .circular(
                                                                          8.0)),
                                                          child: GoogleMap(
                                                            initialCameraPosition:
                                                                _initialPosition,
                                                            mapType:
                                                                MapType.normal,
                                                            onMapCreated:
                                                                _onMapCreated,
                                                            zoomGesturesEnabled:
                                                                true,
                                                            scrollGesturesEnabled:
                                                                true,
                                                            compassEnabled:
                                                                true,
                                                            rotateGesturesEnabled:
                                                                true,
                                                            mapToolbarEnabled:
                                                                true,
                                                            tiltGesturesEnabled:
                                                                true,
                                                            gestureRecognizers:
                                                                <Factory<
                                                                    OneSequenceGestureRecognizer>>[
                                                              new Factory<
                                                                  OneSequenceGestureRecognizer>(
                                                                () =>
                                                                    new EagerGestureRecognizer(),
                                                              ),
                                                            ].toSet(),
                                                            zoomControlsEnabled:
                                                                false,
                                                            // Disable default zoom controls
                                                            markers:
                                                                marker != null
                                                                    ? {marker!}
                                                                    : {},
                                                            onTap: (LatLng
                                                                position) {
                                                              setState(() {
                                                                marker = Marker(
                                                                  markerId:
                                                                      const MarkerId(
                                                                          'selected-location'),
                                                                  position:
                                                                      position,
                                                                  draggable:
                                                                      true,
                                                                  onDragEnd:
                                                                      _onMarkerDragEnd,
                                                                );
                                                                _updateLocationDetails(
                                                                    position
                                                                        .latitude,
                                                                    position
                                                                        .longitude);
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
                                                              heroTag: 'fab1',
                                                              backgroundColor:
                                                                  AppColors
                                                                      .secondary_color,
                                                              onPressed: () {
                                                                _zoomIn();
                                                              },
                                                              child: const Icon(
                                                                Icons.zoom_in,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                              mini: true,
                                                            ),
                                                            const SizedBox(
                                                                height: 10),
                                                            FloatingActionButton(
                                                              heroTag: 'fab2',
                                                              backgroundColor:
                                                                  AppColors
                                                                      .secondary_color,
                                                              onPressed: () {
                                                                _zoomOut();
                                                              },
                                                              child: const Icon(
                                                                Icons.zoom_out,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                              mini: true,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(
                                                height: 10,
                                              ),
                                              UnderlineTextField(
                                                isEmail: false,
                                                showSurfix: false,
                                                onchanged: (p0) {
                                                  ref
                                                      .read(pgDetailProvider
                                                          .notifier)
                                                      .validateProfile(
                                                        _address1Controller
                                                            .text,
                                                        _address2Controller
                                                            .text,
                                                        _cityController.text,
                                                        _stateController.text,
                                                        _pincodeAController
                                                            .text,
                                                        _countryController.text,
                                                        _firstNameController
                                                            .text,
                                                        _lastNameController
                                                            .text,
                                                        _emailController.text,
                                                      );
                                                },
                                                initialValue:
                                                    _address1Controller.text,
                                                isEdit: false,
                                                textEditingController:
                                                    _address1Controller,
                                                // controller: _controllerFirstName,
                                                hintText: 'Enter Door No',
                                                labelText: 'Door No',
                                                fillColor: Colors.white,
                                                doNotAllowSpecialChars: false,
                                                texttype:
                                                    TextInputType.streetAddress,
                                              ),
                                              const SizedBox(
                                                height: 10,
                                              ),
                                              UnderlineTextField(
                                                isEmail: false,
                                                initialValue:
                                                    _address2Controller.text,
                                                showSurfix: false,
                                                isEdit: false,
                                                hintText: 'Enter Street Name',
                                                textEditingController:
                                                    _address2Controller,
                                                fillColor: Colors.white,
                                                // controller: _controllerFirstName,
                                                labelText: 'Street',
                                                texttype:
                                                    TextInputType.streetAddress,
                                                onchanged: (p0) {
                                                  ref
                                                      .read(pgDetailProvider
                                                          .notifier)
                                                      .validateProfile(
                                                        _address1Controller
                                                            .text,
                                                        _address2Controller
                                                            .text,
                                                        _cityController.text,
                                                        _stateController.text,
                                                        _pincodeAController
                                                            .text,
                                                        _countryController.text,
                                                        _firstNameController
                                                            .text,
                                                        _lastNameController
                                                            .text,
                                                        _emailController.text,
                                                      );
                                                },
                                              ),
                                              const SizedBox(
                                                height: 10,
                                              ),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  SizedBox(
                                                    width:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .width *
                                                            0.5,
                                                    child: UnderlineTextField(
                                                      showSurfix: false,
                                                      initialValue:
                                                          _cityController.text,
                                                      isEdit: false,
                                                      hintText: 'Enter City',
                                                      textEditingController:
                                                          _cityController,
                                                      fillColor: Colors.white,
                                                      // controller: _controllerFirstName,
                                                      labelText: 'City',
                                                      onchanged: (p0) {
                                                        ref
                                                            .read(
                                                                pgDetailProvider
                                                                    .notifier)
                                                            .validateProfile(
                                                              _address1Controller
                                                                  .text,
                                                              _address2Controller
                                                                  .text,
                                                              _cityController
                                                                  .text,
                                                              _stateController
                                                                  .text,
                                                              _pincodeAController
                                                                  .text,
                                                              _countryController
                                                                  .text,
                                                              _firstNameController
                                                                  .text,
                                                              _lastNameController
                                                                  .text,
                                                              _emailController
                                                                  .text,
                                                            );
                                                      },
                                                      texttype: TextInputType
                                                          .streetAddress,
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    width:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .width *
                                                            0.33,
                                                    child: UnderlineTextField(
                                                      initialValue:
                                                          _stateController.text,
                                                      isEdit: false,
                                                      showSurfix: false,
                                                      textEditingController:
                                                          _stateController,
                                                      // controller: _controllerFirstName,
                                                      labelText: 'State',
                                                      hintText: 'Enter State',
                                                      texttype: TextInputType
                                                          .streetAddress,
                                                      fillColor: Colors.white,
                                                      onchanged: (p0) {
                                                        ref
                                                            .read(
                                                                pgDetailProvider
                                                                    .notifier)
                                                            .validateProfile(
                                                              _address1Controller
                                                                  .text,
                                                              _address2Controller
                                                                  .text,
                                                              _cityController
                                                                  .text,
                                                              _stateController
                                                                  .text,
                                                              _pincodeAController
                                                                  .text,
                                                              _countryController
                                                                  .text,
                                                              _firstNameController
                                                                  .text,
                                                              _lastNameController
                                                                  .text,
                                                              _emailController
                                                                  .text,
                                                            );
                                                      },
                                                    ),
                                                  )
                                                ],
                                              ),
                                              const SizedBox(
                                                height: 10,
                                              ),
                                              UnderlineTextField(
                                                isEmail: false,
                                                initialValue:
                                                    _countryController.text,
                                                isEdit: false,
                                                showSurfix: false,
                                                textEditingController:
                                                    _countryController,
                                                // controller: _controllerFirstName,
                                                labelText: 'Country',
                                                hintText: 'Enter Country',
                                                fillColor: Colors.white,
                                                onchanged: (p0) {
                                                  ref
                                                      .read(pgDetailProvider
                                                          .notifier)
                                                      .validateProfile(
                                                        _address1Controller
                                                            .text,
                                                        _address2Controller
                                                            .text,
                                                        _cityController.text,
                                                        _stateController.text,
                                                        _pincodeAController
                                                            .text,
                                                        _countryController.text,
                                                        _firstNameController
                                                            .text,
                                                        _lastNameController
                                                            .text,
                                                        _emailController.text,
                                                      );
                                                },
                                                texttype:
                                                    TextInputType.streetAddress,
                                              ),
                                              const SizedBox(
                                                height: 10,
                                              ),
                                              UnderlineTextField(
                                                isEmail: false,
                                                initialValue:
                                                    _pincodeAController.text,
                                                isEdit: false,
                                                showSurfix: false,
                                                hintText: 'Enter Pincode',
                                                textEditingController:
                                                    _pincodeAController,
                                                fillColor: Colors.white,
                                                // controller: _controllerFirstName,
                                                labelText: 'Pincode',
                                                onchanged: (p0) {
                                                  ref
                                                      .read(pgDetailProvider
                                                          .notifier)
                                                      .validateProfile(
                                                        _address1Controller
                                                            .text,
                                                        _address2Controller
                                                            .text,
                                                        _cityController.text,
                                                        _stateController.text,
                                                        _pincodeAController
                                                            .text,
                                                        _countryController.text,
                                                        _firstNameController
                                                            .text,
                                                        _lastNameController
                                                            .text,
                                                        _emailController.text,
                                                      );
                                                },
                                                texttype: TextInputType.number,
                                              ),
                                            ],
                                          )
                                        : UnderlineTextField(
                                            isEmail: false,
                                            initialValue: _mobile,
                                            isEdit: false,
                                            showSurfix: false,
                                            // controller: _controllerFirstName,
                                            labelText: 'Phone Number',
                                            onchanged: (String value) {},
                                            texttype: TextInputType.phone,
                                          ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      GestureDetector(
                        onTap: () {
                          ref.watch(pgDetailProvider).isValid ||
                                  _image != null ||
                                  (profileImage != null &&
                                      profileImage!.isEmpty)
                              ? _updateProfile(context)
                              : null;
                        },
                        child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 12),
                            decoration: BoxDecoration(
                                color: ref.watch(pgDetailProvider).isValid ||
                                        _image != null ||
                                        (profileImage != null &&
                                            profileImage!.isEmpty)
                                    ? AppColors.app_primary_color
                                    : Colors.grey,
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(5))),
                            child: isLoading
                                ? const SizedBox(
                                    height: 25,
                                    width: 25,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 3,
                                    ),
                                  )
                                : Text(
                                    'Update',
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                      color: Colors.white,
                                    ),
                                  )),
                      ),
                      const SizedBox(
                        height: 30,
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget placesAutoCompleteTextField() {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GooglePlaceAutoCompleteTextField(
        textEditingController: controller,
        googleAPIKey: AppConstants().googleMapApk,
        inputDecoration: InputDecoration(
            hintText: "Search your location",
            filled: true,
            fillColor: const Color.fromRGBO(217, 217, 217, 0.2),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14.0),
              borderSide:
                  const BorderSide(color: Color.fromRGBO(217, 217, 217, 0.2)),
            ),
            suffixIcon: const Icon(Icons.search),
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
                vertical: 9,
                horizontal: MediaQuery.sizeOf(context).width * 0.03),
            constraints: const BoxConstraints(maxHeight: 45)),
        debounceTime: 800,
        countries: const ["in", "QA"],
        isLatLngRequired: true,
        getPlaceDetailWithLatLng: (Prediction prediction) async {
          final latitude = double.parse(prediction.lat!);
          final longitude = double.parse(prediction.lng!);
          mapController.animateCamera(
              CameraUpdate.newLatLng(LatLng(latitude, longitude)));
          setState(() {
            marker = Marker(
              markerId: const MarkerId('selected-location'),
              position: LatLng(latitude, longitude),
              draggable: true,
              onDragEnd: _onMarkerDragEnd,
            );
          });
          await _updateLocationDetails(
              double.parse(prediction.lat!), double.parse(prediction.lng!));
        },
        itemClick: (Prediction prediction) {
          controller.text = prediction.description!;
          controller.selection = TextSelection.fromPosition(
            TextPosition(offset: prediction.description!.length),
          );
          _focusNode.unfocus();
        },
        focusNode: _focusNode,
        showError: true,
        containerHorizontalPadding: 0,
        itemBuilder: (context, index, Prediction prediction) {
          return Container(
            padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(prediction.description ?? "",
                    style: GoogleFonts.nunito(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                Divider(color: Colors.grey.shade300, thickness: 0.5),
              ],
            ),
          );
        },
      ),
    );
  }

  _triggerOtp() async {
    print('triggering');
    setState(() {
      _isLoading = true;
    });
    print('mobilenumber===>$_mobile');
    await WebService.sendOtp(_mobile, context).then((value) {
      if (value.statusCode == 200) {
        setState(() {
          _isLoading = false;
        });
        Get.find<UserController>().setUserOtp(value.data.otp.toString());
        Get.to(
          OtpInputScreen(
            userId: value.data.userId,
            otp: value.data.otp,
            isLogin: false,
            isPhUpdate: () {
              showPhoneNumberDialog(context);
            },
          ),
          transition: Transition.rightToLeft,
          duration: const Duration(milliseconds: 500),
        );
      }
    });
  }

  _updateProfile(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? enrollmentId = await prefs.getInt("2ndEnrollmentId");
    if (ref.watch(pgDetailProvider).isValid ||
        _image != null ||
        (profileImage != null && profileImage!.isEmpty)) {
      try {
        setState(() {
          _isLoading = true;
        });
        await WebService.editProfile(
                _firstNameController.text,
                _mobile,
                _emailController.text,
                _lastNameController.text,
                '',
                _pincodeAController.text,
                _address1Controller.text,
                _address2Controller.text,
                latitudeL.toString(),
                longitudeL.toString(),
                _cityController.text,
                _stateController.text,
                _countryController.text,
                _image != null ? _image!.path : "",
                profileImage != null ? profileImage! : '',
                "",
                context,
                widget.tabValue != null ? enrollmentId : 0,
                _pincodeAController.text)
            .then((value) {
          if (value == 200) {
            setState(() {
              _image = null;
              profileImage = null;
              _isLoading = false;
            });
            SnackBarUtils.showSuccessSnackBar(
                context, "Profile updated succesfully!");
            if (widget.tabValue != null) {
              Navigator.pop(context, true);
            } else {
              widget.isAccount == true
                  ? Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const NewDashBoard(
                              isRegistered: true,
                              isTenant: true,
                              isOwner: false)))
                  : Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Profile(
                          role: widget.role,
                        ),
                      ),
                    );
            }
            setState(() {
              isLoading = false;
            });
          } else {
            print('error ===${value}');
            print("true");
          }
        });
        // }
      } catch (ex) {
        SnackBarUtils.showErrorSnackBar(context, "Something went wrong");
        setState(() {
          isLoading = false;
        });
        return;
      }
      // }
      if (_pickedFile != null) {
        try {
          setState(() {
            _isLoading = true;
          });
          await WebService.editProfile(
                  _firstNameController.text,
                  _mobile,
                  _emailController.text,
                  _lastNameController.text,
                  '',
                  _pincodeAController.text,
                  _address1Controller.text,
                  _address2Controller.text,
                  latitudeL.toString(),
                  longitudeL.toString(),
                  _cityController.text,
                  _stateController.text,
                  _countryController.text,
                  _image != null ? _image!.path : "",
                  profileImage != null ? profileImage! : '',
                  _pickedFile!.path,
                  context,
                  widget.tabValue != null ? enrollmentId : 0,
                  _pincodeAController.text)
              .then((value) {
            if (value == 200) {
              setState(() {
                _image = null;
                profileImage = null;
                _isLoading = false;
              });
              SnackBarUtils.showSuccessSnackBar(
                  context, "Profile updated succesfully!");
              if (widget.tabValue != null) {
                Navigator.pop(context, true);
              } else {
                widget.isAccount == true
                    ? Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const NewDashBoard(
                                isRegistered: true,
                                isTenant: true,
                                isOwner: false)))
                    : Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Profile(
                            role: widget.role,
                          ),
                        ),
                      );
              }
              setState(() {
                isLoading = false;
              });
            } else {
              print('error ===${value}');
              print("true");
            }
          });
          // }
        } catch (ex) {
          SnackBarUtils.showErrorSnackBar(context, "Something went wrong");
          setState(() {
            isLoading = false;
          });
          return;
        }
      } else {
        print("Government ID image not selected");
      }

      ref.read(pgDetailProvider.notifier).setProfile(ProfileModel(
            doorNo: _address1Controller.text,
            street: _address2Controller.text,
            city: _cityController.text,
            state: _stateController.text,
            pincode: _pincodeAController.text,
            country: _countryController.text,
            firstName: _firstNameController.text,
            lastName: _lastNameController.text,
            email: _emailController.text,
          ));
    }
  }

  Widget _buildProfileImage() {
    if (_image != null) {
      return ClipOval(
        child: Image.file(_image!, fit: BoxFit.cover, height: 110, width: 110),
      );
    }

    if (profileImage != null && profileImage!.isNotEmpty) {
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: "${profileImage}",
          fit: BoxFit.cover,
          height: 100,
          width: 110,
          placeholder: (context, url) => const CircularProgressIndicator(),
          errorWidget: (context, url, error) => const CircleAvatar(
              radius: 55,
              backgroundImage: AssetImage('assets/no_profile.jpg')),
        ),
      );
    }

    return const CircleAvatar(
        radius: 55, backgroundImage: AssetImage('assets/no_profile.jpg'));
  }

  //
  void showPhoneNumberDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          title: const Text('Update phone number'),
          content: CustomTextField(
              placeholder: 'enter phone number',
              title: 'Please enter the new number',
              showSurfix: false,
              texttype: TextInputType.phone,
              maxLength: 10,
              isMobile: false,
              textEditingController: _phoneNumberController),
          actions: <Widget>[
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                    color: AppColors.primary_color,
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'Cancel',
                    style:
                        GoogleFonts.nunito(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            InkWell(
              onTap: () {
                if (_phoneNumberController.text.isEmpty) {
                  SnackBarUtils.showErrorSnackBar(
                      context, "Please enter the new number");
                } else
                  _updatePhNo(_phoneNumberController.text, context);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                    color: AppColors.app_primary_color,
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'Submit',
                    style:
                        GoogleFonts.nunito(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ),
            // TextButton(
            //   onPressed: () {
            //     Navigator.of(context).pop(); // Close the dialog
            //   },
            //   child: Text('Cancel'),
            // ),
            // SingleButton(title: 'Submit', onPress: (){
            //   _updatePhNo(_phoneNumberController.text, context);
            // })
            // ElevatedButton(
            //   style: ElevatedButton.styleFrom(
            //       backgroundColor: Colors.white,
            //       foregroundColor: AppColors.secondary_color,
            //       surfaceTintColor: Colors.white),
            //   onPressed: () {
            //     if (_phoneNumberController.text.isEmpty) {
            //       SnackBarUtils.showErrorSnackBar(
            //           context, "Please enter the new number");
            //     } else
            //       _updatePhNo(_phoneNumberController.text, context);

            //     // Navigator.of(context).pop(); // Close the dialog
            //   },
            //   child: Text('Submit'),
            // ),
          ],
        );
      },
    );
  }

  void _updatePhNo(String mobileNo, BuildContext context) async {
    setState(() {
      _isLoading = true;
    });
    if (mobileNo.isEmpty) {
      SnackBarUtils.showErrorSnackBar(
          context, "Please enter the updated phone number");
    } else if (mobileNo.length > 0 && mobileNo.length < 10) {
      SnackBarUtils.showErrorSnackBar(
          context, "Please enter the valid phone number");
    } else
      await WebService.updatePhNo(mobileNo, context).then((value) {
        if (value == 200) {
          showModalBottomSheet(
              isDismissible: false,
              enableDrag: false,
              context: context,
              backgroundColor: Colors.transparent,
              builder: (context) {
                return CustomDialogBox(
                    isRegister: false,
                    title1: 'Phone number',
                    title2: '\nupdated successfully',
                    subtitle: 'subtitle',
                    btnName: 'Ok',
                    // btnName2:'Yes' ,
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pop();
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  Profile(role: widget.role)));
                    },
                    // onTap2: () => Navigator.of(context).pop(true),
                    icon: const Icon(
                      Icons.check,
                      color: Colors.white,
                    ),
                    color: Colors.green,
                    singleBtn: true);
              });
        }
      });
  }
}
//

class UnderlineTextField extends StatefulWidget {
  final String initialValue;
  final bool isEdit;
  final TextEditingController? textEditingController;
  final String labelText;
  Function(String)? onchanged;
  final TextInputType texttype;
  final String? hintText;
  final String? Function(String?)? validator;
  final bool showSurfix;
  Function? onDatePick;
  VoidCallback? onMobileEdit;
  final bool? isDatePicker;
  final bool? doNotAllowSpecialChars;

  //final TextEditingController? textController;
  final bool? less18Years;
  final int? maxChars;
  final bool? onlyNumbers;
  final Color? fillColor;

  // final showValidator;
  final bool isEmail;

  UnderlineTextField({
    super.key,
    required this.initialValue,
    required this.isEdit,
    // required this.controller,
    required this.labelText,
    this.onchanged,
    required this.texttype,
    required this.showSurfix,
    this.onDatePick,
    this.hintText,
    this.onMobileEdit,
    this.doNotAllowSpecialChars,
    this.validator,
    this.isDatePicker,
    this.less18Years,
    this.textEditingController,
    this.maxChars,
    this.onlyNumbers,
    this.fillColor = const Color(0XFFE3E5EB),
    // this.showValidator,
    this.isEmail = false,
  });

  @override
  State<UnderlineTextField> createState() => _UnderlineTextFieldState();
}

class _UnderlineTextFieldState extends State<UnderlineTextField> {
  late List<TextInputFormatter> _inputFormatters;
  bool _isValid = true;
  FocusNode _focusNode = FocusNode();

  String? _errorMessage;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _inputFormatters = [];
    if (widget.showSurfix) {
      if (widget.isEmail) {
      } else {
        _inputFormatters.add(
            // DobInputFormatter()
            MaskTextInputFormatter(
          mask: '##-##-####',
          type: MaskAutoCompletionType.eager,
          filter: {"#": RegExp(r'[0-9]')},
        ));
      }
    }

    if (widget.maxChars != null && widget.maxChars! > 0) {
      _inputFormatters.add(
        LengthLimitingTextInputFormatter(widget.maxChars!),
      );
    }

    if (widget.onlyNumbers != null && widget.onlyNumbers!) {
      _inputFormatters.add(FilteringTextInputFormatter.allow(
        RegExp(r'[0-9]'),
      ));
    }

    if (widget.doNotAllowSpecialChars ?? false) {
      _inputFormatters.add(
        FilteringTextInputFormatter.allow(
          RegExp(r'[a-zA-Z0-9\s@._]'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            widget.labelText,
            style:
                GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 5),
        !widget.isEdit
            ? KeyboardActions(
                disableScroll: true,
                config: KeyboardActionsUtils.getKeyboardActionsConfig(
                  _focusNode,
                  widget.texttype,
                ),
                child: _buildTextFormField(widget.fillColor!),
              )
            : _buildTextFormField(widget.fillColor!),
      ],
    );
  }

  Widget _buildTextFormField(Color fillcolor) {
    return TextFormField(
      textInputAction: TextInputAction.done,
      controller: widget.textEditingController != null
          ? widget.textEditingController
          : TextEditingController(text: widget.initialValue ?? ""),
      style: GoogleFonts.nunito(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: const Color(0XFF515151)),
      keyboardType: widget.texttype,
      readOnly: widget.isEdit,
      onChanged: (value) {
        if (widget.onchanged != null) widget.onchanged!(value);
        setState(() {
          if (widget.validator != null) {
            _errorMessage = widget.validator!(value);
            _isValid = _errorMessage == null;
          }
        });
      },
      inputFormatters: _inputFormatters,
      focusNode: _focusNode,
      decoration: InputDecoration(
        filled: true,
        hintText: widget.hintText,
        fillColor: fillcolor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: const BorderSide(color: Color(0XFFC0C7DB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: const BorderSide(color: Color(0XFFC0C7DB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(5),
          borderSide: const BorderSide(color: Color(0XFFC0C7DB), width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        suffixIcon: widget.showSurfix
            ? IconButton(
                icon: const Icon(Icons.edit_square),
                onPressed: () async {
                  widget.onMobileEdit!();
                },
              )
            : widget.isDatePicker != null && widget.isDatePicker!
                ? IconButton(
                    icon: const Icon(Icons.calendar_month_rounded),
                    onPressed: () async {
                      var pickedDate = await showDatePicker(
                        context: context,
                        initialDate: widget.less18Years ?? false
                            ? DateTime.now()
                                .subtract(const Duration(days: 18 * 365))
                            : DateTime.now(),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (widget.onchanged != null) {
                        widget.onchanged!(
                            DateFormat('dd | MM | yyyy').format(pickedDate!));
                      }
                      if (widget.validator != null) {
                        _errorMessage = widget.validator!(
                            DateFormat('dd | MM | yyyy').format(pickedDate!));
                        _isValid = _errorMessage == null;
                      }
                      setState(() {});
                    },
                  )
                : null,
      ),
    );
  }
}
