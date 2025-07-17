import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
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
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_constance.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/custom_dialog_box.dart';
import 'package:who_we/utils/fileUploadBottomModal.dart';
import 'package:who_we/utils/keyboardActionUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/textFieldUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/otpSubmit.dart';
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

class Profile extends StatefulWidget {
  final String role;
  final int? tabValue;
  final bool? isAccount;
  Profile({super.key, required this.role, this.tabValue,this.isAccount});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> with SingleTickerProviderStateMixin {
  File? _image;
  int changeDp = 0;

  bool isLoading = false;
  int? _selectedTab = 1;
  ViewProfileResponse? viewprofile;
  bool isEdit = false;
  bool isAddressEdit = false;
  bool _isLoading = false;
  String _firstname = "";
  String _lastname = "";
  String _idProof = '';

  TextEditingController _emailController = TextEditingController();
  String _dOB = "";
  String _mobile = "";
  TextEditingController _pincodeController = TextEditingController();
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
  late ViewProfileViewModel _viewProfileViewModel;
  TextEditingController _phoneNumberController = TextEditingController();

  //map attributes

  double latitudeL = 0.0;
  double longitudeL = 0.0;
  Marker? marker;
  late GoogleMapController mapController;
  bool _isMapInteracting = false;
  double _mapHeight = 250.0;
  FocusNode _focusNode = FocusNode();
  int? selectedId ;
  // CustomSegmentedController? _controller ;
   bool _visible = true;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _viewProfileViewModel = ViewProfileViewModel();
    _getProfileData();

    //  _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final ViewProfileResponse? response =
        await _viewProfileViewModel.viewProfile(context);
    if (response != null) {
      _onDataBindUserDetails(response);
    }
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
       print('Latitude: $lat, Longitude: $lng');
      List<Placemark>? placemarks = await placemarkFromCoordinates(lat, lng);

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];

        setState(() {
          _address1Controller.text = place.subThoroughfare ?? "";
          _address2Controller.text =
              place.thoroughfare ?? "" + "" + place.subLocality! ?? "";

          _cityController.text = place.locality ?? "";
          _stateController.text = place.administrativeArea ?? "";
          _countryController.text = place.country ?? "";
          _pincodeAController.text = place.postalCode ?? "";
        });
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

  _getProfileData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _isLoading = true;
      if (widget.tabValue != null) {
        _selectedTab = widget.tabValue;
      }
      //  viewprofile =  Provider.of<ViewProfileViewModel>(context, listen: false).viewProfileResponse;
      //  _onDataBindUserDetails(viewprofile!);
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
   SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = userdetails!.id!;
      profileImage = userdetails.profileImages;
      _firstname = "${userdetails.firstName}";
      _lastname = "${userdetails.lastName}";
      userdetails.email!=null?_emailController.text="${userdetails.email}": '';
      //_emailController.text = "${userdetails.email}";
      // governmentProof = "${userdetails.governmentProof!.name ?? ""}";
      // DateTime dobDate = DateTime.parse(userdetails.dob! ?? "");

