import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/myRatingsModal.dart';
import 'package:who_we/utils/responsiveUtils.dart';
import 'package:who_we/view/UserRatings/myPropertiesScreen.dart';
import 'package:who_we/view/UserRatings/myPropertyreviewScreen.dart';
import 'package:who_we/view/UserRatings/ratingPropertyContainer.dart';
import 'package:who_we/view/UserRatings/myReviews.dart';
import 'package:who_we/view/UserRatings/ratingProfile.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/widgets/customLoader.dart';

class MyRatingsTenant extends StatefulWidget {
  final bool isBottomMenu;
  final VoidCallback? onDashBoardBack;
  const MyRatingsTenant(
      {super.key, required this.isBottomMenu, this.onDashBoardBack});

  @override
  State<MyRatingsTenant> createState() => _MyRatingsTenantState();
}

class _MyRatingsTenantState extends State<MyRatingsTenant> {
  bool _isLoading = false;
  Data1? myratings;
  bool isLogggedin = false;
  final controller = PageController(viewportFraction: 1.0);
  @override
  void initState() {
    // TODO: implement initState

    super.initState();
    checkLoginStatus(context);
    //     WidgetsBinding.instance.addPostFrameCallback((_) {

    // });
  }

  void checkLoginStatus(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    isLogggedin = prefs.getBool('isLoggedIn') ?? false;

    if (isLogggedin) {
      setState(() {
        _getMyRatings();
      });
    } else {
      Get.to(
        LoginSignup(onBackPressed: () {
          Get.off(
            const NewDashBoard(
              isRegistered: false,
              isTenant: false,
              isOwner: false,
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: const Duration(milliseconds: 500),
          );
          // Navigator.pushReplacement(
          //   context,
          //   MaterialPageRoute(
          //     builder: (context) => NewDashBoard(
          //       isRegistered: false,
          //       isTenant: false,
          //       isOwner: false,
          //     ),
          //   ),
          // );
        }),
        transition:
            Transition.rightToLeft, // Choose from various transition options
        duration: const Duration(milliseconds: 500),
      );
      // Navigator.push(
      //     context,
      //     MaterialPageRoute(
      //         builder: (context) => LoginSignup(onBackPressed: () {
      //               Navigator.pushReplacement(
      //                 context,
      //                 MaterialPageRoute(
      //                   builder: (context) => NewDashBoard(
      //                     isRegistered: false,
      //                     isTenant: false,
      //                     isOwner: false,
      //                   ),
      //                 ),
      //               );
      //             })));
      // _loginBottomModal(context);
    }
  }

  void _getMyRatings() async {
    setState(() {
      _isLoading = true;
    });

    await WebService.getTenantRatings().then((value) {
      try {
        if (value!.statuscode! == 200) {
          setState(() {
            myratings = value.data!;

            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
          });
          print("error while fetching get rating");
        }
        setState(() {
          _isLoading = false;
        });
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        print(e);
      }
    }).catchError((error) {
      setState(() {
        _isLoading = false;
      });
      print("error while fetching get rating: $error");
    });
    ;
  }

  @override
  Widget build(BuildContext context) {
    double widthPadding = MediaQuery.of(context).size.width;
    double heightPadding = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: CustomAppBarHeader(
        isBottomMenu: widget.isBottomMenu,
        onDashBoardBack: widget.onDashBoardBack,
      ),
      body:
      // true ?
      const CustomLoader()
          // : myratings == null
          //     ? Column(
          //         children: [
          //           Container(
          //             width: double.infinity,
          //             padding: const EdgeInsets.symmetric(
          //               vertical: 10,
          //               horizontal: 14,
          //             ),
          //             child: Text(
          //               'My Ratings',
          //               style: GoogleFonts.nunito(
          //                   fontSize: 20, fontWeight: FontWeight.w600),
          //             ),
          //           ),
          //           Expanded(
          //             child: Center(
          //               child: Column(
          //                 mainAxisAlignment: MainAxisAlignment.center,
          //                 children: [
          //                   Image.asset(
          //                     'assets/sampleUse/NoRatingsImage.png',
          //                     height: 200,
          //                     width: 200,
          //                   ),
          //                   Text(
          //                     'No ratings found',
          //                     style: GoogleFonts.nunito(
          //                         fontSize: 18, fontWeight: FontWeight.w400),
          //                   ),
          //                   const SizedBox(
          //                     height: 50,
          //                   )
          //                 ],
          //               ),
          //             ),
          //           ),
          //         ],
          //       )
          //     : SingleChildScrollView(
          //         child: Column(
          //           children: [
          //             Container(
          //               //surfaceTintColor: Colors.white,
          //               color: Colors.white,
          //               //elevation: 10.0,
          //               child: RatingProfile(
          //                 profileImage:
          //                     myratings!.userDetails!.profileImages != null
          //                         ? myratings!.userDetails!.profileImages!
          //                         : "",
          //                 wowId: myratings!.userDetails!.whoweId ?? "",
          //                 name:
          //                     "${myratings!.userDetails!.firstName} ${myratings!.userDetails!.lastName}",
          //                 starRating: myratings!.ratingDetails!.rating!,
          //                 ratedUser: myratings!.ratingDetails!.userCount!,
          //               ),
          //             ),
          //
          //             Stack(children: [
          //               const Divider(),
          //               Align(
          //                 alignment: Alignment.center,
          //                 child: Container(
          //                   decoration: BoxDecoration(
          //                       borderRadius: BorderRadius.circular(15)),
          //                   height: 15.px,
          //                   child: SmoothPageIndicator(
          //                     controller: controller,
          //                     count: 1,
          //                     effect: ExpandingDotsEffect(
          //                         dotHeight:
          //                             ScreenUtils.calculateHeightPercentage(
          //                                 context, 60),
          //                         dotWidth:
          //                             ScreenUtils.calculateWidthPercentage(
          //                                 context, 40),
          //                         dotColor:
          //                             const Color.fromRGBO(237, 181, 46, 0.4),
          //                         activeDotColor: AppColors.secondary_color,
          //                         radius: 0),
          //                   ),
          //                 ),
          //               ),
          //             ]),
          //
          //             Padding(
          //               padding: EdgeInsets.symmetric(
          //                 horizontal: widthPadding * .04,
          //               ),
          //               child: Row(
          //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //                 children: [
          //                   Text(
          //                     'Most Recent Rating Received',
          //                     //textScaler: TextScaler.linear(1.40),
          //                     style: GoogleFonts.nunito(
          //                         fontWeight: FontWeight.w700,
          //                         fontSize: 16.px,
          //                         color: Colors.black),
          //                   ),
          //                   TextButton(
          //                     onPressed: () {
          //                       Get.to(
          //                         const MyPropertiesScreen(),
          //                         transition: Transition
          //                             .rightToLeft, // Choose from various transition options
          //                         duration: const Duration(milliseconds: 500),
          //                       );
          //                       // Navigator.push(
          //                       //     context,
          //                       //     MaterialPageRoute(
          //                       //         builder: (context) =>
          //                       //             MyPropertiesScreen()));
          //                     },
          //                     child: Text(' See all',
          //                         //textScaler: TextScaler.linear(1.20),
          //                         style: GoogleFonts.nunito(
          //                             fontWeight: FontWeight.w400,
          //                             fontSize: 16,
          //                             color: AppColors.secondary_color)),
          //                   )
          //                 ],
          //               ),
          //             ),
          //             InkWell(
          //               onTap: () {
          //                 Get.to(
          //                   MyPropertyReviewScreen(
          //                     propertyId: myratings!
          //                         .propertyDetails!.location!.propertyId!,
          //                     userType: 2,
          //                   ),
          //                   transition: Transition
          //                       .rightToLeft, // Choose from various transition options
          //                   duration: const Duration(milliseconds: 500),
          //                 );
          //                 // Navigator.push(
          //                 //     context,
          //                 //     MaterialPageRoute(
          //                 //         builder: (context) => MyPropertyReviewScreen(
          //                 //               propertyId: myratings!.propertyDetails!
          //                 //                   .location!.propertyId!,
          //                 //               userType: 2,
          //                 //             )));
          //               },
          //               child: RatingPropertyConatiner(
          //                 isEnrolled: true,
          //                 propertyImage:
          //                     myratings!.propertyDetails!.media[0].filePath!,
          //                 propertyAddress:
          //                     '${myratings!.propertyDetails!.location!.area},${myratings!.propertyDetails!.location!.city}',
          //                 propertyShortName:
          //                     myratings!.propertyDetails!.propertyName!,
          //                 expectedRent:
          //                     myratings!.propertyDetails!.expectedRent!,
          //                 userRatedCount:
          //                     myratings!.propertyDetails!.userCount!,
          //                 userRating:
          //                     myratings!.propertyDetails!.overallRating!,
          //                 propertyCategory:
          //                     myratings!.propertyDetails!.category!,
          //               ),
          //             ),
          //             const SizedBox(height: 10),
          //             Container(
          //               decoration: BoxDecoration(
          //                   borderRadius: BorderRadius.circular(15)),
          //               height: 15.px,
          //               child: SmoothPageIndicator(
          //                 controller: controller,
          //                 count: 1,
          //                 effect: ExpandingDotsEffect(
          //                     dotHeight: ScreenUtils.calculateHeightPercentage(
          //                         context, 60),
          //                     dotWidth: ScreenUtils.calculateWidthPercentage(
          //                         context, 40),
          //                     dotColor: const Color.fromRGBO(237, 181, 46, 0.4),
          //                     activeDotColor: AppColors.secondary_color,
          //                     radius: 0),
          //               ),
          //             ),
          //             MyReviews(
          //               review: myratings!.ratingDetails!.bestReviews,
          //               starRating: myratings!.ratingDetails!.rating!,
          //             ),
          //             // Stack(children: [
          //             //   Divider(),
          //             //    Align(
          //             //     alignment: Alignment.center,
          //             //      child: Container(
          //             //       decoration: BoxDecoration(
          //             //         borderRadius: BorderRadius.circular(
          //             //           15
          //             //         )
          //             //       ),
          //             //                  height: 15.px,
          //             //                  child: SmoothPageIndicator(
          //             //                    controller: controller,
          //             //                    count: 1,
          //             //                    effect: ExpandingDotsEffect(
          //             //                      dotHeight: ScreenUtils.calculateHeightPercentage(context, 60),
          //             //                      dotWidth: ScreenUtils.calculateWidthPercentage(context, 40),
          //             //                      dotColor: Color.fromRGBO(237, 181, 46, 0.4),
          //             //                      activeDotColor: AppColors.secondary_color,
          //             //                      radius: 0
          //             //                    ),
          //             //                  ),
          //             //                ),
          //             //    ),
          //             //   ]),
          //
          //             //   Padding(
          //             //     padding: const EdgeInsets.symmetric(horizontal: 12.0),
          //             //     child: Container(
          //             //       margin: EdgeInsets.symmetric(vertical: 16),
          //             //       padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          //             //       decoration: BoxDecoration(
          //             //         color: Color(0xFFFFF3E0), // light orange background
          //             //         borderRadius: BorderRadius.circular(40), // pill shape
          //             //       ),
          //             //       child: Row(
          //             //         mainAxisSize: MainAxisSize.min,
          //             //         children: [
          //             //           // Icon circle
          //             //           Container(
          //             //             width: 36,
          //             //             height: 36,
          //             //             decoration: BoxDecoration(
          //             //               color: Color(0xFFFF9E14), // orange icon background
          //             //               shape: BoxShape.circle,
          //             //             ),
          //             //             child: Center(
          //             //               child: SvgPicture.asset( 'assets/campaign.svg',height: 25,),
          //             //             ),
          //             //           ),
          //             //           SizedBox(width: 12),
          //             //           // Text
          //             //           Expanded(
          //             //             child: Text(
          //             //               'Next quarter rating (Q2) will open on Mar 21, 2025',
          //             //               style: TextStyle(
          //             //                 fontSize: 13,
          //             //                 fontWeight: FontWeight.bold,
          //             //                 color: Colors.black,
          //             //               ),
          //             //             ),
          //             //           ),
          //             //         ],
          //             //       ),
          //             //     ),
          //             //   )
          //           ],
          //         ),
          //       ),
    );
  }
}
