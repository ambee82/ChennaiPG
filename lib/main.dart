import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/config/appConfig.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/controllers/UserController.dart';
import 'package:who_we/controllers/internet_controller.dart';
import 'package:who_we/firebase_options.dart';
import 'package:who_we/service/notificationservice.dart';
import 'package:who_we/utils/app_constance.dart';
import 'package:who_we/view/homeScreen/new_owner_home.dart';
import 'package:who_we/view/homeScreen/new_tenant_home.dart';
import 'package:who_we/view/newAddProp/addPropHome.dart';
import 'package:who_we/view/splash_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/viewmodal/addAddress_view_modal.dart';
import 'package:who_we/viewmodal/authProvider.dart';
import 'package:who_we/viewmodal/auth_view_modal.dart';
import 'package:who_we/viewmodal/chat_view_modal.dart';
import 'package:who_we/viewmodal/login_view_modal.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';
import 'package:who_we/viewmodal/property_view_modal.dart';
import 'package:who_we/viewmodal/register_view_modal.dart';
import 'package:who_we/viewmodal/searchFilter_view_modal.dart';
import 'package:who_we/viewmodal/viewProfile_view_modal.dart';
import 'package:get/get.dart';
// ignore: unused_import
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

void main() async {

  // Ensure that plugin services are initialized before calling `initializeApp`.
  WidgetsFlutterBinding.ensureInitialized();
  MapboxOptions.setAccessToken(AppConstants().mapboxAccessToken);
  //   if(Platform.isAndroid) {
  //   AndroidGoogleMapsFlutter.useAndroidViewSurface = true;
  // }
 
  // Initialize Firebase
  await Firebase.initializeApp(
    name: "hovee",
  
    options: DefaultFirebaseOptions.currentPlatform,
  );
    await FlutterDownloader.initialize(
    debug: true, // optional: set to false to disable printing logs to console (default: true)
    ignoreSsl: true // option: set to false to disable working with http links (default: false)
  );


  //   if (Firebase.apps.isEmpty) {
  //   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // }
  // FirebaseApp app = Firebase.app();
  
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  final NotificationService notificationService = NotificationService();
  await notificationService.initialize();
  APIConfig.environmentBuild = Environments.PRO;
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]); 
    Get.put(UserController());
    Get.put(InternetController(), permanent: true);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => LoginViewModel()),
        ChangeNotifierProvider(create: (context) => OtpViewModal()),
        ChangeNotifierProvider(create: (context) => RegisterViewModel()),
        //ViewProfileViewModel  AddressViewModal // UserProvider
        ChangeNotifierProvider(create: (context) => ViewProfileViewModel()),
        ChangeNotifierProvider(create: (context) => AddressViewModal()),
        ChangeNotifierProvider(
            create: (context) =>
                UserProvider()), // PropertyProvider()  FoodSelection
        ChangeNotifierProvider(create: (context) => PropertyProvider()),

        ///new for chat
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => ChatViewModel()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => FoodSelection()),//UserProvider
         ChangeNotifierProvider(create: (_) => UserProvider()), //FilterProvider()
          ChangeNotifierProvider(create: (_) => FilterProvider()), 
        // Add more providers here if needed  RegisterViewModel
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveSizer(
      builder: (BuildContext, Orientation, ScreenType) {
        // return MaterialApp(
        //   navigatorObservers: [routeTenantObserver, routeOwnerObserver],
        //   title: 'hovee',
        //   debugShowCheckedModeBanner: false,
        //   theme: ThemeData(
        //     fontFamily: GoogleFonts.nunito().fontFamily,
        //     scaffoldBackgroundColor: Colors.white,
        //     textTheme: TextTheme(
        //       titleLarge: GoogleFonts.nunito(
        //         color: Colors.white,
        //         fontSize: 48,
        //         fontWeight: FontWeight.w700,
        //       ),
        //     ),
        //     primaryColor: AppColors.primary_color,
        //     secondaryHeaderColor: AppColors.secondary_color,
        //     useMaterial3: true,
        //   ),
        //   home: Spalsh(), //NewGuestHomeScreen()
        // );
        return GetMaterialApp(
          title: 'hovee',
          debugShowCheckedModeBanner: false,

          // Navigation observers using GetObserver middleware
          navigatorKey: Get.key, // Necessary for GetX navigation system
          navigatorObservers: [routeTenantObserver, routeOwnerObserver],
          // builder: (context, child) {
          //   ErrorWidget.builder = (errorDetails) {
          //     return const CustomFlutterErrorWidget();
          //   };
          //   return child!;
          // },

          // Theme settings
          theme: ThemeData(
            fontFamily: GoogleFonts.nunito().fontFamily,
            scaffoldBackgroundColor: Colors.white,
            textTheme: TextTheme(
              titleLarge: GoogleFonts.nunito(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.w700,
              ),
            ),
            primaryColor: AppColors.primary_color,
            secondaryHeaderColor: AppColors.secondary_color,
            useMaterial3: true,
          ),

          // Specify the home screen
          home:
              Spalsh(), // Replace with your main home widget like Spalsh() or NewGuestHomeScreen()
        );
      },
    );
  }
}
