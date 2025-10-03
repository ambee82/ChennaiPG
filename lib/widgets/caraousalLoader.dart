import 'package:flutter/material.dart';
import 'package:who_we/constants/colorconstants.dart';

class LoaderIndicator extends StatelessWidget {
  final PageController controller;
  final int? itemCount;
  final int currentPage;
  final int userType;
  final double? progresss;

  LoaderIndicator(
      {required this.controller,
      required this.itemCount,
      required this.currentPage,
      required this.userType,
      this.progresss});

  @override
  Widget build(BuildContext context) {
    double progress = (itemCount != null && itemCount! > 0)
        ? (currentPage + 1) / itemCount!
        : 0.0;

    double safeProgress = progresss ?? progress;
    if (safeProgress.isNaN || safeProgress.isInfinite) {
      safeProgress = 0.0;
    }
    safeProgress = safeProgress.clamp(0.0, 1.0);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 100,
          height: 4,
          child: LinearProgressIndicator(
            value: safeProgress,
            backgroundColor: Colors.grey[300],
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.secondary_color,
            ),
          ),
        ),
      ],
    );
  }

}
