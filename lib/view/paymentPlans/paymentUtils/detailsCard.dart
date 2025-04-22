import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/imageconstants.dart';

class DetailCard extends StatefulWidget {
  String monthlyCost;
  String annualCost;
  bool isMonth;
  DetailCard(
      {super.key,
      required this.monthlyCost,
      required this.annualCost,
      required this.isMonth});

  @override
  State<DetailCard> createState() => _DetailCardState();
}

class _DetailCardState extends State<DetailCard> {
  List<String> _bronze = [
    AppImages().coin,
    'Bronze',
    '100',
    AppImages().rupee,
    AppImages().checked,
    'Chat',
    'SMS',
    'Verification User List'
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.0),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: AppColors.secondary_color.withOpacity(.5))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                _bronze[0],
                height: 26,
                width: 28,
              ),
              SizedBox(
                width: 20,
              ),
              Text(_bronze[1],
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w600,
                      fontSize: 20.px,
                      color: Colors.black.withOpacity(.50)))
            ],
          ),
          Text(
              'Lorem Ipsum is simply dummy text of the printing and typesetting industry',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w500,
                  fontSize: 14.px,
                  color: Colors.black.withOpacity(.50))),
          SizedBox(
            height: 25,
          ),
          Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 15.0),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Image.asset(
                _bronze[3],
                height: 50,
                width: 50,
                color: AppColors.secondary_color,
              ),
              Text(widget.isMonth ? widget.monthlyCost : widget.annualCost,
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w700,
                      fontSize: 40.px,
                      color: AppColors.secondary_color)),
            ]),
          ),
          Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Image.asset(
                  _bronze[4],
                  height: 16,
                  width: 16,
                ),
                SizedBox(
                  width: 5.0,
                ),
                Text(_bronze[5],
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500,
                        fontSize: 14.px,
                        color: Colors.black.withOpacity(.50)))
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [
              Image.asset(
                _bronze[4],
                height: 16,
                width: 16,
              ),
              SizedBox(
                width: 5.0,
              ),
              Text(_bronze[6],
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500,
                      fontSize: 14.px,
                      color: Colors.black.withOpacity(.50))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10.0),
            child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [
              Image.asset(
                _bronze[4],
                height: 16,
                width: 16,
              ),
              SizedBox(
                width: 5.0,
              ),
              Text(_bronze[7],
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500,
                      fontSize: 14.px,
                      color: Colors.black.withOpacity(.50))),
            ]),
          ),
          SizedBox(
            height: 20,
          ),
          InkWell(
            onTap: () {},
            child: Container(
              child: Center(
                  child: Text('BUY NOW',
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w600,
                          fontSize: 16.px,
                          color: Colors.white))),
              height: 50,
              width: 210,
              decoration: BoxDecoration(
                  color: AppColors.secondary_color,
                  borderRadius: BorderRadius.circular(8.0)),
            ),
          ),
        ],
      ),
    );
  }
}
