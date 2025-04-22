import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/imageconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/view/paymentPlans/paymentScreens/paymentDetails.dart';

class PlanCard extends StatefulWidget {
  PlanCard({
    super.key,
    required this.isMonth,
  });
  bool isMonth;
  var monthlyCost;
  var annualCost;

  @override
  State<PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends State<PlanCard> {
  @override
  void initState() {
    super.initState();
    fetchFAQCategories();
  }

  List<dynamic> plandata = [];
  List<SubscriptionPlan> planList = [];
  // List<Map<String, dynamic>> faqList = [];

  void fetchFAQCategories() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonPlan = await prefs.getString('plans');
    if (jsonPlan != null) {
      plandata = jsonDecode(jsonPlan);

      setState(() {
        planList =
            plandata.map((map) => SubscriptionPlan.fromJson(map)).toList();
      });
    }
  }

  List<List<dynamic>> _arrayOfPlans = [];

  List<dynamic> _bronze = [
    AppImages().coin,
    'Bronze',
    '100',
    AppImages().rupee,
    AppImages().checked,
    'Chat',
    'SMS',
    'Verification User List'
  ];
  List<dynamic> _silver = [
    AppImages().coin,
    'Silver',
    '200',
    AppImages().rupee,
    AppImages().checked,
    'Chat',
    'SMS',
    'Verification User List'
  ];
  List<dynamic> _gold = [
    AppImages().coin,
    'Gold',
    '300',
    AppImages().rupee,
    AppImages().checked,
    'Chat',
    'SMS',
    'Verification User List'
  ];

  @override
  Widget build(BuildContext context) {
    // String bronzePlanPrice = planList[0].price;
    // String silverPlanPrice = planList[1].price;
    // String goldPlanPrice = planList[2].price;
    // String annualBronze = bronzePlanPrice * 12;
    // String annualSilver = silverPlanPrice * 12;
    // String annualgold = goldPlanPrice * 12;
    // List<String> price = [
    //   bronzePlanPrice,
    //   annualBronze,
    //   silverPlanPrice,
    //   annualSilver,
    //   goldPlanPrice,
    //   annualgold
    // ];
    // _arrayOfPlans.add(_bronze);
    // _arrayOfPlans.add(_silver);
    // _arrayOfPlans.add(_gold);
    // _arrayOfPlans.add(price);

    return Expanded(
      child: Container(
          child: ListView.builder(
              itemCount: planList.length,
              itemBuilder: (context, int index) {
                int price = 1;
                widget.monthlyCost = price.toString();
                int annualPrice = price *= 12;
                var annualPackage = annualPrice.toString();

                widget.annualCost = annualPackage;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5.0),
                  child: Container(
                    // color: Colors.amber,
                    height: 184,
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                              color: _arrayOfPlans[index][index] ==
                                      _arrayOfPlans[0][index]
                                  ? Color(0xff794108).withOpacity(.8)
                                  : Colors.white,
                              // color: Colors.amber,
                              border: Border.all(
                                color: _arrayOfPlans[index][index] ==
                                        _arrayOfPlans[0][index]
                                    ? Color(0xff794108).withOpacity(.6)
                                    : AppColors.secondary_color,
                              ),
                              borderRadius: BorderRadius.circular(8.0)),
                          padding: EdgeInsets.symmetric(
                              horizontal: 15, vertical: 12),
                          height: 156.0,
                          width: 354.0,
                          child: Column(
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Image.asset(
                                          _arrayOfPlans[index][0],
                                          height: 26,
                                          width: 28,
                                        ),
                                        Text(planList[index].name,
                                            style: GoogleFonts.nunito(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 20.px,
                                                color: Colors.black
                                                    .withOpacity(.50)))
                                      ],
                                    ),
                                    Row(children: [
                                      Image.asset(
                                        _arrayOfPlans[index][3],
                                        height: 20,
                                        width: 20,
                                      ),
                                      Text(planList[index].price,

                                          // widget.isMonth
                                          //     ? widget.monthlyCost
                                          //     : widget.annualCost,
                                          style: GoogleFonts.nunito(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 20.px,
                                              color: Colors.black)),
                                    ]),
                                  ],
                                ),
                              ),
                              Divider(),
                              //
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Image.asset(
                                          _arrayOfPlans[index][4],
                                          height: 16,
                                          width: 16,
                                        ),
                                        SizedBox(
                                          width: 5.0,
                                        ),
                                        Text(planList[index].features![0],
                                            style: GoogleFonts.nunito(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 14.px,
                                                color: Colors.black
                                                    .withOpacity(.50)))
                                      ],
                                    ),
                                    Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Image.asset(
                                            _arrayOfPlans[index][4],
                                            height: 16,
                                            width: 16,
                                          ),
                                          SizedBox(
                                            width: 5.0,
                                          ),
                                          Text(planList[index].features![0],
                                              style: GoogleFonts.nunito(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 14.px,
                                                  color: Colors.black
                                                      .withOpacity(.50))),
                                        ]),
                                    Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Image.asset(
                                            _arrayOfPlans[index][4],
                                            height: 16,
                                            width: 16,
                                          ),
                                          SizedBox(
                                            width: 5.0,
                                          ),
                                          Text(planList[index].features![0],
                                              style: GoogleFonts.nunito(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 14.px,
                                                  color: Colors.black
                                                      .withOpacity(.50))),
                                        ]),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_arrayOfPlans[index][index] ==
                            _arrayOfPlans[0][index])
                          Positioned(
                            right: 30,
                            bottom: 15,
                            child: InkWell(
                              onTap: () {
                                // _selectedPlan = _arrayOfPlans[index];
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => PaymentDeatils(
                                              monthlyCost: widget.monthlyCost,
                                              annualCost: widget.annualCost,
                                            )));
                              },
                              child: Container(
                                child: Center(
                                    child: Text('Active',
                                        style: GoogleFonts.nunito(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16.px,
                                            color: Colors.white))),
                                height: 50,
                                width: 210,
                                decoration: BoxDecoration(
                                    color: AppColors.primary_color,
                                    borderRadius: BorderRadius.circular(8.0)),
                              ),
                            ),
                          ),
                        if (_arrayOfPlans[index][index] !=
                            _arrayOfPlans[0][index])
                          Positioned(
                            right: 30,
                            bottom: 15,
                            child: InkWell(
                              onTap: () {
                                // _selectedPlan = _arrayOfPlans[index];
                                Get.to(
                                  PaymentDeatils(
                                    monthlyCost: widget.monthlyCost,
                                    annualCost: widget.annualCost,
                                  ),
                                  transition: Transition
                                      .rightToLeft, // Choose from various transition options
                                  duration: Duration(milliseconds: 500),
                                );
                                // Navigator.push(
                                //     context,
                                //     MaterialPageRoute(
                                //         builder: (context) => PaymentDeatils(
                                //               monthlyCost: widget.monthlyCost,
                                //               annualCost: widget.annualCost,
                                //             )));
                              },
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
                          ),
                      ],
                    ),
                  ),
                );
              })),
    );
  }
}
