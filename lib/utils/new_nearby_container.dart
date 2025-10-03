import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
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
  final num overallRating;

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
    required this.category,
    required this.index,
    required this.overallRating,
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
      Navigator.push(context,
          MaterialPageRoute(builder: (context) => const LoginSignup()));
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
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
        ),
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
              boxShadow: [
                BoxShadow(
                  color: widget.index % 2 == 0
                      ? const Color(0xFFEADAC7)
                      : const Color(0xFFEADAC7),
                  offset: const Offset(2, 2), // x: 2px, y: 2px
                  blurRadius: 4, // blur: 4px
                  spreadRadius: 0, // spread: 0px
                ),
              ],
              border: const Border(
                top: BorderSide(
                  color: AppColors.primary_color,
                  // widget.index % 2 == 0
                  //     ? AppColors.primary_color
                  //     : AppColors.secondary_color,
                  width: 1.0,
                ),
                left: BorderSide(
                  color: AppColors.primary_color,
                  // widget.index % 2 == 0
                  //     ? AppColors.primary_color
                  //     : AppColors.secondary_color,
                  width: 1.0,
                ),
                right: BorderSide(
                  color: AppColors.primary_color,
                  //  widget.index % 2 == 0
                  //     ? AppColors.primary_color
                  //     : AppColors.secondary_color,
                  width: 1.0,
                ),
                bottom: BorderSide.none, // No bottom border
              ),
              gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFFFFF), // white
                    Color(0xFFFFF1E3)
                  ]
                  // widget.index % 2 == 0
                  // ? [
                  //     Color(0xFFFFFFFF), // white
                  //     Color(0xFFFFF1E3)
                  //   ]
                  // : [
                  //    Color(0xFFFFFFFF), // white
                  //     Color(0xFFF2F4FF),
                  //   ],
                  ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                        placeholder: (context, url) => const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (context, url, error) =>
                            const Center(child: Icon(Icons.error)),
                      ),
                    ),
                  ),
                  Positioned(
                      bottom: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0xFFFFFFFF), // white
                                Color(0xFFFFF1E3)
                              ]
                              //  widget.index % 2 == 0
                              // ? [
                              //     Color(0xFFFFFFFF), // white
                              //     Color(0xFFFFF1E3)
                              //   ]
                              // : [
                              //    Color(0xFFFFFFFF), // white
                              //     Color(0xFFF2F4FF),
                              //   ],
                              ),
                        ),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                              widget.propertyType == 'Home'
                                  ? 'assets/Home_Icon_before_selection.svg'
                                  : widget.propertyType == 'PG'
                                      ? 'assets/PG_Icon_before_selection.svg'
                                      : 'assets/Commercial_Icon_before_selection.svg',
                              // <-- your house image asset
                              width: 20,
                              height: 20,
                            ),
                            const SizedBox(width: 5),
                            Text("${widget.propertyType}",
                                style: GoogleFonts.nunito(
                                  color: AppColors.primary_color,
                                  // widget.index % 2 == 0
                                  //     ? AppColors.primary_color
                                  //     : AppColors.secondary_color,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                )),
                          ],
                        ),
                      )),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: const Color(0XFFFFF2E5)
                          // widget.index % 2 == 0
                          //     ? Color(0XFFFFF2E5)
                          //     : Color(0XFFEFF4FF)
                          ),
                      child: InkWell(
                        onTap: () {
                          widget.tapToFav!();
                        },
                        child: Icon(
                            widget.isFavourite ?? false
                                ? Icons.favorite
                                : Icons.favorite_outline,
                            color: AppColors.primary_color
                            // widget.index % 2 == 0
                            //     ? AppColors.primary_color
                            //     : AppColors.secondary_color,
                            ),
                      ),
                    ),
                  )
                ]),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.35,
                      child: Text(
                        '${widget.shortName}',
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary_color,
                          // widget.index % 2 == 0
                          //     ? AppColors.primary_color
                          //     : AppColors.secondary_color,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    widget.overallRating != 0.0
                        ? Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0XFFFED9B5),
                              // widget.index % 2 == 0
                              //     ? const Color(0XFFFED9B5)
                              //     : const Color(0XFFD3DDFF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star,
                                    color: Colors.amber, size: 20),
                                Text(
                                  widget.overallRating.toString(),
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: AppColors.primary_color,
                                    // widget.index % 2 == 0
                                    //     ? AppColors.primary_color
                                    //     : AppColors.secondary_color,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 2),
                        Container(
                          width: MediaQuery.of(context).size.width * 0.28,
                          child: Text(
                            '${widget.area}, ${widget.city}'
                                .replaceAll('.', ''),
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
                                style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary_color
                                    // widget.index % 2 == 0
                                    //                                     ? AppColors.primary_color
                                    //                                     : AppColors.secondary_color,
                                    ))
                          else
                            TextSpan(
                                text: "₹${widget.rent}",
                                style: GoogleFonts.nunito(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primary_color,
                                )),
                          TextSpan(text: '/ M', style: AppTextStyles.perMonth),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
