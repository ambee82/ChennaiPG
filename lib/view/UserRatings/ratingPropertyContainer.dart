import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/utils/app_theme.dart';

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

    return
        // Padding(
        //   padding: const EdgeInsets.symmetric(horizontal: 8.0),
        //   child: Card(
        //       elevation: 5,
        //       surfaceTintColor: Colors.white,
        //       shadowColor: Colors.white,
        //       child: Container(
        //         decoration: BoxDecoration(
        //             borderRadius: BorderRadius.circular(12), color: Colors.white),
        //         child: Row(children: [
        //           Container(
        //             child: Stack(children: [
        //               ClipRRect(
        //                 borderRadius: BorderRadius.circular(12),
        //                 child: Container(
        //                   width: widthPadding * 0.40,
        //                   height: heightPadding * 0.15,
        //                   // padding: EdgeInsets.all(5),
        //                   child: CachedNetworkImage(
        //                     imageUrl: "${widget.propertyImage}",
        //                     fit: BoxFit.cover,
        //                     placeholder: (context, url) =>
        //                         CircularProgressIndicator(),
        //                     errorWidget: (context, url, error) => Icon(Icons.error),
        //                   ),
        //                 ),
        //               ),
        //               if (widget.isEnrolled != null && widget.isEnrolled!)
        //                 Positioned(
        //                   left: 10,
        //                   top: 10,
        //                   child: Container(
        //                     padding:
        //                         EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        //                     decoration: BoxDecoration(
        //                       borderRadius: BorderRadius.circular(8),
        //                       color: Colors.white.withOpacity(0.7),
        //                     ),
        //                     child: Row(
        //                       children: [
        //                         CircleAvatar(
        //                           backgroundColor: Colors.green,
        //                           radius: 5,
        //                         ),
        //                         SizedBox(
        //                           width: 5,
        //                         ),
        //                         Text(
        //                           "Active",
        //                           style: AppTextStyles.optionLabel,
        //                         )
        //                       ],
        //                     ),
        //                   ),
        //                 ),

        //             ]),
        //           ),
        //           Padding(
        //             padding: const EdgeInsets.symmetric(horizontal: 15),
        //             child: Column(
        //               crossAxisAlignment: CrossAxisAlignment.start,
        //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //               children: [
        //                 Text('${widget.propertyShortName}',
        //                     textScaleFactor: 1.10, style: AppTextStyles.heading18),
        //                 SizedBox(
        //                   width: 160,
        //                   child: Text('${widget.propertyAddress}.',
        //                       overflow: TextOverflow.clip,
        //                       softWrap: true,
        //                       textScaleFactor: 1.0,
        //                       style: AppTextStyles.regWith),
        //                 ),
        //                 Row(
        //                   mainAxisAlignment: MainAxisAlignment.start,
        //                   children: [
        //                     RatingBarIndicator(
        //                       rating: roundedValue,
        //                       itemBuilder: (context, index) => Icon(
        //                         Icons.star,
        //                         color: Colors.amber,
        //                       ),
        //                       itemCount: 5,
        //                       itemSize: 25.0,
        //                       direction: Axis.horizontal,
        //                     ),
        //                   ],
        //                 ),

        //               ],
        //             ),
        //           ),
        //         ]),
        //       )),
        // );
        Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Card(
        elevation: 5,
        surfaceTintColor: const Color(0XFFF4F6FF),
        shadowColor: const Color(0XFFF4F6FF),
        child: Container(
          //height: MediaQuery.of(context).size.height * 0.18,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.amber,
          ),
          child: Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0XFFF4F6FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        width: 120,
                                        height: 120,
                                        // padding: EdgeInsets.all(5),
                                        child: CachedNetworkImage(
                                          imageUrl: "${widget.propertyImage}",
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) =>
                                              const CircularProgressIndicator(),
                                          errorWidget: (context, url, error) =>
                                              const Icon(Icons.error),
                                        ),
                                      ),
                                    ),
                                    if (widget.isEnrolled != null &&
                                        widget.isEnrolled!)
                                      Positioned(
                                        left: 10,
                                        top: 10,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            color:
                                                Colors.white.withOpacity(0.7),
                                          ),
                                          child: Row(
                                            children: [
                                              const CircleAvatar(
                                                backgroundColor: Colors.green,
                                                radius: 5,
                                              ),
                                              const SizedBox(
                                                width: 5,
                                              ),
                                              Text(
                                                "Active",
                                                style:
                                                    AppTextStyles.optionLabel,
                                              )
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(
                              width: widthPadding * .03,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const SizedBox(
                                  height: 10,
                                ),
                                Text('${widget.propertyShortName}',
                                    textScaleFactor: 1.10,
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16.px,
                                      color: Colors.black,
                                    )),
                                const SizedBox(height: 3),
                                SizedBox(
                                  // color: Colors.amber,
                                  width: MediaQuery.of(context).size.width * .5,
                                  child: Text('${widget.propertyAddress}.',
                                      overflow: TextOverflow.clip,
                                      softWrap: true,
                                      maxLines: 1,
                                      textScaleFactor: 1.0,
                                      style: GoogleFonts.nunito(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black.withOpacity(0.5),
                                      )),
                                ),
                                const SizedBox(
                                  height: 3,
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    RatingBarIndicator(
                                      rating: roundedValue,
                                      itemBuilder: (context, index) =>
                                          const Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                      ),
                                      itemCount: 5,
                                      itemSize: 30.0,
                                      direction: Axis.horizontal,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child:
                              Text('Based on ${widget.userRatedCount} ratings',
                                  textScaleFactor: 1.2,
                                  style: GoogleFonts.nunito(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black.withOpacity(0.5),
                                  )),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
