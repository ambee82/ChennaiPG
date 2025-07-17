import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:who_we/constants/colorconstants.dart';

class FavoutitesIcon extends StatefulWidget {
  final int notificationCount;
  final bool isOwner;
  final VoidCallback onTap;
  FavoutitesIcon({
    super.key,
    required this.notificationCount,
    required this.isOwner,
    required this.onTap,
  });
  @override
  _FavoutitesIconState createState() => _FavoutitesIconState();
}

class _FavoutitesIconState extends State<FavoutitesIcon> {
  int notificationCount = 0;

  // Simulate an API call to fetch the notification count
  void fetchNotificationCount() {
    // Here you would normally make an API call and fetch the data
    // For demonstration, we'll just increment the count
    if (mounted) {
      setState(() {
        notificationCount =
            widget.notificationCount; // Replace with the actual count from API
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchNotificationCount();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // IconButton(
          // icon: SvgPicture.asset(
          //   'assets/sidemenu/icons8-notification.svg',
          //   width: 25,
          //   height: 25,
          //   color:!widget.isOwner ?  Colors.white : Colors.black,
          // ),
        //   onPressed: () {
        //     widget.onTap();
        //     // Navigate to the notifications page or perform any action
        //   },
        // ),
        IconButton(
            iconSize: 30,
            onPressed: () {
              widget.onTap();
            },
                icon: SvgPicture.asset(
            'assets/icons/My Favorite icon.svg',
            width: 30,
            height: 30,
            color:!widget.isOwner ?  Colors.white : Colors.white,
          ),
            // icon: SvgPicture.asset("assets/sidemenu/wishlist.svg"),
            // icon: Icon(
            //   Icons.favorite_outline_sharp,
            //   color: Colors.white,

            //   // grade: 0.1,
            //   // opticalSize: 0.1,
            // )
            ),
        // Positioned(
        //   right: 11,
        //   top: 11,
        //   child: notificationCount > 0
        //       ? Container(
        //           padding: EdgeInsets.all(2),
        //           decoration: BoxDecoration(
        //             color: AppColors.primary_color,
        //             borderRadius: BorderRadius.circular(6),
        //           ),
        //           constraints: BoxConstraints(
        //             minWidth: 12,
        //             minHeight: 12,
        //           ),
        //           child: Text(
        //             '$notificationCount',
        //             style: TextStyle(
        //               color: Colors.white,
        //               fontSize: 8,
        //             ),
        //             textAlign: TextAlign.center,
        //           ),
        //         )
        //       : SizedBox(),
        // ),
      ],
    );
  }
}
