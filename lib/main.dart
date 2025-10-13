import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:provider/provider.dart' as provider;
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/config/appConfig.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/controllers/UserController.dart';
import 'package:who_we/controllers/internet_controller.dart';
import 'package:who_we/firebase_options.dart';
import 'package:who_we/service/fcm_provider.dart';
import 'package:who_we/service/notificationservice.dart';
import 'package:who_we/view/homeScreen/new_owner_home.dart';
import 'package:who_we/view/homeScreen/new_tenant_home.dart';
import 'package:who_we/view/newAddProp/addPropHome.dart';
import 'package:who_we/view/pg/model/favorite_model_hive.dart';
import 'package:who_we/view/splash_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/viewmodal/addAddress_view_modal.dart';
import 'package:who_we/viewmodal/authProvider.dart';
import 'package:who_we/viewmodal/login_view_modal.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';
import 'package:who_we/viewmodal/property_view_modal.dart';
import 'package:who_we/viewmodal/register_view_modal.dart';
import 'package:who_we/viewmodal/searchFilter_view_modal.dart';
import 'package:who_we/viewmodal/viewProfile_view_modal.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

// List<CameraDescription> cameras = [];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // try {
  //   cameras = await availableCameras();
  // } catch (e) {
  //   print('Error loading cameras: $e');
  // }
  await Firebase.initializeApp(
    name: "chennaipg",
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FlutterDownloader.initialize(debug: true, ignoreSsl: true);

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  final NotificationService notificationService = NotificationService();
  await notificationService.initialize();
  await Hive.initFlutter();
  Hive.registerAdapter(FavoriteModelHiveAdapter());
  await Hive.openBox<FavoriteModelHive>('favorites');
  APIConfig.environmentBuild = Environments.DEV;
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  Get.put(UserController());
  Get.put(InternetController(), permanent: true);
  runApp(
    provider.MultiProvider(
      providers: [
        provider.ChangeNotifierProvider(create: (context) => LoginViewModel()),
        provider.ChangeNotifierProvider(create: (context) => OtpViewModal()),
        provider.ChangeNotifierProvider(
            create: (context) => RegisterViewModel()),
        provider.ChangeNotifierProvider(
            create: (context) => ViewProfileViewModel()),
        provider.ChangeNotifierProvider(
            create: (context) => AddressViewModal()),
        provider.ChangeNotifierProvider(create: (context) => UserProvider()),
        provider.ChangeNotifierProvider(
            create: (context) => PropertyProvider()),
        provider.ChangeNotifierProvider(create: (_) => CategoryProvider()),
        provider.ChangeNotifierProvider(create: (_) => FoodSelection()),
        provider.ChangeNotifierProvider(create: (_) => UserProvider()),
        provider.ChangeNotifierProvider(create: (_) => FilterProvider()),
      ],
      child: const riverpod.ProviderScope(child: MyApp()),
    ),
  );
}

class MyApp extends riverpod.ConsumerWidget {
  const MyApp({Key? key});

  @override
  Widget build(BuildContext context, riverpod.WidgetRef ref) {
    ref.read(fcmServiceProvider);
    return ResponsiveSizer(
      builder: (BuildContext, Orientation, ScreenType) {
        return GetMaterialApp(
          title: 'Chennai PG',
          debugShowCheckedModeBanner: false,
          navigatorKey: Get.key,
          navigatorObservers: [routeTenantObserver, routeOwnerObserver],
          scrollBehavior: MyBehavior(),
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
          home: const Spalsh(),
        );
      },
    );
  }
}

class MyBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
      BuildContext context, Widget child, ScrollableDetails details) {
    return child;
  }
}
