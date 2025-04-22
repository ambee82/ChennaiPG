import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/imageconstants.dart';
import 'package:who_we/modal/propertyRateReview.dart';

class HistoryContainer extends StatefulWidget {
  final String? tenantFullName;
  final String profileImage;
  final String recentDate;
  final Current? reviewList;
  final reviews2;
  final bool? reviews2Added;

  HistoryContainer({
    super.key,
    required this.tenantFullName,
    required this.profileImage,
    required this.recentDate,
    this.reviewList,
    this.reviews2,
    this.reviews2Added,
  });

  @override
  State<HistoryContainer> createState() => _HistoryContainerState();
}

class _HistoryContainerState extends State<HistoryContainer>
    with SingleTickerProviderStateMixin {
  Container _buildTabContainer(
      {required double widthPadding,
      required double heightPadding,
      required String text,
      required ratingCount,
      required List<String> ratings}) {
    return Container(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: ratingCount == 0
            ? Center(
                child: Text("Ratings will be updated on a three-month cycle."),
              )
            : SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(
                      height: 10,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: List.generate(
                            ratingCount.toInt(),
                            (index) => Padding(
                              padding:
                                  EdgeInsets.only(left: widthPadding * .020),
                              child: Image.asset(
                                AppImages().startrating,
                                scale: 1.8,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 12,
                        ),
                        Container(
                          padding:
                              EdgeInsets.symmetric(vertical: 2, horizontal: 16),
                          decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20)),
                          child: Center(
                            child: Text(
                              "${ratingCount.toDouble()}",
                              overflow: TextOverflow.ellipsis,
                              textScaleFactor: 1.0,
                              style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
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

    _tabController = TabController(
        length: widget.reviews2Added != null && widget.reviews2Added!
            ? widget.reviews2.length
            : 4,
        vsync: this);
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
    if (widget.reviews2Added != null && widget.reviews2Added!) {
      switch (_tabController.index) {
        case 0:
          return getSingleReview(0);
        case 1:
          return getSingleReview(1);
        case 2:
          return getSingleReview(2);
        case 3:
          return getSingleReview(3);
        default:
          return null;
      }
    } else {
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
  }

// entry.key == 'quarter_2'
//                 ? entry.value['review']
//                 : entry.key == 'quarter_3'
//                     ? entry.value['review']
//                     : entry.value['review'];

  getSingleReview(int qtr) {
    if (qtr == 0) {
      for (int i = 0; i < widget.reviews2.length; i++)
        for (var entry in widget.reviews2[i].entries)
          return entry.key == 'quarter_1' ? entry.value['review'] : "";
    } else if (qtr == 1) {
      for (int i = 0; i < widget.reviews2.length; i++)
        for (var entry in widget.reviews2[i].entries)
          return entry.key == 'quarter_2' ? entry.value['review'] : "";
    } else if (qtr == 2) {
      for (int i = 0; i < widget.reviews2.length; i++)
        for (var entry in widget.reviews2[i].entries)
          return entry.key == 'quarter_3' ? entry.value['review'] : "";
    } else {
      for (int i = 0; i < widget.reviews2.length; i++)
        for (var entry in widget.reviews2[i].entries)
          return entry.key == 'quarter_4' ? entry.value['review'] : "";
    }
  }

  @override
  Widget build(BuildContext context) {
    double widthPadding = MediaQuery.of(context).size.width;
    double heightPadding = MediaQuery.of(context).size.height;
    String? reviewText = getReviewText();

    Future.delayed(Duration(seconds: 2), () {
      print('reviewText $reviewText');
    });

    return Container(
      decoration: BoxDecoration(
          border: Border.all(width: 0.5, color: Colors.grey.withOpacity(0.75)),
          color: Colors.white,
          borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor:
                            AppColors.secondary_color.withOpacity(0.3),
                        child: CachedNetworkImage(
                          imageUrl: widget.profileImage,
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              CircularProgressIndicator(),
                          errorWidget: (context, url, error) => Icon(
                            Icons.person,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.sizeOf(context).width * 0.030,
                      ),
                      Expanded(
                        child: Text(
                          "${widget.tenantFullName}",
                          overflow: TextOverflow.ellipsis,
                          textScaleFactor: 1.2,
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 90,
                  child: Text(
                    "${widget.recentDate}",
                    overflow:
                        TextOverflow.ellipsis, // Just in case the date is long
                    textScaleFactor: 1.2,
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.black.withOpacity(0.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(
            thickness: 1.0,
          ),
          Container(
            child: DefaultTabController(
              length: 4,
              child: Column(
                children: [
                  TabBar(
                    controller: _tabController,
                    indicatorColor: Color(0xff0024A5),
                    indicatorSize: TabBarIndicatorSize.label,
                    indicatorWeight: 5.0,
                    tabs: [
                      if (widget.reviews2Added != null && widget.reviews2Added!)
                        for (int i = 0; i < widget.reviews2.length; i++)
                          for (var entry in widget.reviews2[i].entries)
                            Tab(
                              child: Text(
                                entry.key == 'quarter_1'
                                    ? '1st Qtr'
                                    : entry.key == 'quarter_2'
                                        ? '2nd Qtr'
                                        : entry.key == 'quarter_3'
                                            ? '3rd Qtr'
                                            : '4th Qtr',
                                textAlign: TextAlign.center,
                                textScaleFactor: 1.2,
                                style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black),
                              ),
                            ),
                      if (widget.reviews2Added == null ||
                          !widget.reviews2Added!) ...[
                        Tab(
                          child: Text(
                            '1st Qtr',
                            textAlign: TextAlign.center,
                            textScaleFactor: 1.2,
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w500,
                                color: Colors.black),
                          ),
                        ),
                        Tab(
                          child: Text(
                            '2nd Qtr',
                            textAlign: TextAlign.center,
                            textScaleFactor: 1.2,
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w500,
                                color: Colors.black),
                          ),
                        ),
                        Tab(
                          child: Text(
                            '3rd Qtr',
                            textAlign: TextAlign.center,
                            textScaleFactor: 1.2,
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w500,
                                color: Colors.black),
                          ),
                        ),
                        Tab(
                          child: Text(
                            '4th Qtr',
                            textAlign: TextAlign.center,
                            textScaleFactor: 1.2,
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w500,
                                color: Colors.black),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Container(
                    height: MediaQuery.of(context).size.height * 0.25,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        if (widget.reviews2Added != null &&
                            widget.reviews2Added!)
                          for (int i = 0; i < widget.reviews2.length; i++)
                            for (var entry in widget.reviews2[i].entries)
                              _buildTabContainer(
                                widthPadding: widthPadding,
                                heightPadding: heightPadding,
                                text:
                                    'This is the best app in which, I can find a best accomodation',
                                ratingCount: entry.value['rating'],
                                ratings: (entry.value['subcategory']
                                        as List<dynamic>)
                                    .cast<String>(),
                              ),
                        if (widget.reviews2Added == null ||
                            !widget.reviews2Added!)
                          _buildTabContainer(
                            widthPadding: widthPadding,
                            heightPadding: heightPadding,
                            text:
                                'This is the best app in which, I can find a best accomodation',
                            ratingCount: widget.reviewList!.reviews!.quarter1 !=
                                    null
                                ? widget.reviewList!.reviews!.quarter1!.rating
                                : 0,
                            ratings:
                                widget.reviewList!.reviews!.quarter1 != null
                                    ? widget.reviewList!.reviews!.quarter1!
                                        .subcategory
                                    : [],
                          ),
                        if (widget.reviews2Added == null ||
                            !widget.reviews2Added!)
                          _buildTabContainer(
                            widthPadding: widthPadding,
                            heightPadding: heightPadding,
                            text:
                                'Discover the ultimate accommodation solution with this exceptional app',
                            ratingCount: widget.reviewList!.reviews!.quarter2 !=
                                    null
                                ? widget.reviewList!.reviews!.quarter2!.rating
                                : 0,
                            ratings:
                                widget.reviewList!.reviews!.quarter2 != null
                                    ? widget.reviewList!.reviews!.quarter2!
                                        .subcategory
                                    : [],
                          ),
                        if (widget.reviews2Added == null ||
                            !widget.reviews2Added!)
                          _buildTabContainer(
                              widthPadding: widthPadding,
                              heightPadding: heightPadding,
                              text:
                                  'Uncover the perfect lodging option with this outstanding app',
                              ratingCount:
                                  widget.reviewList!.reviews!.quarter3 != null
                                      ? widget
                                          .reviewList!.reviews!.quarter3!.rating
                                      : 0,
                              ratings:
                                  widget.reviewList!.reviews!.quarter3 != null
                                      ? widget.reviewList!.reviews!.quarter3!
                                          .subcategory
                                      : []),
                        if (widget.reviews2Added == null ||
                            !widget.reviews2Added!)
                          _buildTabContainer(
                              widthPadding: widthPadding,
                              heightPadding: heightPadding,
                              text:
                                  'Explore top-tier accommodation choices effortlessly through this exceptional app',
                              ratingCount:
                                  widget.reviewList!.reviews!.quarter4 != null
                                      ? widget
                                          .reviewList!.reviews!.quarter4!.rating
                                      : 0,
                              ratings:
                                  widget.reviewList!.reviews!.quarter4 != null
                                      ? widget.reviewList!.reviews!.quarter4!
                                          .subcategory
                                      : []),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(
            thickness: 1.0,
          ),
          reviewText != null && reviewText != ""
              ? Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.sizeOf(context).width * 0.030,
                    vertical: MediaQuery.sizeOf(context).height * 0.007,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Comments',
                        textScaleFactor: 1.2,
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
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
                              fontWeight: FontWeight.w400, color: Colors.black),
                        ),
                      )
                    ],
                  ),
                )
              : Container(),
        ],
      ),
    );
  }
}
