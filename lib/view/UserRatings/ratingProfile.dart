import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';

import 'package:who_we/constants/imageconstants.dart';
import 'package:who_we/utils/app_theme.dart';

class RatingProfile extends StatefulWidget {
  final String profileImage;
  final String name;
  final String wowId;
  final double starRating;
  final int ratedUser;
  RatingProfile(
      {super.key,
      required this.profileImage,
      required this.name,
      required this.wowId,
      required this.starRating,
      required this.ratedUser});

  @override
  State<RatingProfile> createState() => _RatingProfileState();
}

class _RatingProfileState extends State<RatingProfile> {
  @override
  // Widget build(BuildContext context) {
  //   double widthPadding = MediaQuery.of(context).size.width;
  //   double heightPadding = MediaQuery.of(context).size.height;
  //   return Container(
  //     padding: EdgeInsets.symmetric(vertical: heightPadding * .02),
  //     child: Column(
  //       children: [
          // CircleAvatar(
          //   backgroundColor: Colors.grey.withOpacity(0.75),
          //    radius: 40,
          //   child: CircleAvatar(
       
          //     backgroundColor: AppColors.secondary_color.withOpacity(0.8),
          //     child: widget.profileImage.isEmpty
          //         ? Center(
          //             child: Icon(Icons.person, color: Colors.white),
          //           )
          //         : null,
          //     backgroundImage: widget.profileImage.isNotEmpty
          //         ? CachedNetworkImageProvider("${widget.profileImage}")
          //         : null,
          //     radius: 35,
          //   ),
          // ),
  //         SizedBox(
  //           height: heightPadding * .010,
  //         ),
          // Text(
          //   "${widget.name}",
          //   textScaleFactor: 1.6,
          //   style: GoogleFonts.nunito(
          //       fontWeight: FontWeight.w600, color: Colors.black),
          // ),
  //         SizedBox(
  //           height: heightPadding * .010,
  //         ),

