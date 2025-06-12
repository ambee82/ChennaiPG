import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:logger/logger.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/service/webservice.dart';

import 'package:who_we/utils/app_constance.dart';
import 'package:who_we/utils/keyboardUtils.dart';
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
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  List<Map<String, dynamic>> _predictions = [];
  bool _isLoading = false;
  String _lastQuery = '';
  Timer? _debounceTimer;
  final TextEditingController _textEditingController = TextEditingController();

  @override
  void dispose() {
    _focusNode.dispose();
    _textEditingController.dispose();
    super.dispose();
  }

  void _showErrorPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Invalid Location'),
        content:
            Text('Please select another locality in ${widget.selectedDistrict}.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _textEditingController.clear();
              widget.controller.clear();
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ScreenUtils.calculateHeightPercentage(context, 420),
      width: widget.width,
      padding: EdgeInsets.symmetric(horizontal: 0, vertical: 2),
      child: GooglePlaceAutoCompleteTextField(
        textEditingController: _textEditingController,
        googleAPIKey: AppConstants().googleMapApk,
        inputDecoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
          // Container(
          //   decoration: BoxDecoration(
          //     borderRadius: BorderRadius.circular(4),
          //     color: AppColors.secondary_color,
          //   ),
          //   margin: EdgeInsets.symmetric(horizontal: 0, vertical: 5),
          //   padding: EdgeInsets.all(8),
          //   child: SizedBox(
          //     height: 18,
          //     width: 18,
          //     child: SvgPicture.asset(
          //       'assets/sidemenu/Search icon.svg',
          //       // height: 18,
          //       // width: 18,
          //       color: Colors.white,
          //     ),
          //   ),
          // ),
        ),

        debounceTime: 1000,
        countries: ["in"],

        isLatLngRequired: true,
        focusNode: _focusNode,

        getPlaceDetailWithLatLng: (Prediction prediction) async {
          // widget.onLocationLatLng!(double.parse(prediction.lat!),
          //         double.parse(prediction.lng!)) ??
          //     null;
          if (prediction.lat != null && prediction.lng != null) {
            final lat = double.parse(prediction.lat!);
            final lng = double.parse(prediction.lng!);
            final isValid = await WebService.isLocationInDistrict(
                lat, lng, widget.selectedDistrict);
            if (isValid) {
              widget.onLocationLatLng?.call(lat, lng);
            } else {
              _showErrorPopup(context);
            }
          }
        },
        itemClick: (Prediction prediction) async {
          // widget.controller.text = prediction.description ?? "";
          // widget.controller.selection = TextSelection.fromPosition(
          //     TextPosition(offset: prediction.description?.length ?? 0));
          // if (prediction.lat != null && prediction.lng != null) {
          //   widget.onLocationLatLng!(double.parse(prediction.lat!),
          //           double.parse(prediction.lng!)) ??
          //       null;
          // }
          // _focusNode.unfocus();
          if (prediction.lat != null && prediction.lng != null) {
            final lat = double.parse(prediction.lat!);
            final lng = double.parse(prediction.lng!);
            final isValid = await WebService.isLocationInDistrict(
                lat, lng, widget.selectedDistrict);
            if (isValid) {
              widget.controller.text = prediction.description ?? "";
              widget.controller.selection = TextSelection.fromPosition(
                TextPosition(offset: prediction.description?.length ?? 0),
              );
              widget.onLocationLatLng?.call(lat, lng);
              KeyboardUtil.hideKeyboard(context);
         
              _focusNode.unfocus();
            } else {
               _focusNode.unfocus();
              _showErrorPopup(context);
            }
          }
        },
        // seperatedBuilder: Divider(),
        showError: true,
        containerHorizontalPadding: 4,
        itemBuilder: (context, index, Prediction prediction) {
          return Container(
            padding: EdgeInsets.only(left: 10, top: 5, bottom: 5),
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
                // Text(city!, style:GoogleFonts.nunito(color: Colors.grey,fontSize: 14,fontWeight: FontWeight.w400)),
              ],
            ),
          );
        },
        isCrossBtnShown: true,
      ),
    );
  }
}

class SearchContainer1 extends StatefulWidget {
  final TextEditingController controller;
  final double width;
  final Function(double, double)? onLocationLatLng;
  final VoidCallback? closeTextEditingController;

  const SearchContainer1({
    super.key,
    required this.controller,
    required this.width,
    this.onLocationLatLng,
    this.closeTextEditingController,
  });

  @override
  State<SearchContainer1> createState() => SearchContainerState1();
}

class SearchContainerState1 extends State<SearchContainer1> {
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  List<Map<String, dynamic>> _predictions = [];
  bool _isLoading = false;
  String _lastQuery = '';
  Timer? _debounceTimer;
  final TextEditingController _textEditingController = TextEditingController();

  @override
  void dispose() {
    _focusNode.dispose();
    _textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ScreenUtils.calculateHeightPercentage(context, 380),
      width: widget.width,
      //padding: EdgeInsets.symmetric(horizontal: 5),
      child: GooglePlaceAutoCompleteTextField(
        textEditingController: _textEditingController,
        googleAPIKey: AppConstants().googleMapApk,
        inputDecoration: InputDecoration(
          hintText: 'Search by City or location',
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          suffixIcon: Container(
            padding: EdgeInsets.all(8),
            child: SvgPicture.asset(
              'assets/dropdown.svg',
              fit: BoxFit.contain,
              //color: Colors.white,
            ),
          ),
        ),
        boxDecoration: BoxDecoration(
          border: Border.all(color: Color(0XFFC7D5FF)),
          borderRadius: BorderRadius.circular(4),
        ),
        debounceTime: 1000,
        countries: ["in"],

        isLatLngRequired: true,
        focusNode: _focusNode,

        getPlaceDetailWithLatLng: (Prediction prediction) async {
          widget.onLocationLatLng!(double.parse(prediction.lat!),
                  double.parse(prediction.lng!)) ??
              null;
        },
        itemClick: (Prediction prediction) async {
          widget.controller.text = prediction.description ?? "";
          widget.controller.selection = TextSelection.fromPosition(
              TextPosition(offset: prediction.description?.length ?? 0));
          if (prediction.lat != null && prediction.lng != null) {
            widget.onLocationLatLng!(double.parse(prediction.lat!),
                    double.parse(prediction.lng!)) ??
                null;
          }
          _focusNode.unfocus();
        },
        // seperatedBuilder: Divider(),
        showError: true,
        containerHorizontalPadding: 10,
        itemBuilder: (context, index, Prediction prediction) {
          return Container(
            padding: EdgeInsets.only(left: 10, top: 5, bottom: 5),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(prediction.description ?? "",
                    style: GoogleFonts.nunito(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                // Text(city!, style:GoogleFonts.nunito(color: Colors.grey,fontSize: 14,fontWeight: FontWeight.w400)),
              ],
            ),
          );
        },
        isCrossBtnShown: true,
      ),
    );
  }
}
