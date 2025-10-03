import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import 'package:google_fonts/google_fonts.dart';

import 'package:who_we/constants/imageconstants.dart';
import 'package:who_we/modal/getAllReviewsModal.dart';

class ReviewContainer extends StatefulWidget {
  final String? tenantFullName;
  final String profileImage;
  final String recentDate;
  final String propertyName;
  final ReviewList? reviewList;

  ReviewContainer({
    super.key,
    required this.tenantFullName,
    required this.profileImage,
    required this.recentDate,
    this.reviewList,
    required this.propertyName,
  });

  @override
  State<ReviewContainer> createState() => _ReviewContainerState();
}

class _ReviewContainerState extends State<ReviewContainer>
    with SingleTickerProviderStateMixin {
  Container _buildTabContainer(
      {required double widthPadding,
      required double heightPadding,
      required String text,
      required ratingCount,
      required List<String> ratings}) {
    var rating = double.parse(ratingCount);

    return Container(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: ratingCount == 0
            ? const Center(
                child: Text("Ratings will be updated on a three-month cycle."),
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      height: 10,
                    ),
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                          border: Border.all(color: Colors.black),
                          borderRadius: BorderRadius.circular(8)),
                      child: Text('${text}',
                          textScaler: const TextScaler.linear(1.2),
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w700,
                              color: Colors.black)),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    Row(
                      children: [
                        RatingBarIndicator(
                          rating: rating,
                          itemBuilder: (context, index) => const Icon(
                            Icons.star,
                            color: Colors.amber,
                          ),
                          itemCount: 5,
                          itemSize: 25.0,
                          direction: Axis.horizontal,
                        ),
                        const SizedBox(
                          width: 8,
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: widthPadding * .02,
                              vertical: heightPadding * .004),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${rating}',
                                  textScaler: const TextScaler.linear(1.0),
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
                      ],
                    ),
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.start,
                    //   children: List.generate(
                    //     ratingCount,
                    //     (index) => Padding(
                    //       padding: EdgeInsets.only(left: widthPadding * .020),
                    //       child: Image.asset(
                    //         AppImages().startrating,
                    //         scale: 1.8,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    SizedBox(height: heightPadding * 0.002),
                    Column(
                      children: List.generate(
                        ratings.length,
                        (index) => Row(
                          // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              AppImages().checked,
                              height: 25, width: 25,
                              // scale: .8,
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.70,
                              child: Text(
                                ratings[index],
                                textScaleFactor: 1.1,
                                style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black.withOpacity(.5),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String? getReviewText() {
    switch (_tabController.index) {
      case 0:
        return widget.reviewList!.reviews!.quarter1?.review;
      case 1:
        return widget.reviewList!.reviews!.quarter2?.review;
      case 2:
        return widget.reviewList!.reviews!.quarter3?.review;
      case 3:
        return widget.reviewList!.reviews!.quarter4?.review;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    double widthPadding = MediaQuery.of(context).size.width;
    double heightPadding = MediaQuery.of(context).size.height;
    String? reviewText = getReviewText();
    return Card(
      elevation: 10.0,
      color: Colors.white,
      surfaceTintColor: Colors.white,
      child: Container(
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(8)),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.sizeOf(context).width * 0.04,
                  vertical: MediaQuery.sizeOf(context).height * 0.01),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 20,
                        child: CachedNetworkImage(
                          imageUrl: widget.profileImage,
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              const CircularProgressIndicator(),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.sizeOf(context).width * 0.030,
                      ),
                      Text("${widget.tenantFullName}",
                          textScaleFactor: 1.2,
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w700,
                              color: Colors.black)),
                    ],
                  ),
                  Column(
                    children: [
                      Text("${widget.propertyName}",
                          textScaleFactor: 1.2,
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w500,
                              color: Colors.black.withOpacity(0.6))),
                      Text("${widget.recentDate}",
                          textScaleFactor: 1.2,
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w500,
                              color: Colors.black.withOpacity(0.6))),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(
              thickness: 2.0,
            ),
            Container(
              child: DefaultTabController(
                length: 4,
                child: Column(
                  children: [
                    TabBar(
                      controller: _tabController,
                      indicatorColor: const Color(0xff0024A5),
                      indicatorSize: TabBarIndicatorSize.label,
                      indicatorWeight: 5.0,
                      tabs: [
                        if (widget.reviewList!.reviews!.quarter1 != null)
                          Tab(
                            child: Text(
                              '1st quarter',
                              textAlign: TextAlign.center,
                              textScaleFactor: 1.2,
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black),
                            ),
                          ),
                        if (widget.reviewList!.reviews!.quarter2 != null)
                          Tab(
                            child: Text(
                              '2nd quarter',
                              textAlign: TextAlign.center,
                              textScaleFactor: 1.2,
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black),
                            ),
                          ),
                        if (widget.reviewList!.reviews!.quarter3 != null)
                          Tab(
                            child: Text(
                              '3rd quarter',
                              textAlign: TextAlign.center,
                              textScaleFactor: 1.2,
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black),
                            ),
                          ),
                        if (widget.reviewList!.reviews!.quarter4 != null)
                          Tab(
                            child: Text(
                              '4th quarter',
                              textAlign: TextAlign.center,
                              textScaleFactor: 1.2,
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black),
                            ),
                          )
                      ],
                    ),
                    Card(
                      color: Colors.white,
                      surfaceTintColor: Colors.white,
                      elevation: 20.0,
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.2,
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            if (widget.reviewList!.reviews!.quarter1 != null)
                              _buildTabContainer(
                                widthPadding: widthPadding,
                                heightPadding: heightPadding,
                                text:
                                    '${widget.reviewList!.reviews!.quarter1!.category}',
                                ratingCount:
                                    widget.reviewList!.reviews!.quarter1 != null
                                        ? widget.reviewList!.reviews!.quarter1!
                                            .rating
                                        : "0.0",
                                ratings:
                                    widget.reviewList!.reviews!.quarter1 != null
                                        ? widget.reviewList!.reviews!.quarter1!
                                            .subcategory
                                        : [],
                              ),
                            if (widget.reviewList!.reviews!.quarter2 != null)
                              _buildTabContainer(
                                widthPadding: widthPadding,
                                heightPadding: heightPadding,
                                text:
                                    '${widget.reviewList!.reviews!.quarter2!.category}',
                                ratingCount:
                                    widget.reviewList!.reviews!.quarter2 != null
                                        ? widget.reviewList!.reviews!.quarter2!
                                            .rating
                                        : "0.0",
                                ratings:
                                    widget.reviewList!.reviews!.quarter2 != null
                                        ? widget.reviewList!.reviews!.quarter2!
                                            .subcategory
                                        : [],
                              ),
                            if (widget.reviewList!.reviews!.quarter3 != null)
                              _buildTabContainer(
                                  widthPadding: widthPadding,
                                  heightPadding: heightPadding,
                                  text:
                                      '${widget.reviewList!.reviews!.quarter3!.category}',
                                  ratingCount:
                                      widget.reviewList!.reviews!.quarter3 !=
                                              null
                                          ? widget.reviewList!.reviews!
                                              .quarter3!.rating
                                          : "0.0",
                                  ratings:
                                      widget.reviewList!.reviews!.quarter3 !=
                                              null
                                          ? widget.reviewList!.reviews!
                                              .quarter3!.subcategory
                                          : []),
                            if (widget.reviewList!.reviews!.quarter4 != null)
                              _buildTabContainer(
                                  widthPadding: widthPadding,
                                  heightPadding: heightPadding,
                                  text:
                                      '${widget.reviewList!.reviews!.quarter4!.category}',
                                  ratingCount:
                                      widget.reviewList!.reviews!.quarter4 !=
                                              null
                                          ? widget.reviewList!.reviews!
                                              .quarter4!.rating
                                          : "0.0",
                                  ratings:
                                      widget.reviewList!.reviews!.quarter4 !=
                                              null
                                          ? widget.reviewList!.reviews!
                                              .quarter4!.subcategory
                                          : []),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(
              thickness: 10.0,
            ),
            reviewText != null
                ? Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.sizeOf(context).width * 0.030,
                      vertical: MediaQuery.sizeOf(context).height * 0.010,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Comments',
                            textScaleFactor: 1.2,
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w700,
                                color: Colors.black)),
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.010,
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: widthPadding * 0.04,
                              vertical: heightPadding * 0.02),
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12.0)),
                          child: Text(
                            reviewText,
                            textScaleFactor: 1.2,
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w400,
                                color: Colors.black),
                          ),
                        )
                      ],
                    ),
                  )
                : Container(),
            const SizedBox(
              height: 15,
            )
          ],
        ),
      ),
    );
  }
}
