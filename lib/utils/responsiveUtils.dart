import 'package:flutter/material.dart';

class ScreenUtils {
  static double calculateWidthPercentage(BuildContext context, double value) {
    final screenWidth = MediaQuery.of(context).size.width;
    return (value / screenWidth) * 100;
  }

  static double calculateHeightPercentage(BuildContext context, double value) {
    final screenHeight = MediaQuery.of(context).size.height;
    return (value / screenHeight) * 100;
  }
}
