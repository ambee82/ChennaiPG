import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/colorconstants.dart';

class NotificationBellIcon extends StatelessWidget {
  final int notificationCount;
  final bool isOwner;
  final VoidCallback onTap;
  final double rightPadding;
  final double topPadding;

  NotificationBellIcon({
    super.key,
    required this.notificationCount,
    required this.isOwner,
    required this.onTap,
    this.rightPadding = 10,
    this.topPadding = 5,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          const Padding(
            padding: EdgeInsets.only(right: 8, top: 2),
            child: Icon(
              Icons.notifications_active,
              size: 38,
              color: AppColors.app_primary_color,
            ),
          ),
          Positioned(
            right: rightPadding,
            top: topPadding,
            child: notificationCount > 0
                ? Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      '$notificationCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }
}
