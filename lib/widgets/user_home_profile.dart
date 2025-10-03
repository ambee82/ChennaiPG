import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/route_manager.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:super_tooltip/super_tooltip.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/view/pg/submit_dialog_box.dart';
import 'package:who_we/view/profile.dart';
import 'package:who_we/view/subscription/paymentList.dart';
import 'package:who_we/widgets/switchRole.dart';

// class UserProfileCard extends StatelessWidget {
//   final String name;
//   final String wowId;
//   final double roundedValue;
//   final int userCount;
//   final String profileImage;
//   final VoidCallback onRoleChange;
//   final bool isTenant;
//   final String? firstname;
//   final String? lastName;
//   final String? phone;
//   final String? dob;
//   final String? pincode;
//   final String hoveeId;
//   final String subname, image, colorCode;
//   final Map<String, dynamic>? verificationCount;
//   final Map<String, dynamic>? postPropertyCount;

//   UserProfileCard({
//     required this.name,
//     required this.wowId,
//     required this.roundedValue,
//     required this.userCount,
//     required this.profileImage,
//     required this.onRoleChange,
//     required this.isTenant,
//     this.firstname,
//     this.lastName,
//     this.phone,
//     this.dob,
//     this.pincode,
//     required this.hoveeId,
//     required this.subname,
//     required this.image,
//     required this.colorCode,
//     this.verificationCount,
//     this.postPropertyCount,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final _controller = SuperTooltipController();
//     Color parsedColor = getColorFromHex(colorCode);

