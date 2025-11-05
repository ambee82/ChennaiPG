import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart' as geolocator;
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/RememberPropertyModel2.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_constance.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/new_textfield.dart';
import 'package:who_we/utils/no_leading_space_formatter.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:geocoding/geocoding.dart';
import 'package:who_we/view/newAddProp/addPropHome.dart';
import 'package:who_we/view/newAddProp/new_addProp_deatils.dart';
import 'package:who_we/viewmodal/property_view_modal.dart';
import '../../modal/remeberListModel.dart';

class NewLocationDetails extends StatefulWidget {
  final bool? isresubmit;
  final int? propertyId;
  final int currentWidget;
  final bool? showDialog;

  const NewLocationDetails(
      {super.key,
      this.isresubmit,
      this.propertyId,
      required this.currentWidget,
      this.showDialog});

  @override
  State<NewLocationDetails> createState() => NewLocationDetailsState();
}

class NewLocationDetailsState extends State<NewLocationDetails> {
  TextEditingController doorNoController = TextEditingController();
  TextEditingController streetController = TextEditingController();
  TextEditingController areaController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController countryController = TextEditingController();
  TextEditingController pincodeController = TextEditingController();
  TextEditingController landmarkController = TextEditingController();
  TextEditingController searchController = TextEditingController();

  String? selectedCategory;
  double latitudeL = 11.1271;
  double longitudeL = 78.6569;
  int? propertyId;
  Marker? marker;
  GoogleMapController? mapController;
  bool _isMapInteracting = false;
  double _mapHeight = 250.0;
  bool _isLoading = false;
  FocusNode _focusNode = FocusNode();

  RememberPropertyDetail2? rememberPropertyDetail;

  void _onMapCreated(GoogleMapController controller) {
    setState(() {
      mapController = controller;
    });
    if (widget.isresubmit!) {
      _getPredefinedLocation();
    }
  }

  void _onMarkerDragEnd(LatLng newPosition) async {
    print("getting dragged");
    setState(() {
      latitudeL = newPosition.latitude;
      longitudeL = newPosition.longitude;
    });

    await _updateLocationDetails(newPosition.latitude, newPosition.longitude);
  }

  @override
  void initState() {
    super.initState();
    getSource();
  }

