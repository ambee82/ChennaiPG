import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:who_we/constants/colorconstants.dart';

class RatingsSubmitted extends StatefulWidget {
  Function() onTap;
  RatingsSubmitted({super.key, required this.onTap()});

  @override
  State<RatingsSubmitted> createState() => _RatingsSubmittedState();
}

class _RatingsSubmittedState extends State<RatingsSubmitted> {
  @override
  Widget build(BuildContext context) {
    double widthPadding = MediaQuery.of(context).size.width;
    double heightPadding = MediaQuery.of(context).size.height;
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.3,
        child: Column(
          children: [
            SizedBox(
              height: 150,
              width: 150,
              child: FutureBuilder(
                future: _navigateAfterAnimation(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    // Display your Lottie animation here
                    return Lottie.network(
                        'https://lottie.host/92277dc8-2264-40cc-a4c3-3ebb5dab0aff/EHaXD5T2JY.json'); //https://lottie.host/7a93f388-5397-4e44-a149-6eaa0909426c/7yY6vaw0Yu.json
                  } else {
                    // Lottie animation has finished, return an empty container
                    return Container();
                  }
                },
              ),
            ),
            Text(
              'Thanks for rating',
              style: GoogleFonts.nunito(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: AppColors.secondary_color),
            ),
            InkWell(
              onTap: () {
                widget.onTap();
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                    horizontal: widthPadding * 0.080,
                    vertical: heightPadding * 0.014),
                decoration: BoxDecoration(
                    color: AppColors.secondary_color,
                    borderRadius: BorderRadius.circular(8)),
                child: Text('Okay',
                    textScaler: const TextScaler.linear(1.20),
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _navigateAfterAnimation() async {
    // Simulate delay to wait for the animation to finish
    await Future.delayed(const Duration(
        seconds: 15)); // Adjust the duration according to your animation
    // Navigate to RegisteredHome
    // Navigator.pushReplacement(
    //   context,
    //   MaterialPageRoute(builder: (context) => GuestHome()),
    // );

    // Navigator.pop(context);
  }
}
