import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/route_manager.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:super_tooltip/super_tooltip.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/view/profile.dart';
import 'package:who_we/view/subscription/paymentList.dart';
import 'package:who_we/widgets/switchRole.dart';

class UserProfileCard extends StatelessWidget {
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

  UserProfileCard({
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
  });

  @override
  Widget build(BuildContext context) {
    final _controller = SuperTooltipController();
    Color parsedColor = getColorFromHex(colorCode);

    return InkWell(
      onTap: () {
        // SnackBarUtils.showSuccessSnackBar(context, "123456789");
        Get.to(
          Profile(
            role: isTenant ? "Tenant" : "Owner",
          ),
          transition:
              Transition.rightToLeft, // Choose from various transition options
          duration: Duration(milliseconds: 500),
        );
      },
      child: Card(
        elevation: 20,
        surfaceTintColor: Colors.transparent,
        color: Colors.transparent,
        shadowColor: Colors.white,
        child:
            //  Container(
            //   margin: EdgeInsets.only(top: 10),
            //   // height: MediaQuery.of(context).size.height * 0.19,
            //   padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            //   decoration: BoxDecoration(
            //     color: Colors.white,
            //     borderRadius: BorderRadius.circular(8),
            //   ),
            //   child: Column(
            //     children: [
            //       Row(
            //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //         children: [
            //           Column(
            //             crossAxisAlignment: CrossAxisAlignment.start,
            //             children: [
            //               // SizedBox(height: 25),
            //               SizedBox(
            //                 width: 156,
            //                 child: Text(
            //                   name,
            //                   softWrap: true,
            //                   overflow: TextOverflow.ellipsis,
            //                   style: AppTextStyles.userName(),
            //                 ),
            //               ),
            //               // SizedBox(height: 5),
            //               Container(
            //                 // color: Colors.amber,
            //                 height: 40,
            //                 child: Row(
            //                   crossAxisAlignment: CrossAxisAlignment.center,
            //                   mainAxisSize: MainAxisSize.min,
            //                   children: [
            //                     RichText(
            //                       text: TextSpan(
            //                         children: [
            //                           TextSpan(
            //                             text: "ID : ",
            //                             style: AppTextStyles.wowId(weight: FontWeight.bold),
            //                           ),
            //                           TextSpan(
            //                             text: "$wowId",
            //                             style: AppTextStyles.wowId(),
            //                           ),
            //                         ],
            //                       ),
            //                     ),
            //                   ],
            //                 ),
            //               ),
            //               SizedBox(height: 2),
            //               Row(
            //                 children: [
            //                   RatingBarIndicator(
            //                     rating: roundedValue,
            //                     itemBuilder: (context, index) => Icon(
            //                       Icons.star,
            //                       color: Colors.amber,
            //                     ),
            //                     itemCount: 5,
            //                     itemSize: 18.0,
            //                     direction: Axis.horizontal,
            //                   ),
            //                   SizedBox(width: 5),
            //                   Text(
            //                     "($roundedValue)",
            //                     style: AppTextStyles.wowId(),
            //                   ),
            //                 ],
            //               ),
            //               SizedBox(height: 12),
            //               SwitchRoleButton(
            //                 isTenant: isTenant,
            //                 onTap: onRoleChange,
            //               ),
            //             ],
            //           ),
            //           // SizedBox(width: MediaQuery.of(context).size.width * 0.1),
            //           Column(
            //             children: [
            //               // SizedBox(height: 20),
            //               CircleAvatar(
            //                   radius: 40,
            //                   backgroundColor: Colors.grey.withOpacity(0.75),
            //                   child: CircleAvatar(
            //                     radius: 35,
            //                     backgroundColor:
            //                         AppColors.secondary_color.withOpacity(0.8),
            //                     child: ClipRRect(
            //                       borderRadius: BorderRadius.circular(45),
            //                       child: CachedNetworkImage(
            //                         imageUrl: profileImage,
            //                         fit: BoxFit.cover,
            //                         errorWidget: (context, url, error) => Icon(
            //                           Icons.person,
            //                           color: Colors.white,
            //                         ),
            //                       ),
            //                     ),
            //                   )
            //                   ),
            //               SizedBox(height: 6),
            //               Card(
            //                 elevation: 4.0,
            //                 surfaceTintColor: Colors.white,
            //                 color: Colors.white,
            //                 child: Container(
            //                   padding:
            //                       EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            //                   decoration: BoxDecoration(
            //                     color: Colors.white,
            //                     border: Border.all(color: parsedColor),
            //                     borderRadius: BorderRadius.circular(6),
            //                   ),
            //                   child: Row(
            //                     mainAxisSize: MainAxisSize.min,
            //                     children: [
            // SvgPicture.network(
            //   height: 30,
            //   image ?? '',
            //   fit: BoxFit.cover,
            // ),
            //                       SizedBox(width: 6),
            //                       Text(
            //                         subname,
            //                         style: AppTextStyles.subPlanName(),
            //                       ),
            //                     ],
            //                   ),
            //                 ),
            //               ),
            //             ],
            //           ),
            //         ],
            //       ),
            //       if (verificationCount != null || postPropertyCount != null)
            //         SizedBox(height: 10),
            //       Row(
            //           mainAxisAlignment: postPropertyCount != null
            //               ? MainAxisAlignment.spaceBetween
            //               : MainAxisAlignment.start,
            //           children: [
            //             if (verificationCount != null)
            //               Row(
            //                 children: [
            //                   Text(
            //                     "Verification  :",
            //                     style: AppTextStyles.wowId(),
            //                   ),
            //                   SizedBox(width: 5),
            //                   Text(
            //                     "${verificationCount!['verificationRemainingCount']} / ${verificationCount!['verificationTotalCount']}",
            //                     style: AppTextStyles.wowId(),
            //                   ),
            //                 ],
            //               ),
            //             if (postPropertyCount != null)
            //               Row(
            //                 children: [
            //                   Text(
            //                     "Post property :",
            //                     style: AppTextStyles.wowId(),
            //                   ),
            //                   SizedBox(width: 5),
            //                   Text(
            //                     "${postPropertyCount!['postPropertyRemainingCount']} / ${postPropertyCount!['postPropertyTotalCount']}",
            //                     style: AppTextStyles.wowId(),
            //                   ),
            //                 ],
            //               ),
            //           ]),
            //     ],
            //   ),
            // ),

            Container(
          padding: EdgeInsets.all(5),
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
            gradient: isTenant
                ? LinearGradient(
                    colors: [Color(0XFFFFFFFF), Color(0XFFD5DDFF)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter)
                : LinearGradient(
                    colors: [Color(0XFFFFFFFF), Color(0XFFFDE8CB)],
                    begin: Alignment.topCenter,
                    end: Alignment
                        .bottomCenter), // light gradient/solid background
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: isTenant ? Color(0XFFC5D0FF) : Color(0XFFFFD8BD)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left Section (Profile + Info)
              Container(
                // color: Colors.blue,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _buildProfileImage(), // Your CircleAvatar widget
                            SizedBox(width: 5),
                            _buildUserInfoColumn(),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 10),
                          child: Row(
                            children: [
                              SwitchRoleButton(
                                isTenant: isTenant,
                                onTap: onRoleChange,
                              ),
                              SizedBox(width: 7),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => PaymentList(
                                                isBottomMenu: false,
                                              )));
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Color(0XFFC8D2FF),
                                    border: Border.all(
                                        color: AppColors.secondary_color),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  padding: EdgeInsets.all(8),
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
              _buildPlanInfoColumn(),
            ],
          ),
        ),
      ),
    );
  }

  Color getColorFromHex(String colorCode) {
    // Ensure the color code is properly formatted
    String formattedColor = colorCode.startsWith("#")
        ? colorCode.replaceFirst("#", "0xff")
        : "0xff$colorCode";

    return Color(int.parse(formattedColor));
  }

  Widget _buildUserInfoColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          softWrap: true,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.userName(),
        ),
        SizedBox(height: 4),
        RichText(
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
                text: "$wowId",
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: AppColors.primary_color,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8),
        Row(
          children: [
            RatingBarIndicator(
              rating: roundedValue,
              itemBuilder: (context, index) => Icon(
                Icons.star,
                color: Colors.amber,
              ),
              itemCount: 5,
              itemSize: 22,
              direction: Axis.horizontal,
            ),
            // SizedBox(width: 5),
            // Text(
            //   "($roundedValue)",
            //   style: AppTextStyles.wowId(),
            // ),
          ],
        ),
        SizedBox(height: 10),
      ],
    );
  }

  Widget _buildPlanInfoColumn() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      // crossAxisAlignment: CrossAxisAlignment.center,
      // mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
              //border: Border.all(color: Colors.brown.shade200),
              borderRadius: BorderRadius.circular(10),
              color: isTenant ? Color(0XFFC5D0FF) : Color(0XFFFFD8A6)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SvgPicture.network(
                height: 30,
                image ?? '',
                fit: BoxFit.cover,
              ), // Replace with Svg or Network
              SizedBox(height: 4),
              Container(
                width: 95,
                padding: EdgeInsets.all(5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: Colors.white,
                  border: Border.all(color: Color(0XFF4C2C17)),
                ),
                child: Text(
                  subname,
                  style: AppTextStyles.subPlanName(),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 4),
              if (verificationCount != null)
                Container(
                  width: 95,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.white,
                    border: Border.all(color: Color(0XFF4C2C17)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            height: 20,
                            'assets/Verification_icon_before_hover_V2.svg',
                            fit: BoxFit.cover,
                          ),
                          SizedBox(width: 4),
                          Text(
                            "${verificationCount!['verificationRemainingCount']} / ${verificationCount!['verificationTotalCount']}",
                          )
                        ],
                      ), // Replace with your icon
                      SizedBox(height: 4),
                      Text(
                        "Verification",
                        style: TextStyle(
                            color: Color(0XFF4C2C17),
                            fontWeight: FontWeight.bold,
                            fontSize: 10),
                      ),
                    ],
                  ),
                ),
              SizedBox(height: 4),
              if (postPropertyCount != null)
                Container(
                  width: 95,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.white,
                    border: Border.all(color: Color(0XFF4C2C17)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            height: 20,
                            'assets/Add property icon.svg',
                            fit: BoxFit.cover,
                          ),
                          SizedBox(width: 4),
                          Text(
                            "${postPropertyCount!['postPropertyRemainingCount']} / ${postPropertyCount!['postPropertyTotalCount']}",
                          )
                        ],
                      ), // Replace with your icon
                      SizedBox(height: 4),
                      Text(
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
        SizedBox(height: 10),
      ],
    );
  }

  Widget _buildProfileImage() {
    return  CircleAvatar(
                    radius: 38,
                    backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                    child: ClipOval(
                      child: CachedNetworkImage(
                        fit: BoxFit.cover,
                         width: 70,
                                          height: 70,
                        imageUrl:"${profileImage
}?v=${DateTime.now().millisecondsSinceEpoch}",
                                     errorWidget: (context, url, error) => Icon(
                Icons.person,
                color: Colors.white,
              ),
                      ),
                    ),
                  );
    // CircleAvatar(
    //     radius: 38,
    //     backgroundColor: AppColors.secondary_color.withOpacity(0.8),
    //     // child: CircleAvatar(
    //     //   radius: 33,
    //     //   backgroundColor: AppColors.secondary_color.withOpacity(0.8),
    //     //     backgroundImage: CachedNetworkImageProvider(
    //     //                                     profileImage! ??
    //     //                                                 ""),
    //     // ),
    //       child: ClipOval(
    //         child: CachedNetworkImage(
    //           imageUrl: profileImage,
    //           fit: BoxFit.cover,
              // errorWidget: (context, url, error) => Icon(
              //   Icons.person,
              //   color: Colors.white,
              // ),
    //         ),
    //       ),
        
    //     );
  }
}

//
