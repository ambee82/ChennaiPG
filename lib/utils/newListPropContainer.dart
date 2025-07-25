import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/app_theme.dart';

import 'package:who_we/view/newLoginSignup/loginSignUp.dart';

// ignore: must_be_immutable
class NewListPropContainer extends StatefulWidget {
  final bool isEnroll;
  final String rent;
  final String shortNmae;
  final String fullAddress;
  final String city;
  final int verificationStatus;
  final String maintainanceAmt;
  final String propertyImage;
  final String propertySize;
  final int userrCount;
  bool? isFavourite;
  Function()? tapToFav;
  Function()? verification;
  final String buttonValue, propertyName, bedrooms, bathrooms;
  final String? bhkType, nearByPlaceName;
  final int selectedTab, furinishing;
  final String category, rating;
 final bool isLogggedin;
 final String shareLink;
  NewListPropContainer(
      {super.key,
      required this.isEnroll,
      required this.rent,
      this.isFavourite,
      this.tapToFav,
      required this.shortNmae,
      required this.fullAddress,
      required this.city,
      required this.propertyImage,
      this.verification,
      required this.propertySize,
      required this.buttonValue,
      required this.verificationStatus,
      this.bhkType,
      required this.maintainanceAmt,
      required this.userrCount,
      required this.selectedTab,
      required this.propertyName,
      this.nearByPlaceName,
      required this.bedrooms,
      required this.bathrooms,
      required this.rating,
      required this.furinishing,
      required this.category, required this.isLogggedin, required this.shareLink});

  @override
  State<NewListPropContainer> createState() => _NewListPropContainerState();
}

class _NewListPropContainerState extends State<NewListPropContainer> {
  bool? isLogggedin;

  PageController _pageController = PageController();
  int _currentPage = 0;

