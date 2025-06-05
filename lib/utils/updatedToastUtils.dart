import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:who_we/constants/colorconstants.dart';

class SnackBarUtils {
  static void showInfoSnackBar(BuildContext context, String message) {
  Get.snackbar(message,
        backgroundColor: Color(0XFFFFD5D5),
        colorText: Colors.white,
        duration: Duration(seconds: 2),
        icon: Icon(
          Icons.error_outline,
          size: 30,
          color: Color(0XFFA71313),
        ),
        messageText: Text(
          message,
          style: GoogleFonts.nunito(
              color: Color(0XFFA71313), fontSize: 14, fontWeight: FontWeight.w400),
        )
        );
  }

  static void showSuccessSnackBar(BuildContext context, String message) {
    Get.snackbar(message,
        backgroundColor: Color(0XFFD9F4CF),
        colorText: Colors.black,
        duration: Duration(seconds: 2),
        icon: Icon(
          Icons.check_circle,
          color: Color(0XFF34711E),
          size: 30,
        ),
        messageText: Text(
          message,
          style: GoogleFonts.nunito(
              color: Color(0XFF34711E), fontSize: 14, fontWeight: FontWeight.w400),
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
        backgroundColor: Color(0XFFFFD5D5),
        colorText: Colors.white,
        duration: Duration(seconds: 2),
        icon: Icon(
          Icons.error_outline,
          size: 30,
          color: Color(0XFFA71313),
        ),
        messageText: Text(
          message,
          style: GoogleFonts.nunito(
              color: Color(0XFFA71313), fontSize: 14, fontWeight: FontWeight.w400),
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
