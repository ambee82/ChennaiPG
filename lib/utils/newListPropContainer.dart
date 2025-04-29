import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
  final String buttonValue, propertyName,bedrooms,bathrooms;
  final String? bhkType, nearByPlaceName;
  final int selectedTab,rating;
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
      this.nearByPlaceName, required this.bedrooms, required this.bathrooms, required this.rating});

  @override
  State<NewListPropContainer> createState() => _NewListPropContainerState();
}

class _NewListPropContainerState extends State<NewListPropContainer> {
  bool? isLogggedin;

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

    return  
    Stack(
  children: [
    Card(
      elevation: 8,
      shadowColor: Colors.black,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Property Image
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                child: Container(
                  height: 150,
                  width: double.infinity,
                  child: CachedNetworkImage(
                    imageUrl: "${widget.propertyImage}",
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) => Icon(Icons.error),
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
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.black.withOpacity(0.4)),
                          child: widget.isFavourite!
                              ? IconButton(
                                  onPressed: () {
                                    widget.tapToFav!();
                                  },
                                  icon: Icon(
                                    Icons.favorite,
                                    color: AppColors.primary_color,
                                  ))
                              : IconButton(
                                  onPressed: () {
                                    widget.tapToFav!();
                                  },
                                  icon: Icon(
                                    Icons.favorite_outline,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
            ],
          ),

          // Below Image: Price + Rating
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                    text: "₹${widget.rent}",
                                             style: TextStyle(
                              color: Colors.orange,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),),
                                TextSpan(
                                    text: '/ month',  style: TextStyle(
                              color: Colors.black54,
                              fontSize: 18,
                              fontWeight: FontWeight.normal),),
                              ],
                            ),
                          ),
                           Row(
                            children: List.generate(5, (index) {
                              return Icon(
                                index < widget.rating ? Icons.star : Icons.star_border,
                                color: Colors.orange,
                                size: 16,
                              );
                            }),
                          ),
                  ],
                ),
              //  Text(
              //         '₹ ${widget.rent}/Month',
                      // style: TextStyle(
                      //     color: Colors.orange,
                      //     fontSize: 18,
                      //     fontWeight: FontWeight.bold),
              //       ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Text(
                  '${widget.selectedTab == 1 && widget.bhkType != null && widget.bhkType != "" ? widget.bhkType! : ""} ',
                  overflow: TextOverflow.clip,
                  style: AppTextStyles.properptyName,
                ),
                Text(
                  widget.selectedTab == 3
                      ? "${widget.shortNmae} PG/Paying Guest"
                      : '${widget.shortNmae}',
                  overflow: TextOverflow.clip,
                  style: AppTextStyles.properptyName,
                ),
               
              ],
            ),
                // Property Name
                widget.selectedTab == 1?
                Text(
                  '${widget.propertyName}',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600),
                ):SizedBox.shrink(),
                // Location
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                       width: MediaQuery.of(context).size.width * 0.46,
                      child: Text(
                        '${widget.fullAddress}',
                        overflow: TextOverflow.clip,
                        style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700]),
                      ),
                    ),
                    Column(
              children: [
               // Features Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                  // Row(
                  //           children: List.generate(5, (index) {
                  //             return Icon(
                  //               index < widget.rating ? Icons.star : Icons.star_border,
                  //               color: Colors.orange,
                  //               size: 16,
                  //             );
                  //           }),
                  //         ),


                    FeatureCard(icon: Icons.bed_outlined, label: '${widget.bedrooms}'),
                    SizedBox(width: 3,),
                    FeatureCard(icon: Icons.bathtub, label: '${widget.bathrooms}'),
                    SizedBox(width: 3,),
                    widget.selectedTab == 3?
                    SizedBox.shrink():
                    FeatureCard(icon: Icons.home, label: 'Fully'),
                  ],
                ),
              ],
            )
                  ],
                ),
                SizedBox(height: 2),
                                 widget.selectedTab == 3
                          ? SizedBox(
                              width: MediaQuery.of(context).size.width * 0.55,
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
                            )
                          :  Text(
                  '${widget.propertySize}',
                  style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700]),
                ),
                // Size
               
              ],
            ),
          ),
        ],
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
  final IconData icon;
  final String label;

  const FeatureCard({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        border: Border.all(color: Colors.orange),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.orange),
          SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 14, color: Colors.black)),
        ],
      ),
    );
  }
}
