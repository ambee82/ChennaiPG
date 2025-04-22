import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:linear_progress_bar/linear_progress_bar.dart';

import 'package:who_we/constants/imageconstants.dart';
import 'package:who_we/modal/getAllReviewsModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';

import 'package:who_we/view/UserRatings/reviewContainer.dart';
import 'package:who_we/widgets/customLoader.dart';

class MyReviewScreen extends StatefulWidget {
  const MyReviewScreen({super.key});

  @override
  State<MyReviewScreen> createState() => _MyReviewScreenState();
}

class _MyReviewScreenState extends State<MyReviewScreen> {
  bool _isLoading = false;
  Data? myReviews;

  @override
  void initState() {
    super.initState();
    _getAllReviews();
  }

  void _getAllReviews() async {
    setState(() {
      _isLoading = true;
    });
    await WebService.getAllReviews().then((value) {
      if (value.statuscode == 200) {
        setState(() {
          myReviews = value.data!;
          _isLoading = false;
        });
      } else {
        _isLoading = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    double widthPadding = MediaQuery.of(context).size.width;
    double heightPadding = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: CustomAppBarHeader(
          // isBottomMenu: false,
          ),
      body: _isLoading
          ? CustomLoader()
          : SingleChildScrollView(
              child: Column(
                children: [
                  // myreview row started
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.015,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Card(
                      elevation: 10.0,
                      color: Colors.white,
                      surfaceTintColor: Colors.white,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8)),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(' My Reviews',
                                    textScaler: TextScaler.linear(1.40),
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black)),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: widthPadding * .02,
                                          vertical: heightPadding * .004),
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text('${myReviews!.rating!}',
                                              textScaler:
                                                  TextScaler.linear(1.0),
                                              style: GoogleFonts.nunito(
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white)),
                                          SizedBox(
                                            width: widthPadding * .010,
                                          ),
                                          Image.asset(
                                            AppImages().startrating,
                                            color: Colors.white,
                                            scale: 2.4,
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: widthPadding * .020,
                                    ),
                                    Text('${myReviews!.userCount} Rated',
                                        textScaler: TextScaler.linear(1.0),
                                        style: GoogleFonts.nunito(
                                            fontWeight: FontWeight.w500,
                                            color:
                                                Colors.black.withOpacity(.5)))
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(
                              height: heightPadding * .020,
                            ),
                            RowIndicator(
                              currentSteps: ((myReviews!.ratingCountsByCategory!
                                              .the5Star! /
                                          myReviews!.userCount!) *
                                      100)
                                  .toInt(),
                              color: Colors.green,
                              fixedrating: '5',
                              userCount:
                                  myReviews!.ratingCountsByCategory!.the5Star!,
                            ),
                            RowIndicator(
                              currentSteps: ((myReviews!.ratingCountsByCategory!
                                              .the4Star! /
                                          myReviews!.userCount!) *
                                      100)
                                  .toInt(),
                              color: Colors.green.shade400,
                              fixedrating: '4',
                              userCount:
                                  myReviews!.ratingCountsByCategory!.the4Star!,
                            ),
                            RowIndicator(
                              currentSteps: ((myReviews!.ratingCountsByCategory!
                                              .the3Star! /
                                          myReviews!.userCount!) *
                                      100)
                                  .toInt(),
                              color: Colors.lightGreen,
                              fixedrating: '3',
                              userCount:
                                  myReviews!.ratingCountsByCategory!.the3Star!,
                            ),
                            RowIndicator(
                              currentSteps: ((myReviews!.ratingCountsByCategory!
                                              .the2Star! /
                                          myReviews!.userCount!) *
                                      100)
                                  .toInt(),
                              color: Colors.amber,
                              fixedrating: '2',
                              userCount:
                                  myReviews!.ratingCountsByCategory!.the2Star!,
                            ),
                            RowIndicator(
                              currentSteps: ((myReviews!.ratingCountsByCategory!
                                              .the1Star! /
                                          myReviews!.userCount!) *
                                      100)
                                  .toInt(),
                              color: Colors.red,
                              fixedrating: '1',
                              userCount:
                                  myReviews!.ratingCountsByCategory!.the1Star!,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.sizeOf(context).width * 0.040,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(' All  Reviews',
                            textScaler: TextScaler.linear(1.20),
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w700,
                                color: Colors.black)),
                      ],
                    ),
                  ),

                  Container(
                    height: heightPadding * 0.5,
                    child: ListView.separated(
                        shrinkWrap: true,
                        physics: AlwaysScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          var reviews = myReviews!.reviewList[index];

                          DateTime dateTime = DateTime.parse(
                              reviews.tenantDetails!.lastUpdatedReviewDate!);
                          String formattedDateStr = formatDateString(
                              reviews.tenantDetails!.lastUpdatedReviewDate!);
                          // Regular expression to capture the day, month, and year parts
                          RegExp regExp = RegExp(r'(\d+)([A-Za-z]+)(\d+)');

                          // Replace the matches with the desired format
                          String formattedDate = formattedDateStr
                              .replaceAllMapped(regExp, (Match match) {
                            return '${match.group(1)} ${match.group(2)} ${match.group(3)}';
                          });
                          return ReviewContainer(
                            tenantFullName:
                                '${reviews.tenantDetails!.firstName}',
                            profileImage:
                                reviews.tenantDetails!.profileImage != null
                                    ? '${reviews.tenantDetails!.profileImage}'
                                    : "",
                            recentDate: '${formattedDate}',
                            reviewList: reviews,
                            propertyName:
                                '${reviews.reviews!.quarter1!.propertyName}',
                          );
                        },
                        separatorBuilder: (context, index) {
                          return SizedBox(
                            height: 10,
                          );
                        },
                        itemCount: myReviews!.reviewList.length),
                  )

