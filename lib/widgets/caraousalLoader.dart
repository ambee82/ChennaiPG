import 'package:flutter/material.dart';
import 'package:who_we/constants/colorconstants.dart';

class LoaderIndicator extends StatelessWidget {
  final PageController controller;
  final int? itemCount;
  final int currentPage;
  final int userType;
 final  double? progresss;

  LoaderIndicator({
    required this.controller,
    required this.itemCount,
    required this.currentPage,
    required this.userType,
    this.progresss
  });

  @override
  Widget build(BuildContext context) {
    double progress = (currentPage + 1) / itemCount!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 100,
          height: 4,
          child: LinearProgressIndicator(
            value: progresss ??  progress,
            backgroundColor: Colors.grey[300],
            valueColor:
                AlwaysStoppedAnimation<Color>(AppColors.secondary_color),
          ),
        ),
      ],
    );
  }
}
