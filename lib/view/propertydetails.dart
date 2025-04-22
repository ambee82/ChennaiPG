import 'dart:async';
import 'dart:convert';
import 'package:ai_barcode_scanner/ai_barcode_scanner.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:galleryimage/galleryimage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/addEnrollResponseModal.dart';
import 'package:who_we/modal/nearByfacilityModal.dart';
import 'package:who_we/modal/propertyDetailModal.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/enrollmentForm.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:who_we/view/bottom_modals/verifyBottommodel.dart';
import 'package:who_we/view/new_enrollment_preview.dart';
import 'package:who_we/view/profile.dart';
import 'package:who_we/view/property_listing.dart';
import 'package:who_we/view/verification/verifyPersonalModal.dart';
import 'package:who_we/widgets/customLoader.dart';
import '../widgets/360degreeImageCapture.dart';
import 'package:share_plus/share_plus.dart';

class PropertyDetails extends StatefulWidget {
  final int propertyId;
  final int userType;
  final int? verificationId;
  final bool? next;
  PropertyDetails(
      {super.key,
      required this.propertyId,
      required this.userType,
      this.verificationId,
      this.next});

  @override
  State<PropertyDetails> createState() => _PropertyDetailsState();
}

class _PropertyDetailsState extends State<PropertyDetails>
    with SingleTickerProviderStateMixin {
  void fetchPostFav(int propertyId) async {
    await WebService.postFavourite(propertyId);
  }

  bool _isChecked = false;

  bool? _isLoading;
  static PropertyDetail? propertyDetail;
  List<OverviewItem>? overviewItems = [];
  List<Amenity> amenities = [];

  Widget? loadingWidget;

  int _currentPage = 0;

  final PageController _pageController = PageController();
  late TextEditingController _startDate;
  late TextEditingController _endDate;
  late TextEditingController _planType;
  late TextEditingController _selectedRoommCategoryType;
  List<String> _roomcategory = [];
  List<String> urlList = [];
  List<String> panorama_urlList = [];
  List<String> phisically_challenged__urlList = [];
  bool _isMapInteracting = false;

  final _dateFormatter = MaskTextInputFormatter(
    mask: '## | ## | ####',
    type: MaskAutoCompletionType.eager,
    filter: {"#": RegExp(r'[0-9]')},
  );

  Marker? marker;
  GoogleMapController? mapController;
  CameraPosition? _initialPosition;

  late int currentUserId;

  Map<String, List<PlaceInfo>> _placesCache = {};

  static String? birthDateValidator(String? value) {
    print("value getting====>${value}");
    if (value == null || value.isEmpty) {
      return 'Date is required';
    }

    final DateTime now = DateTime.now();
    final DateFormat formatter = DateFormat('yyyy');
    final String formatted = formatter.format(now);
    String str1 = value;
    List<String> str2 = str1.split('|');
    if (str2.length != 3) {
      return 'Invalid Date format';
    }
    String month = str2[1].trim();
    String day = str2[0].trim();
    String year = str2[2].trim();
    if (int.tryParse(month) == null ||
        int.tryParse(day) == null ||
        int.tryParse(year) == null) {
      return 'Invalid Date format';
    }
    print("year===>${int.parse(year)} > ${int.parse(formatted)})");

    if (int.parse(month) > 12) {
      return 'Month is invalid';
    } else if (int.parse(day) > 31) {
      return 'Day is invalid';
    } else if ((int.parse(formatted) > int.parse(year))) {
      return 'Year is invalid';
    }
    return null;
  }

  bool? isFav = false;
  void addToFavorite() {
    setState(() {
      isFav = !isFav!;
      print(isFav);
    });
  }

  List<PlaceInfo> nearbyPlaces = [];

  @override
  void initState() {
    // TODO: implement initState

    super.initState();
    _startDate = TextEditingController();
    _endDate = TextEditingController();
    _planType = TextEditingController();
    _selectedRoommCategoryType = TextEditingController();
    getCurrentUserId();
    getPropertyDetail();
  }

  getCurrentUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? user_details = await prefs.getString('user_details');

    if (user_details != null) {
      // print("wwwwwwwwwwwwwwwwwwwwwwwww ${user_details}");
      Map<String, dynamic> jsonMap = jsonDecode(user_details);
      // setState(() {
      currentUserId = jsonMap['userdetails']['id'];
      //print("qqqqqqqqqqqqqqqqqqqqq currentUserId  ${currentUserId}");
      // });
    }
  }

  Future<void> _fetchNearbyPlaces(double lat, double long) async {
  final key = "${lat.toStringAsFixed(6)},${long.toStringAsFixed(6)}";

  if (_placesCache.containsKey(key)) {
    print("Using cached nearby places for: $key");
    setState(() {
      nearbyPlaces = _placesCache[key]!;
    });
    return;
  }
  Logger().e("Fetching new nearby places for: $key");
  try {
    List<PlaceInfo> places = await WebService.fetchNearbyPlaces(lat, long);
    setState(() {
      print("Fetched new nearby places for $key, first: ${places.first.name}");
      nearbyPlaces = places;
    });

    // Save to cache
    _placesCache[key] = places;
  } catch (e) {
    print('Error fetching nearby places: $e');
  }
}

  void _onMapCreated(GoogleMapController controller) {
    setState(() {
      mapController = controller;
      if (_initialPosition != null) {
        mapController!.animateCamera(
          CameraUpdate.newCameraPosition(_initialPosition!),
        );
      }
    });
  }

  Future<void> getPropertyDetail() async {
    setState(() {
      _isLoading = true;
    });
    await WebService.propertyDetail(widget.propertyId).then((value) {
      print("getting values==>getting values");
      setState(() {
        propertyDetail = value;
        overviewItems = value.overview;
        amenities = value.amenities;
        urlList = value.media.map((media) => media.filePath).toList();

        panorama_urlList =
            value.image360.map((image360) => image360.filePath360).toList();

        phisically_challenged__urlList =
            value.physically_challenged_images.map((img) => img.image).toList();
        print("getting property favourite==>${value.foodCategory}");

        isFav = value.isFavorite == 1 ? true : false;

        //print("eeeeeeeeeeeee ${phisically_challenged__urlList[0]}");

        _fetchNearbyPlaces(
          double.parse(
              "${propertyDetail!.location.latitude.isNotEmpty ? propertyDetail!.location.latitude : 13.0466764}"),
          double.parse(
              "${propertyDetail!.location.longitude.isNotEmpty ? propertyDetail!.location.longitude : 80.2134936}"),
        );
        print(
            'propdetailsvalues===>${propertyDetail!.location.latitude.isEmpty}');
        _isLoading = false;
        _initialPosition = CameraPosition(
          target: LatLng(
            double.parse(
                "${propertyDetail!.location.latitude.isNotEmpty ? propertyDetail!.location.latitude : 13.0466764}"),
            double.parse(
                "${propertyDetail!.location.longitude.isNotEmpty ? propertyDetail!.location.longitude : 80.2134936}"),
          ),
          zoom: 14.0,
        );
        marker = Marker(
          markerId: MarkerId('current-location'),
          position: LatLng(
            double.parse(
                "${propertyDetail!.location.latitude.isNotEmpty ? propertyDetail!.location.latitude : 13.0466764}"),
            double.parse(
                "${propertyDetail!.location.longitude.isNotEmpty ? propertyDetail!.location.longitude : 80.2134936}"),
          ),
          draggable: true,
        );
        if (mapController != null && _initialPosition != null) {
          mapController!.animateCamera(
            CameraUpdate.newCameraPosition(_initialPosition!),
          );
        }
      });
    });
  }

  static String convertDateString(String inputDate) {
    DateFormat inputFormat = DateFormat('dd | MM | yyyy');
    DateFormat outputFormat = DateFormat('yyyy-MM-dd');

    DateTime dateTime = inputFormat.parse(inputDate);

    String outputDate = outputFormat.format(dateTime);

    return outputDate;
  }

  static Future<void> postEnrollment(
      BuildContext context,
      String startDate,
      endDate,
      int verificationId,
      bool isQR,
      String acceptanceCode,
      String propertryCategory,
      String selectedRoomCategory) async {
    print("valuesssgetting===>${propertryCategory}");
    SharedPreferences prefs = await SharedPreferences.getInstance();

    try {
      final value = await WebService.addEnrollment(
          context,
          convertDateString(startDate),
          convertDateString(endDate),
          verificationId,
          acceptanceCode,
          isQR,
          propertryCategory,
          "",
          selectedRoomCategory);
      if (value is TenantEnrollResponse) {
        await prefs
            .setStringList("EnrollmentStartandEnddate", [startDate, endDate]);
        showModalBottomSheet(
          isDismissible: false,
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) {
            return NewEnrollmentPreview(
              qrFlow: isQR,
              previewDetails: value,
              userType: 1,
              isHome: propertyDetail!.category == "Home" ? true : false,
              tenantProfile: "",
              category: propertryCategory,
              selectedRoomCatyegory: selectedRoomCategory,
            );
          },
        );
      } else if (value == 202) {
        showModalBottomSheet(
          isDismissible: false,
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) {
            return Container(
              padding: EdgeInsets.symmetric(
                vertical: 20,
                horizontal: 20,
              ),
              width: double.infinity,
              height: 240,
              decoration: BoxDecoration(
                color: Colors.white,
              ),
              child: Column(
                children: [
                  Text(
                    "This address is already associated with an existing 'home' property. Please provide a new address for this enrollment.",
                   style: AppTextStyles.heading14BlackMedium,
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Container(
                    height: 112,
                    child: Column(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              //Navigator.pop(context);
                              print("getting1234567890");
                              bool? isAddressUpdated = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      Profile(role: "Tenant", tabValue: 2),
                                ),
                              );
                              if (isAddressUpdated!) {
                                postEnrollment(
                                    context,
                                    startDate,
                                    endDate,
                                    verificationId,
                                    isQR,
                                    acceptanceCode,
                                    propertryCategory,
                                    selectedRoomCategory);
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  borderRadius: BorderRadius.circular(12)),
                              child: Center(
                                child: Text(
                                  'Proceed to change',
                                  style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 20.px,
                                      color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 12,
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                  color: AppColors.primary_color,
                                  borderRadius: BorderRadius.circular(12)),
                              child: Center(
                                child: Text(
                                  'Cancel',
                                style: AppTextStyles.buttonText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      } else {
        print("unexpectedError");
      }
    } catch (e) {
      print(e);
    }
  }

  // static Future<void> postEnrollment(BuildContext context, String startDate,
  //     endDate, int verificationId, bool isQR, String acceptanceCode,String propertryCategory) async {
  //   print("valuesssgetting===>${propertryCategory}");
  //   SharedPreferences prefs = await SharedPreferences.getInstance();

  //   await WebService.addEnrollment(context, convertDateString(startDate),
  //           convertDateString(endDate), verificationId, acceptanceCode, isQR,propertryCategory)
  //       .then((value) async {
  //     try {
  //       if (value.statuscode == 200) {
  //         await prefs
  //             .setStringList("EnrollmentStartandEnddate", [startDate, endDate]);

  //         // Navigator.pop(context);
  //         showModalBottomSheet(
  //           isDismissible: false,
  //           context: context,
  //           isScrollControlled: true,
  //           backgroundColor: Colors.transparent,
  //           builder: (context) {
  //             return NewEnrollmentPreview(
  //               qrFlow: false,
  //               previewDetails: value,
  //               userType: 1,
  //               isHome: propertyDetail!.category == "Home" ? true : false,
  //               tenantProfile: "",
  //             );
  //           },
  //         );
  //       }
  //       else if(value == 202){
  //         bool? isAddressUpdated = await Navigator.push(context, MaterialPageRoute(builder: (context)=>Profile(role: "Tenant" ,tabValue: 2,)));
  //         if(isAddressUpdated!){
  //           postEnrollment(context, startDate, endDate, verificationId, isQR, acceptanceCode, propertryCategory);
  //         }
  //       }
  //        else {
  //         print("unexpectedError");
  //       }
  //     } catch (e) {
  //       print(e);
  //     }
  //   });
  // }

  void _showQrCodeBottomSheet(
      BuildContext context, String qrCodeUrl, String propertyName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      builder: (context) {
        return SizedBox(
          width: MediaQuery.of(context).size.width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 16),
              Text(
                "${propertyName}",
               style: AppTextStyles.submissionMessage,
              ),
              CachedNetworkImage(
                imageUrl: qrCodeUrl,
                placeholder: (context, url) => CircularProgressIndicator(),
                errorWidget: (context, url, error) => Icon(Icons.error),
                width: 200,
                height: 200,
              ),
              SizedBox(height: 16),
              Text(
                "Scan QR to enroll",
                style: AppTextStyles.iconTextStyle,
              ),
              SizedBox(
                height: 10,
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Share.share(qrCodeUrl, subject: 'QR Code');
                },
                icon: Icon(Icons.share),
                label: Text('Share'),
              ),
              SizedBox(height: 16),
              SizedBox(height: 16),
              SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _startDate.dispose();
    _endDate.dispose();
    _planType.dispose();

    super.dispose();
  }

  void _handleCheckboxChanged(bool value) {
    setState(() {
      _isChecked = value;
    });
  }

  String trimSqFt(String input) {
    RegExp regExp = RegExp(r'\b(\d+\s*sq\.ft)\b');
    Match? match = regExp.firstMatch(input);
    if (match != null) {
      return match.group(1) ?? input;
    }
    return input;
  }

  void _verifyBottomModal(
    BuildContext context,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(0.0),
        ),
      ),
      builder: (BuildContext context) {
        return Container(
          width: MediaQuery.of(context).size.width,
          color: Colors.white,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 5.59,
                  ),
                  Container(
                    width: 54,
                    height: 10,
                    decoration: BoxDecoration(
                        color: AppColors.textfield_color,
                        border: Border(),
                        borderRadius: BorderRadius.circular(25)),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Image.asset(
                    'assets/sampleUse/undraw_Notify_re_65on.png',
                    height: 150,
                    width: 150,
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                      'Do not continue with enrollment without verifying the property.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.stepTitle,),
                  SizedBox(
                    height: 10,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Scammers will ask for:",
                            textAlign: TextAlign.left,
                           style: AppTextStyles.heading16,),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Row(
                            children: [
                              Icon(
                                Icons.remove_circle_outline_outlined,
                                size: 15,
                              ),
                              SizedBox(
                                width: 5,
                              ),
                              Text("Enrollment charges",
                                  textAlign: TextAlign.left,
                                 style: AppTextStyles.wowId(),),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Row(
                            children: [
                              Icon(
                                Icons.remove_circle_outline_outlined,
                                size: 15,
                              ),
                              SizedBox(
                                width: 5,
                              ),
                              Text("Property visit charges",
                                  textAlign: TextAlign.left,
                                 style: AppTextStyles.heading16,),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Row(
                            children: [
                              Icon(
                                Icons.remove_circle_outline_outlined,
                                size: 15,
                              ),
                              SizedBox(
                                width: 5,
                              ),
                              Text("Refundable enrollment charges",
                                  textAlign: TextAlign.left,
                                style: AppTextStyles.heading16,),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  //               Text('''Scammers will ask for:
                  // Enrollment charges
                  // Property visit charges
                  // Refundable enrollment charges''',
                  //                   textAlign: TextAlign.center,
                  //                   style: GoogleFonts.nunito(
                  //                       fontWeight: FontWeight.w400,
                  //                       fontSize: 16.px,
                  //                       color: Colors.black)),
                  SizedBox(
                    height: 15,
                  ),
                  CustomButtons(
                      title: "OK",
                      buttonTypeOutline: false,
                      borderPriColor: false,
                      onPress: () {
                        Navigator.pop(context);
                        showModalBottomSheet(
                            isDismissible: true,
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (BuildContext context) {
                              return EnrollmentForm(
                                startDateController: _startDate,
                                endDateController: _endDate,
                                planTypeController: _planType,
                                dateFormatter: _dateFormatter,
                                dateValidator: birthDateValidator,
                                onCheckboxChanged: _handleCheckboxChanged,
                                onSubmit: () {
                                  if (_startDate.text == "") {
                                    SnackBarUtils.showErrorSnackBar(context,
                                        "Please select the start date");
                                  } else if (_endDate.text == "") {
                                    SnackBarUtils.showErrorSnackBar(
                                        context, "Please select the end date");
                                  } else if (propertyDetail!.category == "PG" &&
                                      _selectedRoommCategoryType.text.isEmpty) {
                                    SnackBarUtils.showErrorSnackBar(
                                        context, "Please select the Room type");
                                  } else {
                                    // print(
                                    //     "gettingg values===>${_startDate!.text}");

                                    //       print(
                                    //     "widget.verificationId! ===>${propertyDetail!.propertyVerifications.first.id}");
                                    // print(
                                    //     "gettingg values===>${_endDate!.text}");

                                    if (propertyDetail!
                                        .propertyVerifications.isNotEmpty)
                                      postEnrollment(
                                          context,
                                          _startDate.text,
                                          _endDate.text,
                                          propertyDetail!
                                              .propertyVerifications.first.id!,
                                          false,
                                          "",
                                          propertyDetail!.category,
                                          _selectedRoommCategoryType.text);
                                  }
                                },
                                isChecked: _isChecked,
                                verificationId: widget.verificationId,
                                profileImage: '',
                                profileName: '',
                                wowId: '',
                                ratings: 0.0,
                                userRated: '',
                                roomCategory: propertyDetail!
                                        .propertyVerifications.isNotEmpty
                                    ? propertyDetail!.propertyVerifications
                                        .first.roomcategory!
                                    : [],
                                selectedRoomCategory:
                                    _selectedRoommCategoryType,
                                propertyCategory: propertyDetail!.category,
                                resubmitCount: 0,
                              );
                            });
                      },
                      buttonfullwidth: false),
                  SizedBox(
                    height: 30,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _verificationBottomModal(
      BuildContext contexts, int propertyId, String propertyCategory) {
    showModalBottomSheet(
      context: contexts,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(0.0),
        ),
      ),
      builder: (BuildContext context) {
        return VerifyBottom(
          propertyId: propertyId,
          propertyCatyegory: propertyCategory,
          resubmitText: false,
          onNext: () {
            Navigator.pop(context);
            // ignore: invalid_use_of_protected_member
            // print("context======${context.widget.debugDescribeChildren()}");
            showModalBottomSheet(
              backgroundColor: Colors.transparent,
              context: contexts,
              isScrollControlled: true,
              isDismissible: false,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(0.0)),
              ),
              builder: (BuildContext context) {
                return VerifyPersonalModal(
                  isResubmit: false,
                  propertyId: propertyId,
                  propertyCatyegory: propertyCategory,
                  propertyRoomcategory: propertyDetail!.roomCategory!,
                  resubmitCount: 0,
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> onscan(String value, BuildContext scanContext) async {
    // print("values getting from scanner====>${value}");

    // // Extract values using regular expressions
    // final uri = Uri.parse(value);
    // final segments = uri.pathSegments;

    // // Correctly extract the required values based on segment indices
    // final verificationId = segments[3].split('-')[1];
    // final acceptanceCode = segments[4].split('-')[1];
    // final userId = segments[5].split('-')[1];

    // print("verificationId===>${verificationId}");
    // print("acceptanceCode===>${acceptanceCode}");
    // print("userId===>${userId}");
    // Navigator.pop(scanContext);
    //  showModalBottomSheet(
    //     isDismissible: true,
    //     context: context,
    //     isScrollControlled: true,
    //     backgroundColor: Colors.transparent,
    //     builder: (BuildContext context) {
    //       return EnrollmentForm(
    //         startDateController: _startDate,
    //         endDateController: _endDate,
    //         planTypeController: _planType,
    //         dateFormatter: _dateFormatter,
    //         dateValidator: birthDateValidator,
    //         onCheckboxChanged: _handleCheckboxChanged,
    //         onSubmit: () {
    //           if (_startDate!.text == "") {
    //             SnackBarUtils.showErrorSnackBar(
    //                 context, "Please select the start date");
    //           } else if (_endDate.text == "") {
    //             SnackBarUtils.showErrorSnackBar(
    //                 context, "Please select the end date");
    //           } else {
    //             print("getting values===>${_startDate!.text}");
    //             print("getting values===>${_endDate!.text}");
    //             postEnrollment(context, _startDate!.text, _endDate.text,
    //                 int.parse("${verificationId}"));
    //           }
    //         },
    //         isChecked: _isChecked,
    //         verificationId: widget.verificationId,
    //         profileImage: '',
    //         profileName: '',
    //         wowId: '',
    //         ratings: 0.0,
    //         userRated: '',
    //       );
    //     });

    print("Values getting from scanner: $value");

    // Ensure URL parsing works correctly
    try {
      final uri = Uri.parse(value);
      final segments = uri.pathSegments;

      if (segments.length >= 6) {
        final verificationId = segments[3].split('-')[1];
        final acceptanceCode = segments[4].split('-')[1];
        final userId = segments[5].split('-')[1];

        print("verificationId===>: $verificationId");
        print("acceptanceCode====>: $acceptanceCode");
        print("userId>>>>>: $userId");
        SharedPreferences prefs = await SharedPreferences.getInstance();

        await prefs.remove("acceptance_code");
        await prefs.setString('acceptance_code', acceptanceCode);

        // Close the scanner screen
        Navigator.pop(context);

        // Show the bottom modal sheet with the enrollment form
        await showModalBottomSheet(
            isDismissible: true,
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (BuildContext context) {
              return EnrollmentForm(
                startDateController: _startDate,
                endDateController: _endDate,
                planTypeController: _planType,
                dateFormatter: _dateFormatter,
                dateValidator: birthDateValidator,
                onCheckboxChanged: _handleCheckboxChanged,
                onSubmit: () {
                  if (_startDate.text == "") {
                    SnackBarUtils.showErrorSnackBar(
                        context, "Please select the start date");
                  } else if (_endDate.text == "") {
                    SnackBarUtils.showErrorSnackBar(
                        context, "Please select the end date");
                  } else if (propertyDetail!.category == "PG" &&
                      _selectedRoommCategoryType.text.isEmpty) {
                    SnackBarUtils.showErrorSnackBar(
                        context, "Please select the Room type");
                  } else {
                    print("getting values===>${_startDate.text}");
                    print("getting values===>${_endDate.text}");
                    postEnrollment(
                        context,
                        _startDate.text,
                        _endDate.text,
                        int.parse("${verificationId}"),
                        true,
                        acceptanceCode,
                        propertyDetail!.category,
                        _selectedRoommCategoryType.text);
                  }
                },
                isChecked: _isChecked,
                verificationId: widget.verificationId,
                profileImage: '',
                profileName: '',
                wowId: '',
                ratings: 0.0,
                userRated: '',
                roomCategory: propertyDetail!.roomCategory!,
                selectedRoomCategory: _selectedRoommCategoryType,
                propertyCategory: propertyDetail!.category,
                resubmitCount: 0,
              );
            });
      } else {
        print("Error: Unexpected URI structure.");
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Unexpected URI structure.')));
      }
    } catch (e) {
      print("Error parsing URI: $e");
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error parsing the QR code.')));
    }
  }

  Widget? buildBottomNavigationBar() {
    if (_isLoading!) {
      return SizedBox.shrink();
    }

    if (widget.userType == 1 && propertyDetail!.propertyVerifications.isEmpty) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          fixedSize: const Size(350, 70),
          shape: const BeveledRectangleBorder(),
          backgroundColor: const Color(0xff0024A5),
        ),
        onPressed: () {
          if (propertyDetail!.verificationLimit!.limitReached! == false) {
            _verificationBottomModal(
              context,
              propertyDetail!.id,
              propertyDetail!.category,
            );
          } else {
            SnackBarUtils.showErrorSnackBar(
                context, propertyDetail!.verificationLimit!.reason!);
          }
        },
        child: Text(
          'View contact',
          style: GoogleFonts.nunito(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      );
    }

    if (widget.userType == 1 &&
        propertyDetail!.propertyVerifications.isNotEmpty &&
        propertyDetail!.propertyVerifications.first.status == 1 &&
        propertyDetail!.status != 6 &&
        !checkEnrolled(
          propertyDetail!.enrollmentList,
          propertyDetail!.propertyVerifications.first.id,
        )) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          fixedSize: const Size(350, 70),
          shape: const BeveledRectangleBorder(),
          backgroundColor: const Color(0xff0024A5),
        ),
        onPressed: () {
          _verifyBottomModal(context);
        },
        child: Text(
          widget.next != null && widget.next! ? 'Next' : 'Enroll now',
          style: GoogleFonts.nunito(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      );
    }

    return null;
  }

  String getFormattedCategory(String category, String propertyName) {
    // Map the category from the API to the required format
    String formattedCategory = category;

    if (category == 'Double') {
      formattedCategory = 'Double sharing';
    } else if (category == 'Triple') {
      formattedCategory = 'Triple sharing';
    }

    // Return the formatted text with the property name
    return "$formattedCategory in $propertyName";
  }

  double _mapHeight = 250.0;

  @override
  Widget build(BuildContext context) {
    // if (loadingWidget == null) {
    //   WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
    //     setState(() {
    //       loadingWidget =
    //           _body().redacted(context: context, redact: true);
    //     });
    //   });
    // }
    List<Map<String, String>> infoList = [];

    if (propertyDetail != null) if (propertyDetail!.propertyType != null &&
        propertyDetail!.size != null &&
        propertyDetail!.expectedDeposit != null &&
        propertyDetail!.expectedRent != null &&
        propertyDetail!.maintenance != null) {
      infoList = [
        {'name': 'Property type', 'value': propertyDetail!.propertyType!.type},
        {'name': 'Carpet area', 'value': propertyDetail!.size!},
        {'name': 'Expected rent', 'value': propertyDetail!.expectedRent!},
        {'name': 'Expected deposit', 'value': propertyDetail!.expectedDeposit!},
        {'name': 'Maintenance', 'value': propertyDetail!.maintenance!},
      ];
    }

    String _scanResult = 'No scan result';
    print("getting values from UI binding");

    return SafeArea(
      child: Scaffold(
        appBar: !_isLoading!
            ? CustomAppBarHeader(
                showScanner: (widget.userType == 1 &&
                        propertyDetail!.propertyVerifications.isNotEmpty &&
                        propertyDetail!.propertyVerifications.first.status ==
                            1 &&
                        propertyDetail!.status != 6 &&
                        !checkEnrolled(
                          propertyDetail!.enrollmentList,
                          propertyDetail!.propertyVerifications.first.id,
                        ))
                    ? true
                    : false,
                // isBottomMenu: false,
                showQR: false,
                // onTapQR: () {
                //   _showQrCodeBottomSheet(
                //       context,
                //       propertyDetail!.qrImageList.isNotEmpty
                //           ? "${propertyDetail!.qrImageList.first.qrImage}"
                //           : "",
                //       propertyDetail!.propertyName);
                // },
                usertype: widget.userType,
                onTapScanner: () async {
                  // Navigator.push(context, MaterialPageRoute(builder: (context)=>QRViewExample()));
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AiBarcodeScanner(
                        // appBar: CustomAppBarHeader(),
                        // bottomBar: Container(
                        //   width: MediaQuery.of(context).size.width,
                        //   height: MediaQuery.of(context).size.height * 0.13,
                        //   color: Colors.white,
                        //   child: Column(
                        //     mainAxisAlignment: MainAxisAlignment.start,
                        //     children: [
                        //       Padding(
                        //         padding: const EdgeInsets.only(top: 10),
                        //         child: Text(
                        //           "${propertyDetail!.propertyName}\n\nScan the QR code to enroll the property\n",
                        //           textAlign: TextAlign.center,
                        //           style: GoogleFonts.nunito(
                        //               fontSize: 16,
                        //               fontWeight: FontWeight.w600),
                        //         ),
                        //       )
                        //     ],
                        //   ),
                        // ),

                        // bottomBarText:
                        //     "${propertyDetail!.propertyName}\n\nScan the QR code to enroll the property\n",
                        // bottomBarTextStyle: GoogleFonts.nunito(
                        //     fontSize: 16, fontWeight: FontWeight.w600),
                        onDispose: () {
                          debugPrint("Barcode scanner disposed!");
                        },
                        controller: MobileScannerController(
                            detectionSpeed: DetectionSpeed.noDuplicates,
                            facing: CameraFacing.back),
                        onDetect: (p0) {
                          print("1234567890===>${p0.barcodes.first.rawValue}");
                          onscan(p0.barcodes.first.rawValue!, context);
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => PropertyListing(
                                      userType: 1,
                                      currentlocation: "chennai")));
                        },
                        // onScannerStarted: (p0) {
                        //   p0!.numberOfCameras = 1;
                        // },
                        // validator: (p0) =>
                        //     p0.barcodes.first.rawValue?.startsWith('https://') ??
                        //     false

                        //     ,

                        // onScan: (value) => onscan(value, context),
                      ),
                    ),
                  );
                },
              )
            : null,
        backgroundColor: Colors.white,
        bottomNavigationBar: buildBottomNavigationBar(),
        // bottomNavigationBar: _isLoading == true
        //     ? SizedBox()
        //     : widget.userType == 1 &&
        //             propertyDetail!.propertyVerifications.isEmpty
        //         ? ElevatedButton(
        //             style: ElevatedButton.styleFrom(
        //                 fixedSize: const Size(350, 70),
        //                 shape: const BeveledRectangleBorder(),
        //                 backgroundColor: const Color(0xff0024A5)),
        //             onPressed: () {
        //               print("entered");
        //               _verificationBottomModal(context, propertyDetail!.id,
        //                   propertyDetail!.category!);
        //               // _verifyBottomModal(context);
        //             },
        //             child: Text(
        //               'Show contacts',
        //               style: GoogleFonts.nunito(
        //                   color: Colors.white,
        //                   fontWeight: FontWeight.w600,
        //                   fontSize: 18),
        //             ),
        //           )
        //         : widget.userType == 1 &&
        //                 propertyDetail!.propertyVerifications.isNotEmpty &&
        //                 propertyDetail!.propertyVerifications.first.status ==
        //                     1 &&
        //                 propertyDetail!.status != 6 &&
        //                 !checkEnrolled(
        //                   propertyDetail!.enrollmentList,
        //                   propertyDetail!.propertyVerifications.first.id,
        //                 )
        //             ? ElevatedButton(
        //                 style: ElevatedButton.styleFrom(
        //                   fixedSize: const Size(350, 70),
        //                   shape: const BeveledRectangleBorder(),
        //                   backgroundColor: const Color(0xff0024A5),
        //                 ),
        //                 onPressed: () {
        //                   _verifyBottomModal(context);
        //                 },
        //                 child: Text(
        //                   widget.next != null && widget.next!
        //                       ? 'Next'
        //                       : 'Enroll now',
        //                   style: GoogleFonts.nunito(
        //                     color: Colors.white,
        //                     fontWeight: FontWeight.w600,
        //                     fontSize: 18,
        //                   ),
        //                 ),
        //               )
        //             : null,

        body: _isLoading!
            ? Center(
                child: CustomLoader(),
              )
            : GestureDetector(
                onVerticalDragUpdate: (details) {
                  // Detect dragging on the map

                  if (details.localPosition.dy <= _mapHeight) {
                    setState(() {
                      _isMapInteracting = true;
                    });
                  }
                },
                onVerticalDragEnd: (details) {
                  // Reset the interaction flag when the drag ends
                  setState(() {
                    _isMapInteracting = false;
                  });
                },
                child: Container(
                  child: ListView(
                    physics: _isMapInteracting
                        ? NeverScrollableScrollPhysics()
                        : AlwaysScrollableScrollPhysics(),
                    children: [
                      // Stack(
                      //   children: [],
                      // ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal:
                                MediaQuery.of(context).size.width * 0.02),
                        child: Stack(
                          children: [
                            SizedBox(
                              height: 250,
                              child: PageView.builder(
                                controller: _pageController,
                                itemCount: propertyDetail!.media.length,
                                onPageChanged: (index) {
                                  setState(() {
                                    _currentPage = index;
                                  });
                                },
                                itemBuilder: (context, index) {
                                  //print("getting images===>${propertyDetail!.media[index].toString()}");
                                  return Card(
                                    color: Colors.white,
                                    surfaceTintColor: Colors.white,
                                    elevation: 10.0,
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(12.0)),
                                      child: CachedNetworkImage(
                                        imageUrl: propertyDetail!
                                            .media[index].filePath,
                                        height: 250,
                                        width:
                                            MediaQuery.of(context).size.width,
                                        fit: BoxFit.fill,
                                        placeholder: (context, url) =>
                                            CircularProgressIndicator(),
                                        errorWidget: (context, url, error) =>
                                            Icon(Icons.error),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            if (_currentPage > 0)
                              Positioned(
                                left: 16.0,
                                bottom: 100,
                                child: IconButton(
                                  icon: Icon(
                                    Icons.arrow_back_ios,
                                    size: 40,
                                    color: AppColors.secondary_color,
                                  ),
                                  onPressed: () {
                                    _pageController.previousPage(
                                      duration: Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                    );
                                  },
                                ),
                              ),
                            if (_currentPage < propertyDetail!.media.length - 1)
                              Positioned(
                                right: 16.0,
                                bottom: 100,
                                child: IconButton(
                                  icon: Icon(
                                    Icons.arrow_forward_ios,
                                    size: 40,
                                    color: AppColors.secondary_color,
                                  ),
                                  onPressed: () {
                                    _pageController.nextPage(
                                      duration: Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                    );
                                  },
                                ),
                              ),
                            // Card(
                            //   color: Colors.white,
                            //   surfaceTintColor: Colors.white,
                            //   elevation: 10.0,
                            //   child: ClipRRect(
                            //     borderRadius:
                            //         const BorderRadius.all(Radius.circular(12.0)),
                            //     child: CachedNetworkImage(
                            //       imageUrl: propertyDetail!.media.first.filePath,
                            //       height: 250,
                            //       width: MediaQuery.sizeOf(context).width,
                            //       fit: BoxFit.fill,
                            //       placeholder: (context, url) =>
                            //           CircularProgressIndicator(),
                            //       errorWidget: (context, url, error) =>
                            //           Icon(Icons.error),
                            //     ),
                            //   ),
                            // ),
                            Visibility(
                              visible: widget.userType == 1,
                              child: Positioned(
                                top: 20.0,
                                right: 20,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 5, vertical: 5),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: Colors.black.withOpacity(0.4)),
                                  child: !isFav!
                                      ? InkWell(
                                          onTap: () {
                                            setState(() {
                                              isFav = !isFav!;
                                            });

                                            fetchPostFav(propertyDetail!.id);
                                            print(
                                                'id=====>>>>${propertyDetail!.id}');
                                          },
                                          child: Icon(
                                            Icons.favorite_outline_rounded,
                                            size: 35,
                                            color: Colors.white,
                                          ),
                                        )
                                      : InkWell(
                                          onTap: () {
                                            setState(() {
                                              isFav = !isFav!;
                                            });

                                            fetchPostFav(propertyDetail!.id);
                                            print(
                                                'id=====>>>>${propertyDetail!.id}');
                                          },
                                          child: Icon(
                                            Icons.favorite,
                                            size: 35,
                                            color: AppColors.primary_color,
                                          ),
                                        ),
                                ),
                              ),
                            ),

                            Visibility(
                                visible: widget.userType != 1,
                                child: Positioned(
                                    top: 20.0,
                                    right: 20,
                                    child: InkWell(
                                      onTap: () {
                                        _showQrCodeBottomSheet(
                                            context,
                                            propertyDetail!
                                                    .qrImageList.isNotEmpty
                                                ? "${propertyDetail!.qrImageList.first.qrImage}"
                                                : "",
                                            propertyDetail!.propertyName);
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 5),
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            color:
                                                Colors.white.withOpacity(0.4)),
                                        child: Icon(
                                          Icons.qr_code,
                                          color: AppColors.secondary_color,
                                          size: 40,
                                        ),
                                      ),
                                    )))
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 5.0,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12.0, vertical: 5),
                        child: GalleryImage(
                          closeWhenSwipeDown: true,
                          closeWhenSwipeUp: true,
                          titleGallery: "",
                          imageUrls: urlList,
                          numOfShowImages:
                              urlList.length >= 4 ? 4 : urlList.length,
                          showListInGalley: true,
                          textStyleOfNumberWidget: GoogleFonts.nunito(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white),
                          showAppBar: true,
                          crossAxisCount: 4,
                        ),
                      ),
                      if (panorama_urlList.length > 0)
                        const SizedBox(
                          height: 5.0,
                        ),

                      if (panorama_urlList.length > 0)
                        Container(
                          height: 100,
                          // color: Colors.amber,
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 10),
                          child: SizedBox(
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: EdgeInsets.zero,
                              itemCount: panorama_urlList
                                  .length, // Number of items in your list
                              itemBuilder: (BuildContext context, int index) {
                                // itemBuilder builds each item in the list
                                return GestureDetector(
                                  onTap: () async {
                                    if (panorama_urlList[index]
                                            .toString()
                                            .trim() !=
                                        "")
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => Image360View(
                                            imageFile: panorama_urlList[index],
                                          ),
                                        ),
                                      );
                                  },
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: CachedNetworkImage(
                                          height: 90,
                                          width: 90,

                                          imageUrl: panorama_urlList[index],
                                          placeholder: (context, url) =>
                                              CircularProgressIndicator(), // Placeholder widget while loading
                                          errorWidget: (context, url, error) =>
                                              Icon(Icons
                                                  .error), // Error widget if unable to load
                                          fit: BoxFit.cover, // Image fit
                                        ),
                                      ),
                                      if (panorama_urlList[index].trim() != "")
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 2),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12),
                                            decoration: BoxDecoration(
                                              color:
                                                  Colors.white.withOpacity(0.5),
                                              borderRadius:
                                                  BorderRadius.circular(30),
                                            ),
                                            child: Container(
                                              height: 50,
                                              width: 60,
                                              child: Image.asset(
                                                'assets/icons/360_overlay_icon.png',
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              // padding: const EdgeInsets.all(8.0),
                              decoration: const BoxDecoration(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(6.0))),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${propertyDetail!.propertyName}',
                                    textAlign: TextAlign.left,
                                    style: AppTextStyles.heading18BlackBold,
                                  ),
                                  if (propertyDetail!.bedroom != null &&
                                      propertyDetail!.propertyType != null)
                                    Text(
                                      "${propertyDetail!.category == "Home" ? propertyDetail!.bedroom!.name + " " : ""}${propertyDetail!.propertyType!.type} ",
                                      style: AppTextStyles.rentLabel,
                                    ),
                                  if (propertyDetail!.community != null &&
                                      propertyDetail!.community
                                              .toString()
                                              .trim() !=
                                          "")
                                    Text(
                                      "${propertyDetail!.community} community ",
                                      style: AppTextStyles.rentLabel,
                                    ),

                                  // Text(
                                  //   '${propertyDetail!.category} for Rent',
                                  //   textAlign: TextAlign.left,
                                  //   style: GoogleFonts.nunito(
                                  //     fontSize: 18.0,
                                  //     fontWeight: FontWeight.w400,
                                  //   ),
                                  // ),
                                ],
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (propertyDetail!.size != null)
                                  Text(
                                    "${propertyDetail!.size}",
                                    style: AppTextStyles.heading14BlackMedium,
                                  ),
                                SizedBox(
                                  height: 5,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12.0, vertical: 1.0),
                                  decoration: const BoxDecoration(
                                    color: Color(0xff1CA141),
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(30.0),
                                    ),
                                  ),
                                  child: Center(
                                    child: Row(
                                      children: [
                                        Text(
                                          '${propertyDetail!.overallRating}',
                                          style: AppTextStyles.buttonText,
                                        ),
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Image.asset('assets/sampleUse/star.png')
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // SizedBox(height: 10,),
                      if (propertyDetail!.expectedRent != null &&
                          propertyDetail!.expectedDeposit != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12.0, vertical: 5),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Rent : ₹${propertyDetail!.expectedRent}/month ",
                                style: AppTextStyles.rentLabel,
                              ),
                              Text(
                                "Deposit : ₹${propertyDetail!.expectedDeposit}/-",
                                style: AppTextStyles.rentLabel,
                              ),
                            ],
                          ),
                        ),
                      if (propertyDetail!.maintenance != null &&
                          propertyDetail!.facing != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (propertyDetail!.maintenance!.isNotEmpty)
                                Text(
                                  "Maintenance : ₹${propertyDetail!.maintenance}/month",
                                  style: AppTextStyles.rentLabel,
                                ),
                              Text(
                                "Facing : ${propertyDetail!.facing}",
                                style: AppTextStyles.rentLabel,
                              ),
                            ],
                          ),
                        ),
                      if (propertyDetail!.category == "Home")
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12.0, vertical: 5),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Preferred Tenant: ${propertyDetail!.tenantType!.name}",
                                style: AppTextStyles.rentLabel,
                              ),
                            ],
                          ),
                        ),
                      if (propertyDetail!.category == "PG")
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12.0, vertical: 5),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "PG type : ${propertyDetail!.preferredGender}",
                                style: AppTextStyles.rentLabel,
                              ),
                            ],
                          ),
                        ),
                      if (propertyDetail!.category == "PG") Divider(),
                      if (propertyDetail!.category == "PG")
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          child: Container(
                            height: 255, // Adjust based on your design
                            // color: AppColors.secondary_color.withOpacity(0.3),
                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Available Room types',
                                    style: AppTextStyles.rentLabel,
                                  ),
                                ),
                                Expanded(
                                  child: ListView.builder(
                                    // shrinkWrap: true,
                                    scrollDirection: Axis.horizontal,
                                    itemCount:
                                        propertyDetail!.roomCategory!.length,
                                    itemBuilder: (context, index) {
                                      String category =
                                          propertyDetail!.roomCategory![index];
                                      String rent = propertyDetail!
                                          .pgRent![index]
                                          .split('-')[0];
                                      String deposit = propertyDetail!
                                          .pgDeposit![index]
                                          .split('-')[0];
                                      String lastNumberInRent = propertyDetail!
                                          .pgDeposit![index]
                                          .split('-')
                                          .last;
                                      bool isOthers = propertyDetail!
                                          .roomCategory![index]
                                          .contains('Others');
                                      String rentLabel;
                                      if (category == "Single") {
                                        rentLabel = "Rent";
                                      } else if (category == "Double" ||
                                          category == "Triple" ||
                                          category == "Others") {
                                        rentLabel = "Rent per bed";
                                      } else {
                                        rentLabel =
                                            "Rent"; // Default label in case of unexpected category
                                      }

                                      String getCategoryImage(String category) {
                                        switch (category) {
                                          case 'Single':
                                            return 'assets/pg/single.png'; // Example asset image for Single category
                                          case 'Double':
                                            return 'assets/pg/double.png'; // Example asset image for Double category
                                          case 'Triple':
                                            return 'assets/pg/triple.png'; // Example asset image for Triple category
                                          case 'Others':
                                            return 'assets/pg/others.png'; // Example asset image for Others category
                                          default:
                                            return 'assets/pg/single.png'; // Default image
                                        }
                                      }

                                      return Card(
                                        borderOnForeground: false,
                                        //  color: AppColors.secondary_color.withOpacity(0.5),
                                        //  surfaceTintColor: AppColors.secondary_color,
                                        color: Colors.white,
                                        elevation: 15,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(15),
                                        ),
                                        child: Container(
                                          width: 300,
                                          // padding: const EdgeInsets.all(12.0),
                                          decoration: BoxDecoration(
                                              color: Colors.white,
                                              // border: Border.all(
                                              //     color: Colors.black),
                                              borderRadius:
                                                  BorderRadius.circular(15)),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                height: 150,
                                                child: Stack(
                                                  children: [
                                                    ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                      child: Image.asset(
                                                        getCategoryImage(
                                                            category), // Use the category-based asset image
                                                        height: 200,
                                                        width: MediaQuery.of(
                                                                context)
                                                            .size
                                                            .width,
                                                        fit: BoxFit.fill,
                                                      ),
                                                    ),
                                                    Positioned(
                                                        top: 5,
                                                        left: 5,
                                                        child: Container(
                                                          height: 25,
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal: 5,
                                                                  vertical: 3),
                                                          decoration: BoxDecoration(
                                                              border: Border.all(
                                                                  color: Colors
                                                                      .white),
                                                              color: AppColors
                                                                  .secondary_color,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          12)),
                                                          child: Text(
                                                            "₹$rent /month",
                                                            style: AppTextStyles
                                                                .rentWhite,
                                                          ),
                                                        )),
                                                    Positioned(
                                                      right: 5,
                                                      top: 5,
                                                      child: Row(
                                                        children: [
                                                          Icon(
                                                            Icons.info_outline,
                                                            size: 20,
                                                          ),
                                                          Text(
                                                            "$lastNumberInRent rooms left",
                                                            style: AppTextStyles
                                                                .stepValue,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    if (category == "Others")
                                                      Positioned(
                                                        right: 5,
                                                        bottom: 5,
                                                        child: Row(
                                                          children: [
                                                            Icon(
                                                              Icons
                                                                  .info_outline,
                                                              size: 20,
                                                            ),
                                                            Text(
                                                              "Beds - ${propertyDetail!.pgbedrooms ?? ""}",
                                                              style:
                                                                  AppTextStyles
                                                                      .rentLabel,
                                                            ),
                                                          ],
                                                        ),
                                                      )
                                                  ],
                                                ),
                                              ),
                                              SizedBox(
                                                height: 5,
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12),
                                                child: Text(
                                                  "${getFormattedCategory(category, propertyDetail!.propertyName)}",
                                                  style:
                                                      AppTextStyles.properptyName,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        SizedBox(height: 5),
                                                        Row(
                                                          children: [
                                                            Text(
                                                              "Food preference:",
                                                              style: AppTextStyles
                                                                  .depositText,
                                                            ),
                                                            const SizedBox(
                                                                width: 5),

                                                            // Check foodCategory and display the relevant icons
                                                            if (propertyDetail!
                                                                .foodCategory!
                                                                .contains(
                                                                    "Veg"))
                                                              SvgPicture.asset(
                                                                "assets/pg/Veg Icon.svg",
                                                                height: 13,
                                                                width: 133,
                                                              ),
                                                            // Icon(Icons.eco,
                                                            //     color: Colors
                                                            //         .green,
                                                            //     size:
                                                            //         20), // Veg icon

                                                            if (propertyDetail!
                                                                .foodCategory!
                                                                .contains(
                                                                    "Non-Veg"))
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .only(
                                                                        left:
                                                                            5.0),
                                                                child:
                                                                    SvgPicture
                                                                        .asset(
                                                                  "assets/pg/Non-Veg Icon.svg",
                                                                  height: 13,
                                                                  width: 13,
                                                                ),
                                                                // child: Icon(
                                                                //     Icons
                                                                //         .local_dining,
                                                                //     color: Colors
                                                                //         .red,
                                                                //     size:
                                                                //         20), // Non-Veg icon
                                                              ),
                                                            if (propertyDetail!
                                                                .foodCategory!
                                                                .isEmpty)
                                                              Text(
                                                                "No",
                                                                style: AppTextStyles
                                                                    .depositText,
                                                              )
                                                          ],
                                                        ),
                                                        //                  Text(
                                                        //   "Food provided : ${propertyDetail!.foodCategory}",
                                                        //   style: GoogleFonts.nunito(
                                                        //       fontSize: 14.0,
                                                        //       fontWeight:
                                                        //           FontWeight.w600,
                                                        //       color: Colors.black),
                                                        // ),
                                                        if (propertyDetail!
                                                            .foodCategory!
                                                            .isNotEmpty)
                                                          Text(
                                                            "${propertyDetail!.foodProvided!.isNotEmpty ? propertyDetail!.foodProvided!.join(', ') : "No"}",
                                                            style: AppTextStyles
                                                                .depositText,
                                                          ),
                                                      ],
                                                    ),
                                                    Column(
                                                      children: [
                                                        SizedBox(height: 3),
                                                        Text(
                                                          "Deposit",
                                                          style: AppTextStyles
                                                              .depositText,
                                                        ),
                                                        Text(
                                                          "₹$deposit /-",
                                                          style: AppTextStyles
                                                              .depositText,
                                                        ),
                                                      ],
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // Padding(
                      //   padding: const EdgeInsets.symmetric(
                      //       horizontal: 12.0, vertical: 5),
                      //   child: Align(
                      //     alignment: Alignment.centerLeft,
                      //     child: Text(
                      //       "Property type : ${propertyDetail!.propertyType.type} ",
                      //       style: GoogleFonts.nunito(
                      //           fontSize: 15.0,
                      //           fontWeight: FontWeight.w600,
                      //           color: Colors.black),
                      //     ),
                      //   ),
                      // ),
                      // if (propertyDetail!.community != null &&
                      //     propertyDetail!.community.toString().trim() != "")
                      //   Padding(
                      //     padding: const EdgeInsets.symmetric(
                      //         horizontal: 12.0, vertical: 5),
                      //     child: Align(
                      //       alignment: Alignment.centerLeft,
                      //       child: Text(
                      //         "Community : ${propertyDetail!.community} ",
                      //         style: GoogleFonts.nunito(
                      //             fontSize: 15.0,
                      //             fontWeight: FontWeight.w600,
                      //             color: Colors.black),
                      //       ),
                      //     ),
                      //   ),
                      //  if (propertyDetail!.category == "PG")

                      //     Divider(),

                      SizedBox(
                        height: 10,
                      ),
                      if (propertyDetail!.propertyVerifications.isNotEmpty &&
                          propertyDetail!.propertyVerifications.first.status ==
                              1)
                        Divider(),

                      if (propertyDetail!.propertyVerifications.isNotEmpty &&
                          propertyDetail!.propertyVerifications.first.status ==
                              1)
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 15.0, vertical: 5.0),
                          child: Text(
                            'Owner  info ',
                            style: AppTextStyles.heading16,
                          ),
                        ),
                      if (propertyDetail!.propertyVerifications.isNotEmpty &&
                          propertyDetail!.propertyVerifications.first.status ==
                              1)
                        Card(
                          // shadowColor: Colors.blueAccent,
                          elevation: 30,
                          semanticContainer: false,
                          color: Colors.white,
                          surfaceTintColor: AppColors.primary_color,
                          child: Container(
                            // height: 120,
                            width: MediaQuery.of(context).size.width,
                            padding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [
                                  AppColors.primary_color,
                                  AppColors.primary_color.withOpacity(0.5),
                                ]),
                                //  color: AppColors.primary_color,
                                borderRadius: BorderRadius.circular(8)),

                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                CircleAvatar(
                                  radius: 45,
                                  backgroundColor: AppColors.secondary_color
                                      .withOpacity(0.3),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(45),
                                    child: CachedNetworkImage(
                                      fit: BoxFit.cover,
                                      imageUrl:
                                          propertyDetail!.user!.profileimages ??
                                              "",
                                      errorWidget: (context, url, error) =>
                                          Center(
                                        child: Icon(
                                          Icons.person,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                // SizedBox(
                                //   width: 10,
                                // ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.person_2,
                                          size: 20,
                                          color: Colors.black,
                                        ),
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Text(
                                          "${propertyDetail!.user!.name ?? ""}",
                                          style: AppTextStyles.paragraph14Black,
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 6,
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.mail,
                                          size: 20,
                                          color: Colors.black,
                                        ),
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Text(
                                          "${propertyDetail!.user!.email ?? ""}",
                                          style: AppTextStyles.heading16,
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 6,
                                    ),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.mobile_friendly,
                                          size: 20,
                                          color: Colors.black,
                                        ),
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Text(
                                          "${propertyDetail!.user!.mobileNo ?? ""}",
                                          style: AppTextStyles.heading16,
                                        ),
                                      ],
                                    )
                                    // SizedBox(
                                    //   height: 6,
                                    // ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    // SizedBox(
                                    //   width: 10,
                                    // ),
                                    GestureDetector(
                                      onTap: () {
                                        _makePhoneCall(
                                            '${propertyDetail!.user!.mobileNo}');
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 5),
                                        decoration: BoxDecoration(
                                            color: AppColors.secondary_color,
                                            borderRadius:
                                                BorderRadius.circular(3)),
                                        child: Transform.rotate(
                                          angle: 360,
                                          child: Icon(
                                            AntDesign.phone_outline,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        _openWhatsApp(
                                            '${propertyDetail!.user!.mobileNo}');
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 5),
                                        decoration: BoxDecoration(
                                            color: Colors.grey[200],
                                            borderRadius:
                                                BorderRadius.circular(3)),
                                        child: Icon(
                                          AntDesign.whats_app_outline,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      if (propertyDetail!.propertyVerifications.isNotEmpty &&
                          propertyDetail!.propertyVerifications.first.status ==
                              1)
                        Divider(),
                      if (propertyDetail!.propertyVerifications.isNotEmpty &&
                          propertyDetail!.propertyVerifications.first.status ==
                              1)
                        SizedBox(
                          height: 10,
                        ),
                      if (propertyDetail!.propertyVerifications.isEmpty)
                        Divider(),

                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 15.0, vertical: 5.0),
                        child: Text(
                          'Amenities',
                          style: AppTextStyles.heading16,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),

                      //  if ( propertyDetail!.category != "PG" )

                      // Padding(
                      //   padding: const EdgeInsets.symmetric(horizontal: 15.0),
                      //   child: Wrap(
                      //     direction: Axis.horizontal,
                      //     alignment: WrapAlignment.start,
                      //     crossAxisAlignment: WrapCrossAlignment.start,
                      //     spacing: 35.0,
                      //     runSpacing: 15.0,
                      //     children: List.generate(
                      //       overviewItems!.length,
                      //       (index) => IntrinsicWidth(
                      //           child: Row(
                      //         mainAxisAlignment: MainAxisAlignment.center,
                      //         mainAxisSize: MainAxisSize.min,
                      //         children: [
                      //           // Image.asset(
                      //           //   overviewItems[index].,
                      //           // height: 30,
                      //           // width: 22,
                      //           // ),
                      //           SvgPicture.network(
                      //             overviewItems![index].icon!,
                      //             height: 25,
                      //             width: 22,
                      //           ),

                      //           const SizedBox(width: 8.0),
                      //           Text(
                      //             overviewItems![index].name,
                      //             style: GoogleFonts.nunito(
                      //                 fontSize: 15.0,
                      //                 fontWeight: FontWeight.w600,
                      //                 color: Colors.black),
                      //           ),
                      //         ],
                      //       )),
                      //     ),
                      //   ),
                      // )

                      // else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15.0),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3, // 3 items per row
                            mainAxisSpacing: 2.0, // Space between rows
                            crossAxisSpacing: 3.0, // Space between columns
                            childAspectRatio:
                                1.3, // Adjust the aspect ratio as needed
                          ),
                          itemCount: overviewItems!.length,
                          itemBuilder: (context, index) {
                            return Card(
                              elevation: 10,
                              child: Container(
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.white,
                                ),
                                height: 60,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SvgPicture.network(
                                      overviewItems![index].icon!,
                                      height: 25,
                                      width: 22,
                                    ),
                                    // const SizedBox(width: 8.0),
                                    Text(
                                      overviewItems![index].name,
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.properptyType,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Padding(
                      //   padding: const EdgeInsets.symmetric(horizontal: 15.0),
                      //   child: Wrap(
                      //     direction: Axis.horizontal,
                      //     alignment: WrapAlignment.start,
                      //     crossAxisAlignment: WrapCrossAlignment.start,
                      //     spacing: 35.0,
                      //     runSpacing: 15.0,
                      //     children: List.generate(
                      //       overviewItems!.length,
                      //       (index) => IntrinsicWidth(
                      //           child: Row(
                      //         mainAxisAlignment: MainAxisAlignment.center,
                      //         mainAxisSize: MainAxisSize.min,
                      //         children: [
                      //           // Image.asset(
                      //           //   overviewItems[index].,
                      //           // height: 30,
                      //           // width: 22,
                      //           // ),
                      //           SvgPicture.network(
                      //             overviewItems![index].icon!,
                      //             height: 25,
                      //             width: 22,
                      //           ),

                      //           const SizedBox(width: 8.0),
                      //           Text(
                      //             overviewItems![index].name,
                      //             style: GoogleFonts.nunito(
                      //                 fontSize: 15.0,
                      //                 fontWeight: FontWeight.w600,
                      //                 color: Colors.black),
                      //           ),
                      //         ],
                      //       )),
                      //     ),
                      //   ),
                      // ),
                      SizedBox(
                        height: 12,
                      ),
                      Divider(),
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 15.0, vertical: 5.0),
                        child: Text(
                          'Nearest public facilities',
                          style: GoogleFonts.nunito(
                              fontSize: 16.0, fontWeight: FontWeight.w600),
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 5.0, bottom: 0.0),
                        child: Container(
                          height: 50,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: nearbyPlaces.length,
                            separatorBuilder: (context, index) {
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 18.0),
                                child: Container(
                                  color: Color.fromRGBO(149, 152, 154, 1),
                                  height: 5,
                                  width: 2,
                                ),
                              );
                            },
                            itemBuilder: (context, index) {
                              return Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                // height: 55,
                                padding: EdgeInsets.symmetric(horizontal: 14),
                                // width: 157,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CachedNetworkImage(
                                      imageUrl: nearbyPlaces[index].image,
                                      errorWidget: (context, url, error) =>
                                          Icon(Icons.error),
                                      height: 45,
                                      width: 32,
                                    ),
                                    // Image.asset(
                                    //   nearbyPlaces[index].image,
                                    // height: 30,
                                    // width: 22,
                                    // ),
                                    const SizedBox(width: 5.0),
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 150,
                                          child: Text(
                                            "${nearbyPlaces[index].name}",
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.nunito(
                                              color: Color(0xff828282),
                                              fontSize: 14.0,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        Text(
                                            "${nearbyPlaces[index].distance} Mtrs"),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Divider(),
                      if (propertyDetail!.disabled_person == "true")
                        SizedBox(
                          height: 10,
                        ),

                      if (propertyDetail!.disabled_person == "true")
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 10,
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 15.0, vertical: 5.0),
                              child: Text(
                                'Facilities for Physically Challenged',
                                style: AppTextStyles.properptyName,
                              ),
                            ),
                            const SizedBox(
                              height: 5.0,
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12.0, vertical: 5),
                              child: GalleryImage(
                                titleGallery: "",
                                imageUrls: phisically_challenged__urlList,
                                numOfShowImages:
                                    phisically_challenged__urlList.length >= 4
                                        ? 4
                                        : phisically_challenged__urlList.length,
                                showListInGalley: true,
                                textStyleOfNumberWidget: GoogleFonts.nunito(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white),
                                showAppBar: true,
                                crossAxisCount: 4,
                              ),
                            ),
                          ],
                        ),
                      if (propertyDetail!.disabled_person == "true")
                        SizedBox(
                          height: 10,
                        ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 15.0, vertical: 5.0),
                        child: Text(
                          'Address',
                          style: AppTextStyles.properptyName,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 15.0,
                        ),
                        child: Text(
                          "${propertyDetail!.location.address}, ${propertyDetail!.location.street}, ${propertyDetail!.location.area}, ${propertyDetail!.location.city}, ${propertyDetail!.location.pincode}.\n${propertyDetail!.location.landmark ?? ""}",
                          style: GoogleFonts.nunito(
                            color: Colors.black,
                          ),
                        ),
                      ),

                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 15.0,
                        ),
                        child: Text(
                          'Location on map',
                          style: AppTextStyles.properptyName,
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      // SizedBox(
                      //   height: 10,
                      // ),
                      // Padding(
                      //   padding: EdgeInsets.only(left: 12),
                      //   child: Text(
                      //     'Location',
                      //     style: GoogleFonts.nunito(
                      //         fontSize: 16.0, fontWeight: FontWeight.w600),
                      //   ),
                      // ),
                      // SizedBox(
                      //   height: 10,
                      // ),
                      Container(
                        height: MediaQuery.sizeOf(context).height * 0.25,
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            // border: Border.all(
                            //     color:
                            //         AppColors.secondary_color.withOpacity(0.3),
                            //     width: 3),
                            borderRadius:
                                BorderRadius.all(Radius.circular(8.0))),
                        child: ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(8.0)),
                          child: GoogleMap(
                            initialCameraPosition: _initialPosition!,
                            mapType: MapType.normal,
                            onMapCreated: _onMapCreated,
                            markers: marker != null ? {marker!} : {},
                            zoomGesturesEnabled: true,
                            scrollGesturesEnabled: propertyDetail!
                                    .propertyVerifications.isNotEmpty &&
                                propertyDetail!
                                        .propertyVerifications[0].status ==
                                    1,
                            compassEnabled: true,
                            rotateGesturesEnabled: true,
                            mapToolbarEnabled: true,
                            tiltGesturesEnabled: true,
                            gestureRecognizers: propertyDetail!
                                        .propertyVerifications.isNotEmpty &&
                                    propertyDetail!
                                            .propertyVerifications[0].status ==
                                        1
                                ? <Factory<OneSequenceGestureRecognizer>>{
                                    Factory<OneSequenceGestureRecognizer>(
                                      () => EagerGestureRecognizer(),
                                    ),
                                  }
                                : <Factory<OneSequenceGestureRecognizer>>{},
                            // gestureRecognizers:
                            //     <Factory<OneSequenceGestureRecognizer>>[
                            //   new Factory<OneSequenceGestureRecognizer>(
                            //     () => new EagerGestureRecognizer(),
                            //   ),
                            // ].toSet(),
                            zoomControlsEnabled: false,
                            // onTap: (LatLng position) {
                            //   setState(() {
                            //     marker = Marker(
                            //       markerId: MarkerId('selected-location'),
                            //       position: position,
                            //       draggable: true,
                            //       onDragEnd:_onMarkerDragEnd,
                            //     );
                            //     _updateLocationDetails(position.latitude,position.longitude);
                            //   });
                            // },
                          ),
                        ),
                      ),
                      if (propertyDetail!.description != null &&
                          propertyDetail!.description.toString().trim().length >
                              0)
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 15.0, vertical: 5.0),
                          child: Text(
                            'Other information',
                            style: AppTextStyles.properptyName,
                          ),
                        ),
                      if (propertyDetail!.description != null &&
                          propertyDetail!.description.toString().trim().length >
                              0)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20.0, vertical: 5),
                          child: Text(
                            '${propertyDetail!.description}',
                            textAlign: TextAlign.left,
                            style: GoogleFonts.nunito(
                              color: Colors.black,
                            ),
                          ),
                        ),
                      SizedBox(
                        height: 10,
                      ),
                      if (propertyDetail!.reviews.length > 0)
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 15.0, vertical: 5.0),
                          child: Text(
                            'Ratings & Reviews',
                            style: AppTextStyles.properptyName,
                          ),
                        ),
                      if (propertyDetail!.reviews.length > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20.0, vertical: 6),
                          child: Column(
                            children: [
                              for (int i = 0;
                                  i < propertyDetail!.reviews.length;
                                  i++)
                                Column(
                                  children: [
                                    NewReviewContainer(
                                        image:
                                            "${propertyDetail!.reviews[i].tenant.profile_images ?? ""}",
                                        name:
                                            "${propertyDetail!.reviews[i].tenant.firstName} ${propertyDetail!.reviews[i].tenant.lastName}",
                                        rating:
                                            propertyDetail!.reviews[i].rating,
                                        review:
                                            '${propertyDetail!.reviews[i].reviews}',
                                        editable: false
                                        // propertyDetail!.reviews[i].tenant.id! ==
                                        //     currentUserId,
                                        ),
                                    if (propertyDetail!.reviews.length - 1 != i)
                                      Divider()
                                  ],
                                ),
                            ],
                          ),
                        ),

                      const SizedBox(
                        height: 10,
                      ),
                      // Padding(
                      //   padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      //   child: Container(
                      //     padding: EdgeInsets.all(10.0),
                      //     decoration: BoxDecoration(
                      //       color: Colors.white,
                      //       borderRadius: BorderRadius.circular(8.0),
                      //     ),
                      //     child: Column(
                      //       children: [
                      //         Row(
                      //           crossAxisAlignment: CrossAxisAlignment.start,
                      //           children: [
                      //             // Profile image
                      //             ClipRRect(
                      //               borderRadius: BorderRadius.circular(8.0),
                      //               child: Image.network(
                      //                 'https://i.pinimg.com/564x/2f/26/0c/2f260c8ae22267ef889ff86e4ba25641.jpg', // Replace with actual image URL
                      //                 height: 50.0,
                      //                 width: 50.0,
                      //                 fit: BoxFit.cover,
                      //               ),
                      //             ),
                      //             SizedBox(width: 10.0),
                      //             Column(
                      //               mainAxisSize: MainAxisSize.min,
                      //               crossAxisAlignment: CrossAxisAlignment.start,
                      //               children: [
                      //                 Text(
                      //                   'Justin',
                      //                   style: TextStyle(
                      //                     fontWeight: FontWeight.w600,
                      //                     fontSize: 14.0,
                      //                   ),
                      //                 ),
                      //                 SizedBox(height: 5.0),
                      //                 // Star rating
                      //                 Row(
                      //                   children: List.generate(5, (index) {
                      //                     return Padding(
                      //                       padding: const EdgeInsets.all(2.0),
                      //                       child: Image.asset(
                      //                           'assets/sampleUse/star.png'),
                      //                     );
                      //                   }),
                      //                 ),
                      //               ],
                      //             ),
                      //             // Column with name, rating, and description
                      //           ],
                      //         ),
                      //         SizedBox(height: 5.0),
                      //         Text(
                      //           'when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has not only five centuries',
                      //           style: TextStyle(
                      //             fontSize: 14.0,
                      //             color: Colors.black,
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // )
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  void _makePhoneCall(String number) async {
    String phoneNumber = 'tel:+$number'; // Replace with your phone number
    // ignore: deprecated_member_use
    if (await canLaunch(phoneNumber)) {
      // ignore: deprecated_member_use
      await launch(phoneNumber);
    } else {
      throw 'Could not launch $phoneNumber';
    }
  }

  void _openWhatsApp(String phoneNumber) async {
    // Replace with your WhatsApp number or group chat ID
    // String phoneNumber = '+1234567890'; // Use your WhatsApp phone number here
    String message = 'Hello!'; // Your default message
    String url = "https://wa.me/$phoneNumber/?text=${Uri.parse(message)}";

    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  checkEnrolled(List<Enrolling> enrollmentList, int? verification_id) {
    if (enrollmentList.length == 0) return false;

    for (int i = 0; i < enrollmentList.length; i++) {
      if (enrollmentList[i].verificationId == verification_id &&
          enrollmentList[i].status! > 0) return true;
    }
    return false;
  }
}

