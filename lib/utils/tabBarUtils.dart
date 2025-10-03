import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';

class UnfilledTab extends StatelessWidget {
  final String title;
  UnfilledTab({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0XFF6676B0)),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.1),
        //     offset: Offset(0, 4),
        //     blurRadius: 24, // Adjust blur radius
        //     spreadRadius: 0,
        //   ),
        // ],
      ),
      child: Center(
        child: Text(title,
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0XFF6676B0),
            )),
      ),
    );
  }
}

class FilledTabs extends StatelessWidget {
  final String title;
  FilledTabs({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.secondary_color.withOpacity(0.1),
        border: Border.all(color: AppColors.secondary_color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(title,
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.secondary_color,
            )),
      ),
    );
  }
}
