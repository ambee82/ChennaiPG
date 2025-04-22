import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/buttonUtils.dart';

import 'package:who_we/view/newDashBoard.dart';

class SubmittedModel extends StatelessWidget {
  final int? userType;
  final bool isVerify;
  const SubmittedModel({
    super.key,
    this.userType,
    required this.isVerify,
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
                  builder: (context) => NewDashBoard(
                        isOwner: true,
                        isRegistered: true,
                        isTenant: false,
                      )));
        } else
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => NewDashBoard(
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
               // color: Colors.amber,
                height: 130,
                width: 150,
                child: Lottie.network(
                    'https://lottie.host/92277dc8-2264-40cc-a4c3-3ebb5dab0aff/EHaXD5T2JY.json'),
              ),
              Text(
                !isVerify
                      ? ""
              :  'Submitted!',
                  textAlign: TextAlign.center,
                 style: AppTextStyles.headingLarge,),
              !isVerify
                      ? SizedBox.shrink()
             : SizedBox(
                height: 5,
              ),
              Text(
                  !isVerify
                      ? "Enrollment Submitted"
                      : "",
                  textAlign: TextAlign.center,
                style: AppTextStyles.headingMedium,),
             
              !isVerify
                      ?  SizedBox(
                height: 20,
              ) :SizedBox.shrink(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: MediaQuery.of(context).size.width * .8,
                    child: Text(
                        userType == 1
                            ? " Note : We'll notify you once the owner reviews your request."
                            : " Note : You'll be notified upon \ntenant's acceptance.",
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                       style: AppTextStyles.noteGrey16,),
                  ),
                ],
              ),
              SizedBox(
                height: 15,
              ),
              CustomButtons(
                  title: "DONE",
                  buttonTypeOutline: false,
                  borderPriColor: false,
                  onPress: () {
                    Navigator.pop(context);
                    // _verifyFormBottomModel(context);

                    if (userType == 0) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => NewDashBoard(
                                    isOwner: true,
                                    isRegistered: true,
                                    isTenant: false,
                                  )));
                    } else
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => NewDashBoard(
                                    isOwner: false,
                                    isRegistered: true,
                                    isTenant: true,
                                  )));
                  },
                  buttonfullwidth: false),
              SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _navigateAfterAnimation() async {
    // Simulate delay to wait for the animation to finish
    await Future.delayed(Duration(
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
            SizedBox(
              height: 5.59,
            ),
            Container(
              width: 54,
              height: 10,
              decoration: BoxDecoration(
                  color: AppColors.textfield_color,
                  border: Border(),
                  borderRadius: BorderRadius.circular(25)),
            ),
            SizedBox(
              height: 10,
            ),
            SizedBox(
              height: 150,
              width: 150,
              child: Lottie.network(
                  'https://lottie.host/92277dc8-2264-40cc-a4c3-3ebb5dab0aff/EHaXD5T2JY.json'),
            ),
            if (userType == 1)
              Text('Congratulations!!!',
                  textAlign: TextAlign.center,
                 style: AppTextStyles.headingLarge,),

            SizedBox(
              height: 10,
            ),
            Text(
                userType == 1
                    ? "You are successfully enrolled."
                    : "Enrollment form accepted!!!",
                textAlign: TextAlign.center,
               style: AppTextStyles.headingMedium,),
            if (userType == 0)
              SizedBox(
                height: 15,
              ),
            if (userType == 0)
              Text(
                  "Note : Code has been sent to the tenant for enrollment confirmation",
                  textAlign: TextAlign.center,
                   style: AppTextStyles.noteGrey14,),
            SizedBox(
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
                            builder: (context) => NewDashBoard(
                                  isRegistered: true,
                                  isTenant: true,
                                  isOwner: false,
                                )));
                  } else
                    Navigator.pop(context);
                },
                buttonfullwidth: false),
            SizedBox(
              height: 15,
            ),
          ],
        ),
      ),
    );
  }
}
