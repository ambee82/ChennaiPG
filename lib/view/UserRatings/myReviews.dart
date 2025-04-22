import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:who_we/constants/colorconstants.dart';

import 'package:who_we/utils/myRatingsModal.dart';
import 'package:super_tooltip/super_tooltip.dart';

import 'package:who_we/utils/responsiveUtils.dart';
import 'package:flutter/rendering.dart';

// class MyReviews extends StatefulWidget {
//   final List<LatestReview> review;
//   const MyReviews({super.key, required this.review});

//   @override
//   State<MyReviews> createState() => _MyReviewsState();
// }

// class _MyReviewsState extends State<MyReviews> {
//   final controller = PageController(viewportFraction: 1.0);
//   final _controller = SuperTooltipController();
//   @override
//   Widget build(BuildContext context) {
//     double widthPadding = MediaQuery.of(context).size.width;
//     double heightPadding = MediaQuery.of(context).size.height;
//     return Container(
//       padding: EdgeInsets.symmetric(
//           horizontal: widthPadding * .04, vertical: heightPadding * .01),
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Row(
//                 children: [
//                   RichText(
//                     text: TextSpan(
//                         text: 'My Reviews',
//                         style: GoogleFonts.nunito(
//                             fontWeight: FontWeight.w700,
//                             fontSize: 16.px,
//                             color: Colors.black),
//                         children: [
//                           // TextSpan(
//                           //   text: '(246)',
//                           //   style: GoogleFonts.nunito(
//                           //       fontWeight: FontWeight.w600,
//                           //       fontSize: 16.px,
//                           //       color: Colors.black.withOpacity(.5)),
//                           // )
//                         ]),
//                   ),
//                   SizedBox(
//                     width: 0,
//                   ),
//                   SuperTooltip(
//                     showBarrier: true,
//                     controller: _controller,
//                     showDropBoxFilter: false,
//                     popupDirection: TooltipDirection.down,
//                     content: SingleChildScrollView(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             "Understand How Our Rating System Works!",
//                             softWrap: true,
//                             style: GoogleFonts.nunito(
//                                 color: AppColors.secondary_color,
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600),
//                           ),
//                           SizedBox(height: 10),
//                           Text(
//                             "1. Authentic Reviews",
//                             softWrap: true,
//                             style: GoogleFonts.nunito(
//                                 color: AppColors.secondary_color,
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600),
//                           ),
//                           Text(
//                             "Our platform encourages genuine feedback from current and former residents. "
//                             "Users can submit reviews quarterly, which allows them to really get to know their collaborator.",
//                             softWrap: true,
//                             style: GoogleFonts.nunito(
//                                 color: Colors.black, fontSize: 14),
//                           ),
//                           SizedBox(height: 10),
//                           Text(
//                             "2. Thorough Review Screening",
//                             softWrap: true,
//                             style: GoogleFonts.nunito(
//                                 color: AppColors.secondary_color,
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600),
//                           ),
//                           Text(
//                             "We ensure the quality of our reviews through manual screening. "
//                             "Our team meticulously checks each review to maintain the highest standards of authenticity.",
//                             softWrap: true,
//                             style: GoogleFonts.nunito(
//                                 color: Colors.black, fontSize: 14),
//                           ),
//                           SizedBox(height: 10),
//                           Text(
//                             "3. Scoring-Based Rating Calculation",
//                             softWrap: true,
//                             style: GoogleFonts.nunito(
//                                 color: AppColors.secondary_color,
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600),
//                           ),
//                           Text(
//                             "Our ratings are based on a scoring system where users rate their experiences on a scale of 1 to 5. "
//                             "Additionally, users rate specific aspects of the property or locality. "
//                             "This detailed approach ensures a nuanced overall rating.",
//                             softWrap: true,
//                             style: GoogleFonts.nunito(
//                                 color: Colors.black, fontSize: 14),
//                           ),
//                         ],
//                       ),
//                     ),
//                     child: IconButton(
//                       icon: Icon(
//                         Icons.info,
//                         color: AppColors.secondary_color,
//                       ),
//                       onPressed: () async {
//                         await _controller.showTooltip();

