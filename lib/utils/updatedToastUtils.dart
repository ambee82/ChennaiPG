import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:who_we/constants/colorconstants.dart';

class SnackBarUtils {
  static void showInfoSnackBar(BuildContext context, String message) {
    showTopSnackBar(
      Overlay.of(context),
      CustomSnackBar.info(
        message: message,
        backgroundColor: AppColors.primary_color.withOpacity(0.8),
        // icon: Icon(
        //   Icons.check_circle,
        //   color: AppColors.secondary_color,
        //   size: 40,
        // ),
        iconPositionLeft: 10,
        iconRotationAngle: 0,
      ),
    );
  }

  static void showSuccessSnackBar(BuildContext context, String message) {
    Get.snackbar(message,
        backgroundColor: AppColors.primary_color.withOpacity(0.8),
        colorText: Colors.black,
        duration: Duration(seconds: 2),
        icon: Icon(
          Icons.check_circle,
          color: AppColors.secondary_color,
          size: 30,
        ),
        messageText: Text(
          message,
          style: GoogleFonts.nunito(
              color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
        ));
    // showTopSnackBar(
    //   // padding: EdgeInsets.symmetric(vertical: 0),
    //   Overlay.of(context),
    //   CustomSnackBar.success(
    //     message: message,
    //     backgroundColor: AppColors.primary_color.withOpacity(0.8),
    //     icon: Icon(
    //       Icons.check_circle,
    //       color: AppColors.secondary_color,
    //       size: 30,
    //     ),
    //     iconPositionLeft: 10,
    //     iconRotationAngle: 0,
    //     textStyle: GoogleFonts.nunito(
    //         color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold),
    //   ),
    // );
  }

  static void showErrorSnackBar(BuildContext context, String message) {
    Get.snackbar(message,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 2),
        icon: Icon(
          Icons.error_outline,
          size: 30,
          color: Colors.white,
        ),
        messageText: Text(
          message,
          style: GoogleFonts.nunito(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        )
        );
    // showTopSnackBar(
    //   Overlay.of(context),
    //   CustomSnackBar.error(
    //     message: message,
    //     // icon: Icon(
    //     //   Icons.error_outline,
    //     //   size: 30,
    //     //   color: Colors.white,
    //     // ),
    //     iconPositionLeft: 10,
    //     iconRotationAngle: 0,
    //     textStyle: GoogleFonts.nunito(
    //         color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
    //   ),
    // );
  }
}