  void getLoggedin(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    isLogggedin = await prefs.getBool('isLoggedIn');
    print('islogged in=====${isLogggedin}');
    if (isLogggedin == false || isLogggedin == null) {
      // _loginBottomModal(context);
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => LoginSignup()));
    } else {
      if ((widget.verification != null && widget.verificationStatus == 0) ||
          widget.verificationStatus == 2) {
        widget.verification!();
      }
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page!.round();
      });
    });
   //  getLoggedin(context);

    // print(
    //     "{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}");

    // print("isEnroll ${widget.isEnroll.toString()}");
    // print("rent ${widget.rent.toString()}");
    // print("shortNmae ${widget.shortNmae.toString()}");

    // print("fullAddress ${widget.fullAddress.toString()}");
    // print("city ${widget.city.toString()}");
    // print("verificationStatus ${widget.verificationStatus.toString()}");

    // print("maintainanceAmt ${widget.maintainanceAmt.toString()}");
    // print("propertyImage ${widget.propertyImage.toString()}");
    // print("propertySize ${widget.propertySize.toString()}");

    // print("isFavourite ${widget.isFavourite.toString()}");
    // print("buttonValue ${widget.buttonValue.toString()}");
    // print("bhkType ${widget.bhkType.toString()}");

    // print("selectedTab ${widget.selectedTab.toString()}");

    // print(
    //     "{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{{}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}");
  }

  @override
  Widget build(BuildContext context) {
    String? buttonValue = "";
    if (widget.verificationStatus == 1) {
      buttonValue = "Verified";
    } else {
      buttonValue = "Show contacts";
    }

    return Stack(
      children: [
        Card(
          elevation: 8,
          shadowColor: Colors.white,
          surfaceTintColor: Colors.white,
          color: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                  colors: [Color(0XFFFFFFFF), Color(0XFFFDF6EF)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter),
              border: Border(
                top: BorderSide(color: AppColors.primary_color),
                left: BorderSide(
                  color: AppColors.primary_color,
                  width: 1.0,
                ),
                right: BorderSide(
                  color: AppColors.primary_color,
                  width: 1.0,
                ),
                bottom: BorderSide.none, // No bottom border
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Property Image
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(12)),
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        child: CachedNetworkImage(
                          imageUrl: "${widget.propertyImage}",
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              Center(child: CircularProgressIndicator()),
                          errorWidget: (context, url, error) =>
                              Icon(Icons.error),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 20,
                      top: 10,
                      child: Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            color: Color(0XFFFFF2E5)),
                        child: widget.isFavourite!
                            ? IconButton(
                                onPressed: () {
                                  widget.tapToFav!();
                                },
                                icon: Icon(
                                  Icons.favorite,
                                  color: AppColors.primary_color,
                                  size: 30,
                                ))
                            : IconButton(
                                onPressed: () {
                                  widget.tapToFav!();
                                },
                                icon: Icon(
                                  Icons.favorite_outline,
                                  color: Color(0XFFF3751C),
                                  size: 30,
                                ),
                              ),
                      ),
                    ),
                    if (widget.isLogggedin == true)
                      Positioned(
                        right: 20,
                        bottom: 10,
                        child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 0, vertical: 0),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                color: Color(0XFFFFF2E5)),
                            child: IconButton(
                                onPressed: () {
                                    Share.share(
          widget.shareLink,
          subject: 'Awesome Property for Rent',
        );
                                },
                                icon: Icon(
                                  Icons.share,
                                  color: Color(0XFFF3751C),
                                  size: 25,
                                ))),
                      ),
                  ],
                ),

                // Stack(
                //   children: [
                //     ClipRRect(
                //       borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                //       child: SizedBox(
                //         height: 150,
                //         width: double.infinity,
                //         child: widget.propertyImage.length == 1
                //             ? CachedNetworkImage(
                //                 imageUrl: widget.propertyImage[0],
                //                 fit: BoxFit.cover,
                //                 placeholder: (context, url) =>
                //                     const Center(child: CircularProgressIndicator()),
                //                 errorWidget: (context, url, error) => const Icon(Icons.error),
                //               )
                //             : PageView.builder(
                //                 controller: _pageController,
                //                 itemCount: widget.propertyImage.length,
                //                 onPageChanged: (index) {
                //                   setState(() {
                //                     _currentPage = index;
                //                   });
                //                 },
                //                 itemBuilder: (context, index) {
                //                   return CachedNetworkImage(
                //                     imageUrl: widget.propertyImage[index],
                //                     fit: BoxFit.cover,
                //                     placeholder: (context, url) =>
                //                         const Center(child: CircularProgressIndicator()),
                //                     errorWidget: (context, url, error) =>
                //                         const Icon(Icons.error),
                //                   );
                //                 },
                //               ),
                //       ),
                //     ),

                //     // Heart Icon (always shown)
                //     Positioned(
                //       right: 10,
                //       top: 10,
                //       child: Container(
                //         decoration: BoxDecoration(
                //           color: Colors.black.withOpacity(0.4),
                //           borderRadius: BorderRadius.circular(8),
                //         ),
                //         child: IconButton(
                //           onPressed: () => widget.tapToFav?.call(),
                //           icon: Icon(
                //             widget.isFavourite! ? Icons.favorite : Icons.favorite_border,
                //             color:
                //                 widget.isFavourite! ? AppColors.primary_color : Colors.white,
                //           ),
                //         ),
                //       ),
                //     ),

                //     // Page Indicator (only for multiple images)
                //     if (widget.propertyImage.length > 1)
                //       Positioned(
                //         bottom: 8,
                //         left: 0,
                //         right: 0,
                //         child: Row(
                //           mainAxisAlignment: MainAxisAlignment.center,
                //           children: List.generate(widget.propertyImage.length, (index) {
                //             return Container(
                //               margin: const EdgeInsets.symmetric(horizontal: 3),
                //               width: 8,
                //               height: 8,
                //               decoration: BoxDecoration(
                //                 shape: BoxShape.circle,
                //                 color: _currentPage == index
                //                     ? Colors.white
                //                     : Colors.white.withOpacity(0.5),
                //               ),
                //             );
                //           }),
                //         ),
                //       ),
                //   ],
                // ),

                // Below Image: Price + Rating
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: "₹${widget.rent}",
                                  style: GoogleFonts.nunito(
                                    color: Colors.orange,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text: '/Month',
                                  style: GoogleFonts.nunito(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              widget.selectedTab == 1 &&
                                      widget.bhkType != null &&
                                      widget.bhkType != ""
                                  ? Text(
                                      '${widget.bhkType!} ',
                                      overflow: TextOverflow.clip,
                                      style: GoogleFonts.nunito(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black,
                                      ),
                                    )
                                  : SizedBox.shrink(),
                              Text(
                                widget.selectedTab == 3
                                    ? "${widget.shortNmae}"
                                    : '${widget.shortNmae}',
                                overflow: TextOverflow.clip,
                                style: AppTextStyles.properptyName,
                              ),
                            ],
                          ),
                          // Property Name
                          widget.selectedTab != 3
                              ? Text(
                                  '${widget.propertyName}',
                                  style: GoogleFonts.nunito(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600),
                                )
                              : SizedBox.shrink(),
                          // Location
                          Container(
                            //color: Colors.amber,
                            child: Container(
                              //color: Colors.amber,
                              width: MediaQuery.of(context).size.width * 0.5,
                              child: Text(
                                '${widget.fullAddress}',
                                overflow: TextOverflow.clip,
                                style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                    color: Colors.grey[700]),
                              ),
                            ),
                          ),
                          // SizedBox(height: 2),
                          widget.selectedTab != 3
                              ? Text(
                                  '${widget.propertySize.replaceAll("sqft", "Sq.ft")}',
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 12,
                                    color: Colors.grey[700],
                                  ),
                                )
                              : SizedBox.shrink(),

                          // Size
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white,
                              border: Border(
                                top: BorderSide(color: AppColors.primary_color),
                                left: BorderSide(
                                  color: AppColors.primary_color,
                                  width: 1.0,
                                ),
                                right: BorderSide(
                                  color: AppColors.primary_color,
                                  width: 1.0,
                                ),
                                bottom: BorderSide(
                                  color: AppColors.primary_color,
                                  width: 1.0,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(5, (index) {
                                    double rating = 0.0;

                                    if (widget.maintainanceAmt != null) {
                                      try {
                                        rating = double.parse(
                                            widget.maintainanceAmt.toString());
                                      } catch (e) {
                                        rating =
                                            0.0; // fallback if parsing fails
                                      }
                                    }

                                    if (rating == 0) {
                                      return Icon(
                                        Icons.star_border,
                                        color: Colors.orange,
                                        size: 23,
                                      );
                                    } else if (index < rating.floor()) {
                                      return Icon(
                                        Icons.star,
                                        color: Colors.orange,
                                        size: 23,
                                      );
                                    } else if (index == rating.floor() &&
                                        rating % 1 != 0) {
                                      return Icon(
                                        Icons.star_half,
                                        color: Colors.orange,
                                        size: 23,
                                      );
                                    } else {
                                      return Icon(
                                        Icons.star_border,
                                        color: Colors.orange,
                                        size: 23,
                                      );
                                    }
                                  }),
                                ),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: widget.userrCount != 0
                                            ? 'Rated by '
                                            : 'Not rated yet',
                                        style: GoogleFonts.nunito(
                                            fontSize: 12,
                                            color: Colors.black87,
                                            fontWeight: FontWeight.w500),
                                      ),
                                      TextSpan(
                                        text: widget.userrCount != 0
                                            ? '${widget.userrCount} people'
                                            : '',
                                        style: GoogleFonts.nunito(
                                          fontSize: 12,
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Column(
                            children: [
                              // Features Row
                              Row(
                                mainAxisAlignment: widget.selectedTab == 2
                                    ? MainAxisAlignment.center
                                    : MainAxisAlignment.start,
                                children: [
                                  widget.selectedTab == 1
                                      ? FeatureCard1(
                                          title: 'Bed rooms',
                                          icon: 'assets/bed.svg',
                                          label: '${widget.bedrooms}')
                                      : SizedBox.shrink(),
                                  SizedBox(
                                    width: 4,
                                  ),
                                  //  if( widget.selectedTab == 2)
                                  //   FeatureCard(
                                  //       icon: Icons.bathtub,
                                  //       label: '${widget.bathrooms}'),
                                  // SizedBox(
                                  //   width: 3,
                                  // ),
                                  widget.category == 'PG'
                                      ? SizedBox.shrink()
                                      : FeatureCard(
                                          icon: 'assets/furniching.svg',
                                          label: widget.furinishing == 1
                                              ? 'Furnished'
                                              : widget.furinishing == 2
                                                  ? 'Semi'
                                                  : 'Unfurnished'),
                                ],
                              ),
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                ),

                widget.selectedTab == 3
                    ? Padding(
                        padding: const EdgeInsets.only(left: 8, bottom: 4),
                        child: SizedBox(
                          //color: Colors.amber,
                          width: MediaQuery.of(context).size.width * 0.94,
                          child: RichText(
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              style: AppTextStyles.propertySize,
                              children: [
                                TextSpan(
                                  text: 'Room type: ',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors
                                          .black), // Make "Room type:" bold
                                ),
                                TextSpan(
                                  text: widget.propertySize,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : SizedBox.shrink()
              ],
            ),
          ),
        ),
      ],
    );

    // Stack(
    //   children: [
    //     Card(
    //       elevation: 20,
    //       shadowColor: Colors.black,
    //       surfaceTintColor: Colors.white,
    //       color: Colors.white,
    //       child: Container(
    //         decoration: BoxDecoration(
    //           // border: Border.all(color: Colors.black.withOpacity(.4)),
    //           borderRadius: BorderRadius.circular(12),
    //         ),
    //         child: Column(
    //           crossAxisAlignment: CrossAxisAlignment.start,
    //           children: [
    //             ClipRRect(
    //               borderRadius: BorderRadius.circular(8),
    //               child: Stack(
    //                 children: [
    //                   Container(
    //                     height: 150,
    //                     width: MediaQuery.of(context).size.width,
    //                     decoration: BoxDecoration(),
    //                     child: CachedNetworkImage(
    //                       imageUrl: "${widget.propertyImage}",
    //                       fit: BoxFit.cover,
    //                       placeholder: (context, url) =>
    //                           CircularProgressIndicator(),
    //                       errorWidget: (context, url, error) =>
    //                           Icon(Icons.error),
    //                     ),
    //                   ),
    //                   Positioned(
    //                     right: 20,
    //                     top: 10,
    //                     child: Container(
    //                       padding:
    //                           EdgeInsets.symmetric(horizontal: 0, vertical: 0),
    //                       decoration: BoxDecoration(
    //                           borderRadius: BorderRadius.circular(8),
    //                           color: Colors.black.withOpacity(0.4)),
    //                       child: widget.isFavourite!
    //                           ? IconButton(
    //                               onPressed: () {
    //                                 widget.tapToFav!();
    //                               },
    //                               icon: Icon(
    //                                 Icons.favorite,
    //                                 color: AppColors.primary_color,
    //                               ))
    //                           : IconButton(
    //                               onPressed: () {
    //                                 widget.tapToFav!();
    //                               },
    //                               icon: Icon(
    //                                 Icons.favorite_outline,
    //                                 color: Colors.white,
    //                               ),
    //                             ),
    //                     ),
    //                   ),
    //                 ],
    //               ),
    //             ),
    //             Padding(
    //               padding: const EdgeInsets.symmetric(horizontal: 3),
    //               child: Row(
    //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                 crossAxisAlignment: CrossAxisAlignment.start,
    //                 children: [
    //                   SizedBox(
    //                     width: MediaQuery.of(context).size.width * 0.76,
    //                     child: Text(
    //                       widget.selectedTab == 3
    //                           ? "${widget.shortNmae} PG/Paying Guest"
    //                           : '${widget.shortNmae}',
    //                       overflow: TextOverflow.clip,
    //                       style: AppTextStyles.properptyName,
    //                     ),
    //                   ),
    //                   Text(
    //                     '${widget.selectedTab == 1 && widget.bhkType != null && widget.bhkType != "" ? widget.bhkType! : ""} ',
    //                     overflow: TextOverflow.clip,
    //                     style: AppTextStyles.properptyName,
    //                   ),
    //                 ],
    //               ),
    //             ),
    //             widget.selectedTab == 1
    //                 ? Padding(
    //                     padding: const EdgeInsets.symmetric(horizontal: 3),
    //                     child: Row(
    //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                       crossAxisAlignment: CrossAxisAlignment.start,
    //                       children: [
    //                         SizedBox(
    //                           width: MediaQuery.of(context).size.width * 0.46,
    //                           child: Text(
    //                             ' ${widget.propertyName}',
    //                             overflow: TextOverflow.clip,
    //                             style: AppTextStyles.heading14BlackMedium,
    //                           ),
    //                         ),
    //                         Text(
    //                           ' ${widget.propertySize}',
    //                           overflow: TextOverflow.clip,
    //                           style: AppTextStyles.propertySize,
    //                         ),
    //                       ],
    //                     ),
    //                   )
    //                 : SizedBox.shrink(),
    //             Row(
    //               mainAxisAlignment: MainAxisAlignment.start,
    //               children: [
    //                 Padding(
    //                   padding: const EdgeInsets.symmetric(horizontal: 3),
    //                   child: SizedBox(
    //                     width: MediaQuery.of(context).size.width * 0.86,
    //                     child: Text(
    //                       ' ${widget.fullAddress}',
    //                       overflow: TextOverflow.clip,
    //                       style: AppTextStyles.propertyAddress,
    //                     ),
    //                   ),
    //                 ),
    //               ],
    //             ),
    //             Padding(
    //               padding:
    //                   const EdgeInsets.symmetric(horizontal: 3, vertical: 0),
    //               child: Row(
    //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                 children: [
    // widget.selectedTab == 3
    //     ? SizedBox(
    //         width: MediaQuery.of(context).size.width * 0.55,
    //         child: RichText(
    //           overflow: TextOverflow.ellipsis,
    //           text: TextSpan(
    //             style: AppTextStyles.propertySize,
    //             children: [
    //               TextSpan(
    //                 text: 'Room type: ',
    //                 style: TextStyle(
    //                     fontWeight: FontWeight.bold,
    //                     color: Colors
    //                         .black), // Make "Room type:" bold
    //               ),
    //               TextSpan(
    //                 text: widget.propertySize,
    //               ),
    //             ],
    //           ),
    //         ),
    //       )
    //     : SizedBox.shrink(),
    //                   SizedBox(
    //                     height: 5,
    //                   ),
    //                   Row(
    //                     children: [
    //                       if (widget.userrCount != 0)
    //                         Row(
    //                           children: [
    //                             Icon(
    //                               Icons.person,
    //                               color: AppColors.secondary_color,
    //                             ),
    //                             SizedBox(
    //                               width: 5,
    //                             ),
    //                             Text(
    //                               '${widget.userrCount}',
    //                               overflow: TextOverflow.ellipsis,
    //                               style: GoogleFonts.nunito(
    //                                   fontSize: 16,
    //                                   color: Colors.black,
    //                                   fontWeight: FontWeight.w400),
    //                             ),
    //                           ],
    //                         ),
    //                       if (widget.maintainanceAmt != "0" &&
    //                           widget.maintainanceAmt != "")
    //                         SizedBox(
    //                           width: 10,
    //                         ),
    //                       if (widget.maintainanceAmt != "0" &&
    //                           widget.maintainanceAmt != "")
    //                         Row(
    //                           children: [
    //                             Icon(
    //                               Icons.star,
    //                               color: AppColors.primary_color,
    //                             ),
    //                             SizedBox(
    //                               width: 5,
    //                             ),
    //                             Text(
    //                               '${widget.maintainanceAmt}',
    //                               overflow: TextOverflow.ellipsis,
    //                               style: AppTextStyles.iconTextStyle,
    //                             ),
    //                           ],
    //                         ),
    //                     ],
    //                   ),
    //                 ],
    //               ),
    //             ),
    //             Padding(
    //               padding: const EdgeInsets.only(left: 10, right: 0),
    //               child: Row(
    //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //                 //mainAxisSize: MainAxisSize.min,
    //                 children: [
    //                   // Text(
    //                   //   '₹${widget.rent}' + '/month',
    //                   // style: AppTextStyles.rentAmount ,
    //                   // ),
    // RichText(
    //   text: TextSpan(
    //     children: [
    //       TextSpan(
    //           text: "₹${widget.rent}",
    //           style: AppTextStyles.rentAmount),
    //       TextSpan(
    //           text: '/ month', style: AppTextStyles.perMonth),
    //     ],
    //   ),
    // ),

    //                   InkWell(
    //                     onTap: () {},
    //                     child: Container(
    //                       margin: EdgeInsets.only(left: 30, top: 0),
    //                       padding:
    //                           EdgeInsets.symmetric(horizontal: 20, vertical: 5),
    //                       decoration: BoxDecoration(
    //                           borderRadius: BorderRadius.only(
    //                               bottomRight: Radius.circular(12)),
    //                           color: AppColors.primary_color),
    //                       child: Text(
    //                         "Book visit",
    //                         style: AppTextStyles.buttonWhite16Bold,
    //                       ),
    //                     ),
    //                   ),
    //                 ],
    //               ),
    //             ),
    //           ],
    //         ),
    //       ),
    //     ),
    //   ],
    // );
  }
}

class FeatureCard extends StatelessWidget {
  final String icon;
  final String label;
  final String? title;
  const FeatureCard({required this.icon, required this.label, this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.orange),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.bold)),
          SizedBox(width: 4),
          SvgPicture.asset(
            icon,
            height: 20,
            width: 20,
          ),
        ],
      ),
    );
  }
}

class FeatureCard1 extends StatelessWidget {
  final String icon;
  final String label;
  final String? title;
  const FeatureCard1({required this.icon, required this.label, this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 45,
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.orange),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.bold)),
          SizedBox(width: 4),
          SvgPicture.asset(
            icon,
            height: 20,
            width: 20,
          ),
        ],
      ),
    );
  }
}