//                         // Action when the icon is pressed
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           IntrinsicHeight(
//             child: PageView.builder(
//               controller: controller,
//               itemCount: widget.review.length,
//               itemBuilder: (BuildContext context, int index) {
//                 return Container(
//                   //elevation: 20.0,
//                   //surfaceTintColor: Colors.white,
//                   color: Colors.white,
//                   child: Padding(
//                     padding: EdgeInsets.only(bottom: heightPadding * .02),
//                     child: Container(
//                       padding: EdgeInsets.symmetric(
//                         horizontal: widthPadding * .04,
//                         vertical: heightPadding * .006,
//                       ),
//                       child: SingleChildScrollView(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.spaceAround,
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             // Adding the category text
//                             Container(
//                               padding: EdgeInsets.all(5),
//                               decoration: BoxDecoration(
//                                   border: Border.all(
//                                       color: AppColors.primary_color),
//                                   borderRadius: BorderRadius.circular(8)),
//                               child: Text(
//                                 widget.review[index].category!,
//                                 textScaleFactor: 1.2,
//                                 style: GoogleFonts.nunito(
//                                   fontWeight: FontWeight.bold,
//                                   color: AppColors.primary_color,
//                                 ),
//                               ),
//                             ),
//                             SizedBox(
//                               height: 15,
//                             ),
//                             // Generating the subcategory list
//                             ...List.generate(
//                               widget.review[index].subcategory.length,
//                               (indexs) => Padding(
//                                 padding:
//                                     const EdgeInsets.symmetric(vertical: 4.0),
//                                 child: Row(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Icon(
//                                       Icons.check_circle,
//                                       color: AppColors.secondary_color,
//                                       size: 20,
//                                     ),
//                                     SizedBox(
//                                       width: 6,
//                                     ),
//                                     SizedBox(
//                                       width: MediaQuery.of(context).size.width *
//                                           0.70,
//                                       child: Text(
//                                         widget
//                                             .review[index].subcategory[indexs],
//                                         textScaleFactor: 1.1,
//                                         style: GoogleFonts.nunito(
//                                           fontWeight: FontWeight.w500,
//                                           color: Colors.black.withOpacity(.5),
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//           SizedBox(
//             height: 15.px,
//             child: SmoothPageIndicator(
//               controller: controller,
//               count: widget.review.length,
//               effect: ExpandingDotsEffect(
//                 dotHeight: ScreenUtils.calculateHeightPercentage(context, 60),
//                 dotWidth: ScreenUtils.calculateWidthPercentage(context, 40),
//                 dotColor: Color.fromRGBO(237, 181, 46, 0.4),
//                 activeDotColor: AppColors.primary_color,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

class MyReviews extends StatefulWidget {
  final List<LatestReview> review;
  const MyReviews({super.key, required this.review});

  @override
  State<MyReviews> createState() => _MyReviewsState();
}

class _MyReviewsState extends State<MyReviews> {
  final controller = PageController(viewportFraction: 1.0);
  final _controller = SuperTooltipController();

  double currentPageHeight = 100.0;

  // double _calculateHeightForPage(int index) {
  //   // Example calculation, adjust according to your content
  //   int subcategoryCount = widget.review[index].subcategory.length;
  //   return 100.0 + (subcategoryCount * 40.0); // Basic estimate
  // }

  final List<GlobalKey> _keyList = [];
   int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    double widthPadding = MediaQuery.of(context).size.width;
    double heightPadding = MediaQuery.of(context).size.height;
    _keyList.clear();
    for (var i = 0; i < widget.review.length; i++) {
      _keyList.add(GlobalKey());
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: widthPadding * .04,
        vertical: heightPadding * .005,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              RichText(
                text: TextSpan(
                  text: 'My Reviews',
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.px,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(width: 0),
              SuperTooltip(
                showBarrier: true,
                controller: _controller,
                showDropBoxFilter: false,
                popupDirection: TooltipDirection.down,
                content: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTooltipText(
                        "Explore our rating system!",
                        AppColors.secondary_color,
                        FontWeight.w600,
                      ),
                      SizedBox(height: 10),
                      _buildTooltipText(
                        "1. Authentic Reviews",
                        AppColors.secondary_color,
                        FontWeight.w600,
                      ),
                      _buildTooltipText(
                        "Our platform encourages genuine feedback from current and former residents. Users can submit reviews quarterly, which allows them to really get to know their collaborator.",
                      ),
                      SizedBox(height: 10),
                      _buildTooltipText(
                        "2. Thorough Review Screening",
                        AppColors.secondary_color,
                        FontWeight.w600,
                      ),
                      _buildTooltipText(
                        "We ensure the quality of our reviews through manual screening. Our team meticulously checks each review to maintain the highest standards of authenticity.",
                      ),
                      SizedBox(height: 10),
                      _buildTooltipText(
                        "3. Scoring-Based Rating Calculation",
                        AppColors.secondary_color,
                        FontWeight.w600,
                      ),
                      _buildTooltipText(
                        "Our ratings are based on a scoring system where users rate their experiences on a scale of 1 to 5. Additionally, users rate specific aspects of the property or locality. This detailed approach ensures a nuanced overall rating.",
                      ),
                    ],
                  ),
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.info,
                    color: AppColors.secondary_color,
                  ),
                  onPressed: () async {
                    await _controller.showTooltip();
                  },
                ),
              ),
            ],
          ),
           GestureDetector(
            onHorizontalDragUpdate: (details) {
              // Detect swipe left or right and update the current index
              if (details.primaryDelta! > 0) {
                // Swiped right
                if (currentIndex > 0) {
                  setState(() {
                    currentIndex--;
                  });
                }
              } else if (details.primaryDelta! < 0) {
                // Swiped left
                if (currentIndex < widget.review.length - 1) {
                  setState(() {
                    currentIndex++;
                  });
                }
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              child: _buildAutoCategory(
                context,
                widget.review[currentIndex],
                currentIndex,
              ),
            ),
          ),

          // AnimatedContainer(
          //   duration: const Duration(milliseconds: 300),
          //   child: Row(
          //     children:widget.review.map((review) {
          //       return _buildAutoCategory(context, review, widget.review.indexOf(review));
          //     }).toList() ,
          //   ),
          
          // ),



          SizedBox(
            height: 15.px,
            child: SmoothPageIndicator(
              controller: controller,
              count: widget.review.length,
              effect: ExpandingDotsEffect(
                dotHeight: ScreenUtils.calculateHeightPercentage(context, 60),
                dotWidth: ScreenUtils.calculateWidthPercentage(context, 40),
                dotColor: Color.fromRGBO(237, 181, 46, 0.4),
                activeDotColor: AppColors.primary_color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Text _buildTooltipText(String text, [Color? color, FontWeight? fontWeight]) {
    return Text(
      text,
      softWrap: true,
      style: GoogleFonts.nunito(
        color: color ?? Colors.black,
        fontSize: 14,
        fontWeight: fontWeight ?? FontWeight.normal,
      ),
    );
  }

  Widget _buildAutoCategory(
      BuildContext context, LatestReview latestReview, int index) {
    return IntrinsicHeight(
      child: Container(
      key: GlobalKey(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: EdgeInsets.all(3),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary_color),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                latestReview.category ?? "",
                textScaleFactor: 1.0,
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary_color,
                ),
              ),
            ),
            SizedBox(height: 15),
            ..._buildSubcategoryList(
              latestReview.subcategory ?? [],
              context,
            ),
          ]),
        ),
      ),
    );
  }

  List<Widget> _buildSubcategoryList(
    List<String> subcategories,
    BuildContext context,
  ) {
    return List.generate(
      subcategories.length,
      (index) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle,
                  color: AppColors.secondary_color,
                  size: 20,
                ),
                SizedBox(width: 6),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.70,
                  child: Text(
                    subcategories[index],
                    textScaleFactor: 1.1,
                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500,
                      color: Colors.black.withOpacity(.5),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

//

