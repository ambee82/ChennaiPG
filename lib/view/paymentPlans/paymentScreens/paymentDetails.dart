import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/appbarUtils.dart';

import 'package:who_we/view/paymentPlans/paymentUtils/detailsCard.dart';

class PaymentDeatils extends StatefulWidget {
  String monthlyCost;
  String annualCost;
  PaymentDeatils(
      {super.key, required this.monthlyCost, required this.annualCost});

  @override
  State<PaymentDeatils> createState() => _PaymentDeatilsState();
}

class _PaymentDeatilsState extends State<PaymentDeatils> {
  bool isMonth = true;

  void _switchMonth() {
    setState(() {
      isMonth = !isMonth;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarHeader(
          // isBottomMenu: false,
          ),
      body: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Column(
          children: [
            RichText(
                text: TextSpan(
                    text: 'Subscription',
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w600,
                        fontSize: 20.px,
                        color: AppColors.secondary_color),
                    children: [
                  TextSpan(
                      text: 'Plans',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w600,
                          fontSize: 20.px,
                          color: Colors.black))
                ])),
            SizedBox(
              height: 10,
            ),
            //
            //
            Text('Your current plan will expire on \n August 15',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w500,
                    fontSize: 14.px,
                    color: Colors.black.withOpacity(.50))),
            SizedBox(
              height: 25,
            ),
            _tabMonthYear(isMonth),
            SizedBox(
              height: 15,
            ),
            DetailCard(
              monthlyCost: widget.monthlyCost,
              annualCost: widget.annualCost,
              isMonth: isMonth,
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabMonthYear(bool isMonth) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      height: 46,
      width: 272,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.0),
          color: Colors.black.withOpacity(0.05)),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              _switchMonth();
            },
            child: Container(
              height: 36,
              width: 126,
              decoration: isMonth
                  ? BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.0))
                  : null,
              child: Center(
                child: Text('Monthly',
                    style: isMonth
                        ? GoogleFonts.nunito(
                            fontWeight: FontWeight.w600,
                            fontSize: 18.px,
                            color: AppColors.secondary_color)
                        : GoogleFonts.nunito(
                            fontWeight: FontWeight.w400,
                            fontSize: 18.px,
                            color: Colors.black)),
              ),
            ),
          ),
          InkWell(
            onTap: () {
              _switchMonth();
            },
            child: Container(
              height: 36,
              width: 126,
              decoration: !isMonth
                  ? BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.0))
                  : null,
              child: Center(
                child: Text('Annual',
                    style: !isMonth
                        ? GoogleFonts.nunito(
                            fontWeight: FontWeight.w600,
                            fontSize: 18.px,
                            color: AppColors.secondary_color)
                        : GoogleFonts.nunito(
                            fontWeight: FontWeight.w400,
                            fontSize: 18.px,
                            color: Colors.black)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