                  // Padding(
                  //   padding: EdgeInsets.symmetric(
                  //       horizontal: MediaQuery.sizeOf(context).width * 0.040,
                  //       vertical: MediaQuery.sizeOf(context).height * 0.01),
                  // child: ReviewContainer(
                  //   tenantFullName: '${myReviews.ratingCountsByCategory}',
                  //   profileImage: '',
                  // ),
                  // ),
                  // Padding(
                  //   padding: EdgeInsets.symmetric(
                  //       horizontal: MediaQuery.sizeOf(context).width * 0.040,
                  //       vertical: MediaQuery.sizeOf(context).height * 0.01),
                  //   child: ReviewContainer(
                  //     tenantFullName: '',
                  //     profileImage: '',
                  //   ),
                  // ),
                ],
              ),
            ),
    );
  }

  String formatDateString(String dateStr) {
    // Parse the original date string
    DateTime parsedDate = DateTime.parse(dateStr);

    // Format the date to the desired format
    DateFormat formatter = DateFormat('dMMMyyyy');
    String formattedDate = formatter.format(parsedDate);

    return formattedDate;
  }
}

class RowIndicator extends StatelessWidget {
  RowIndicator(
      {super.key,
      required this.currentSteps,
      required this.color,
      required this.fixedrating,
      required this.userCount});
  final int currentSteps;
  final Color color;
  final String fixedrating;
  final int userCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          vertical: MediaQuery.sizeOf(context).height * 0.006),
      child: Row(
        // mainAxisSize: MainAxisSize.min,
        // mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text('${userCount} People',
              textScaler: TextScaler.linear(1.0),
              style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w500,
                  color: Colors.black.withOpacity(.5))),
          SizedBox(
            width: MediaQuery.sizeOf(context).width * 0.05,
          ),
          Container(
            width: MediaQuery.sizeOf(context).width * .5,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressBar(
                minHeight: 10,
                maxSteps: 5,
                progressType:
                    LinearProgressBar.progressTypeLinear, // Use Linear progress
                currentStep: currentSteps,
                progressColor: color,
                backgroundColor: Colors.grey.shade300,
              ),
            ),
          ),
          SizedBox(
            width: MediaQuery.sizeOf(context).width * 0.05,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(fixedrating.toString(),
                  textScaler: TextScaler.linear(1.0),
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500, color: Colors.black)),
              SizedBox(
                width: 10,
              ),
              Icon(
                Icons.star,
                color: Colors.amber,
              ),
            ],
          )
        ],
      ),
    );
  }
}
