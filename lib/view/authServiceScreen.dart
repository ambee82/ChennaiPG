import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/viewmodal/authProvider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:who_we/widgets/customLoader.dart';

class AuthServiceScreen extends StatefulWidget {
  @override
  State<AuthServiceScreen> createState() => _AuthServiceScreenState();
}

class _AuthServiceScreenState extends State<AuthServiceScreen> {
  final WebService _authService = WebService();
  bool _isLoading = true;
  int roleType = 1;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  void _initialize() async {
    await _getLocation();
    await _requestNotificationPermission();
    await _validateToken();
  }

  Future<void> _requestNotificationPermission() async {
    var status = await Permission.notification.status;
    if (status.isDenied) {
      // Request the permission
      if (await Permission.notification.request().isGranted) {
        print('Notification permission granted');
      } else {
        print('Notification permission denied');
      }
    } else if (status.isGranted) {
      print('Notification permission already granted');
    }
  }

  Future<void> _getLocation() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    try {
      Position position = await _determinePosition();
      double latitude = position.latitude;
      double longitude = position.longitude;

      await prefs.setString("Lat", "$latitude");
      await prefs.setString("Long", "$longitude");
      // await _getCityName(latitude, longitude);

      // setState(() {
      //   // latitudeL = latitude;
      //   // longitudeL = longitude;
      // });

      // setState(() {
      //   _isLoading = true;
      // });
      // _getProfileData();
      // _getHomeData();
    } catch (e) {}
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
      // throw 'Location services are disabled.';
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

  Future<void> _validateToken() async {
    Logger().d("validateToken");
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final validationResult = await WebService.validateToken();
    if (mounted) {
      Provider.of<UserProvider>(context, listen: false)
          .setLoggedIn(validationResult.isValid);
      await prefs.setBool("isLoggedIn", validationResult.isValid);
      Logger().d("validateToken==>${true}");

      setState(() {
        roleType = validationResult.role;
        _isLoading = false;
      });
    }
  }

  Widget _buildDashboardBasedOnRole() {
    // Assume you have a roleType in your UserProvider

    if (roleType == 1) {
      return const NewDashBoard(
          isRegistered: true, isTenant: false, isOwner: true);
    } else if (roleType == 2) {
      return const NewDashBoard(
          isRegistered: true, isTenant: true, isOwner: false);
    } else {
      return const NewDashBoard(
          isRegistered: false, isTenant: false, isOwner: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const CustomLoader()
          : Provider.of<UserProvider>(context).isLoggedIn
              ? _buildDashboardBasedOnRole()
              : const NewDashBoard(
                  isRegistered: false, isTenant: false, isOwner: false),
    );
  }
}
