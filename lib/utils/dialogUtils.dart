import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/view/newDashBoard.dart';

class modals {
  static Future<void> showDeleteConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onDelete,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(title),
          contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(content),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          side: const BorderSide(
                              color: AppColors.app_primary_color)),
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text(
                        "No",
                        style: TextStyle(color: AppColors.app_primary_color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.app_primary_color,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        onDelete();
                      },
                      child: const Text(
                        "Yes",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  static void showbottomModal(
      {required String title,
      required String imagePath,
      required String message,
      required String buttonText,
      VoidCallback? onButtonPressed,
      int? role}) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 8),
            Text(
              "$title",
              style: GoogleFonts.nunito(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Image.asset(
              imagePath,
              // Adjust the height as needed
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              //spacing: 13,
              children: [
                InkWell(
                  onTap: () {
                    Get.back(); // Close the bottom modal
                    if (onButtonPressed != null) {
                      onButtonPressed(); // Execute additional actions
                    }
                  },
                  child: Container(
                    // height: 50,
                    // width: 100,
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                            color: AppColors.app_primary_color, width: 1),
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(
                        buttonText,
                        style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.app_primary_color),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () {
                    Get.back(); // Close the bottom modal
                    // Navigate to Home
                    Get.offAll(() => NewDashBoard(
                        isRegistered: true,
                        isTenant: role == 2 ? true : false,
                        isOwner: role == 1
                            ? true
                            : false)); // Execute additional actions
                  },
                  child: Container(
                    // height: 50,
                    // width: 100,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: AppColors.app_primary_color,
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(
                        "Go to Home",
                        style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white),
                      ),
                    ),
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      isDismissible: false,
      enableDrag: false,
    );
  }

  static void showCustomBottomSheet({
    required String title,
    required String message,
    required String imagePath,
    String buttonText = "OK",
    VoidCallback? onConfirm,
  }) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        width: 300,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(imagePath, height: 80), // Display success/failure image
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Get.back(); // Close the bottom modal
                if (onConfirm != null) {
                  onConfirm(); // Execute additional actions
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary_color,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              ),
              child: Text(
                buttonText,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
      isDismissible: false,
      enableDrag: false,
    );
  }

  static void showbottomModalRatings(
      {required String title,
      required String imagePath,
      required String message,
      required String buttonText,
      VoidCallback? onButtonPressed,
      int? role}) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            //SizedBox(height: 20),
            Text(
              "$title",
              style: GoogleFonts.nunito(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Image.asset(
              imagePath,
              // Adjust the height as needed
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 20),
            InkWell(
              onTap: () {
                Get.back(); // Close the bottom modal
                if (onButtonPressed != null) {
                  onButtonPressed(); // Execute additional actions
                }
              },
              child: Container(
                // height: 50,
                width: 150,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                    color: AppColors.secondary_color,
                    //border: Border.all(color: AppColors.secondary_color, width: 1),
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    buttonText,
                    style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
      isDismissible: false,
      enableDrag: false,
    );
  }
}
