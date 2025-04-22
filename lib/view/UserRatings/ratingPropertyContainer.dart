import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class RatingPropertyConatiner extends StatefulWidget {
  final String propertyImage;
  final String propertyAddress;
  final String propertyShortName;
  final String expectedRent;
  final int userRatedCount;

  final dynamic userRating;
  final String propertyCategory;
  final bool? isEnrolled;
  RatingPropertyConatiner({
    super.key,
    required this.propertyImage,
    required this.propertyAddress,
    required this.propertyShortName,
    required this.expectedRent,
    required this.userRatedCount,
    this.userRating,
    required this.propertyCategory,
    this.isEnrolled,
  });

  @override
  State<RatingPropertyConatiner> createState() => _RatingPropertyState();
}

class _RatingPropertyState extends State<RatingPropertyConatiner> {
  bool isFavourite = true;
  void onTapFavourite() {
    isFavourite = !isFavourite;
  }

  @override
  Widget build(BuildContext context) {
    double widthPadding = MediaQuery.of(context).size.width;
    double heightPadding = MediaQuery.of(context).size.height;
    double roundedValue;

    try {
      double doubleValue = double.parse(widget.userRating.toString());
      roundedValue = doubleValue;
    } catch (e) {
      roundedValue = 0; // Default value in case of conversion failure
      print("Error parsing userRating: $e");
    }
    return Card(
      elevation: 5,
      surfaceTintColor: Colors.transparent,
      child: Container(
        color: Colors.transparent,
        padding: EdgeInsets.symmetric(
            horizontal: widthPadding * 0.020, vertical: heightPadding * 0.006),
        // padding: ,

        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: widthPadding * 0.40,
                                  height: heightPadding * 0.15,
                                  // padding: EdgeInsets.all(5),
                                  child: CachedNetworkImage(
                                    imageUrl: "${widget.propertyImage}",
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) =>
                                        CircularProgressIndicator(),
                                    errorWidget: (context, url, error) =>
                                        Icon(Icons.error),
                                  ),
                                ),
                              ),
                              if (widget.isEnrolled != null &&
                                  widget.isEnrolled!)
                                Positioned(
                                  left: 10,
                                  top: 10,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor: Colors.green,
                                          radius: 5,
                                        ),
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Text(
                                          "Active",
                                          style: GoogleFonts.nunito(
                                              fontSize: 12,
                                              color: Colors.black,
                                              fontWeight: FontWeight.w700),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          // RichText(
                          //   textScaleFactor: 1.2,
                          //   text: TextSpan(
                          //     style: GoogleFonts.nunito(
                          //       color: Colors.black,
                          //     ),
                          //     children: <TextSpan>[
                          //       TextSpan(
                          //         text: '₹${widget.expectedRent}/',
                          //         style: GoogleFonts.nunito(
                          //             fontWeight: FontWeight.w600,
                          //             color: AppColors.secondary_color),
                          //       ),
                          //       TextSpan(
                          //         text: 'month',
                          //         style: GoogleFonts.nunito(
                          //             fontWeight: FontWeight.w500,
                          //             color: Colors.black.withOpacity(0.5)),
                          //       ),
                          //     ],
                          //   ),
                          // ),
                        ],
                      ),
                      SizedBox(
                        width: widthPadding * .03,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        // mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text('${widget.propertyShortName}',
                              textScaleFactor: 1.10,
                              style: GoogleFonts.nunito(
                                fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black)),
                          SizedBox(
                            width: 160,
                            child: Text('${widget.propertyAddress}.',
                                overflow: TextOverflow.clip,
                                softWrap: true,
                                textScaleFactor: 1.0,
                                style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black.withOpacity(.5))),
                          ),
                          // Text('${widget.city}',
                          //     textScaleFactor: 1.0,
                          //     style: GoogleFonts.nunito(
                          //         fontWeight: FontWeight.w500,
                          //         color: Colors.black.withOpacity(.5))),
                          // SizedBox(height: heightPadding * .009),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              RatingBarIndicator(
                                rating: roundedValue,
                                itemBuilder: (context, index) => Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                ),
                                itemCount: 5,
                                itemSize: 20.0,
                                direction: Axis.horizontal,
                              ),
                              // SizedBox(
                              //   width: widthPadding * .040,
                              // ),
                              // if (widget.userRating != "null")
                              //   Text('${widget.userRating}', //
                              //       style: GoogleFonts.nunito(
                              //           fontWeight: FontWeight.w700,
                              //           fontSize: 16.px,
                              //           color: Colors.black)),
                            ],
                          ),

                          Text(
                            '${widget.userRatedCount} Rated',
                            textScaleFactor: 1.2,
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Colors.black.withOpacity(.5),
                            ),
                          ),

                          // SizedBox(
                          //   height: heightPadding * .006,
                          // ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
