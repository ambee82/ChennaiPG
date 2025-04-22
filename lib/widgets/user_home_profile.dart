import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:super_tooltip/super_tooltip.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/view/profile.dart';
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
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) => Profile(
        //       role: isTenant ? "Tenant" : "Owner",
        //     ),
        //   ),
        // );
      },
      child: Card(
        elevation: 20,
        surfaceTintColor: Colors.transparent,
        color: Colors.transparent,
        child: Container(
          margin: EdgeInsets.only(top: 10),
          // height: MediaQuery.of(context).size.height * 0.19,
          padding: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // SizedBox(height: 25),
                      SizedBox(
                        width: 156,
                        child: Text(
                          name,
                          softWrap: true,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.userName(),
                        ),
                      ),
                      // SizedBox(height: 5),
                      Container(
                        // color: Colors.amber,
                        height: 40,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: "ID : ",
                                    style: AppTextStyles.wowId(weight: FontWeight.bold),
                                  ),
                                  TextSpan(
                                    text: "$wowId",
                                    style: AppTextStyles.wowId(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 2),
                      Row(
                        children: [
                          RatingBarIndicator(
                            rating: roundedValue,
                            itemBuilder: (context, index) => Icon(
                              Icons.star,
                              color: Colors.amber,
                            ),
                            itemCount: 5,
                            itemSize: 18.0,
                            direction: Axis.horizontal,
                          ),
                          SizedBox(width: 5),
                          Text(
                            "($roundedValue)",
                            style: AppTextStyles.wowId(),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      SwitchRoleButton(
                        isTenant: isTenant,
                        onTap: onRoleChange,
                      ),
                    ],
                  ),
                  // SizedBox(width: MediaQuery.of(context).size.width * 0.1),
                  Column(
                    children: [
                      // SizedBox(height: 20),
                      CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.grey.withOpacity(0.75),
                          child: CircleAvatar(
                            radius: 35,
                            backgroundColor:
                                AppColors.secondary_color.withOpacity(0.8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(45),
                              child: CachedNetworkImage(
                                imageUrl: profileImage,
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) => Icon(
                                  Icons.person,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          )
                          ),
                      SizedBox(height: 6),
                      Card(
                        elevation: 4.0,
                        surfaceTintColor: Colors.white,
                        color: Colors.white,
                        child: Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: parsedColor),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.network(
                                height: 30,
                                image ?? '',
                                fit: BoxFit.cover,
                              ),
                              SizedBox(width: 6),
                              Text(
                                subname,
                                style: AppTextStyles.subPlanName(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (verificationCount != null || postPropertyCount != null)
                SizedBox(height: 10),
              Row(
                  mainAxisAlignment: postPropertyCount != null
                      ? MainAxisAlignment.spaceBetween
                      : MainAxisAlignment.start,
                  children: [
                    if (verificationCount != null)
                      Row(
                        children: [
                          Text(
                            "Verification  :",
                            style: AppTextStyles.wowId(),
                          ),
                          SizedBox(width: 5),
                          Text(
                            "${verificationCount!['verificationRemainingCount']} / ${verificationCount!['verificationTotalCount']}",
                            style: AppTextStyles.wowId(),
                          ),
                        ],
                      ),
                    if (postPropertyCount != null)
                      Row(
                        children: [
                          Text(
                            "Post property :",
                            style: AppTextStyles.wowId(),
                          ),
                          SizedBox(width: 5),
                          Text(
                            "${postPropertyCount!['postPropertyRemainingCount']} / ${postPropertyCount!['postPropertyTotalCount']}",
                            style: AppTextStyles.wowId(),
                          ),
                        ],
                      ),
                  ]),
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
}

//
