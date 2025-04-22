import 'dart:io';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/mypaymentModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/view/subscription/myPayment_detail_screen.dart';
import 'package:who_we/widgets/customLoader.dart';

class MyPayments extends StatefulWidget {
  const MyPayments({super.key});

  @override
  State<MyPayments> createState() => _MyPaymentsState();
}

class _MyPaymentsState extends State<MyPayments> {
  bool isLoading = false;
  List<Datum> paymentList = [];
  List<Datum> filteredList = [];
  String selectedFilter = "All"; // Default filter
  @override
  void initState() {
    super.initState();
    _getPaymentList();
  }

  Future<void> _getPaymentList() async {
    setState(() {
      isLoading = true;
    });
    var response = await WebService.getMyPaymentList();
    if (response.success) {
      setState(() {
        paymentList = response.data;
        filteredList = paymentList;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _filterPayments(String status) {
    setState(() {
      selectedFilter = status;
      if (status == "All") {
        filteredList = paymentList;
      } else {
        filteredList =
            paymentList.where((payment) => payment.status == status).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: CustomAppBarHeader(),
        body: isLoading
            ? const CustomLoader()
            : filteredList.isEmpty
                ? buildNoListingFoundView()
                : SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.sizeOf(context).width * 0.024),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'My payments',
                                style: GoogleFonts.nunito(
                                    fontSize: 20, fontWeight: FontWeight.w600),
                              ),
                              PopupMenuButton<String>(
                                onSelected: _filterPayments,
                                itemBuilder: (BuildContext context) {
                                  return ["All", "Paid", "Failed"]
                                      .map((String choice) =>
                                          PopupMenuItem<String>(
                                            value: choice,
                                            child: Text(choice,
                                                style: GoogleFonts.nunito(
                                                    fontSize: 16)),
                                          ))
                                      .toList();
                                },
                                icon: Icon(Icons.filter_list,
                                    color: Colors.black),
                              )
                            ],
                          ),
                          const SizedBox(height: 10),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: filteredList.length,
                            itemBuilder: (BuildContext context, int index) {
                              Logger().i(filteredList[index].purchaseDate);
                              Color parsedColor;
                              if (filteredList[index]
                                  .colorCode!
                                  .contains("#")) {
                                parsedColor = Color(int.parse(
                                    filteredList[index]
                                        .colorCode!
                                        .replaceFirst("#", "0xff")));
                              } else {
                                parsedColor = Color(int.parse(
                                    "0x" + filteredList[index].colorCode!));
                              }
                              return InkWell(
                                onTap: () {
                                  Get.to(
                                    MyPaymentDetailScreen(
                                      paymentDetail: filteredList[index],
                                    ),
                                    transition: Transition.rightToLeft,
                                    duration: Duration(milliseconds: 500),
                                  );
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withOpacity(0.5),
                                          spreadRadius: 2,
                                          blurRadius: 5,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                      border: Border.all(
                                          color: AppColors.secondary_color)),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                            color: parsedColor,
                                            height: MediaQuery.of(context)
                                                    .size
                                                    .height *
                                                0.15,
                                            child: CachedNetworkImage(
                                              imageUrl: "imageUrl",
                                              // height: 100,
                                              width: 100,
                                              fit: BoxFit.fill,
                                              color: Colors.white,
                                              errorWidget:
                                                  (context, url, error) =>
                                                      const Icon(
                                                Icons.shopping_bag_outlined,
                                                color: Colors.white,
                                              ),
                                            )),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            _buildPaymentItem("Plan name",
                                                filteredList[index].name),
                                            _buildPaymentItem("Price",
                                                "₹ ${filteredList[index].price}"),
                                            if (filteredList[index]
                                                .purchaseDate!
                                                .isNotEmpty)
                                              _buildPaymentItem(
                                                  "Payment date",
                                                  DateFormat("d MMM yyyy")
                                                      .format(DateTime.parse(
                                                          filteredList[index]
                                                                  .purchaseDate ??
                                                              ""))),
                                            _buildPaymentItem("Status",
                                                filteredList[index].status),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          )
                        ])));
  }

  Widget buildNoListingFoundView() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          SizedBox(height: 30),
          Image.asset(
            'assets/logo/No_Verification_Found_Image_app.png',
            height: 200,
          ),
          SizedBox(height: 30),
          Center(
            child: Text(
              "No listing found",
              style: GoogleFonts.nunito(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        children: [
          Text(title,
              style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black)),
          const Spacer(),
          Text(value,
              style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black.withOpacity(0.5))),
        ],
      ),
    );
  }
}
