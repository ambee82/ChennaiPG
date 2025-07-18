import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/view/authServiceScreen.dart';
import 'package:who_we/view/onboarding_screen.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/widgets/gifController.dart';

class Spalsh extends StatefulWidget {
  const Spalsh({Key? key}) : super(key: key);

  @override
  State<Spalsh> createState() => _SpalshState();
}

class _SpalshState extends State<Spalsh> {
  bool _isLoading = true;
  double _progressValue = 0.0;
  final Duration _loadingDuration =
      const Duration(seconds: 3); // Adjust duration as needed
  final int _steps = 100; // Number of steps to reach 100%
  bool _showSecondImage = false;

  // AppConfigResponse? _appconfig;

  @override
  void initState() {
    super.initState();
    FirebaseMessaging.instance.getToken().then((token) {
      print("FCM Token: $token");
      storeFcm(token.toString());
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("Received a foreground message: ${message.data.toString()}");
      // Handle the message and display a notification or update UI accordingly
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("Message clicked!");
      // Handle the message and navigate to specific screen if necessary
    });
    startLoading();
    print('init ended');
    Future.delayed(Duration(seconds: 3), () {
      setState(() {
        _showSecondImage = true;
      });
    });
  }

  void storeFcm(String fcmToken) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("FCM_TOKEN", "${fcmToken}");
  }

  // Function to simulate the loading process
  Future<void> startLoading() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final stepDuration = _loadingDuration ~/ _steps;
    try {
      final AppConfig appConfigResponse = await WebService.appconfig();
      print('appConfigResponse${appConfigResponse.statusCode} ');
      print('appConfigResponse${appConfigResponse.data} ');

      if (appConfigResponse.statusCode == 200) {
        // Map<String, String> cmsPages = appConfigResponse.data.cmsPages;
        CmsPages cmsPages = appConfigResponse.data.cmsPages!;
        await prefs.setString(
            "TermsAndConditions", cmsPages.termsAndConditions!); //AboutUs
        await prefs.setString("AboutUs", cmsPages.aboutUs!);
        await prefs.setString("PrivacyPolicy", cmsPages.privacyPolicy!);
          await prefs.setString("how-it-works", cmsPages.howitworks!);
            await prefs.setString("help-and-support", cmsPages.helpAndSupport!);
        List<Map<String, dynamic>> propertyTypeMaps = appConfigResponse
            .data.propertyType!.home
            .map((type) => type.toJson())
            .toList();
        List<Map<String, dynamic>> govermentProofTypes = appConfigResponse
            .data.governmentProof
            .map((type) => type.toJson())
            .toList();
        List<Map<String, dynamic>> comercialpropertyTypeMaps = appConfigResponse
            .data.propertyType!.commercial
            .map((type) => type.toJson())
            .toList();

        /// pg module
        List<Map<String, dynamic>> prefferedgender = appConfigResponse
            .data.prefferedgender
            .map((type) => type.toJson())
            .toList();
        List<Map<String, dynamic>> roomCategory = appConfigResponse
            .data.roomCategory
            .map((type) => type.toJson())
            .toList();
        List<Map<String, dynamic>> foodProvided = appConfigResponse
            .data.foodProvided
            .map((type) => type.toJson())
            .toList();

        String jsonPrefferedType = jsonEncode(prefferedgender);
        String jsonRoomCategory = jsonEncode(roomCategory);
        String jsonfoodProviderType = jsonEncode(foodProvided);

        // print('propertType===>${propertyTypeMaps[0]['type']}');

        String jsonPropertyType = jsonEncode(propertyTypeMaps);
        String jsonGovernmentProof = jsonEncode(govermentProofTypes);
        String jsonCommercialPropertyType =
            jsonEncode(comercialpropertyTypeMaps);
        List<Map<String, dynamic>> bhkTypeMaps =
            appConfigResponse.data.bhk.map((type) => type.toJson()).toList();
        String jsonBhkType = jsonEncode(bhkTypeMaps);

        //
        List<Map<String, dynamic>> amenitiesMaps = appConfigResponse
            .data.amenities
            .map((type) => type.toJson())
            .toList();

        String jsonAmenities = jsonEncode(amenitiesMaps);
        List<Map<String, dynamic>> furnishingMaps = appConfigResponse
            .data.furnishing
            .map((type) => type.toJson())
            .toList(); //furnishing

        String jsonfurnishing = jsonEncode(furnishingMaps);
        List<Map<String, dynamic>> propertyAgeMaps = appConfigResponse
            .data.propertyAge
            .map((type) => type.toJson())
            .toList(); //furnishing

        String jsonpropertyAge = jsonEncode(propertyAgeMaps);
        // print('aminities Maps ${jsonpropertyAge}');
        List<Map<String, dynamic>> availabilityMaps = appConfigResponse
            .data.availability
            .map((type) => type.toJson())
            .toList(); //tenantType
        String jsonavailability = jsonEncode(availabilityMaps);
        List<Map<String, dynamic>> tenantTypeMaps = appConfigResponse
            .data.tenantType
            .map((type) => type.toJson())
            .toList(); //tenantType
        String jsontenantType = jsonEncode(tenantTypeMaps);
        List<Map<String, dynamic>> plansMap = appConfigResponse
            .data.subscriptionPlan
            .map((e) => e.toJson())
            .toList(); //tenantType
        String jsonSubscription = jsonEncode(plansMap);
        List<Map<String, dynamic>> splashList =
            appConfigResponse.data.splash.map((type) => type.toJson()).toList();
             print('spalsh=====123456=====>${splashList.length}');
        List<Map<String, dynamic>> testimonialList = appConfigResponse
            .data.testimonials
            .map((type) => type.toJson())
            .toList();
        String jsonSplash = jsonEncode(splashList);
        String jsonTestimonials = jsonEncode(testimonialList);
        print('spalsh=====123456=====>${jsonSplash}');
        await prefs.setString("splash", jsonSplash);
        await prefs.setString("testimonials", jsonTestimonials);
        await prefs.setString("govermentProofTypes", jsonGovernmentProof);
        await await prefs.setString(
            'commercialpropertyTypes', jsonCommercialPropertyType);
        await prefs.setString('propertyTypes', jsonPropertyType);
        await prefs.setString('bhk', jsonBhkType);
        await prefs.setString('amenities', jsonAmenities);
        await prefs.setString('furnishing', jsonfurnishing);
        await prefs.setString('propertyAge', jsonpropertyAge);
        await prefs.setString('availability', jsonavailability);
        await prefs.setString('tenantType', jsontenantType);
        // await prefs.setString("faq", faqListTypes);
        await prefs.setString("plans", jsonSubscription);
        await prefs.remove('property_id');

        //pg module
        await prefs.setString('prefferedgender', jsonPrefferedType);
        await prefs.setString('roomCategory', jsonRoomCategory);
        await prefs.setString('foodProvided', jsonfoodProviderType);
      }
    } catch (e) {
      print(e);
    }

    for (int i = 0; i <= _steps; i++) {
      setState(() {
        _progressValue = i / _steps; // Update progress value for each step
      });
      await Future.delayed(stepDuration);
    }
    setState(() {
      _isLoading = false; // Set loading state to false when loading ends
    });
    bool? isLogin = prefs.getBool("isLoggedIn");

      if (isLogin != null && isLogin) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => AuthServiceScreen()),
          (route) => false,
        ); //SampleAuthCheck
      } else
    Get.off(
      OnBoarding(),
      transition:
          Transition.rightToLeft, // Choose from various transition options
      duration: Duration(milliseconds: 500),
    );
    // Navigator.pushReplacement(
    //     context, MaterialPageRoute(builder: (context) => const OnBoarding()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _showSecondImage == true?
      Stack(
        fit: StackFit.expand,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ClipRRect(
                  //   borderRadius: BorderRadius.circular(12.0),
                  //   child: Image.asset(
                  //     'assets/updatedIcons/Whowe_curvededge.png',
                  //     height: 70,
                  //   ),
                  // ),
                  //  LogoGif(),
                  // SizedBox(
                  //   width: 6,
                  // ),
                  if (_showSecondImage == true)
                   LogoGif(),
                  // if (_showSecondImage == true)
                  //   Text(
                  //     'Beta',
                  //     style: GoogleFonts.nunito(
                  //         fontSize: 18,
                  //         fontWeight: FontWeight.w700,
                  //         color: AppColors.secondary_color),
                  //   )
                ],
              ),
            ],
          ),
           if (_showSecondImage == true)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: 2.0.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Knowing me and you',
                    style: GoogleFonts.poppins(
                        fontSize: 0.3.dp,
                        fontWeight: FontWeight.w200,
                        fontStyle: FontStyle.italic,
                        color: Colors.black),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 97,
                    child: LinearProgressIndicator(
                      minHeight: 5.0,
                      backgroundColor: Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary_color),
                      value: _progressValue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      )
      :Center(child: CircularProgressIndicator(color: AppColors.secondary_color,)),
    );
  }
}
