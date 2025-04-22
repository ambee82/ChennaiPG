import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/myRatingsModal.dart';
import 'package:who_we/view/UserRatings/myPropertyreviewScreen.dart';
import 'package:who_we/view/UserRatings/myPropertyRating.dart';
import 'package:who_we/view/UserRatings/myReviews.dart';
import 'package:who_we/view/UserRatings/ratingProfile.dart';
import 'package:who_we/view/UserRatings/ratingPropertyContainer.dart';
import 'package:who_we/widgets/customLoader.dart';

class OwnerMyRatings extends StatefulWidget {
  final bool isBottomMenu;
  final VoidCallback? onDashBoardBack;
  const OwnerMyRatings(
      {super.key, required this.isBottomMenu, this.onDashBoardBack});

  @override
  State<OwnerMyRatings> createState() => _OwnerMyRatingsState();
}

class _OwnerMyRatingsState extends State<OwnerMyRatings> {
  bool _isLoading = false;
  Data? myratings;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getMyRatings();
  }

  void _getMyRatings() async {
    setState(() {
      _isLoading = true;
    });

    await WebService.getOwnerRatings().then((value) {
      try {
        if (value.statuscode == 200) {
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
      body: _isLoading
          ? CustomLoader()
          : myratings == null
              ? Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 14,
                      ),
                      child: Text(
                        'My ratings',
                        style: GoogleFonts.nunito(
                            fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Image.asset(
                            //   'assets/decorationImage/noRatings.png',
                            //   height: 200,
                            //   width: 200,
                            // ),
                            Image.asset(
                              'assets/sampleUse/NoRatingsImage.png',
                              height: 200,
                              width: 200,
                            ),
                            Text(
                              'No ratings found',
                              style: GoogleFonts.nunito(
                                  fontSize: 18, fontWeight: FontWeight.w400),
                            ),
                            SizedBox(
                              height: 50,
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        // surfaceTintColor: Colors.white,
                        color: Colors.white,
                        // elevation: 10.0,
                        child: RatingProfile(
                          profileImage:
                              myratings!.userDetails!.profileImages != null
                                  ? myratings!.userDetails!.profileImages!
                                  : "",
                          wowId: myratings!.userDetails!.whoweId!,
                          name:
                              "${myratings!.userDetails!.firstName} ${myratings!.userDetails!.lastName}",
                          starRating: myratings!.ratingDetails!.rating!,
                          ratedUser: myratings!.ratingDetails!.userCount!,
                        ),
                      ),
                      Divider(),
                      Container(
                        // surfaceTintColor: Colors.white,
                        color: Colors.white,
                        // elevation: 10.0,
                        child: MyReviews(
                          review: myratings!.ratingDetails!.bestReviews,
                        ),
                      ),

                      Divider(),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: widthPadding * .04,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              ' My Properties',
                              style: GoogleFonts.nunito(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            TextButton(
                              onPressed: () {
                                Get.to(
                                  MyPropertyRatings(
                                    tabs: 1,
                                  ),
                                  transition: Transition
                                      .rightToLeft, // Choose from various transition options
                                  duration: Duration(milliseconds: 500),
                                );
                                // Navigator.push(
                                //     context,
                                //     MaterialPageRoute(
                                //         builder: (context) => MyPropertyRatings(
                                //               tabs: 1,
                                //             )));
                              },
                              child: Text(' See all',
                                  style: GoogleFonts.nunito(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.secondary_color)),
                            )
                          ],
                        ),
                      ),
                      // SizedBox(
                      //   height: MediaQuery.sizeOf(context).height * 0.01,
                      // ),
                      InkWell(
                        onTap: () {
                          Get.to(MyPropertyReviewScreen(
                            propertyId: myratings!
                                .propertyDetails!.location!.propertyId!,
                            userType: 1,
                          ));
                          // Navigator.push(
                          //     context,
                          //     MaterialPageRoute(
                          //         builder: (context) => MyPropertyReviewScreen(
                          //               propertyId: myratings!
                          //                   .propertyDetails!.location!.propertyId!,
                          //               userType: 1,
                          //             )));
                        },
                        child: RatingPropertyConatiner(
                          isEnrolled: true,
                          propertyImage:
                              myratings!.propertyDetails!.media[0].filePath!,
                          propertyAddress:
                              '${myratings!.propertyDetails!.location!.area},${myratings!.propertyDetails!.location!.city}',
                          propertyShortName:
                              myratings!.propertyDetails!.propertyName!,
                          expectedRent:
                              myratings!.propertyDetails!.expectedRent!,
                          userRatedCount:
                              myratings!.propertyDetails!.userCount!,
                          userRating:
                              myratings!.propertyDetails!.overallRating!,
                          propertyCategory:
                              myratings!.propertyDetails!.category!,
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
