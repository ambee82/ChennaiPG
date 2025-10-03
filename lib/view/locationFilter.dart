import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:who_we/utils/app_constance.dart';
import 'package:who_we/utils/appbarUtils.dart';

class LocationFilter extends StatefulWidget {
  final Function(double, double)? onLocationLatLng;
  const LocationFilter({super.key, this.onLocationLatLng});

  @override
  State<LocationFilter> createState() => _LocationFilterState();
}

class _LocationFilterState extends State<LocationFilter> {
  FocusNode _focusNode = FocusNode();
  TextEditingController _controller = TextEditingController();
  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: const CustomAppBarHeader(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          children: [
            const SizedBox(
              height: 10,
            ),
            GooglePlaceAutoCompleteTextField(
              textEditingController: _controller,

              googleAPIKey: AppConstants().googleMapApk,

              inputDecoration: InputDecoration(
                hintText: "Search by City or location",
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                suffixIcon: Container(
                  decoration: BoxDecoration(
                    // color: Colors.transparent, // Replace with your color
                    borderRadius: BorderRadius.circular(4),
                    // boxShadow: [
                    //   BoxShadow(
                    //     color: Colors.grey.withOpacity(0.5),
                    //     spreadRadius: 1,
                    //     blurRadius: 1,
                    //     offset: Offset(0, 1),
                    //   ),
                    // ],
                  ),
                  child: Icon(Icons.search, color: Colors.grey[600]),
                  // margin: EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                  // padding: EdgeInsets.all(3),
                  // child: Transform.scale(
                  //   scale: 0.5,
                  //   child: SvgPicture.asset(
                  //     'assets/sidemenu/Search icon.svg',
                  //     // height: 24,
                  //     // width: 24,
                  //     color: Colors.grey[600],
                  //   ),
                  // ),
                ),
              ),

              debounceTime: 400,
              countries: const ["in"],
              isLatLngRequired: true,
              focusNode: _focusNode,

              getPlaceDetailWithLatLng: (Prediction prediction) async {
                widget.onLocationLatLng!(double.parse(prediction.lat!),
                        double.parse(prediction.lng!)) ??
                    null;
              },

              itemClick: (Prediction prediction) async {
                _controller.text = prediction.description ?? "";
                _controller.selection = TextSelection.fromPosition(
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
                // String? area =
                //     prediction.terms!.length > 0 ? prediction.terms![0].value : "";
                // String? city =
                //     prediction.terms!.length > 1 ? prediction.terms![1].value : "";

                return Container(
                  padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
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
          ],
        ),
      ),
    );
  }
}
