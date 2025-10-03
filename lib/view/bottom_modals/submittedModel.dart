import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/view/enrollment/owner_myEnrollment.dart';
import 'package:who_we/view/enrollment/tenant_myEnrollment.dart';

import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/new_pg_list_screen.dart';
import 'package:who_we/view/property_listing.dart';
import 'package:who_we/view/tenantVerificationList.dart';
import 'package:who_we/view/verification/tenant_enquiries_list.dart';

class SubmittedModel extends StatelessWidget {
  final int? userType;
  final bool isVerify;
  final bool isResubmit;
  final VoidCallback? onRefrence;

  const SubmittedModel({
    super.key,
    this.userType,
    required this.isVerify,
    this.onRefrence,
    required this.isResubmit,
  });

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context);

        if (userType == 0) {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const NewDashBoard(
                        isOwner: true,
                        isRegistered: true,
                        isTenant: false,
                      )));
        } else
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const NewDashBoard(
                        isOwner: false,
                        isRegistered: true,
                        isTenant: true,
                      )));
        return true;
      },
      child: Container(
        // height: MediaQuery.of(context).size.height * .60,
        // width: MediaQuery.of(context).size.width,
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              height: 20,
            ),
            Text(
              //          isResubmit
              // ? "Query responsed Successfully"
              // :
              !isVerify
                  ? "Enrollment Submitted!"
                  : 'Request Submitted Successfully!',
              style: GoogleFonts.nunito(
                fontWeight: FontWeight.w600,
                fontSize: 16.0, // or 24.px if using extension
                color: AppColors.secondary_color,
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            Image.asset(
              width: 250,
              'assets/verifiy_bg.png',
              fit: BoxFit.contain,
            ),
            // Container(
            //  // color: Colors.amber,
            //   height: 130,
            //   width: 150,
            //   child: Lottie.network(
            //       'https://lottie.host/92277dc8-2264-40cc-a4c3-3ebb5dab0aff/EHaXD5T2JY.json'),
            // ),
            // Text(
            //   !isVerify
            //         ? ""
            // :  'Submitted!',
            //     textAlign: TextAlign.center,
            //    style: AppTextStyles.headingLarge,),
            //   !isVerify
            //           ? SizedBox.shrink()
            //  : SizedBox(
            //     height: 5,
            //   ),
            // Text(
            //     !isVerify
            //         ? "Enrollment Submitted"
            //         : "",
            //     textAlign: TextAlign.center,
            //   style: AppTextStyles.headingMedium,),

            // !isVerify
            //         ?  SizedBox(
            //   height: 20,
            // ) :SizedBox.shrink(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: MediaQuery.of(context).size.width * .8,
                  child: Text(
                    //'Thank you for completing your profile.Your details have been shared with the property owner. They will review your information and get in touch if it’s a good match.',
                    //              isResubmit
                    // ? "Your message has been shared with the other party. You’ll be notified when they respond."
                    // :
                    !isVerify
                        ? userType == 1
                            ? "We’ll notify you once the owner reviews your request."
                            : "You'll be notified when the tenant accepts."
                        : 'We’ve shared your details with the property owner. They’ll reach out shortly with the next steps.',
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 4,
                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w400,
                      fontSize: 13.0,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 15,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    onTap: () async {
                      !isVerify
                          ? userType == 0
                              ? Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => OwnerMyEnrollments(
                                      isBottomMenu: true,
                                      homeFilterIndex: 4,
                                      onDashBoardBack: () => {
                                        Get.offAll(() => const NewDashBoard(
                                              isRegistered: true,
                                              isTenant: false,
                                              isOwner: true,
                                            ))
                                      },
                                    ),
                                  ),
                                )
                              : Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => MyEnrollments(
                                            currentindex: 1,
                                            homeFilterIndex: 4,
                                            isBottomMenu: true,
                                            onDashBoardBack: () => {
                                              Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (context) =>
                                                          const NewDashBoard(
                                                            isOwner: false,
                                                            isRegistered: true,
                                                            isTenant: true,
                                                          )))
                                            },
                                          )),
                                  (route) => route
                                      .isFirst, // This ensures Home stays in the stack
                                )
                          : Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const TenantEnquiriesList(
                                        isBottomMenu: true,
                                      )
                                  //     VerificationTenantListScreen(
                                  //   isBottomMenu: true,
                                  //   homeFilterIndex: 4,
                                  //   tabIndex: 1,
                                  //   onDashBoardBack: () {
                                  //     Navigator.push(
                                  //         context,
                                  //         MaterialPageRoute(
                                  //             builder: (context) =>
                                  //                 const NewDashBoard(
                                  //                   isOwner: false,
                                  //                   isRegistered: true,
                                  //                   isTenant: true,
                                  //                 )));
                                  //   },
                                  // ),
                                  ),
                              (route) => route
                                  .isFirst, // This ensures Home stays in the stack
                            );
                      // Navigator.pop(context);
                      // if (userType == 0) {
                      //   Navigator.push(
                      //       context,
                      //       MaterialPageRoute(
                      //           builder: (context) => NewDashBoard(
                      //                 isOwner: true,
                      //                 isRegistered: true,
                      //                 isTenant: false,
                      //               )));
                      // } else
                      // Navigator.push(
                      //     context,
                      //     MaterialPageRoute(
                      //         builder: (context) => NewDashBoard(
                      //               isOwner: false,
                      //               isRegistered: true,
                      //               isTenant: true,
                      //             )));
                    },
                    child: Card(
                      elevation: 10.0,
                      child: Container(
                        height: 53,
                        //width: 130,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 25, vertical: 0),
                        decoration: BoxDecoration(
                            borderRadius:
                                const BorderRadius.all(Radius.circular(8)),
                            color: Colors.white,
                            border: Border.all(
                                color: AppColors.secondary_color, width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 1)
                            ]),

                        child: Center(
                          child: Text('View My Submission',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                color: const Color(0XFF070059),
                                fontWeight: FontWeight.w600,
                              )),
                        ),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      if (!isVerify) {
                        if (userType == 0) {
                          onRefrence?.call();

                          // Close BottomSheet 2 (NewEnrollmentPreview)
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }

                          // Close BottomSheet 1 (EnrollmentForm)
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }
                        } else {
                          onRefrence?.call();

                          // Close BottomSheet 3
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }

                          // Close BottomSheet 2
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }

                          // Close BottomSheet 1
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }

                          // Pop PropertyDetails Page (if it exists)
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }
                        }
                      } else {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => NewPgListScreen(
                              currentLocation: '',
                              userType: 1,
                            ),
                          ),
                          (route) => route
                              .isFirst, // This ensures Home stays in the stack
                        );
                        //  Get.offAll(PropertyListing(
                        //       userType: 1,
                        //       currentlocation: '',
                        //     ));
                      }
                    },
                    child: Card(
                      elevation: 10.0,
                      child: Container(
                        height: 53,
                        //width: 140,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 25, vertical: 0),
                        decoration: BoxDecoration(
                            borderRadius:
                                const BorderRadius.all(Radius.circular(8)),
                            color: const Color(0XFF0024A5),
                            border: Border.all(
                                color: const Color(0XFF0024A5), width: 2.0),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 1)
                            ]),

                        child: Center(
                          child: Text('Back to listings',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              )),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // CustomButtons(
            //     title: "DONE",
            //     buttonTypeOutline: false,
            //     borderPriColor: false,
            //     onPress: () {
            // Navigator.pop(context);
            // // _verifyFormBottomModel(context);

            // if (userType == 0) {
            //   Navigator.push(
            //       context,
            //       MaterialPageRoute(
            //           builder: (context) => NewDashBoard(
            //                 isOwner: true,
            //                 isRegistered: true,
            //                 isTenant: false,
            //               )));
            // } else
            //   Navigator.push(
            //       context,
            //       MaterialPageRoute(
            //           builder: (context) => NewDashBoard(
            //                 isOwner: false,
            //                 isRegistered: true,
            //                 isTenant: true,
            //               )));
            //     },
            //     buttonfullwidth: false),
            const SizedBox(
              height: 20,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _navigateAfterAnimation() async {
    // Simulate delay to wait for the animation to finish
    await Future.delayed(const Duration(
        seconds: 5)); // Adjust the duration according to your animation
    // Navigate to RegisteredHome
    // Navigator.pushReplacement(
    //   context,
    //   MaterialPageRoute(builder: (context) => GuestHome()),
    // );
    // Navigator.pop(context);
  }
}

