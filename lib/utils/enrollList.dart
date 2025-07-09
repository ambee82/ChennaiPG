import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/myPropertyModal.dart';
import 'package:who_we/modal/ownerHomeModal.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/view/my_properties.dart';

class EnrollList extends StatefulWidget {
  // final int homeTotalCount;
  // final int commercialTotalCount;
  final String tenantOrOwner;
  final Myproperty? myproperties;
  final Function() onTap;
  final Livecount? livecount;
  final String? email;
  // final List<String> propertyhome;
  // final List<String> propertyCommercial;
  const EnrollList(
      {super.key,
      required this.tenantOrOwner,
      this.myproperties,
      required this.onTap,
      this.livecount, this.email
      // required this.homeTotalCount,
      // required this.commercialTotalCount,
      // required this.propertyhome,
      // required this.propertyCommercial
      });

  @override
  State<EnrollList> createState() => _EnrollListState();
}

class _EnrollListState extends State<EnrollList> {
  bool isActive1 = true;
  bool isActive2 = false;
  bool showAllItems = false;
  List<String> myproperties = ["Home", "Commercial", "PG"];
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 230,
      padding: EdgeInsets.symmetric(horizontal: 10),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: myproperties.length,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () {
              if (index == 0) {
                Get.to(
                  MyProperties(
                    tabs: 0, email: widget.email ?? "",
                  ),
                  transition: Transition
                      .rightToLeft, // Choose from various transition options
                  duration: Duration(milliseconds: 500),
                );
                // Navigator.push(
                //     context,
                //     MaterialPageRoute(
                //         builder: (context) => MyProperties(
                //               tabs: 0,
                //             )));
              } else if (index == 1) {
                Get.to(
                  MyProperties(
                    tabs: 1, email: widget.email?? "",
                  ),
                  transition: Transition
                      .rightToLeft, // Choose from various transition options
                  duration: Duration(milliseconds: 500),
                );
                // Navigator.push(
                //     context,
                //     MaterialPageRoute(
                //         builder: (context) => MyProperties(
                //               tabs: 1,
                //             )));
              } else {
                Get.to(
                  MyProperties(
                    tabs: 2, email: widget.email?? "",
                  ),
                  transition: Transition
                      .rightToLeft, // Choose from various transition options
                  duration: Duration(milliseconds: 500),
                );
                // Navigator.push(
                //     context,
                //     MaterialPageRoute(
                //         builder: (context) => MyProperties(
                //               tabs: 2,
                //             )));
              }
            },
            child: Card(
              color: Colors.white,
              surfaceTintColor: Colors.white,
              elevation: 20.0,
              child: Container(
                // padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                    // color: AppColors.secondary_color.withOpacity(0.1),
                    // gradient:RadialGradient(colors: [AppColors.secondary_color,AppColors.primary_color]),
                    borderRadius: BorderRadius.circular(12)),
                width: MediaQuery.of(context).size.width * 0.50,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                          height: MediaQuery.of(context).size.height,
                          width: MediaQuery.of(context).size.width,
                          child: Image.asset(
                            index == 0
                                ? "assets/decorationImage/hovee_rent_app_homepage_Commercial (2).png"
                                : index == 1
                                    ? "assets/decorationImage/hovee_rent_app_homepage_Commercial-1.png"
                                    : "assets/decorationImage/hovee_rent_app_homepage_PG.png",
                            fit: BoxFit.fill,
                          )),
                    ),
                    Positioned(
                        right: 10,
                        top: 20,
                        child: Image.asset(
                          "assets/decorationImage/dotDecoration.png",
                          fit: BoxFit.contain,
                        )),
                    Positioned(
                        left: 10,
                        bottom: 10,
                        child: Image.asset(
                          "assets/decorationImage/dotDecoration.png",
                          fit: BoxFit.contain,
                        )),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                    color: AppColors.secondary_color,
                                    borderRadius: BorderRadius.circular(5)),
                                padding: EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 3),
                                child: Text(
                                  myproperties[index],
                                  style: AppTextStyles.propertyIndex
                                ),
                              ),
                              _activeButton(index == 0
                                  ? widget.myproperties!.home!.length
                                  : index == 1
                                      ? widget.myproperties!.commercial!.length
                                      : widget
                                          .myproperties!.payingGest!.length),
                            ],
                          ),
                          SizedBox(height: 5),
                          _accepted(index),
                          _liveCount(index),
                          _enrolled(index),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: Container(
                        height: 30,
                        width: 80,
                        decoration: BoxDecoration(
                          color: AppColors.primary_color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text("View List",
                             style: AppTextStyles.white16Bold),
                        ),
                      ),
                      // child: Image.asset(
                      //   "assets/decorationImage/dotDecoration.png",
                      //   fit: BoxFit.contain,
                      // )
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        separatorBuilder: (BuildContext context, int index) {
          return SizedBox(
            width: 10,
          );
        },
      ),
    );
  }

  Widget _activeButton(int value) {
    return InkWell(
      onTap: () {
        // setState(() {
        //   value = !value;
        // });
      },
      child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
              color: AppColors.primary_color,
              borderRadius: BorderRadius.circular(8.0)),
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AppTextStyles.propertyCategory
          )),
    );
  }

  Widget _inActiveButton(bool value) {
    return InkWell(
      onTap: () {
        setState(() {
          value = !value;
        });
      },
      child: Container(
          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
              color: Colors.red, borderRadius: BorderRadius.circular(8.0)),
          child: Text(
            'Inactive (0)',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
                fontSize: 11.px,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          )),
    );
  }

  Widget _liveCount(int index) {
    final liveCount = index == 0
        ? widget.livecount?.home?.live ?? 0
        : index == 1
            ? widget.livecount?.commercial?.live ?? 0
            : widget.livecount?.pg?.live ?? 0;
    return Text(
      'Live - $liveCount',
      style: AppTextStyles.propertySize
    );
  }

  Widget _enrolled(int index) {
    final liveCount = index == 0
        ? widget.livecount?.home?.enrolled ?? 0
        : index == 1
            ? widget.livecount?.commercial?.enrolled ?? 0
            : widget.livecount?.pg?.enrolled ?? 0;
    return Text(
      'Enrolled - $liveCount',
     style: AppTextStyles.propertySize
    );
  }

  Widget _accepted(int index) {
    final liveCount = index == 0
        ? widget.livecount?.home?.accepted ?? 0
        : index == 1
            ? widget.livecount?.commercial?.accepted ?? 0
            : widget.livecount?.pg?.accepted ?? 0;
    return Text(
      'Accepted - $liveCount',
      style: AppTextStyles.propertySize
    );
  }

  //
}
