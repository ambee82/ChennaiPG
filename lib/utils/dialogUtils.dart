import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';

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
          title: Text(title),
          content: Text(content),
          actions: <Widget>[
            // TextButton(
            //   child: Text('Cancel'),
            //   onPressed: () {
            //     Navigator.of(context).pop(); // Close the dialog
            //   },
            // ),
            // ElevatedButton(
            //   style: ElevatedButton.styleFrom(
            //     backgroundColor: Colors.red, // Red color for the delete button
            //   ),
            //   child: Text('Delete'),
            //   onPressed: () {
            // Navigator.of(context).pop(); // Close the dialog
            // onDelete(); // Call the onDelete callback
            //   },
            // ),

            InkWell(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                height: 50,
                width: 70,
                decoration: BoxDecoration(
                    color: AppColors.primary_color,
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'No',
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500, color: Colors.white),
                  ),
                ),
              ),
            ),
            InkWell(
              onTap: () {
                Navigator.of(context).pop(); // Close the dialog
                onDelete(); // Call the onDelete callback
              },
              child: Container(
                height: 50,
                width: 70,
                decoration: BoxDecoration(
                    color: AppColors.secondary_color,
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'Yes',
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        );
      },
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
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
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
}
