import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:lottie/lottie.dart';

import 'package:who_we/view/bottom_modals/switchTenantorOwner.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';

class SuccessBottomModal extends StatefulWidget {
  final String title;
  final String? name;
  final bool isRegister;
  const SuccessBottomModal(
      {Key? key, required this.title, this.name, required this.isRegister});

  @override
  State<SuccessBottomModal> createState() => _SuccessBottomModalState();
}

class _SuccessBottomModalState extends State<SuccessBottomModal> {
  @override
  Widget build(BuildContext context) {
    final otpViewModel = Provider.of<OtpViewModal>(context);
    final firstName =
        otpViewModel.otpResponse!.data.userDetails.firstName ?? 'xxxxxx';
    return Container(
      width: MediaQuery.of(context).size.width,
      color: Colors.white,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 46),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(
                  height: 4.59,
                ),
                Container(
                  width: 54,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.textfield_color,
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 50,
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12.0),
                            child: Image.asset(
                                'assets/updatedIcons/Whowe_curvededge.png'),
                          ),
                          const SizedBox(
                            width: 6,
                          ),
                          Image.asset(
                            'assets/updatedIcons/hovee.png',
                            height: 60,
                            width: 97,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 10,
                ),
                Text(
                  'Welcome, ${firstName}',
                  style: GoogleFonts.nunito(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondary_color),
                ),
                const SizedBox(height: 21),
                Container(
                  height: 50,
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 80,
                      ),
                      Text(
                        'Knowing',
                        style: GoogleFonts.nunito(
                            fontSize: 22.0, color: AppColors.primary_color),
                      ),
                      const SizedBox(
                        width: 2,
                      ),
                      DefaultTextStyle(
                        style: GoogleFonts.nunito(
                            fontSize: 22.0, color: AppColors.secondary_color),
                        child: AnimatedTextKit(
                          animatedTexts: [
                            RotateAnimatedText(' me and you',
                                textStyle: GoogleFonts.nunito(
                                  color: AppColors.secondary_color,
                                )),
                            RotateAnimatedText(' me and you',
                                textStyle: GoogleFonts.nunito(
                                  color: AppColors.secondary_color,
                                )),
                          ],
                          isRepeatingAnimation: true,
                          repeatForever: true,
                          onTap: () {
                            print("Tap Event");
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 31),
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
                Center(
                  child: Text(
                    '${widget.title} ',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondary_color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Positioned(
          //       top: 0,right: 0,
          //       child: Image.asset(AppImages().decoreleft))
        ],
      ),
    );
  }

  //---------------- choosing  TENANT OR OWNER
  void _switchTenantOrOwner() {
    showDialog(
        barrierDismissible: false,
        context: context,
        builder: (BuildContext context) {
          return SwitchTo(
            isRegister: widget.isRegister,
          );
        });
  }
  // CHOOSED TENANT OR OWNER BY ABOVE BOTTOM MODEL-------------

  Future<void> _navigateAfterAnimation() async {
    // Simulate delay to wait for the animation to finish
    await Future.delayed(const Duration(
        seconds: 5)); // Adjust the duration according to your animation
    // Navigate to RegisteredHome
    // Navigator.pushReplacement(
    //   context,
    //   MaterialPageRoute(builder: (context) => GuestHome()),
    // );
    Navigator.pop(context);
    _switchTenantOrOwner();
  }
}
