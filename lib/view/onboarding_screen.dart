import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/responsiveUtils.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/view/authServiceScreen.dart';

class OnBoarding extends StatefulWidget {
  const OnBoarding({Key? key}) : super(key: key);

  @override
  State<OnBoarding> createState() => _OnBoardingState();
}

class _OnBoardingState extends State<OnBoarding> {
  late PageController _pageController;
  int _currentPage = 0;
  VideoPlayerController? _controller;
  List<Splash> splashList = [];
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    fetchSplash();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  void fetchSplash() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonSplash = await prefs.getString('splash');

    print("zzzzzzzzzzzzzzzzzzzzzzzzzzz ${jsonSplash.toString()}");
    if (jsonSplash != null) {
      List<dynamic> splashData = jsonDecode(jsonSplash);
      setState(() {
        splashList = splashData.map((map) => Splash.fromJson(map)).toList();
      });
      initializeVideoPlayer();
    }
  }

  void initializeVideoPlayer() {
    if (splashList.isNotEmpty) {
      _controller?.dispose();

      _controller = VideoPlayerController.networkUrl(
          Uri.parse(splashList[_currentPage].video),
          videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true))
        ..initialize().then((_) {
          setState(() {
            _controller?.play();
            _controller?.setLooping(true);
            _controller?.setVolume(0);
          });
        }).catchError((error) {
          print('Error initializing video: $error');
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: CustomAppBarHeader(),
        body: splashList.isEmpty
            ? Center(child: CircularProgressIndicator())
            : Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.of(context).size.width * .060,
                  vertical: MediaQuery.of(context).size.width * .06,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipRRect(
                        //borderRadius: BorderRadius.circular(4),
                        child: Container(
                          height: MediaQuery.of(context).size.height * 0.72,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.grey.withOpacity(0.5),
                            ),
                          ),
                          child: ClipRRect(
                            //borderRadius: BorderRadius.circular(4.0),
                            // child: VideoPlayer(_controller!),
                            child: _controller != null &&
                                    _controller!.value.isInitialized
                                ? VideoPlayer(_controller!)
                                : Center(
                                    child: CircularProgressIndicator(),
                                  ),
                          ),
                        ),
                      ),

                      // SizedBox(
                      //     height:
                      //         ScreenUtils.calculateHeightPercentage(context, 12)
                      //             .h),
                      // SizedBox(
                      //   height: 8,
                      // ),

                      // Text(
                      //   splashList[_currentPage].subtext +" rent",
                      //   textScaler: TextScaler.linear(1.1),
                      //   style: GoogleFonts.nunito(fontWeight: FontWeight.w500),
                      //   textAlign: TextAlign.center,
                      // ),
                      SizedBox(
                          height:
                              ScreenUtils.calculateHeightPercentage(context, 16)
                                  .h),
                      InkWell(
                        onTap: () {
                          _goToNextImage();
                        },
                        child: Container(
                          width: 110,
                          height:
                              ScreenUtils.calculateHeightPercentage(context, 34)
                                  .h,
                          decoration: BoxDecoration(
                            border: Border.all(
                              width: 2,
                              color: AppColors.secondary_color,
                            ),
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Center(
                            child: Text(
                              'Skip',
                              style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  void _goToNextImage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _controller?.pause();
    // _controller?.dispose();

    if (_currentPage < splashList.length - 3) {
      setState(() {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 500),
          curve: Curves.ease,
        );
      });
    } else {
      bool? isLogin = prefs.getBool("isLoggedIn");

      if (isLogin != null && isLogin) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => AuthServiceScreen()),
          (route) => false,
        ); //SampleAuthCheck
      } else
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => AuthServiceScreen()),
          (route) => false,
        );
    }
  }
}
