import 'dart:core';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/buttonUtils.dart';

class VerifyBottom extends StatefulWidget {
  int propertyId;
  final String propertyCatyegory;
  // final bool? isResubmit;
  final int? verificationId;
  final bool? resubmitText;
  final VoidCallback onNext;

  VerifyBottom(
      {super.key,
      required this.propertyId,
      required this.propertyCatyegory,
      this.verificationId,
      this.resubmitText,
      required this.onNext});

  @override
  State<VerifyBottom> createState() => _VerifyBottomState();
}

class _VerifyBottomState extends State<VerifyBottom> {
  // @override
  // void initState() {
  //   // TODO: implement initState
  //   super.initState();
  //   print('uesrgeuhjhdhj====>${widget.propertyCatyegory}');
  // }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      color: Colors.white,
      padding: const EdgeInsets.only(left: 15, right: 15),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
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
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              Image.asset(
                'assets/sampleUse/undraw_Notify_re_65on.png',
                height: 150,
                width: 150,
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                "Please Complete Your Tenancy Request",
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500,
                    fontSize: 20.px,
                    color: Colors.black),
              ),
              const SizedBox(
                height: 10,
              ),
              Text(
                  'To keep owner details and the full address secure, we ask tenants to share a few details about themselves first. Please complete the tenancy request to proceed.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w400,
                      fontSize: 14.px,
                      color: Colors.black)),
              const SizedBox(
                height: 15,
              ),
              CustomButton(
                  title: "Continue",
                  buttonTypeOutline: false,
                  borderPriColor: false,
                  onPress: () {
                    widget.onNext();
                    // showModalBottomSheet(
                    //   backgroundColor: Colors.transparent,
                    //   context: context,
                    //   isScrollControlled: true,
                    //   isDismissible: false,
                    //   shape: const RoundedRectangleBorder(
                    //     borderRadius:
                    //         BorderRadius.vertical(top: Radius.circular(0.0)),
                    //   ),
                    //   builder: (BuildContext context) {
                    //     return VerifyPersonalModal(
                    //       isResubmit: widget.resubmitText,
                    //       propertyId: widget.propertyId,
                    //       propertyCatyegory: widget.propertyCatyegory, verificationId: widget.verificationId ?? null,
                    //     );
                    //   },
                    // );
                    // Navigator.push(
                    //     context,
                    //     MaterialPageRoute(
                    //         builder: (context) => VerifyPersonalModal(
                    //               propertyId: widget.propertyId,
                    //               propertyCatyegory: widget.propertyCatyegory,
                    //             )));
                    // Navigator.push(
                    //     context,
                    //     MaterialPageRoute(
                    //         builder: (context) => VerifyPersonalModal(
                    //               propertyId: widget.propertyId,
                    //               propertyCatyegory: widget.propertyCatyegory,
                    //             )));
                  },
                  buttonfullwidth: false),
              const SizedBox(
                height: 30,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

//Verify personal Info Bottom Model

//Custom Text Field For  this Module