  Future<void> _getPredefinedLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      Future.microtask(() async {
        await Provider.of<PropertyProvider>(context, listen: false)
            .fetchPropertyDetails(widget.propertyId!);

        var value =
            Provider.of<PropertyProvider>(context, listen: false).property;
        //  var propertyDetails = await Provider.of<PropertyProvider>(context, listen: false).property;
        print("getting location value==>?${value!.category}");
        // var value = await WebService.propertyDetail(widget.propertyId!) ;
        mapController?.animateCamera(CameraUpdate.newLatLng(LatLng(
            double.parse(value.location?.latitude ?? '0.0'),
            double.parse(value.location?.longitude ?? '0.0'))));

        marker = await Marker(
          markerId: const MarkerId('current-location'),
          position: LatLng(double.parse(value.location?.latitude ?? '0.0'),
              double.parse(value.location?.longitude ?? '0.0')),
          draggable: true,
          onDragEnd: _onMarkerDragEnd,
        );

        setState(() {
          doorNoController.text = value.location?.address ?? "";
          streetController.text = value.location?.street ?? "";
          areaController.text = value.location?.area ?? "";
          cityController.text = value.location?.city ?? "";
          stateController.text = value.location?.state ?? "";
          countryController.text = value.location?.country ?? "";
          pincodeController.text = value.location?.pincode ?? "";
          landmarkController.text = value.location?.landmark ?? "";
          latitudeL = double.parse(value.location?.latitude ?? '0.0');
          longitudeL = double.parse(value.location?.longitude ?? '0.0');
          _isLoading = false;
        });
      });
    } catch (e) {
      print("getting error==>${e}");
      setState(() {
        _isLoading = false;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _getLocation() async {
    try {
      geolocator.Position position = await _determinePosition();
      double latitude = position.latitude;
      double longitude = position.longitude;

      mapController
          ?.animateCamera(CameraUpdate.newLatLng(LatLng(latitude, longitude)));
      marker = Marker(
        markerId: const MarkerId('current-location'),
        position: LatLng(latitude, longitude),
        draggable: true,
        onDragEnd: _onMarkerDragEnd,
      );
      await _updateLocationDetails(latitude, longitude);
    } catch (e) {
      print(e);
    }
  }

  Future<geolocator.Position> _determinePosition() async {
    bool serviceEnabled;
    geolocator.LocationPermission permission;

    serviceEnabled = await geolocator.Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      bool locationServiceRequest =
          await geolocator.Geolocator.openLocationSettings();
      if (!locationServiceRequest) {
        throw 'Location services are disabled.';
      }
      await Future.delayed(const Duration(seconds: 1));
    }

    permission = await geolocator.Geolocator.checkPermission();
    if (permission == geolocator.LocationPermission.denied) {
      permission = await geolocator.Geolocator.requestPermission();
      if (permission == geolocator.LocationPermission.denied) {
        throw 'Location permissions are denied';
      }
    }

    if (permission == geolocator.LocationPermission.deniedForever) {
      throw 'Location permissions are permanently denied.';
    }

    return await geolocator.Geolocator.getCurrentPosition();
  }

  Future<void> _updateLocationDetails(double lat, double lng) async {
    print("Updating location details: lat=$lat, lng=$lng");
    try {
      List<Placemark>? placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          latitudeL = lat;
          longitudeL = lng;
          doorNoController.text = place.subThoroughfare ?? "";
          streetController.text = place.thoroughfare ?? "";
          areaController.text = place.subLocality ?? "";
          cityController.text = place.locality ?? "";
          stateController.text = place.administrativeArea ?? "";
          countryController.text = place.country ?? "";
          pincodeController.text = place.postalCode ?? "";
          landmarkController.text = "";
        });
      } else {
        print("No placemarks found.");
        _clearTextFields();
      }
    } catch (e) {
      print("Error fetching placemarks: $e");
      _clearTextFields();
    }
  }

  void _clearTextFields() {
    setState(() {
      doorNoController.clear();
      streetController.clear();
      areaController.clear();
      cityController.clear();
      stateController.clear();
      countryController.clear();
      pincodeController.clear();
      landmarkController.clear();
    });
  }

  void getSource() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? propertyid = await prefs.getInt('property_id');
    mapController
        ?.animateCamera(CameraUpdate.newLatLng(LatLng(latitudeL, longitudeL)));
    setState(() {
      propertyId = propertyid;
    });
    //    WidgetsBinding.instance.addPostFrameCallback((_) {
    //   if (widget.isresubmit == false) {

    //   }
    // });
  }

  Future<int> uploadLocation() async {
    if (doorNoController.text.trim().isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, 'Please enter the door no.');
      return -1;
    } else if (streetController.text.trim().isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, 'Please enter the street name.');
      return -1;
    } else if (areaController.text.trim().isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, 'Please enter the area name.');
      return -1;
    } else if (cityController.text.trim().isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, 'Please enter the city name.');
      return -1;
    } else if (stateController.text.trim().isEmpty) {
      SnackBarUtils.showErrorSnackBar(context, 'Please enter the state name.');
      return -1;
    } else if (countryController.text.trim().isEmpty) {
      SnackBarUtils.showErrorSnackBar(
          context, 'Please enter the country name.');
      return -1;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? propertyid = await prefs.getInt('property_id');
    return await WebService.addPropertyLocation(
      propertyId: propertyid!,
      address: doorNoController.text,
      street: streetController.text,
      area: areaController.text,
      pincode: pincodeController.text,
      city: cityController.text,
      state: stateController.text,
      country: countryController.text,
      landmark: landmarkController.text,
      context: context,
      latitude: latitudeL.toString(),
      longitude: longitudeL.toString(),
    );
  }

  double _zoomLevel = 14.0;

  final CameraPosition _initialPosition = const CameraPosition(
    target: LatLng(0.0, 0.0),
    zoom: 14.0,
  );

  void _zoomIn() {
    setState(() {
      _zoomLevel++;
      mapController?.animateCamera(
        CameraUpdate.zoomTo(_zoomLevel),
      );
    });
  }

  void _zoomOut() {
    setState(() {
      _zoomLevel--;
      mapController?.animateCamera(
        CameraUpdate.zoomTo(_zoomLevel),
      );
    });
  }

  @override
  void dispose() {
    doorNoController.dispose();
    streetController.dispose();
    areaController.dispose();
    cityController.dispose();
    stateController.dispose();
    countryController.dispose();
    pincodeController.dispose();
    landmarkController.dispose();
    searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    selectedCategory = context.watch<CategoryProvider>().selectedCategory;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Consumer<PropertyProvider>(
        builder: (BuildContext context, propertyProvider, Widget? child) {
          return GestureDetector(
            onVerticalDragUpdate: (details) {
              if (details.localPosition.dy <= _mapHeight) {
                setState(() {
                  _isMapInteracting = true;
                });
              }
            },
            onVerticalDragEnd: (details) {
              setState(() {
                _isMapInteracting = false;
              });
            },
            child: SingleChildScrollView(
              physics: _isMapInteracting
                  ? const NeverScrollableScrollPhysics()
                  : const AlwaysScrollableScrollPhysics(),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [Colors.white, Color(0XFFE9EEFF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      child: InkWell(
                        onTap: () {
                          _getLocation();
                        },
                        child: Text(
                          "Use my current location",
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            decoration: TextDecoration.underline,
                            fontWeight: FontWeight.w500,
                            color: AppColors.app_primary_color,
                          ),
                        ),
                      ),
                    ),
                    placesAutoCompleteTextField(),
                    const SizedBox(height: 10),
                    Stack(
                      children: [
                        Container(
                          height: MediaQuery.sizeOf(context).height * 0.25,
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: AppColors.secondary_color.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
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
                            zoomControlsEnabled: false,
                            // Disable default zoom controls
                            markers: marker != null ? {marker!} : {},
                            onTap: (LatLng position) {
                              setState(() {
                                marker = Marker(
                                  markerId: const MarkerId('selected-location'),
                                  position: position,
                                  draggable: true,
                                  onDragEnd: _onMarkerDragEnd,
                                );
                                _updateLocationDetails(
                                    position.latitude, position.longitude);
                              });
                            },
                          ),
                        ),
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Column(
                            children: [
                              FloatingActionButton(
                                heroTag: "fab1",
                                backgroundColor: AppColors.app_primary_color,
                                onPressed: () {
                                  _zoomIn();
                                },
                                child: const Icon(
                                  Icons.zoom_in,
                                  color: Colors.white,
                                ),
                                mini: true,
                              ),
                              const SizedBox(height: 10),
                              FloatingActionButton(
                                heroTag: "fab2",
                                backgroundColor: AppColors.app_primary_color,
                                onPressed: () {
                                  _zoomOut();
                                },
                                child: const Icon(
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
                    buildTextField(
                        selectedCategory != "PG"
                            ? 'Door Number'
                            : "Door Number",
                        'your door or flat number',
                        '*',
                        doorNoController,
                        doNotAllowSpecialChars: false),
                    buildTextField('Street Name', 'your street name', '*',
                        streetController,
                        doNotAllowSpecialChars: true),
                    buildTextField('Locality / Area',
                        'your locality or neighborhood', '*', areaController,
                        readOnly: false, doNotAllowSpecialChars: true),
                    buildTextField('City', 'your city', '*', cityController,
                        readOnly: true, doNotAllowSpecialChars: true),
                    buildTextField('State', 'your state', '*', stateController,
                        readOnly: true, doNotAllowSpecialChars: true),
                    buildTextField(
                        'Country', 'your country', '*', countryController,
                        readOnly: true, doNotAllowSpecialChars: true),
                    buildTextField(
                        'Pincode', '6-digit pincode', '*', pincodeController,
                        maxLength: 6,
                        keyboardType: TextInputType.number,
                        readOnly: false),
                    buildTextField(
                        'Landmark', 'your landmark', '', landmarkController,
                        doNotAllowSpecialChars: true),
                    const SizedBox(height: 70),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildTextField(
      String label, label1, String mandatory, TextEditingController controller,
      {int maxLength = 50,
      TextInputType keyboardType = TextInputType.text,
      bool readOnly = false,
      bool doNotAllowSpecialChars = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: AppTextStyles.inputForm),
              Text(
                mandatory,
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          InputTextField(
              placeholder: 'Enter $label1',
              hintText: 'Enter $label1',
              keyboardType: keyboardType,
              controller: controller,
              prefix: false,
              maxLength: maxLength,
              readOnly: readOnly,
              doNotAllowSpecialChars: doNotAllowSpecialChars,
              onTap: () async {
                if (readOnly) {
                  showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(20)),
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
                                  const SizedBox(
                                    height: 5.59,
                                  ),
                                  Container(
                                    width: 54,
                                    height: 10,
                                    decoration: BoxDecoration(
                                        color: AppColors.textfield_color,
                                        border: const Border(),
                                        borderRadius:
                                            BorderRadius.circular(25)),
                                  ),
                                  const SizedBox(
                                    height: 20,
                                  ),
                                  Text('Please note',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.nunito(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 20.px,
                                          color: Colors.black)),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        left: 7, right: 7),
                                    child: Text(
                                        "Click ‘Use My Current Location’ or use the search bar to fill your property address.",
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.nunito(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14.px,
                                            color: Colors.black)),
                                  ),
                                  const SizedBox(
                                    height: 15,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      Navigator.pop(context);
                                    },
                                    child: Container(
                                      width: 110,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 20, vertical: 8),
                                      decoration: BoxDecoration(
                                          color: AppColors.secondary_color,
                                          borderRadius:
                                              BorderRadius.circular(12.0)),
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
                }
              }),
        ],
      ),
    );
  }

  Future<void> showRememberList() async {
    await WebService.getRememberList().then((value) {
      List<RememberListDetail>? rememberListDetail = value.details;
      showRememberListBottomSheet(rememberListDetail);
    });
  }

  Future<void> showRememberListBottomSheet(
      List<RememberListDetail> list) async {
    await showModalBottomSheet(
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
                          const SizedBox(height: 24),
                          list.isEmpty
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
                            child: list.isEmpty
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
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceAround,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      '${list[index].propertyName}',
                                                      style: GoogleFonts.nunito(
                                                          fontSize: 15,
                                                          color: Colors.black
                                                              .withOpacity(
                                                                  0.85),
                                                          fontWeight:
                                                              FontWeight.w700),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      '${list[index].location.address}, ${list[index].location.street}, ${list[index].location.area}\n${list[index].location.city}, ${list[index].location.state}, ${list[index].location.country}\n${list[index].location.pincode}',
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      maxLines: 3,
                                                      style: GoogleFonts.nunito(
                                                          fontSize: 12,
                                                          color: Colors.black
                                                              .withOpacity(
                                                                  0.85),
                                                          fontWeight:
                                                              FontWeight.w500),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Icon(
                                                Icons.arrow_forward_ios,
                                                color: Colors.black
                                                    .withOpacity(0.7),
                                              ),
                                            ],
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

  // void bindPropertyRent(property.PropertyDetail property) async {
  //   mapController.setCamera(CameraOptions(
  //     center: Point(
  //       coordinates: Position(
  //         double.parse(property.location.longitude),
  //         double.parse(property.location.latitude),
  //       ),
  //     ),
  //     zoom: 14.0,
  //   ));
  //   _addMarker(
  //     double.parse(property.location.latitude),
  //     double.parse(property.location.longitude),
  //   );
  //   setState(() {
  //     doorNoController.text = property.location.address ?? "";
  //     streetController.text = property.location.street ?? "";
  //     areaController.text = property.location.area ?? "";
  //     cityController.text = property.location.city ?? "";
  //     stateController.text = property.location.state ?? "";
  //     countryController.text = property.location.country ?? "";
  //     pincodeController.text = property.location.pincode ?? "";
  //     landmarkController.text = property.location.landmark ?? "";
  //   });
  // }

  Future<void> getRememberProperty(propId) async {
    await WebService.getRememberProperty2(propId, 2).then((value) {
      RememberPropertyResponse2 rememberPropertyResponse = value;
      rememberPropertyDetail = rememberPropertyResponse.details;
      doorNoController.text = rememberPropertyDetail!.location.address;
      streetController.text = rememberPropertyDetail!.location.street;
      areaController.text = rememberPropertyDetail!.location.area;
      cityController.text = rememberPropertyDetail!.location.city;
      stateController.text = rememberPropertyDetail!.location.state;
      countryController.text = rememberPropertyDetail!.location.country;
      pincodeController.text = rememberPropertyDetail!.location.pincode;
      landmarkController.text = rememberPropertyDetail!.location.landmark;
      setState(() {});
      Navigator.pop(context);
    });
  }

  Widget placesAutoCompleteTextField() {
    return Container(
      // height: 50,
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
      ),
      child: GooglePlaceAutoCompleteTextField(
        textEditingController: searchController,
        googleAPIKey: AppConstants().googleMapApk,
        // inputFormatters: [
        //   NoLeadingSpaceFormatter(),
        // ],
        inputDecoration: InputDecoration(
          hintText: "Search your location",
          filled: true,
          fillColor: const Color.fromRGBO(217, 217, 217, 0.2),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.0),
            borderSide:
                const BorderSide(color: Color.fromRGBO(217, 217, 217, 0.2)),
          ),
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
              vertical: MediaQuery.sizeOf(context).height * 0.015,
              horizontal: MediaQuery.sizeOf(context).width * 0.03),
          suffixIcon: const Icon(
            Icons.search,
            color: Color(0XFF0024A5),
          ),
        ),
        boxDecoration: BoxDecoration(
          border: Border.all(color: const Color(0XFFC7D5FF)),
          borderRadius: BorderRadius.circular(4),
        ),
        debounceTime: 800,
        countries: const ["in", "QA"],
        isLatLngRequired: true,
        getPlaceDetailWithLatLng: (Prediction prediction) async {
          setState(() {
            latitudeL = double.parse(prediction.lat!);
            longitudeL = double.parse(prediction.lng!);
          });
          mapController?.animateCamera(
              CameraUpdate.newLatLng(LatLng(latitudeL, longitudeL)));
          setState(() {
            marker = Marker(
              markerId: const MarkerId('selected-location'),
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
          searchController.text = prediction.description!;
          searchController.selection = TextSelection.fromPosition(
              TextPosition(offset: prediction.description!.length));

          // Unfocus the text field after item click
          _focusNode.unfocus();
          // KeyboardUtil.hideKeyboard(context);
        },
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
                // Text(city!, style:GoogleFonts.nunito(color: Colors.grey,fontSize: 14,fontWeight: FontWeight.w400)),
                Divider(color: Colors.grey.shade300, thickness: 0.5),
              ],
            ),
          );
        },
        focusNode: _focusNode,
      ),
    );
  }
}

class MarkerWidget extends StatelessWidget {
  final String imagePath;
  final double rotationAngle; // Rotation angle in radians

  const MarkerWidget({
    Key? key,
    required this.imagePath,
    this.rotationAngle = 0, // Default rotation is 0
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotationAngle, // Apply the rotation here
      child: Image.asset(
        imagePath,
        height: 110,
        width: 110,
      ),
    );
  }
}
