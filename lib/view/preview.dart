import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/imageconstants.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/buttonUtils.dart';

class PreviewDetails extends StatelessWidget {
  const PreviewDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarHeader(
          // isBottomMenu: false,
          ),
      body: Container(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              child: Image.asset(AppImages().p_image),
            ),
            Text('Enquiry form',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    fontSize: 18.px,
                    color: AppColors.secondary_color)),
            Text('Personal Details',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    fontSize: 18.px,
                    color: AppColors.secondary_color)),
            const SizedBox(
              height: 15,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 10, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Name',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          fontSize: 18.px,
                          color: Colors.black)),
                  Text('John Cena',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.px,
                          color: Colors.black))
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('E-mail',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          fontSize: 18.px,
                          color: Colors.black)),
                  Text('johncena@gmail.com',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.px,
                          color: Colors.black))
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Phone no',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          fontSize: 18.px,
                          color: Colors.black)),
                  Text('+91  1234567890',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.px,
                          color: Colors.black)),
                ],
              ),
            ),
            Text('Property Details',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    fontSize: 18.px,
                    color: AppColors.secondary_color)),
            const SizedBox(
              height: 15,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Employment status',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          fontSize: 18.px,
                          color: Colors.black)),
                  Text('Employed',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.px,
                          color: Colors.black)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Occupants type',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          fontSize: 18.px,
                          color: Colors.black)),
                  Text('Bachelor',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.px,
                          color: Colors.black)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('No. of occupants',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          fontSize: 18.px,
                          color: Colors.black)),
                  Text('5',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.px,
                          color: Colors.black)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Dietry preference',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          fontSize: 18.px,
                          color: Colors.black)),
                  Text('Non-vegetarian',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.px,
                          color: Colors.black)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('vehicles',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          fontSize: 18.px,
                          color: Colors.black)),
                  Text('Motor-cycle',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.px,
                          color: Colors.black)),
                ],
              ),
            ),
            Text('Enrollment',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w700,
                    fontSize: 18.px,
                    color: AppColors.secondary_color)),
            const SizedBox(
              height: 15,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Start-date',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          fontSize: 18.px,
                          color: Colors.black)),
                  Text('15 | 03 | 2024',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.px,
                          color: AppColors.primary_color)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('End-date',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          fontSize: 18.px,
                          color: Colors.black)),
                  Text('14 | 02 | 2025',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 18.px,
                          color: AppColors.primary_color)),
                ],
              ),
            ),
            const SizedBox(
              height: 40,
            ),
            CustomButtons(
                title: 'Done',
                buttonTypeOutline: false,
                borderPriColor: false,
                onPress: () {},
                buttonfullwidth: true)
          ],
        ),
      ),
    );
  }
}
