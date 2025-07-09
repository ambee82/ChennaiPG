import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NotificationBellIcon extends StatefulWidget {
  final int notificationCount;
  final bool isOwner;
  final VoidCallback onTap;
  NotificationBellIcon({
    super.key,
    required this.notificationCount,
    required this.isOwner,
    required this.onTap,
  });
  @override
  _NotificationBellIconState createState() => _NotificationBellIconState();
}

class _NotificationBellIconState extends State<NotificationBellIcon> {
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
        IconButton(
          // icon: Icon(
          //   Icons.notifications_active_outlined,
          //   size: 30,
          //   color: widget.isOwner ? Colors.white : Colors.white,
          // ),
          icon: SvgPicture.asset(
            'assets/icons/Notification icon.svg',
            width: 30,
            height: 30,
            color:!widget.isOwner ?  Colors.white : Colors.white,
          ),
          onPressed: () {
            widget.onTap();
            // Navigate to the notifications page or perform any action
          },
        ),
        Positioned(
          right: 11,
          top: 11,
          child: notificationCount > 0
              ? Container(
                  padding: EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  constraints: BoxConstraints(
                    minWidth: 12,
                    minHeight: 12,
                  ),
                  child: Text(
                    '$notificationCount',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                    ),
                    textAlign: TextAlign.center,
                  ),
                )
              : SizedBox(),
        ),
      ],
    );
  }
}
