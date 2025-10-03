import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';

class SwitchRoleButton extends StatelessWidget {
  final bool isTenant;
  final Function onTap;

  const SwitchRoleButton({
    Key? key,
    required this.isTenant,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onTap(),
      child: Container(
        //width: 150,
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          // color: isTenant
          //     ? AppColors.secondary_color
          //     : AppColors.primary_color.withOpacity(.8),
          gradient:
              //  isTenant
              //     ? LinearGradient(
              //         colors: [
              //           Color.fromRGBO(68, 96, 197, 1),
              //           Color.fromRGBO(161, 216, 255, 1),
              //         ], // Define the colors for the gradient
              //         begin: Alignment.topLeft, // Starting point of the gradient
              //         end: Alignment.bottomRight, // Ending point of the gradient
              //       )
              //     :
              LinearGradient(
            colors: [
              AppColors.primary_color,
              AppColors.primary_color.withOpacity(0.5),
            ], // Define the colors for the gradient
            begin: Alignment.topLeft, // Starting point of the gradient
            end: Alignment.bottomRight, // Ending point of the gradient
          ),
          borderRadius: BorderRadius.circular(8.0),
          boxShadow: [
            const BoxShadow(
              offset: Offset(2, 1),
              color: Colors.white,
              blurRadius: 10,
              spreadRadius: 1,
            ),
            BoxShadow(
              offset: const Offset(-2, -1),
              color: Colors.grey.shade300,
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          children: [
            // Image.asset(
            //   "assets/icons/lender.png",
            //   height: 22,
            //   width: 22,
            // ),
            //SizedBox(width: 5),
            Text(
              isTenant ? 'Tenant' : 'Owner',
              style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            Image.asset(
              "assets/icons/droparrow.png",
              height: 25,
              width: 25,
            ),
          ],
        ),
      ),
    );
  }
}
