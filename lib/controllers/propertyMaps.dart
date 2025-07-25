import 'dart:ui';

import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/web.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/view/listPropertyMapScreen.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/propertydetails.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

class PropertyMapController extends GetxController {
  late GoogleMapController mapController;
  final RxSet<Marker> markers = <Marker>{}.obs;
  final Rx<Map<String, dynamic>?> selectedProperty =
      Rx<Map<String, dynamic>?>(null);

      var isPropertyList = false.obs;

  final List<Map<String, dynamic>> properties;

  PropertyMapController(this.properties);

  bool isLogggedin = false;

  @override
  void onInit() {
    super.onInit();
    _initializeMarkers();
  }

  @override
  void onReady() {
    super.onReady();
    _initializeMarkers(); // Re-initialize markers when controller is ready
  }

  void _initializeMarkers() async {
    final newMarkers = await Future.wait(properties.map((property) async {
      return Marker(
        markerId: MarkerId(property['id'].toString()),
        position: LatLng(property['lat'], property['long']),
        infoWindow: InfoWindow(title: property['name']),
        icon: await MarkerWidget(
          imagePath: property['type'] == "Home"
              ? 'assets/mapsSvgmarker/home_Location_marker.svg'
              : property['type'] == "Commercial"
                  ? 'assets/mapsSvgmarker/Commercial_location_marker.svg'
                  : 'assets/mapsSvgmarker/PG_location_marker.svg',
        ).toBitmapDescriptor(
          logicalSize: const Size(150, 150),
          imageSize: const Size(400, 400),
        ),
        onTap: () {
          Logger().i("getting tapped");
          selectProperty(property);
        },
      );
    }).toList()); // Convert the map to a list before passing to Future.wait

    markers.value = newMarkers.toSet(); // Trigger the UI update
  }

  void selectProperty(Map<String, dynamic> property) {
    selectedProperty.value = property;
    Logger().i("Selected Property: ${property['name']}");
  }

  void getNavigation(int propertyId, int verificationId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    isLogggedin = prefs.getBool('isLoggedIn') ?? false;
    if (isLogggedin) {
      Get.to(() => PropertyDetails(
            propertyId: propertyId,
            userType: 1,
            verificationId: verificationId, rating: 0.toString(), isLogggedin: isLogggedin,
          ));
    } else {
      Get.to(() => LoginSignup());
    }
  }

  @override
  void onClose() {
    mapController.dispose();
    markers.clear(); // Clear markers on close
    selectedProperty.value = null;
    super.onClose();
  }
}