          //  RichText(
          //                 text: TextSpan(
          //                   children: [
          //                     TextSpan(
          //                       text: "ID : ",
          //                       style: AppTextStyles.wowId()
          //                     ),
          //                     TextSpan(
          //                       text: "${widget.wowId}",
          //                       style:AppTextStyles.wowId()
          //                     ),
          //                   ],
          //                 ),
          //               ),
  //         SizedBox(height: heightPadding * .010),
  //         Container(
  //           padding: EdgeInsets.symmetric(
  //               horizontal: widthPadding * .02, vertical: heightPadding * .004),
  //           decoration: BoxDecoration(
  //             color: Colors.green,
  //             borderRadius: BorderRadius.circular(8.0),
  //           ),
  //           child: Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               Text("${widget.starRating}",
  //                   textScaleFactor: 1.2,
  //                   style: GoogleFonts.nunito(
  //                       fontWeight: FontWeight.w700, color: Colors.white)),
  //               SizedBox(
  //                 width: widthPadding * .010,
  //               ),
  //               Image.asset(
  //                 AppImages().startrating,
  //                 color: Colors.white,
  //                 scale: 2.2,
  //               ),
  //             ],
  //           ),
  //         ),
  //         SizedBox(
  //           height: heightPadding * .010,
  //         ),
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             Padding(
  //               padding: EdgeInsets.symmetric(horizontal: widthPadding * .040),
  //               child: Container(
  //                 height: heightPadding * .020,
  //                 width: widthPadding * .004,
  //                 color: Colors.black,
  //               ),
  //             ),
  //             Text(
  //               '${widget.ratedUser} Rated',
  //               textScaleFactor: 1.2,
  //               style: GoogleFonts.nunito(
  //                 fontWeight: FontWeight.w500,
  //                 color: Colors.black.withOpacity(.5),
  //               ),
  //             ),
  //           ],
  //         )
  //       ],
  //     ),
  //   );
  // }

  int currentQuarter = 1; // Q1 by default

 Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Profile, Name, ID, Rating
          Row(
            children: [
              // Profile Image
          //               CircleAvatar(
          //   backgroundColor: Colors.grey.withOpacity(0.75),
          //    radius: 40,
          //   child: CircleAvatar(
       
          //     backgroundColor: AppColors.secondary_color.withOpacity(0.8),
          //     child: widget.profileImage.isEmpty
          //         ? Center(
          //             child: Icon(Icons.person, color: Colors.white),
          //           )
          //         : null,
          //     backgroundImage: widget.profileImage.isNotEmpty
          //         ? CachedNetworkImageProvider("${widget.profileImage}")
          //         : null,
          //     radius: 40,
          //   ),
          // ),
          CircleAvatar(
                                radius: 38,
                                backgroundColor: Colors.grey.shade200,
                                backgroundImage: widget.profileImage != ""
                                    ? CachedNetworkImageProvider(
                                        widget.profileImage)
                                    : AssetImage('assets/guest_profile.png') as ImageProvider,
                               
                              ),
              SizedBox(width: 12),

              // Name & ID & Ratings
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${widget.name}",
                        style: GoogleFonts.nunito(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.black
                        )),
                          RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "ID : ",
                                style:GoogleFonts.nunito(
        fontWeight: FontWeight.w400,
        fontSize: 16,
        color: Colors.black,
      )
                              ),
                              TextSpan(
                                text: "${widget.wowId}",
                                    style: GoogleFonts.nunito(
                          fontSize: 16,
                          color: Colors.grey[600],
                        )
                              ),
                            ],
                          ),
                        ),
                    // Text("${widget.wowId}",
                        // style: GoogleFonts.nunito(
                        //   fontSize: 13,
                        //   color: Colors.grey[600],
                        // )),
                  ],
                ),
              ),

              // Rating Box
              Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Text("${widget.starRating}",
                            style: TextStyle(color: Colors.white, fontSize: 14)),
                        SizedBox(width: 4),
                        Icon(Icons.star, color: Colors.white, size: 16),
                      ],
                    ),
                  ),
                   SizedBox(height: 8),
              Text('${widget.ratedUser} Ratings',
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    color: Colors.grey[600],
                  )),
                ],
              ),
             
            ],
          ),

          SizedBox(height: 12),

         // Description
          // Align(
          //   alignment: Alignment.centerLeft,
          //   child: Text(
          //     "Happy customer reward tracker",
          //     style: GoogleFonts.nunito(
          //         fontSize: 16, fontWeight: FontWeight.w500),
          //   ),
          // ),

          // SizedBox(height: 20),

          // // Progress Bar with Star & Labels
          // Stack(
          //   clipBehavior: Clip.none,
          //   children: [
          //     // Progress Bar
          //     Container(
          //       height: 18,
          //       decoration: BoxDecoration(
          //         borderRadius: BorderRadius.circular(20),
          //         color: Colors.grey[300],
          //       ),
          //       child: Row(
          //         children: List.generate(4, (index) {
          //           return Expanded(
          //             child: Container(
          //               decoration: BoxDecoration(
          //                 color: index < currentQuarter
          //                     ? AppColors.secondary_color
          //                     : Colors.white,
          //                 borderRadius: index == 0
          //                     ? BorderRadius.only(
          //                         topLeft: Radius.circular(20),
          //                         bottomLeft: Radius.circular(20))
          //                     : index == 3
          //                         ? BorderRadius.only(
          //                             topRight: Radius.circular(20),
          //                             bottomRight: Radius.circular(20))
          //                         : BorderRadius.zero,
          //                 border:  Border(
          //                         right: BorderSide(
          //                           color: Colors.grey,
          //                           width: 2,
          //                         ),
          //                          left: BorderSide(
          //                           color: Colors.grey,
          //                           width: 2,
          //                         ),
          //                          top: BorderSide(
          //                           color: Colors.grey,
          //                           width: 2,
          //                         ),
          //                          bottom: BorderSide(
          //                           color: Colors.grey,
          //                           width: 2,
          //                         ),
          //                       )
          //                     ,
          //               ),
          //             ),
          //           );
          //         }),
          //       ),
          //     ),

          //     // Star Icon above currentQuarter
          //     Positioned(
          //       left: (width - 52) / 4 * (currentQuarter - 1) + 35,
          //       top: -10,
          //       child: CircleAvatar(
          //          radius: 17,
          //         backgroundColor: AppColors.secondary_color,
          //         child: CircleAvatar(
          //           radius: 14,
          //           backgroundColor: Colors.white,
          //           child: Icon(Icons.star, color: Colors.orange, size: 18),
          //         ),
          //       ),
          //     ),

          //     // Labels under Q1–Q4
          //     Positioned(
          //       bottom: -26,
          //       left: 0,
          //       right: 0,
          //       child: Row(
          //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //         children: List.generate(4, (index) {
          //           return Expanded(
          //             child: Center(
          //               child: Text(
          //                 'Q${index + 1}',
          //                 style: GoogleFonts.nunito(
          //                   color: Colors.grey,
          //                     fontSize: 13, fontWeight: FontWeight.w600),
          //               ),
          //             ),
          //           );
          //         }),
          //       ),
          //     ),
          //   ],
          // ),
      SizedBox(height: 8),
          ],
      ),
    );
  }
}