      // String formattedDOB = DateFormat('dd-MM-yyyy').format(dobDate);
      // _dOB = "${formattedDOB}";
      // // _mobile = "${userdetails.mobileNo}";
      // _pincodeController.text = "${userdetails.pincode ?? ""}";
      // _idProof = '${userdetails.governmentProofImage ?? ""}';
      selectedId!=null?
      _idProof= selectedId.toString()
      :selectedId=0;
      _wowId = '${userdetails.whoweId   ?? ""}';
       addressDetails!.address1!=null?
      _address1Controller.text = "${addressDetails!.address1}":'';
      addressDetails.address2!=null?
      _address2Controller.text = "${addressDetails.address2}":'';
      addressDetails.city!=null?
      _cityController.text = "${addressDetails.city}":'';
      addressDetails.state!=null?
      _stateController.text = "${addressDetails.state}":'';
      addressDetails.country!=null?
      _countryController.text = "${addressDetails.country}":'';
      userdetails.mobileNo!=null?
      _mobile = "${userdetails.mobileNo}":'';
      addressDetails.pincodeL!=null?
      _pincodeAController.text = "${addressDetails.pincodeL}":'';
        prefs.setString('user_details', jsonEncode(userdetails));
    });
     if (_wowId == null) {
      _timer = Timer.periodic(Duration(milliseconds: 500), (timer) {
        setState(() {
          _visible = !_visible;
        });
      });
    }
  }

  Future<void> _getImage(ImageSource source) async {
    XFile? pickedFile = await _picker.pickImage(source: source);

    setState(() {
      if (pickedFile != null) {
        _image = File(pickedFile.path);
      }
      profileImage = "";
    });
    // File? _byteData = await WebService().cropImage(_image!.path);
    // _byteData = (await WebService().imageCompress(_byteData, _image!.path));
    setState(() {
      // _image = _byteData;
      profileImage = "";
      CustomCacheManager.instance.emptyCache();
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
                leading: Icon(Icons.photo_library),
                title: Text('Choose from Gallery'),
                onTap: () {
                  _getImage(ImageSource.gallery);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text('Take a Photo'),
                onTap: () {
                  _getImage(ImageSource.camera);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.delete),
                title: Text('Remove Profile Picture'),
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
      profileImage = "";
    });

    // Call your API to update the profile picture
    // Assume updateProfilePicture is a method that makes an API call
    // await updateProfilePicture(null);
    await _updateProfile(context);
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
             selectedId = id; // Uncomment if you have this variable in your state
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
    final screen_width = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: CustomAppBarHeader(),
      body: _isLoading
          ? CustomLoader()
          : GestureDetector(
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      // Icon(Icons.remove),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8.0, vertical: 14),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('My Profile',
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 20,
                                    color: Colors.black,
                                  )),
                              // isLoading
                              //     ? SizedBox(
                              //         width: MediaQuery.of(context).size.width,
                              //         child: CustomLoader())
                              //     :
                                   GestureDetector(
                                      onTap: () {
                                        _isNonEdit
                                            ? _fileUploadBottomModal(context)
                                            : _updateProfile(context);
                                      },
                                      child: Container(
                                          padding: const EdgeInsets.all(8.0),
                                          decoration: BoxDecoration(
                                              color: Color(0XFFD0DBFF),
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(5))),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Icon(
                                                Icons.edit_square,
                                                color: Color(0XFF0024A5),
                                                size: 20,
                                              ),
                                              SizedBox(
                                                width: 5,
                                              ),
                                              Text(
                                                _isLoading
                                                    ? "......"
                                                    : !_isNonEdit
                                                        ? "Update"
                                                        : "Edit Profile",
                                                style: GoogleFonts.nunito(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,
                                                  color:
                                                      AppColors.secondary_color,
                                                ),
                                              )
                                            ],
                                          )),
                                    )
                            ]),
                      ),
                      Container(
                        color: Colors.white,
                        height: screen_height * 0.13,
                        child: Center(
                          child: Stack(
                            children: [
                              CircleAvatar(
  radius: 55,
  backgroundColor: Colors.grey.withOpacity(0.75),
  child: CircleAvatar(
    //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
    radius: 50,
    child: _buildProfileImage(),
  ),
),
                              // CircleAvatar(
                              //   radius: 55,
                              //   backgroundColor: Colors.grey.withOpacity(0.75),
                              //   child: CircleAvatar(
                              //     backgroundColor: AppColors.secondary_color
                              //         .withOpacity(0.8),
                              //     radius: 50,
                              //     backgroundImage: _image != null
                              //         ? FileImage(_image!) as ImageProvider
                              //         : null,
                              //     child: _image == null
                              //         ? (viewprofile != null && viewprofile!.data!.userdetails!
                              //                         .profileImages !=
                              //                     null &&
                              //                 viewprofile!.data!.userdetails!
                              //                     .profileImages!.isNotEmpty
                              //             ? CircleAvatar(
                              //                 radius: 50,
                              //                 backgroundImage: CachedNetworkImageProvider(
                              //               viewprofile!
                              //                               .data!
                              //                               .userdetails!
                              //                               .profileImages ??
                              //                           ""),
                              //                 child: ClipRRect(
                              //                   borderRadius:
                              //                       BorderRadius.circular(50),
                              //                 ),
                              //               )
                              //             : Icon(
                              //                 Icons.person,
                              //                 color: Colors.white,
                              //               ))
                              //         : null,
                              //   ),
                              // ),
                              if (!_isNonEdit)
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        changeDp++;
                                      });
                                      _getImageSource(context);
                                    },
                                    child: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary_color,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Icon(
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
                      Center(
                        child: Text(
                          "${widget.role} Profile",
                          style: AppTextStyles.userName(),
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                       _wowId == null || _wowId == ""
          ? AnimatedOpacity(
              opacity: _visible ? 1.0 : 0.0,
              duration: Duration(milliseconds: 500),
              child: Text(
                "hovee ID Not Ready",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.secondary_color,
                ),
              ),
            )
          : RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "ID : ",
                    style: AppTextStyles.heading14BlackMedium,
                  ),
                  TextSpan(
                    text: "$_wowId",
                    style: AppTextStyles.heading14BlackMedium,
                  ),
                ],
              ),
            ),
                      // Center(
                      //   child: RichText(
                      //     text: TextSpan(
                      //       children: [
                      //         TextSpan(
                      //           text: "ID : ",
                      //           style: AppTextStyles.heading14BlackMedium,
                      //         ),
                      //         TextSpan(
                      //           text: "$_wowId",
                      //           style: AppTextStyles.heading14BlackMedium,
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      //   // child: Text(
                      //   //   "${_wowId}",
                      //   //   style: GoogleFonts.nunito(
                      //   //       fontSize: 16,
                      //   //       fontWeight: FontWeight.w700,
                      //   //       color: AppColors.primary_color),
                      //   // ),
                      // ),
                      SizedBox(
                        height: 10,
                      ),
                      TabBarUtils1(
                        onTabSelected: (int index) {
                          setState(() {
                            _selectedTab = index;
                            _getProfileData();
                          });
                        },
                        title_01: "Profile info",
                        title_02: "Address details",
                        icon_01: 'assets/icons/hovee_rent_profile_info.svg',
                        icon_02: 'assets/icons/hovee_rent_address.svg',
                        currentIndex: _selectedTab!,
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Card(
                        elevation: 10.0,
                        shadowColor: Colors.white,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10, vertical: 14),
                          decoration: BoxDecoration(
                              color: Color(0XFFF9FAFF),
                              //       gradient: LinearGradient(
                              // colors: [Color(0XFFC8CEED), Color(0XFFC8CEED)],
                              // begin: Alignment.topLeft,
                              // end: Alignment.bottomRight),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0XFF000000).withOpacity(0.4),
                                  spreadRadius: 0,
                                  blurRadius: 4,
                                  offset: Offset(
                                      0, 2), // changes position of shadow
                                ),
                              ]),
                          child: _selectedTab == 1
                              ? Column(
                                  children: [
                                    UnderlineTextField(
                                      initialValue: _firstname,
                                      doNotAllowSpecialChars: true,
                                      isEdit: true,
                                      // controller: _controllerFirstName,
                                      labelText: 'First Name',
                                      onchanged: (String value) {
                                        setState(() {
                                          _firstname = value;
                                        });
                                      },
                                      texttype: TextInputType.name,
                                      showSurfix: false,
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    UnderlineTextField(
                                      initialValue: _lastname,
                                      showSurfix: false,
                                      doNotAllowSpecialChars: true,
                                      isEdit: true,
                                      // controller: _controllerFirstName,
                                      labelText: 'Last Name',
                                      texttype: TextInputType.name,
                                      onchanged: (String value) {
                                        setState(() {
                                          _lastname = value;
                                        });
                                      },
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    UnderlineTextField(
                                      initialValue: _emailController.text,
                                      showSurfix: false,
                                      isEdit: _isNonEdit,
                                      doNotAllowSpecialChars: true,
                                      fillColor: !_isNonEdit ? Colors.white : Color(0XFFE3E5EB),
                                      // controller: _controllerFirstName,
                                      labelText: 'Email ID',
                                      textEditingController: _emailController,
                                      // onchanged: (String value) {
                                      //   setState(() {
                                      //     _email = value;
                                      //   });
                                      // },
                                      texttype: TextInputType.emailAddress,
                                      // showValidator: (value) {
                                      //   if (value == null || value.isEmpty) {
                                      //     return 'Please enter some text';
                                      //   }
                                      //   return null;
                                      // },
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    // UnderlineTextField(
                                    //   initialValue: _dOB,
                                    //   isEdit: true,
                                    //   showSurfix: false,
                                    //   isDatePicker: !_isNonEdit ? true : false,
                                    //   validator: Validators.birthDateValidator,
                                    //   // controller: _controllerFirstName,
                                    //   less18Years: true,
                                    //      fillColor: !_isNonEdit ? Colors.white : Color(0XFFE3E5EB),
                                    //   labelText: 'Date of Birth',
                                    //   onchanged: (String value) {
                                    //     print('value12345=====>${value}');

                                    //     DateTime parsedDate =
                                    //         DateFormat("dd | MM | yyyy")
                                    //             .parse(value);

                                    //     String formattedDOB =
                                    //         DateFormat('dd-MM-yyyy')
                                    //             .format(parsedDate);
                                    //     _dOB = "${formattedDOB}";

                                    //     // _dOB = value;
                                    //     setState(() {});
                                    //   },
                                    //   onDatePick: (String value) {
                                    //     DateTime parsedDate =
                                    //         DateFormat("dd | MM | yyyy")
                                    //             .parse(value);

                                    //     String formattedDOB =
                                    //         DateFormat('dd-MM-yyyy')
                                    //             .format(parsedDate);
                                    //     _dOB = "${formattedDOB}";
                                    //     //_dOB = value;
                                    //     setState(() {});
                                    //   },
                                    //   texttype: TextInputType.datetime,
                                    // ),
                                    // SizedBox(
                                    //   height: 10,
                                    // ),
                                    UnderlineTextField(
                                      initialValue: _mobile,
                                      isEdit: true,
                                      showSurfix: true,
                                      labelText: 'Phone Number',
                                         fillColor: !_isNonEdit ? Colors.white : Color(0XFFE3E5EB),
                                      onchanged: (String value) {},
                                      texttype: TextInputType.phone,
                                      onMobileEdit: _triggerOtp,
                                      // onDatePick:  _triggerOtp() ,
                                    ),
                                    // SizedBox(
                                    //   height: 10,
                                    // ),
                                    // UnderlineTextField(
                                    //   initialValue: _idProof,
                                    //   showSurfix: false,
                                    //   isEdit: _isNonEdit,
                                    //   // controller: _controllerFirstName,
                                    //   labelText: 'ID proof',
                                    //   onchanged: (String value) {
                                    //     setState(() {
                                    //       _idProof = value;
                                    //     });
                                    //   },
                                    //   texttype: TextInputType.emailAddress,
                                    // ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    // UnderlineTextField(
                                    //   showSurfix: false,
                                    //   initialValue: _pincodeController.text,
                                    //   isEdit: _isNonEdit,
                                    //   textEditingController: _pincodeController,
                                    //   onlyNumbers: true,
                                    //   maxChars: 10,
                                    //      fillColor: !_isNonEdit ? Colors.white : Color(0XFFE3E5EB),
                                    //   // controller: _controllerFirstName,
                                    //   labelText: 'Pincode',
                                    //   // onchanged: (String value) {
                                    //   //   setState(() {
                                    //   //     _pincode = value;
                                    //   //   });
                                    //   // },
                                    //   texttype: TextInputType.number,
                                    // ),
                                    // SizedBox(
                                    //   height: 10,
                                    // ),
                                    // UnderlineTextField(
                                    //   showSurfix: false,
                                    //   initialValue: governmentProof,
                                    //   isEdit: true,
                                    //   // controller: _controllerFirstName,
                                    //   labelText: 'ID Proof',
                                    //   onchanged: (String value) {
                                    //     // setState(() {
                                    //     //   _pincode = value;
                                    //     // });
                                    //   },
                                    //   texttype: TextInputType.emailAddress,
                                    // )
                                  ],
                                )
                              : _selectedTab == 2
                                  ? Column(
                                      children: [
                                        Visibility(
                                            visible: !_isNonEdit,
                                            child: Column(
                                              children: [
                                                placesAutoCompleteTextField(),
                                                SizedBox(
                                                  height: 10,
                                                ),
                                                Stack(
                                                  children: [
                                                    Container(
                                                      height: MediaQuery.sizeOf(
                                                                  context)
                                                              .height *
                                                          0.25,
                                                      width:
                                                          MediaQuery.of(context)
                                                              .size
                                                              .width,
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        border: Border.all(
                                                          color: AppColors
                                                              .secondary_color
                                                              .withOpacity(0.3),
                                                          width: 1,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius.all(
                                                                Radius.circular(
                                                                    8.0)),
                                                      ),
                                                      child: ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.all(
                                                                Radius.circular(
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
                                                          compassEnabled: true,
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
                                                              false, // Disable default zoom controls
                                                          markers:
                                                              marker != null
                                                                  ? {marker!}
                                                                  : {},
                                                          onTap: (LatLng
                                                              position) {
                                                            setState(() {
                                                              marker = Marker(
                                                                markerId: MarkerId(
                                                                    'selected-location'),
                                                                position:
                                                                    position,
                                                                draggable: true,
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
                                                            backgroundColor:
                                                                AppColors
                                                                    .secondary_color,
                                                            onPressed: () {
                                                              _zoomIn();
                                                            },
                                                            child: Icon(
                                                              Icons.zoom_in,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                            mini: true,
                                                          ),
                                                          SizedBox(height: 10),
                                                          FloatingActionButton(
                                                            backgroundColor:
                                                                AppColors
                                                                    .secondary_color,
                                                            onPressed: () {
                                                              _zoomOut();
                                                            },
                                                            child: Icon(
                                                              Icons.zoom_out,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                            mini: true,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            )),
                                        UnderlineTextField(
                                          showSurfix: false,
                                          initialValue:
                                              _address1Controller.text,
                                          isEdit: _isNonEdit,
                                          textEditingController:
                                              _address1Controller,
                                          // controller: _controllerFirstName,
                                          labelText: 'Door No',
                                             fillColor: !_isNonEdit ? Colors.white : Color(0XFFE3E5EB),
                                          // onchanged: (String value) {
                                          //   setState(() {
                                          //     _address1 = value;
                                          //   });
                                          // },
                                          doNotAllowSpecialChars: false,
                                          texttype: TextInputType.streetAddress,
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        UnderlineTextField(
                                          initialValue:
                                              _address2Controller.text,
                                          showSurfix: false,
                                          isEdit: _isNonEdit,
                                          textEditingController:
                                              _address2Controller,
                                                 fillColor: !_isNonEdit ? Colors.white : Color(0XFFE3E5EB),
                                          // controller: _controllerFirstName,
                                          labelText: 'Street',
                                          texttype: TextInputType.streetAddress,
                                          // onchanged: (String value) {
                                          //   setState(() {
                                          //     _address2 = value;
                                          //   });
                                          // },
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            SizedBox(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.5,
                                              child: UnderlineTextField(
                                                showSurfix: false,
                                                initialValue:
                                                    _cityController.text,
                                                isEdit: _isNonEdit,
                                                textEditingController:
                                                    _cityController,
                                                       fillColor: !_isNonEdit ? Colors.white : Color(0XFFE3E5EB),
                                                // controller: _controllerFirstName,
                                                labelText: 'City',
                                                // onchanged: (String value) {
                                                //   setState(() {
                                                //     _city = value;
                                                //   });
                                                // },
                                                texttype:
                                                    TextInputType.streetAddress,
                                              ),
                                            ),
                                            SizedBox(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.33,
                                              child: UnderlineTextField(
                                                initialValue:
                                                    _stateController.text,
                                                isEdit: _isNonEdit,
                                                showSurfix: false,
                                                textEditingController:
                                                    _stateController,
                                                // controller: _controllerFirstName,
                                                labelText: 'State',
                                                texttype:
                                                    TextInputType.streetAddress,
                                                       fillColor: !_isNonEdit ? Colors.white : Color(0XFFE3E5EB),
                                                // onchanged: (String value) {
                                                //   setState(() {
                                                //     _state = value;
                                                //   });
                                                // },
                                              ),
                                            )
                                          ],
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        UnderlineTextField(
                                          initialValue: _countryController.text,
                                          isEdit: _isNonEdit,
                                          showSurfix: false,
                                          textEditingController:
                                              _countryController,
                                          // controller: _controllerFirstName,
                                          labelText: 'Country',
                                             fillColor: !_isNonEdit ? Colors.white : Color(0XFFE3E5EB),
                                          // onchanged: (String value) {
                                          //   setState(() {
                                          //     _country = value;
                                          //   });
                                          // },
                                          texttype: TextInputType.streetAddress,
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        UnderlineTextField(
                                          initialValue:
                                              _pincodeAController.text,
                                          isEdit: _isNonEdit,
                                          showSurfix: false,
                                          textEditingController:
                                              _pincodeAController,
                                                 fillColor: !_isNonEdit ? Colors.white : Color(0XFFE3E5EB),
                                          // controller: _controllerFirstName,
                                          labelText: 'Pincode',
                                          // onchanged: (String value) {
                                          //   setState(() {
                                          //     _pincodeA = value;
                                          //   });
                                          // },
                                          texttype: TextInputType.number,
                                        ),
                                      ],
                                    )
                                  : UnderlineTextField(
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
                      SizedBox(
                        height: 10,
                      ),

                      // Padding(
                      //   padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      //   child: Align(
                      //     alignment: Alignment.bottomLeft,
                      //     child: Text(
                      //         'Note : You can’t edit first name, last name and ID proof',
                      //         style: GoogleFonts.nunito(
                      //           fontWeight: FontWeight.w500,
                      //           fontSize: 12,
                      //           color: Color(0XFF626262),
                      //         )),
                      //   ),
                      // ),

                      SizedBox(
                        height: 30,
                      ),
                    ],
                  ),
                ),
              ),
            ),
      // bottomNavigationBar: isLoading
      //     ? SizedBox(
      //         width: MediaQuery.of(context).size.width,
      //         child: CustomLoader())
      //     : Padding(
      //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      //         child: CustomButtons(
      //             title:_isLoading
      //     ? "......": !_isNonEdit ? "Update" : "Edit Profile",
      //             buttonTypeOutline: false,
      //             borderPriColor: false,
      //             onPress: () {
      // _isNonEdit
      //     ? _fileUploadBottomModal(context)
      //     : _updateProfile(context);
      //             },
      //             buttonfullwidth: true),
      //       ),
    );
  }

  Widget placesAutoCompleteTextField() {
    return Container(
      height: 60,
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10),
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
        Get.to(
          OtpInputScreen(
            userId: value.data.userId,
            otp: value.data.otp,
            isLogin: false,
            isPhUpdate: () {
              showPhoneNumberDialog(context);
            },
          ),
          transition:
              Transition.rightToLeft, // Choose from various transition options
          duration: Duration(milliseconds: 500),
        );
        // Navigator.push(
        //     context,
        //     MaterialPageRoute(
        //         builder: (context) => OtpInputScreen(
        //               userId: value.data.userId,
        //               otp: value.data.otp,
        //               isLogin: false,
        //               isPhUpdate: () {
        //                 showPhoneNumberDialog(context);
        //               },
        //             )));
        // _otpBottomModal(context, false, value.data.otp);
      }
    });
  }

  //otp

  _updateProfile(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? enrollmentId = await prefs.getInt("2ndEnrollmentId");
    if (_emailController.text.trim() == "") {
      SnackBarUtils.showErrorSnackBar(context, 'Email id is required');
    } else if (Validators.emailValidator(_emailController.text) != null) {
      SnackBarUtils.showErrorSnackBar(
          context, '${Validators.emailValidator(_emailController.text)}');
    } 
    else if (_address1Controller.text.trim() == "") {
      SnackBarUtils.showErrorSnackBar(context, 'Door number is required');
    } else if (_address2Controller.text.trim() == "") {
      SnackBarUtils.showErrorSnackBar(context, 'Street name is required');
    } else if (_cityController.text.trim() == "") {
      SnackBarUtils.showErrorSnackBar(context, 'City name is required');
    } else if (_stateController.text.trim() == "") {
      SnackBarUtils.showErrorSnackBar(context, 'State name is required');
    } else if (_countryController.text.trim() == "") {
      SnackBarUtils.showErrorSnackBar(context, 'City name is required');
    } 
    else {
      if (_pickedFile != null) {
        try {
          setState(() {
            _isLoading = true;
            profileImage = "";
          });
            await WebService.editProfile(
                    _firstname,
                    _mobile,
                    _emailController.text,
                    _lastname,
                    '',
                    _pincodeController.text,
                    _address1Controller.text,
                    _address2Controller.text,
                    _cityController.text,
                    _stateController.text,
                    _countryController.text,
                    _image != null ? _image!.path : "",
                    _pickedFile!.path,
                    context,
                    widget.tabValue != null ? enrollmentId : 0,
                    _pincodeAController.text)
                .then((value) {
              
              if (value == 200) {
                setState(() {
                  _image = null;
                  _isLoading = false;
                });
                SnackBarUtils.showSuccessSnackBar(
                    context, "Profile updated succesfully!");
                if (widget.tabValue != null) {
             
                  Navigator.pop(context, true);
                } else {
                  widget.isAccount==true?         Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => NewDashBoard(
                              isRegistered: true,
                              isTenant: true,
                              isOwner: false))):
                  Navigator.pushReplacement(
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
        // Handle the case where the government ID image is not selected
      }
    }
  }

  Widget _buildProfileImage() {
  // Priority 1: Newly selected image
  if (_image != null) {
    return ClipOval(
      //borderRadius: BorderRadius.circular(80),
      child: Image.file(_image!, fit: BoxFit.cover,
      height: 110,
      width: 110
    ),
    );
  }
  
  // Priority 2: Existing profile image from API
  if (viewprofile?.data?.userdetails?.profileImages?.isNotEmpty ?? false) {
    return ClipOval(
      //borderRadius: BorderRadius.circular(50),
      child: CachedNetworkImage(
       imageUrl: "${viewprofile!.data!.userdetails!.profileImages}?v=${DateTime.now().millisecondsSinceEpoch}",
        fit: BoxFit.cover,
        height: 100,
        width: 110,
        placeholder: (context, url) => CircularProgressIndicator(),
        errorWidget: (context, url, error) => CircleAvatar(
                                radius: 55,
                                //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                                backgroundImage:  AssetImage('assets/guest_profile.png') as ImageProvider
                              ),
      ),
    );
  }
  
  // Default: Person icon
  return CircleAvatar(
                                radius: 55,
                                //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                                backgroundImage:  AssetImage('assets/guest_profile.png') as ImageProvider
                              );
}

  //
  void showPhoneNumberDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          title: Text('Update phone number'),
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
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
            SizedBox(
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
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                    color: AppColors.secondary_color,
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
                    icon: Icon(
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
      _inputFormatters.add(
          // DobInputFormatter()
          MaskTextInputFormatter(
        mask: '##-##-####',
        type: MaskAutoCompletionType.eager,
        filter: {"#": RegExp(r'[0-9]')},
      ));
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
        SizedBox(height: 5),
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
    // return Column(
    //   mainAxisSize: MainAxisSize.min,
    //   children: [
    //     Align(
    //       alignment: Alignment.centerLeft,
    //       child: Text(
    //         widget.labelText,
    //         style:
    //             GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700),
    //       ),
    //     ),
    //     KeyboardActions(
    //          disableScroll: true,
    //      config: KeyboardActionsUtils.getKeyboardActionsConfig(_focusNode,widget.texttype),

    //       child: TextFormField(
    //           textInputAction: TextInputAction.done,
    //         controller: widget.textEditingController != null
    //             ? widget.textEditingController
    //             : TextEditingController(text: widget.initialValue ?? ""),
    //         style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w500),
    //         // initialValue: widget.initialValue,
    //         keyboardType: widget.texttype,
    //         readOnly: widget.isEdit,
    //         // validator: widget.showValidator,
    //         onChanged: (value) {
    //           if (widget.onchanged != null) widget.onchanged!(value);
    //           setState(() {
    //             if (widget.validator != null) {
    //               _errorMessage = widget.validator!(value);
    //               _isValid = _errorMessage == null;
    //             }
    //             // _isValid =
    //             //     widget.validator == null || widget.validator!(value) == null;
    //           });
    //         },
    //         inputFormatters: _inputFormatters,
    //         focusNode: _focusNode,
    //         decoration: InputDecoration(
    //           contentPadding: EdgeInsets.symmetric(vertical: 05),
    //           // labelText: widget.labelText,

    //           suffixIcon: widget.showSurfix
    //               ? IconButton(
    //                   icon: Icon(Icons.edit_square),
    //                   onPressed: () async {
    //                     widget.onMobileEdit!();
    //                   },
    //                 )
    //               : widget.isDatePicker != null && widget.isDatePicker!
    //                   ? IconButton(
    //                       icon: const Icon(Icons.calendar_month_rounded),
    //                       onPressed: () async {
    //                         var pickedDate = await showDatePicker(
    //                           context: context,
    //                           initialDate: widget.less18Years ?? false
    //                               ? DateTime.now()
    //                                   .subtract(Duration(days: 18 * 365))
    //                               : DateTime.now(),
    //                           firstDate: DateTime(1900),
    //                           lastDate: DateTime.now(),
    //                         );
    //                         // if (pickedDate != null) {
    //                         //   print('date picked ${pickedDate}');
    //                         //   setState(() {
    //                         //     widget.textEditingController.text =
    //                         //         DateFormat('dd | MM | yyyy').format(pickedDate);
    //                         //   });
    //                         //   print(
    //                         //       'date controller ${widget.textEditingController.text}');
    //                         // }
    //                         if (widget.onchanged != null) {
    //                           widget.onchanged!(DateFormat('dd | MM | yyyy')
    //                               .format(pickedDate!));
    //                         }
    //                         if (widget.validator != null) {
    //                           _errorMessage = widget.validator!(
    //                               DateFormat('dd | MM | yyyy')
    //                                   .format(pickedDate!));
    //                           _isValid = _errorMessage == null;
    //                         }
    //                         setState(() {});
    //                       },
    //                     )
    //                   : null,
    //           // labelStyle:
    //           //     GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w500)
    //         ),
    //       ),
    //     ),
    //   ],
    // );
  }

  Widget _buildTextFormField(Color fillcolor) {
    return TextFormField(
      textInputAction: TextInputAction.done,
      controller: widget.textEditingController != null
          ? widget.textEditingController
          : TextEditingController(text: widget.initialValue ?? ""),
      style: GoogleFonts.nunito(
          fontSize: 16, fontWeight: FontWeight.w500, color: Color(0XFF515151)),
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
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        suffixIcon: widget.showSurfix
            ? IconButton(
                icon: Icon(Icons.edit_square),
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
                            ? DateTime.now().subtract(Duration(days: 18 * 365))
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
  //
}
