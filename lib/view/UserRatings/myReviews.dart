import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import 'package:who_we/utils/myRatingsModal.dart';
import 'package:super_tooltip/super_tooltip.dart';

class MyReviews extends StatefulWidget {
  final List<LatestReview> review;
  final double starRating;
  const MyReviews({super.key, required this.review, required this.starRating});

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Rating and Review',
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w700,
                      fontSize: 16.px,
                      color: Colors.black)),
              const Spacer(),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF002D9C), // Deep blue background
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Q1',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // SizedBox(width: 6),
                  ...List.generate(
                    3,
                    (index) => Padding(
                      padding: const EdgeInsets.only(left: 6.0),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.lock,
                          size: 16,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Row(
          //   children: [
          //     RichText(
          //       text: TextSpan(
          //         text: 'My rating & reviews',
          //         style: AppTextStyles.properptyName
          //       ),
          //     ),
          //     SizedBox(width: 0),
          // SuperTooltip(
          //   showBarrier: true,
          //   controller: _controller,
          //   showDropBoxFilter: false,
          //   popupDirection: TooltipDirection.down,
          //   content: SingleChildScrollView(
          //     child: Column(
          //       crossAxisAlignment: CrossAxisAlignment.start,
          //       children: [
          //         _buildTooltipText(
          //           "Explore our rating system!",
          //           AppColors.secondary_color,
          //           FontWeight.w600,
          //         ),
          //         SizedBox(height: 10),
          //         _buildTooltipText(
          //           "1. Authentic Reviews",
          //           AppColors.secondary_color,
          //           FontWeight.w600,
          //         ),
          //         _buildTooltipText(
          //           "Our platform encourages genuine feedback from current and former residents. Users can submit reviews quarterly, which allows them to really get to know their collaborator.",
          //         ),
          //         SizedBox(height: 10),
          //         _buildTooltipText(
          //           "2. Thorough Review Screening",
          //           AppColors.secondary_color,
          //           FontWeight.w600,
          //         ),
          //         _buildTooltipText(
          //           "We ensure the quality of our reviews through manual screening. Our team meticulously checks each review to maintain the highest standards of authenticity.",
          //         ),
          //         SizedBox(height: 10),
          //         _buildTooltipText(
          //           "3. Scoring-Based Rating Calculation",
          //           AppColors.secondary_color,
          //           FontWeight.w600,
          //         ),
          //         _buildTooltipText(
          //           "Our ratings are based on a scoring system where users rate their experiences on a scale of 1 to 5. Additionally, users rate specific aspects of the property or locality. This detailed approach ensures a nuanced overall rating.",
          //         ),
          //       ],
          //     ),
          //   ),
          //   child: IconButton(
          //     icon: Icon(
          //       Icons.info,
          //       color: AppColors.secondary_color,
          //     ),
          //     onPressed: () async {
          //       await _controller.showTooltip();
          //     },
          //   ),
          // ),
          //   ],
          // ),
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

          // SizedBox(
          //   height: 15.px,
          //   child: SmoothPageIndicator(
          //     controller: controller,
          //     count: widget.review.length,
          //     effect: ExpandingDotsEffect(
          //       dotHeight: ScreenUtils.calculateHeightPercentage(context, 60),
          //       dotWidth: ScreenUtils.calculateWidthPercentage(context, 40),
          //       dotColor: Color.fromRGBO(237, 181, 46, 0.4),
          //       activeDotColor: AppColors.secondary_color,
          //     ),
          //   ),
          // ),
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
          padding: const EdgeInsets.symmetric(vertical: 10),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            RatingBarIndicator(
              rating: widget.starRating,
              itemBuilder: (context, index) => const Icon(
                Icons.star,
                color: Colors.amber,
              ),
              itemCount: 5,
              itemSize: 55.0,
              direction: Axis.horizontal,
            ),

            const SizedBox(height: 8),
            // Container(
            //   padding: EdgeInsets.all(7),
            //   decoration: BoxDecoration(
            //     border: Border.all(color: Color(0XFFADADAD)
            //   //  AppColors.primary_color
            //     ),
            //     borderRadius: BorderRadius.circular(8),
            //   ),
            //   child: Text(
            //     latestReview.category ?? "",
            //     textScaleFactor: 1.0,
            //     style: GoogleFonts.nunito(
            //       fontWeight: FontWeight.bold,
            //       color: Colors.black,
            //       fontSize: 14,
            //      // AppColors.primary_color,
            //     ),
            //   ),
            // ),
            // SizedBox(height: 15),
            // ..._buildSubcategoryList(
            //   latestReview.subcategory ?? [],
            //   context,
            // ),
//             Container(
//   padding: EdgeInsets.all(12),
//   decoration: BoxDecoration(
//     color: Color(0XFFF4F6FF),
//    // border: Border.all(color: Colors.grey.shade300),
//     borderRadius: BorderRadius.circular(8),
//   ),
//   child: Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: _buildSubcategoryList(latestReview.subcategory ?? [], context),
//   ),
// ),

            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0XFFF4F6FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Theme(
                data: Theme.of(context).copyWith(
                    dividerColor: Colors.transparent), // Removes lines
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(top: 0),
                  initiallyExpanded: true, // optional
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        latestReview.category ?? "",
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 14,
                          // AppColors.primary_color,
                        ),
                      ),
                      Text(
                        latestReview.title ?? "",
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontSize: 14,
                          // AppColors.primary_color,
                        ),
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.keyboard_arrow_up,
                      color: Color(0XFF2E2E2E)), // matches the arrow in image
                  children: _buildSubcategoryList(
                      latestReview.subcategory ?? [], context),
                ),
              ),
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
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SvgPicture.asset(
              'assets/comments.svg',
              color: const Color(0XFFD9D9D9),
              height: 18,
              width: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                subcategories[index],
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: const Color(0XFF2E2E2E),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//
