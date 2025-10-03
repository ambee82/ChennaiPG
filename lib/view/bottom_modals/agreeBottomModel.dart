import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/view/bottom_modals/submittedModel.dart';

class AgreeBottomModel extends StatefulWidget {
  VoidCallback postVerification;
  bool isResubmit;
  AgreeBottomModel(
      {super.key, required this.postVerification, required this.isResubmit});

  @override
  State<AgreeBottomModel> createState() => _AgreeBottomModelState();
}

class _AgreeBottomModelState extends State<AgreeBottomModel> {
  void _submittedBottomModel(BuildContext context) {
    showModalBottomSheet(
        // useRootNavigator: true,
        barrierColor: Colors.black.withOpacity(.8),
        context: context,
        isScrollControlled: true,
        enableDrag: false,
        // showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(0.0)), // Set border radius
        ),
        builder: (BuildContext context) {
          return SubmittedModel(
            isResubmit: widget.isResubmit,
            userType: 1,
            isVerify: true,
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // height: MediaQuery.of(context).size.height * .35,
      // width: MediaQuery.of(context).size.width,
      color: Colors.white,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Positioned(
          //     top: 0, right: 0, child: Image.asset(AppImages().decoreleft)),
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
                    borderRadius: BorderRadius.circular(25)),
              ),

              const SizedBox(
                height: 20,
              ),

              Padding(
                padding: const EdgeInsets.only(left: 25, right: 25),
                child: Text(
                    'Do you want to share these details with the property owner?',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500,
                        fontSize: 18.px,
                        color: Colors.black)),
              ),
              // SizedBox(
              //   height: 5,
              // ),

              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: AppColors.secondary_color),
                          borderRadius: BorderRadius.circular(12.0)),
                      child: Center(
                        child: Text(
                          'No',
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w500,
                              fontSize: 20.px,
                              color: AppColors.secondary_color),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 30,
                  ),
                  InkWell(
                    onTap: () {
                      widget.postVerification();
                      Navigator.pop(context);
                      // _submittedBottomModel(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                          color: AppColors.secondary_color,
                          borderRadius: BorderRadius.circular(12.0)),
                      child: Center(
                        child: Text(
                          'Yes',
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w500,
                              fontSize: 20.px,
                              color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
