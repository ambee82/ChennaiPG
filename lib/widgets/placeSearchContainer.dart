import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:who_we/service/webservice.dart';

import 'package:who_we/utils/app_constance.dart';
import 'package:who_we/utils/keyboardUtils.dart';
import 'package:who_we/utils/no_leading_space_formatter.dart';
import 'package:who_we/utils/responsiveUtils.dart';

class SearchContainer extends StatefulWidget {
  final TextEditingController controller;
  final double width;
  final Function(double, double)? onLocationLatLng;
  final VoidCallback? closeTextEditingController;
  final String selectedDistrict;

  const SearchContainer({
    super.key,
    required this.controller,
    required this.width,
    this.onLocationLatLng,
    this.closeTextEditingController,
    required this.selectedDistrict,
  });

  @override
  State<SearchContainer> createState() => SearchContainerState();
}

class SearchContainerState extends State<SearchContainer> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ScreenUtils.calculateHeightPercentage(context, 420),
      width: widget.width,
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 2),
      child: GooglePlaceAutoCompleteTextField(
        textEditingController: widget.controller,
        googleAPIKey: AppConstants().googleMapApk,
        //inputFormatters: [NoLeadingSpaceFormatter()],
        inputDecoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          hintText: "Search by City or location",
          hintStyle: GoogleFonts.nunito(
              color: Colors.black, fontSize: 15, fontWeight: FontWeight.w400),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          suffixIcon: Transform.scale(
            scale: 0.5,
            child: SvgPicture.asset(
              'assets/sidemenu/Search icon.svg',
              // height: 18,
              // width: 18,
              color: Colors.grey,
            ),
          ),
        ),
        debounceTime: 1000,
        countries: const ["in"],
        isLatLngRequired: true,
        focusNode: _focusNode,
        getPlaceDetailWithLatLng: (Prediction prediction) async {
          if (prediction.lat != null && prediction.lng != null) {
            final lat = double.parse(prediction.lat!);
            final lng = double.parse(prediction.lng!);
            final isValid = await WebService.isLocationInDistrict(lat, lng, '');
            if (isValid) {
              widget.onLocationLatLng?.call(lat, lng);
            }
          }
        },
        itemClick: (Prediction prediction) async {
          if (prediction.lat != null && prediction.lng != null) {
            final lat = double.parse(prediction.lat!);
            final lng = double.parse(prediction.lng!);
            final isValid = await WebService.isLocationInDistrict(
                lat, lng, widget.selectedDistrict);
            if (isValid) {
              print(prediction.description);
              print(prediction.placeId);
              widget.controller.text = prediction.description ?? "";
              widget.controller.selection = TextSelection.fromPosition(
                TextPosition(offset: prediction.description?.length ?? 0),
              );
              widget.onLocationLatLng?.call(lat, lng);
              KeyboardUtil.hideKeyboard(context);
              _focusNode.unfocus();
            } else {
              _focusNode.unfocus();
            }
          }
        },
        showError: true,
        containerHorizontalPadding: 4,
        itemBuilder: (context, index, Prediction prediction) {
          return Container(
            padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(prediction.description ?? "",
                    style: GoogleFonts.nunito(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
                Divider(color: Colors.grey.shade300, thickness: 0.5),
              ],
            ),
          );
        },
        isCrossBtnShown: true,
      ),
    );
  }
}