class EnrollSuccessPopUp extends StatelessWidget {
  final int userType;
  final bool? isQR;

  const EnrollSuccessPopUp({
    super.key,
    required this.userType,
    this.isQR,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        //height: MediaQuery.of(context).size.height * .5,
        width: MediaQuery.of(context).size.width,
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              height: 5.59,
            ),
            Container(
              width: 54,
              height: 10,
              decoration: BoxDecoration(
                  color: AppColors.textfield_color,
                  border: const Border(),
                  borderRadius: BorderRadius.circular(25)),
            ),
            const SizedBox(
              height: 10,
            ),
            SizedBox(
              height: 150,
              width: 150,
              child: Lottie.network(
                  'https://lottie.host/92277dc8-2264-40cc-a4c3-3ebb5dab0aff/EHaXD5T2JY.json'),
            ),
            // if (userType == 1)
            Text(
              'Congratulations!!!',
              textAlign: TextAlign.center,
              style: AppTextStyles.headingLarge,
            ),
            const SizedBox(
              height: 10,
            ),
            Text(
              userType == 1
                  ? "You are successfully enrolled."
                  : "Your Property is enrolled.",
              textAlign: TextAlign.center,
              style: AppTextStyles.headingMedium,
            ),
            if (userType == 0)
              const SizedBox(
                height: 15,
              ),
            // if (userType == 0)
            //   Text(
            //     "Note : We've sent a code to the tenant for confirmation.",
            //     textAlign: TextAlign.center,
            //     style: AppTextStyles.noteGrey14,
            //   ),
            const SizedBox(
              height: 15,
            ),
            CustomButtons(
                title: "DONE",
                buttonTypeOutline: false,
                borderPriColor: false,
                onPress: () {
                  if (isQR != null && isQR!) {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const NewDashBoard(
                                  isRegistered: true,
                                  isTenant: true,
                                  isOwner: false,
                                )));
                  } else
                    Navigator.pop(context);
                },
                buttonfullwidth: false),
            const SizedBox(
              height: 15,
            ),
          ],
        ),
      ),
    );
  }
}