//     return InkWell(
//       onTap: () {
//         Get.to(
//           Profile(
//             role: isTenant ? "Tenant" : "Owner",
//           ),
//           transition:
//               Transition.rightToLeft, // Choose from various transition options
//           duration: Duration(milliseconds: 500),
//         );
//       },
//       child: Card(
//         elevation: 20,
//         surfaceTintColor: Colors.transparent,
//         color: Colors.transparent,
//         shadowColor: Colors.white,
//         child:
//             Container(
//           padding: EdgeInsets.all(5),
//           width: MediaQuery.of(context).size.width,
//           decoration: BoxDecoration(
//             gradient: isTenant
//                 ? LinearGradient(
//                     colors: [Color(0XFFFFFFFF), Color(0XFFD5DDFF)],
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter)
//                 : LinearGradient(
//                     colors: [Color(0XFFFFFFFF), Color(0XFFFDE8CB)],
//                     begin: Alignment.topCenter,
//                     end: Alignment
//                         .bottomCenter), // light gradient/solid background
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(
//                 color: isTenant ? Color(0XFFC5D0FF) : Color(0XFFFFD8BD)),
//           ),
//           child: Row(
//             mainAxisSize: MainAxisSize.min,
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               // Left Section (Profile + Info)
//               Container(
//                 // color: Colors.blue,
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.start,
//                   children: [
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             _buildProfileImage(), // Your CircleAvatar widget
//                             SizedBox(width: 5),
//                             _buildUserInfoColumn(),
//                           ],
//                         ),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 5, vertical: 10),
//                           child: Row(
//                             children: [
//                               SwitchRoleButton(
//                                 isTenant: isTenant,
//                                 onTap: onRoleChange,
//                               ),
//                               SizedBox(width: 7),
//                               GestureDetector(
//                                 onTap: () {
//                                   Navigator.push(
//                                       context,
//                                       MaterialPageRoute(
//                                           builder: (context) => PaymentList(
//                                                 isBottomMenu: false,
//                                               )));
//                                 },
//                                 child: Container(
//                                   decoration: BoxDecoration(
//                                     color: Color(0XFFC8D2FF),
//                                     border: Border.all(
//                                         color: AppColors.secondary_color),
//                                     borderRadius: BorderRadius.circular(6),
//                                   ),
//                                   padding: EdgeInsets.all(8),
//                                   child: Text("Manage Plan",
//                                       style: GoogleFonts.nunito(
//                                         fontWeight: FontWeight.w600,
//                                         fontSize: 14,
//                                         color: AppColors.secondary_color,
//                                       )),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//               _buildPlanInfoColumn(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Color getColorFromHex(String colorCode) {
//     // Ensure the color code is properly formatted
//     String formattedColor = colorCode.startsWith("#")
//         ? colorCode.replaceFirst("#", "0xff")
//         : "0xff$colorCode";

//     return Color(int.parse(formattedColor));
//   }

//   Widget _buildUserInfoColumn() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           name,
//           softWrap: true,
//           overflow: TextOverflow.ellipsis,
//           style: AppTextStyles.userName(),
//         ),
//         SizedBox(height: 4),
//         RichText(
//           text: TextSpan(
//             children: [
//               TextSpan(
//                 text: "ID : ",
//                 style: GoogleFonts.nunito(
//                   fontWeight: FontWeight.w800,
//                   fontSize: 12,
//                   color: AppColors.primary_color,
//                 ),
//               ),
//               TextSpan(
//                 text: "$wowId",
//                 style: GoogleFonts.nunito(
//                   fontWeight: FontWeight.w800,
//                   fontSize: 12,
//                   color: AppColors.primary_color,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: 8),
//         Row(
//           children: [
//             RatingBarIndicator(
//               rating: roundedValue,
//               itemBuilder: (context, index) => Icon(
//                 Icons.star,
//                 color: Colors.amber,
//               ),
//               itemCount: 5,
//               itemSize: 22,
//               direction: Axis.horizontal,
//             ),
//             // SizedBox(width: 5),
//             // Text(
//             //   "($roundedValue)",
//             //   style: AppTextStyles.wowId(),
//             // ),
//           ],
//         ),
//         SizedBox(height: 10),
//       ],
//     );
//   }

//   Widget _buildPlanInfoColumn() {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       // crossAxisAlignment: CrossAxisAlignment.center,
//       // mainAxisAlignment: MainAxisAlignment.spaceAround,
//       children: [
//         Container(
//           padding: EdgeInsets.all(8),
//           decoration: BoxDecoration(
//               //border: Border.all(color: Colors.brown.shade200),
//               borderRadius: BorderRadius.circular(10),
//               color: isTenant ? Color(0XFFC5D0FF) : Color(0XFFFFD8A6)),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               SvgPicture.network(
//                 height: 30,
//                 image ?? '',
//                 fit: BoxFit.cover,
//               ), // Replace with Svg or Network
//               SizedBox(height: 4),
//               Container(
//                 width: 95,
//                 padding: EdgeInsets.all(5),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(6),
//                   color: Colors.white,
//                   border: Border.all(color: Color(0XFF4C2C17)),
//                 ),
//                 child: Text(
//                   subname,
//                   style: AppTextStyles.subPlanName(),
//                   textAlign: TextAlign.center,
//                 ),
//               ),
//               SizedBox(height: 4),
//               if (verificationCount != null)
//                 Container(
//                   width: 95,
//                   padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(6),
//                     color: Colors.white,
//                     border: Border.all(color: Color(0XFF4C2C17)),
//                   ),
//                   child: Column(
//                     children: [
//                       Row(
//                         children: [
//                           SvgPicture.asset(
//                             height: 20,
//                             'assets/Verification_icon_before_hover_V2.svg',
//                             fit: BoxFit.cover,
//                           ),
//                           SizedBox(width: 4),
//                           Text(
//                             "${verificationCount!['verificationRemainingCount']} / ${verificationCount!['verificationTotalCount']}",
//                           )
//                         ],
//                       ), // Replace with your icon
//                       SizedBox(height: 4),
//                       Text(
//                         "Verification",
//                         style: TextStyle(
//                             color: Color(0XFF4C2C17),
//                             fontWeight: FontWeight.bold,
//                             fontSize: 10),
//                       ),
//                     ],
//                   ),
//                 ),
//               SizedBox(height: 4),
//               if (postPropertyCount != null)
//                 Container(
//                   width: 95,
//                   padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(6),
//                     color: Colors.white,
//                     border: Border.all(color: Color(0XFF4C2C17)),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           SvgPicture.asset(
//                             height: 20,
//                             'assets/Add property icon.svg',
//                             fit: BoxFit.cover,
//                           ),
//                           SizedBox(width: 4),
//                           Text(
//                             "${postPropertyCount!['postPropertyRemainingCount']} / ${postPropertyCount!['postPropertyTotalCount']}",
//                           )
//                         ],
//                       ), // Replace with your icon
//                       SizedBox(height: 4),
//                       Text(
//                         "Post property",
//                         style: TextStyle(
//                             color: Color(0XFF4C2C17),
//                             fontWeight: FontWeight.bold,
//                             fontSize: 10),
//                       ),
//                     ],
//                   ),
//                 ),
//             ],
//           ),
//         ),
//         SizedBox(height: 10),
//       ],
//     );
//   }

//   Widget _buildProfileImage() {
//     return  CircleAvatar(
//                     radius: 38,
//                     backgroundColor: AppColors.secondary_color.withOpacity(0.8),
//                     child: ClipOval(
//                       child: CachedNetworkImage(
//                         fit: BoxFit.cover,
//                          width: 70,
//                                           height: 70,
//                         imageUrl:"${profileImage
// }?v=${DateTime.now().millisecondsSinceEpoch}",
//                                      errorWidget: (context, url, error) => Icon(
//                 Icons.person,
//                 color: Colors.white,
//               ),
//                       ),
//                     ),
//                   );
//   }
// }

//

class UserProfileCard extends StatefulWidget {
  final String name;
  final String wowId;
  final double roundedValue;
  final int userCount;
  final String profileImage;
  final VoidCallback onRoleChange;
  final bool isTenant;
  final String? firstname;
  final String? lastName;
  final String? phone;
  final String? dob;
  final String? pincode;
  final String hoveeId;
  final String subname, image, colorCode;
  final Map<String, dynamic>? verificationCount;
  final Map<String, dynamic>? postPropertyCount;

  const UserProfileCard({
    Key? key,
    required this.name,
    required this.wowId,
    required this.roundedValue,
    required this.userCount,
    required this.profileImage,
    required this.onRoleChange,
    required this.isTenant,
    this.firstname,
    this.lastName,
    this.phone,
    this.dob,
    this.pincode,
    required this.hoveeId,
    required this.subname,
    required this.image,
    required this.colorCode,
    this.verificationCount,
    this.postPropertyCount,
  }) : super(key: key);

  @override
  _UserProfileCardState createState() => _UserProfileCardState();
}

class _UserProfileCardState extends State<UserProfileCard> {
  late SuperTooltipController _controller;

  bool _visible = true;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _controller = SuperTooltipController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color getColorFromHex(String colorCode) {
    // Ensure the color code is properly formatted
    String formattedColor = colorCode.startsWith("#")
        ? colorCode.replaceFirst("#", "0xff")
        : "0xff$colorCode";
    return Color(int.parse(formattedColor));
  }

  @override
  Widget build(BuildContext context) {
    Color parsedColor = getColorFromHex(widget.colorCode);

    return InkWell(
      onTap: () {
        Get.to(
          Profile(
            role: widget.isTenant ? "Tenant" : "Owner",
          ),
          transition: Transition.rightToLeft,
          duration: const Duration(milliseconds: 500),
        );
      },
      child: Card(
        elevation: 20,
        surfaceTintColor: Colors.transparent,
        color: Colors.transparent,
        shadowColor: Colors.white,
        child: Container(
          padding: const EdgeInsets.all(5),
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
            gradient: widget.isTenant
                ? const LinearGradient(
                    colors: [Color(0XFFFFFFFF), Color(0XFFD5DDFF)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter)
                : const LinearGradient(
                    colors: [Color(0XFFFFFFFF), Color(0XFFFDE8CB)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: widget.isTenant
                    ? const Color(0XFFC5D0FF)
                    : const Color(0XFFFFD8BD)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left Section (Profile + Info)
              Container(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileImage(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const SizedBox(width: 7),
                            _buildUserInfoColumn(),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 10),
                          child: Row(
                            children: [
                              SwitchRoleButton(
                                isTenant: widget.isTenant,
                                onTap: widget.onRoleChange,
                              ),
                              const SizedBox(width: 7),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              const PaymentList(
                                                isBottomMenu: false,
                                              )));
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0XFFC8D2FF),
                                    border: Border.all(
                                        color: AppColors.secondary_color),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: Text("Manage Plan",
                                      style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: AppColors.secondary_color,
                                      )),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // _buildPlanInfoColumn(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfoColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          widget.name,
          softWrap: true,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.userName(),
        ),
        const SizedBox(height: 4),
        widget.wowId == ""
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AnimatedOpacity(
                    opacity: _visible ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 500),
                    child: const Text(
                      "HOV ID Pending",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.secondary_color,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return Dialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            backgroundColor: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Container(
                                  //   width: 54,
                                  //   height: 10,
                                  //   decoration: BoxDecoration(
                                  //     color: AppColors.textfield_color,
                                  //     borderRadius: BorderRadius.circular(25),
                                  //   ),
                                  // ),
                                  // SizedBox(height: 20),
                                  Text(
                                    'Please note',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20.px,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 0),
                                    child: Text(
                                      "Complete your profile details to get your HOV ID.",
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 14.px,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  InkWell(
                                    onTap: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: Container(
                                      width: 110,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 20, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondary_color,
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Got it',
                                          style: GoogleFonts.nunito(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 20.px,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                    child: const Icon(Icons.info,
                        color: AppColors.secondary_color, size: 20),
                  )
                ],
              )
            : RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "ID : ",
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: AppColors.primary_color,
                      ),
                    ),
                    TextSpan(
                      text: "${widget.wowId}",
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: AppColors.primary_color,
                      ),
                    ),
                  ],
                ),
              ),
        const SizedBox(height: 8),
        Row(
          children: [
            RatingBarIndicator(
              rating: widget.roundedValue,
              itemBuilder: (context, index) => const Icon(
                Icons.star,
                color: Colors.amber,
              ),
              itemCount: 5,
              itemSize: 22,
              direction: Axis.horizontal,
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildPlanInfoColumn() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: widget.isTenant
                  ? const Color(0XFFC5D0FF)
                  : const Color(0XFFFFD8A6)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgPicture.network(
                widget.image,
                height: 30,
                fit: BoxFit.cover,
              ),
              const SizedBox(height: 4),
              Container(
                width: 95,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: Colors.white,
                  border: Border.all(
                    color: widget.subname == 'Basic'
                        ? const Color(0XFFFCD7F32)
                        : widget.subname == 'Plus'
                            ? const Color(0XFF484848)
                            : const Color(0XFFA27105),
                  ),
                ),
                child: Text(
                  widget.subname,
                  style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: widget.subname == 'Basic'
                        ? const Color(0XFFFCD7F32)
                        : widget.subname == 'Plus'
                            ? const Color(0XFF484848)
                            : const Color(0XFFA27105),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 4),
              if (widget.verificationCount != null)
                Container(
                  width: 95,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.white,
                    border: Border.all(color: const Color(0XFF4C2C17)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/Verification_icon_before_hover_V2.svg',
                            height: 20,
                            fit: BoxFit.cover,
                            color: widget.subname == 'Basic'
                                ? const Color(0XFFFCD7F32)
                                : widget.subname == 'Plus'
                                    ? const Color(0XFF484848)
                                    : const Color(0XFFA27105),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "${widget.verificationCount!['verificationRemainingCount']} / ${widget.verificationCount!['verificationTotalCount']}",
                          )
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Verification",
                        style: TextStyle(
                            color: Color(0XFF4C2C17),
                            fontWeight: FontWeight.bold,
                            fontSize: 10),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              if (widget.postPropertyCount != null)
                Container(
                  width: 95,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.white,
                    border: Border.all(color: const Color(0XFF4C2C17)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/Add property icon.svg',
                            height: 20,
                            fit: BoxFit.cover,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            "${widget.postPropertyCount!['postPropertyRemainingCount']} / ${widget.postPropertyCount!['postPropertyTotalCount']}",
                          )
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Post property",
                        style: TextStyle(
                            color: Color(0XFF4C2C17),
                            fontWeight: FontWeight.bold,
                            fontSize: 10),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildProfileImage() {
    return Padding(
      padding: const EdgeInsets.only(left: 8, top: 8),
      child: CircleAvatar(
        radius: 45,
        //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
        child: ClipOval(
          child: CachedNetworkImage(
            fit: BoxFit.cover,
            width: 90,
            height: 90,
            imageUrl: "${widget.profileImage}",
            errorWidget: (context, url, error) => const CircleAvatar(
                radius: 58,
                //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                backgroundImage:
                    AssetImage('assets/no_profile.jpg') as ImageProvider),
          ),
        ),
      ),
    );
  }
}