class NewReviewContainer extends StatelessWidget {
  const NewReviewContainer(
      {super.key,
      required this.image,
      required this.name,
      required this.rating,
      required this.review,
      required this.editable});

  final String image;
  final String name;
  final double rating;
  final String review;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  width: 60,
                  height: 60,
                  color: Colors.grey[400],
                  // padding: EdgeInsets.all(5),
                  child: CachedNetworkImage(
                    imageUrl: image,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => CircularProgressIndicator(),
                    errorWidget: (context, url, error) => Icon(Icons.person),
                  ),
                ),
              ),

              // CircleAvatar(
              //   radius: 30,
              //   backgroundColor: Colors.grey.shade200,
              //   child: CachedNetworkImage(
              //     imageUrl: propertyDetail!
              //         .reviews[i].tenant.profile_images!,
              //     imageBuilder: (context, imageProvider) =>
              //         CircleAvatar(
              //       radius: 28,
              //       backgroundImage: imageProvider,
              //     ),
              //     placeholder: (context, url) =>
              //       CircularProgressIndicator(),
              //   errorWidget: (context, url, error) =>
              //       Icon(Icons.error),
              //   ),
              // ),
              SizedBox(
                width: 12,
              ),
              Expanded(
                child: SizedBox(
                  child: Text(
                    name,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.rentLabel,
                  ),
                ),
              ),
              SizedBox(
                width: 12,
              ),
              if (editable)
                InkWell(
                  onTap: () {
                    // Navigator.push(
                    //                     context,
                    //                     MaterialPageRoute(
                    //                         builder: (context) => PostRatings(
                    //                               propertyImage: myEnrollments
                    //                                   .property!
                    //                                   .media[0]
                    //                                   .filePath!,
                    //                               propertyType: myEnrollments
                    //                                   .property!
                    //                                   .propertyType!
                    //                                   .type!,
                    //                               shortName: myEnrollments
                    //                                   .property!.shortName!,
                    //                               area: myEnrollments.property!
                    //                                   .location!.street!,
                    //                               city: myEnrollments.property!
                    //                                   .location!.city!,
                    //                               enrollmentId:
                    //                                   myEnrollments.id!,
                    //                               userType: 0,
                    //                             )));
                  },
                  child: Container(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.edit_square,
                      color: AppColors.secondary_color,
                      //size: 24,
                    ),
                  ),
                ),
              Container(
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: Colors.green,
                ),
                child: Row(
                  children: [
                    Text(
                      '${rating}', //
                      style: AppTextStyles.buttonWhite16Bold,
                    ),
                    SizedBox(
                      width: 4,
                    ),
                    Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 21,
                    )
                  ],
                ),
              )
            ],
          ),
          SizedBox(
            height: 8,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              review,
              textAlign: TextAlign.left,
              style: GoogleFonts.nunito(
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
