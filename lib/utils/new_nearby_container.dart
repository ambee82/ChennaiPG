
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';

class NewNearbyContainer extends StatefulWidget {
  final bool isEnroll;
  final String rent;
  final String shortName;
  final String city, area;
  final int verificationStatus;
  final String propertyImage;
  final String propertySize;
  Function()? verification;
  bool? isFavourite;
  Function()? tapToFav;
  final String buttonValue;
  final String propertyType, category;
   final int index; 
  NewNearbyContainer({
    super.key,
    required this.isEnroll,
    required this.rent,
    this.isFavourite,
    this.tapToFav,
    required this.shortName,
    required this.city,
    required this.propertyImage,
    this.verification,
    required this.propertySize,
    required this.buttonValue,
    required this.verificationStatus,
    required this.propertyType,
    required this.area,
    required this.category, required this.index,
    
  });

  @override
  State<NewNearbyContainer> createState() => _NewNearbyContainerState();
}

class _NewNearbyContainerState extends State<NewNearbyContainer> {
  bool? isLoggedIn;

  void getLoggedIn(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    isLoggedIn = prefs.getBool('isLoggedIn');

    if (isLoggedIn == false || isLoggedIn == null) {
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => LoginSignup()));
    } else {
      if (widget.verification != null &&
          (widget.verificationStatus == 0 || widget.verificationStatus == 2)) {
        widget.verification!();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String buttonValue =
        widget.verificationStatus == 1 ? "Verified" : "View details";

    return Padding(
      padding: const EdgeInsets.all(6.0),
      child: Card(
        elevation: 0,
        surfaceTintColor: Colors.white,
        color: Colors.white,
       shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.75,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
             border: Border(
      top: BorderSide(
        color: widget.index % 2 == 0
            ? AppColors.primary_color
            : AppColors.secondary_color,
        width: 1.0,
      ),
      left: BorderSide(
        color: widget.index % 2 == 0
            ? AppColors.primary_color
            : AppColors.secondary_color,
        width: 1.0,
      ),
      right: BorderSide(
        color: widget.index % 2 == 0
            ? AppColors.primary_color
            : AppColors.secondary_color,
        width: 1.0,
      ),
      bottom: BorderSide.none, // No bottom border
    ),
          ),
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(children: [
                Card(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      height: MediaQuery.of(context).size.height * 0.13,
                      width: double.infinity,
                      imageUrl: widget.propertyImage,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          CircularProgressIndicator(),
                      errorWidget: (context, url, error) => Icon(Icons.error),
                    ),
                  ),
                ),
                Positioned(
                    bottom: 10,
                    left: 10,
                    child: Container(
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: Colors.black.withOpacity(0.4)),
                      child: Text("${widget.propertyType}",
                          style: AppTextStyles.propertyCategory),
                    )),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: Colors.grey.withOpacity(0.4)),
                    child: InkWell(
                      onTap: () {
                        widget.tapToFav!();
                      },
                      child: Icon(
                        widget.isFavourite ?? false
                            ? Icons.favorite
                            : Icons.favorite_outline,
                        color: widget.index % 2 == 0? AppColors.primary_color : AppColors.secondary_color, 
                      ),
                    ),
                  ),
                )
              ]),
              SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.35,
                    child: Text(
                      '${widget.shortName}',
                      style: AppTextStyles.properptyName,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // widget.propertyType == "PG"
                  //     ? Text(
                  //         '${widget.category} hostel',
                  //         style: AppTextStyles.properptyType,
                  //         overflow: TextOverflow.ellipsis,
                  //       )
                  //     : SizedBox.shrink(),
                ],
              ),
              SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Row(
                     children: [
                        Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                                     SizedBox(width: 2),
                       Container(
                    width: MediaQuery.of(context).size.width * 0.28,
                         child: Text(
                                         '${widget.area}, ${widget.city}'.replaceAll('.', ''),
                                         style: AppTextStyles.propertyAddress,
                                         overflow: TextOverflow.ellipsis,
                                         maxLines: 2,
                                       ),
                       ),
                     ],
                   ),
                  RichText(
                    text: TextSpan(
                      children: [
                        if (widget.propertyType != "PG")
                          TextSpan(
                              text: "₹${widget.rent}",
                              style: AppTextStyles.rentAmount)
                        else
                          TextSpan(
                              text: "₹${widget.rent}",
                              style: AppTextStyles.rentAmount),
                        TextSpan(
                            text: '/ m', style: AppTextStyles.perMonth),
                      ],
                    ),
                  ),
                  //Text(widget.propertySize, style: AppTextStyles.propertySize),
                ],
              ),
              //SizedBox(height: 4),
              // Text(
              //   '${widget.area}, ${widget.city}'.replaceAll('.', ''),
              //   style: AppTextStyles.propertyAddress,
              //   overflow: TextOverflow.ellipsis,
              // ),

              //SizedBox(height: 2),
              // InkWell(
              //   onTap: () async {
              //     getLoggedIn(context);
              //   },
              //   child: Container(
              //     padding: EdgeInsets.symmetric(vertical: 4),
              //     width: double.infinity,
              //     decoration: BoxDecoration(
              //       color: AppColors.primary_color,
              //       borderRadius:
              //           BorderRadius.vertical(bottom: Radius.circular(8)),
              //     ),
              //     child: Text(buttonValue,
              //         textAlign: TextAlign.center,
              //         style: AppTextStyles.buttonText),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
