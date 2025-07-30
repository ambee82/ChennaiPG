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
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/addEnrollResponseModal.dart';
import 'package:who_we/modal/nearByfacilityModal.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/modal/propertyDetailModal.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/enrollmentForm.dart';
import 'package:who_we/utils/newListPropContainer.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:who_we/view/accountsetup.dart';
import 'package:who_we/view/bottom_modals/verifyBottommodel.dart';
import 'package:who_we/view/new_enrollment_preview.dart';
import 'package:who_we/view/profile.dart';
import 'package:who_we/view/property_listing.dart';
import 'package:who_we/view/subscription/paymentList.dart';
import 'package:who_we/view/verification/verifyPersonalModal.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';
import 'package:who_we/widgets/customLoader.dart';
import '../widgets/360degreeImageCapture.dart';
import 'package:share_plus/share_plus.dart';

class PropertyDetails extends StatefulWidget {
  final int propertyId;
  final int userType;
  final int? verificationId;
  final bool? next;
  final String rating;
  final VoidCallback? onRefrence;
  final String? msg;
  final bool? status;
  final bool isLogggedin;
  PropertyDetails(
      {super.key,
      required this.propertyId,
      required this.userType,
      this.verificationId,
      this.next,
      required this.rating,
      this.onRefrence,
      this.status,
      this.msg,
      required this.isLogggedin});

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
  List<List<Availabilities>>? overviewItems = [];
  List<Amenity> amenities = [];
  List<Availabilities> propertyInfo = [];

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
  static PropertyAge? propertyAge;
  static Availability? availability;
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

  bool isLoading = false;

  String helpsupport = "";

  ViewProfileResponse? viewprofile;

  UserData? userDetails;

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
    getViewProfileData();
  }

  Future<void> getViewProfileData() async {
    setState(() {
      isLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? user_details = await prefs.getString('user_details');
    helpsupport = prefs.getString("help-and-support")! ?? "";
    await WebService.viewProfile(context).then((value) {
      setState(() {
        viewprofile = value;

        if (widget.verificationId != null && widget.verificationId != 0) {
          // gettenantVerificationList();
        } else {
          isLoading = false;
        }
      });
    });

    if (user_details != null) {
      setState(() {
        userDetails = UserData.fromJson(jsonDecode(user_details));

        // userDetails = Data.fromJson(jsonMap);
      });
    }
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
        print(
            "Fetched new nearby places for $key, first: ${places.first.name}");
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
        overviewItems = value.propertyAmenity;
        amenities = value.amenities;
        propertyInfo = value.propertyInfo;
        urlList = value.media.map((media) => media.filePath).toList();
        propertyAge = value.propertyAge;
        availability = value.availabilities;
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

  void postEnrollment(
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
              onRefrence: widget.onRefrence,
              qrFlow: isQR,
              previewDetails: value,
              userType: 1,
              isHome: propertyDetail!.category == "Home" ? true : false,
              tenantProfile: value.data!.tenantdetails!.profileImage!,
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
                    "This address is already linked to an existing 'home' property. Please enter a different address to continue this enrollment.",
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
                                  'Change Address',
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
                                  style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 20.px,
                                      color: Colors.white),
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
                  // SizedBox(
                  //   height: 20,
                  // ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.warning_amber_outlined,
                              size: 20,
                              color: Color(0XFFFF9E14),
                            ),
                            Text(
                              "Caution:",
                              textAlign: TextAlign.left,
                              style: AppTextStyles.heading16,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(
                    height: 10,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Be aware of common scams:",
                          textAlign: TextAlign.left,
                          style: AppTextStyles.heading16,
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
                              Text(
                                "Tenancy Enrollment fees",
                                textAlign: TextAlign.left,
                                style: AppTextStyles.heading16,
                              ),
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
                              Text(
                                "Property visit charges",
                                textAlign: TextAlign.left,
                                style: AppTextStyles.heading16,
                              ),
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
                              Text(
                                "Refundable enrollment deposits",
                                textAlign: TextAlign.left,
                                style: AppTextStyles.heading16,
                              ),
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
                                roomCategory:
                                    propertyDetail!.roomCategory!.isNotEmpty
                                        ? propertyDetail!.roomCategory!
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
            // if (viewprofile!.data!.userdetails!.email != null && viewprofile!.data!.userdetails!.email!.trim().isNotEmpty) {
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
                  propertyId: propertyId ?? 0,
                  propertyCatyegory: propertyCategory ?? '',
                  propertyRoomcategory: propertyDetail!.roomCategory!.isNotEmpty
                      ? propertyDetail!.roomCategory!
                      : [],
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
          backgroundColor: const Color(0xffFF9E14),
        ),
        onPressed: () {
          if (viewprofile!.data!.userdetails!.email == null) {
            final parentContext =
                Navigator.of(context, rootNavigator: true).context;
            showAccountConfirmationDialog(
              context: parentContext,
              title: 'Profile Setup Incomplete',
              content: 'Please complete your profile to continue',
              onAccountSetup: () async {
                Navigator.pushReplacement(
                    parentContext,
                    MaterialPageRoute(
                        builder: (context) => AccountSetUp(
                              otpViewModal: Provider.of<OtpViewModal>(
                                  parentContext,
                                  listen: false),
                              type: 1,
                              isGoogleLogin: false,
                              userData: {},
                            )));
              },
            );
          } else if (propertyDetail!.verificationLimit!.limitReached! ==
              false) {
            _verificationBottomModal(
              context,
              propertyDetail!.id,
              propertyDetail!.category,
            );
          } else {
            showDeleteConfirmationDialog(
              context: context,
              title: 'Choose a plan',
              content:
                  'You\'ve used all your verifications. Choose a plan to continue.',
              onDelete: () async {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => PaymentList(
                              isBottomMenu: false,
                            )));
              },
            );
          }
        },
        child: Text(
          'Contact Owner',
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
          backgroundColor: const Color(0xffFF9E14),
        ),
        onPressed: () {
          //  widget.next != null && widget.next! ?
          // Navigator.pop(context);
          widget.status == true || propertyDetail!.allowEnrollment == true
              ? widget.next != null && widget.next!
                  ? showModalBottomSheet(
                      isDismissible: true,
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (BuildContext context) {
                        return EnrollmentForm(
                          onRefrence: widget.onRefrence,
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
                          roomCategory: propertyDetail!.roomCategory!.isNotEmpty
                              ? propertyDetail!.roomCategory!
                              : [],
                          selectedRoomCategory: _selectedRoommCategoryType,
                          propertyCategory: propertyDetail!.category,
                          resubmitCount: 0,
                        );
                      })
                  : showAccountConfirmationDialog1(
                      context: context,
                      title: 'Choose Enrollment Method',
                      content: "",
                      onQrCodeSetup: () async {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => AiBarcodeScanner(
                              onDispose: () {
                                debugPrint("Barcode scanner disposed!");
                              },
                              controller: MobileScannerController(
                                  detectionSpeed: DetectionSpeed.noDuplicates,
                                  facing: CameraFacing.back),
                              onDetect: (p0) async {
                                print(
                                    "1234567890===>${p0.barcodes.first.rawValue}");
                                await onscan(
                                    p0.barcodes.first.rawValue!, context);
                                Navigator.pop(context);
                              },
                            ),
                          ),
                        );
                      },
                      onAccountSetup: () async {
                        showModalBottomSheet(
                            isDismissible: true,
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (BuildContext context) {
                              return EnrollmentForm(
                                onRefrence: widget.onRefrence,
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
                                roomCategory:
                                    propertyDetail!.roomCategory!.isNotEmpty
                                        ? propertyDetail!.roomCategory!
                                        : [],
                                selectedRoomCategory:
                                    _selectedRoommCategoryType,
                                propertyCategory: propertyDetail!.category,
                                resubmitCount: 0,
                              );
                            });
                      },
                    )
              : showDeleteConfirmationDialog1(
                  context: context,
                  title: 'Action Not Allowed',
                  content: widget.msg != null
                      ? widget.msg!
                      : propertyDetail!.allowEnrollmentReason!,
                  // onDelete: () async {
                  //    Navigator.of(context).pop();
                  // },
                );
          ;
          //_verifyBottomModal(context);
        },
        child: Text(
          widget.next != null && widget.next! ? 'Next' : 'Enroll Now',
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

  static Future<void> showDeleteConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onDelete,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(
            content,
            style: GoogleFonts.nunito(color: Colors.black),
          ), // Text(content,),
          actions: <Widget>[
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                height: 50,
                width: 80,
                decoration: BoxDecoration(
                    color: AppColors.primary_color,
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'Later',
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500, color: Colors.white),
                  ),
                ),
              ),
            ),
            InkWell(
              onTap: () {
                Navigator.of(context).pop(); // Close the dialog
                onDelete(); // Call the onDelete callback
              },
              child: Container(
                height: 50,
                width: 150,
                decoration: BoxDecoration(
                    color: AppColors.secondary_color,
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'Upgrade Now',
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static Future<void> showAccountConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onAccountSetup,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: GoogleFonts.nunito(
                color: Colors.black, fontSize: 20, fontWeight: FontWeight.w600),
          ),
          content: Text(
            content,
            style: GoogleFonts.nunito(color: Colors.black, fontSize: 15),
          ), // Text(content,),
          actions: <Widget>[
            InkWell(
              onTap: () {
                Navigator.of(context).pop(); // Close the dialog
                onAccountSetup(); // Call the onDelete callback
              },
              child: Container(
                height: 50,
                width: 150,
                decoration: BoxDecoration(
                    color: AppColors.secondary_color,
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'Complete Now',
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static Future<void> showDeleteConfirmationDialog1({
    required BuildContext context,
    required String title,
    required String content,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(
            content,
            style: GoogleFonts.nunito(color: Colors.black),
          ), // Text(content,),
          actions: <Widget>[
            InkWell(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                height: 50,
                width: 80,
                decoration: BoxDecoration(
                    color: AppColors.primary_color,
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'Got it',
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String getFormattedCategory(String category) {
    // Map the category from the API to the required format
    String formattedCategory = category;

    if (category == 'Double') {
      formattedCategory = 'Double sharing';
    } else if (category == 'Triple') {
      formattedCategory = 'Triple sharing';
    }

    // Return the formatted text with the property name
    return "$formattedCategory";
  }

  double _mapHeight = 250.0;

  @override
  Widget build(BuildContext context) {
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
                showScanner: propertyDetail!.propertyVerifications.isNotEmpty &&
                        propertyDetail!.propertyVerifications.first.status ==
                            1 &&
                        propertyDetail!.status != 6 &&
                        !checkEnrolled(
                          propertyDetail!.enrollmentList,
                          propertyDetail!.propertyVerifications.first.id,
                        )
                    ? true
                    : false,
                // isBottomMenu: false,
                showQR: false,
                usertype: widget.userType,
                onTapScanner: () async {
                  // Navigator.push(context, MaterialPageRoute(builder: (context)=>QRViewExample()));
                  if (widget.userType == 1) {
                    widget.status == true ||
                            propertyDetail!.allowEnrollment == true
                        ? Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => AiBarcodeScanner(
                                onDispose: () {
                                  debugPrint("Barcode scanner disposed!");
                                },
                                controller: MobileScannerController(
                                    detectionSpeed: DetectionSpeed.noDuplicates,
                                    facing: CameraFacing.back),
                                onDetect: (p0) async {
                                  print(
                                      "1234567890===>${p0.barcodes.first.rawValue}");
                                  await onscan(
                                      p0.barcodes.first.rawValue!, context);
                                  Navigator.pop(context);
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => PropertyListing(
                                              userType: 1,
                                              currentlocation: "chennai")));
                                },
                              ),
                            ),
                          )
                        : showDeleteConfirmationDialog1(
                            context: context,
                            title: 'Action Not Allowed',
                            content: widget.msg != null
                                ? widget.msg!
                                : propertyDetail!.allowEnrollmentReason!,
                            // onDelete: () async {
                            //    Navigator.of(context).pop();
                            // },
                          );
                  } else {
                    _showQrCodeBottomSheet(
                      context,
                      propertyDetail!.qrImageList.isNotEmpty
                          ? "${propertyDetail!.qrImageList.first.qrImage}"
                          : "",
                      propertyDetail!.propertyName,
                    );
                  }
                },
              )
            : null,
        backgroundColor: Colors.white,
        bottomNavigationBar: buildBottomNavigationBar(),
        body: _isLoading!
            ? Center(
                child: CustomLoader(),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(vertical: 5.0),
                child: GestureDetector(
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
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal:
                                MediaQuery.of(context).size.width * 0.02,
                          ),
                          child: Stack(
                            children: [
                              SizedBox(
                                height: 220,
                                child: propertyDetail!.media.length == 1
                                    ? Card(
                                        color: Colors.white,
                                        surfaceTintColor: Colors.white,
                                        elevation: 10.0,
                                        child: ClipRRect(
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(12.0)),
                                          child: CachedNetworkImage(
                                            imageUrl: propertyDetail!
                                                .media[0].filePath,
                                            height: 220,
                                            width: MediaQuery.of(context)
                                                .size
                                                .width,
                                            fit: BoxFit.fill,
                                            placeholder: (context, url) =>
                                                CircularProgressIndicator(),
                                            errorWidget:
                                                (context, url, error) =>
                                                    Icon(Icons.error),
                                          ),
                                        ),
                                      )
                                    : PageView.builder(
                                        controller: _pageController,
                                        itemCount: propertyDetail!.media.length,
                                        onPageChanged: (index) {
                                          setState(() {
                                            _currentPage = index;
                                          });
                                        },
                                        itemBuilder: (context, index) {
                                          return Card(
                                            color: Colors.white,
                                            surfaceTintColor: Colors.white,
                                            elevation: 10.0,
                                            child: ClipRRect(
                                              borderRadius:
                                                  const BorderRadius.all(
                                                      Radius.circular(12.0)),
                                              child: CachedNetworkImage(
                                                imageUrl: propertyDetail!
                                                    .media[index].filePath,
                                                height: 250,
                                                width: MediaQuery.of(context)
                                                    .size
                                                    .width,
                                                fit: BoxFit.fill,
                                                placeholder: (context, url) =>
                                                    CircularProgressIndicator(),
                                                errorWidget:
                                                    (context, url, error) =>
                                                        Icon(Icons.error),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                              ),

                              // Left Arrow
                              // if (propertyDetail!.media.length > 1 && _currentPage > 0)
                              //   Positioned(
                              //     left: 16.0,
                              //     bottom: 100,
                              //     child: IconButton(
                              //       icon: Icon(
                              //         Icons.arrow_back_ios,
                              //         size: 40,
                              //         color: AppColors.secondary_color,
                              //       ),
                              //       onPressed: () {
                              //         _pageController.previousPage(
                              //           duration: Duration(milliseconds: 300),
                              //           curve: Curves.easeInOut,
                              //         );
                              //       },
                              //     ),
                              //   ),

                              // // Right Arrow
                              // if (propertyDetail!.media.length > 1 &&
                              //     _currentPage < propertyDetail!.media.length - 1)
                              //   Positioned(
                              //     right: 16.0,
                              //     bottom: 100,
                              //     child: IconButton(
                              //       icon: Icon(
                              //         Icons.arrow_forward_ios,
                              //         size: 40,
                              //         color: AppColors.secondary_color,
                              //       ),
                              //       onPressed: () {
                              //         _pageController.nextPage(
                              //           duration: Duration(milliseconds: 300),
                              //           curve: Curves.easeInOut,
                              //         );
                              //       },
                              //     ),
                              //   ),

                              // Dot Indicators (for multiple images)
                              if (propertyDetail!.media.length > 1)
                                Positioned(
                                  bottom: 10,
                                  left: 0,
                                  right: 0,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(
                                        propertyDetail!.media.length, (index) {
                                      return Container(
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 3),
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _currentPage == index
                                              ? Color(0XffFF9C55)
                                              : Colors.white,
                                        ),
                                      );
                                    }),
                                  ),
                                ),

                              // Favorite Icon
                              if (widget.userType == 1)
                                Positioned(
                                  top: 20.0,
                                  right: 20,
                                  child: Container(
                                    padding: EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(30),
                                      color: Color(0XFFFFF2E5),
                                    ),
                                    child: InkWell(
                                      onTap: () {
                                        setState(() {
                                          isFav = !isFav!;
                                        });
                                        fetchPostFav(propertyDetail!.id);
                                      },
                                      child: Icon(
                                        isFav!
                                            ? Icons.favorite
                                            : Icons.favorite_outline_rounded,
                                        size: 35,
                                        color: isFav!
                                            ? AppColors.primary_color
                                            : Color(0XFFF3751C),
                                      ),
                                    ),
                                  ),
                                ),
                              if (widget.isLogggedin == true)
                                Positioned(
                                  right: 20,
                                  top: 75,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 0, vertical: 0),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(30),
                                      color: Color(0XFFFFF2E5),
                                    ),
                                    child: IconButton(
                                      onPressed: () {
                                        Share.share(
                                          propertyDetail!.shareLink!,
                                          subject: 'Awesome Property for Rent',
                                        );
                                      },
                                      icon: Icon(
                                        Icons.share,
                                        color: Color(0XFFF3751C),
                                        size: 25,
                                      ),
                                    ),
                                  ),
                                ),

                              // QR Code Icon
                              // if (widget.userType != 1 &&
                              //     propertyDetail!
                              //         .propertyVerifications.isNotEmpty &&
                              //     propertyDetail!
                              //             .propertyVerifications.first.status ==
                              //         1 &&
                              //     propertyDetail!.status != 6 &&
                              //     !checkEnrolled(
                              //       propertyDetail!.enrollmentList,
                              //       propertyDetail!
                              //           .propertyVerifications.first.id,
                              //     ))
                              //   Positioned(
                              //     top: 20.0,
                              //     right: 20,
                              //     child: InkWell(
                              //       onTap: () {
                              // _showQrCodeBottomSheet(
                              //   context,
                              //   propertyDetail!.qrImageList.isNotEmpty
                              //       ? "${propertyDetail!.qrImageList.first.qrImage}"
                              //       : "",
                              //   propertyDetail!.propertyName,
                              // );
                              //       },
                              //       child: Container(
                              //         padding: EdgeInsets.all(5),
                              //         decoration: BoxDecoration(
                              //           borderRadius: BorderRadius.circular(8),
                              //           color: Colors.white.withOpacity(0.4),
                              //         ),
                              //         child: Icon(
                              //           Icons.qr_code,
                              //           color: AppColors.secondary_color,
                              //           size: 40,
                              //         ),
                              //       ),
                              //     ),
                              //   ),
                              if (propertyDetail!.disabled_person == "true")
                                Positioned(
                                  bottom: 20.0,
                                  right: 20,
                                  child: SvgPicture.asset(
                                    "assets/wheel.svg",
                                    height: 50,
                                    width: 50,
                                    // color: Color(0XFFF3751C),
                                  ),
                                )
                            ],
                          ),
                        ),

                        const SizedBox(
                          height: 5.0,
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
                                              imageFile:
                                                  panorama_urlList[index],
                                            ),
                                          ),
                                        );
                                    },
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: CachedNetworkImage(
                                            height: 90,
                                            width: 90,

                                            imageUrl: panorama_urlList[index],
                                            placeholder: (context, url) =>
                                                CircularProgressIndicator(), // Placeholder widget while loading
                                            errorWidget: (context, url,
                                                    error) =>
                                                Icon(Icons
                                                    .error), // Error widget if unable to load
                                            fit: BoxFit.cover, // Image fit
                                          ),
                                        ),
                                        if (panorama_urlList[index].trim() !=
                                            "")
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 2),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12),
                                              decoration: BoxDecoration(
                                                color: Colors.white
                                                    .withOpacity(0.5),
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
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        '${propertyDetail!.propertyName}',
                                        style: AppTextStyles.heading18BlackBold,
                                      ),
                                      SizedBox(width: 4),
                                      propertyDetail!.category == "Home"
                                          ? SvgPicture.asset(
                                              'assets/home.svg',
                                              height: 20,
                                              width: 20,
                                            )
                                          : propertyDetail!.category ==
                                                  "Commercial"
                                              ? Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 3,
                                                      vertical: 3),
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                      border: Border.all(
                                                          color: AppColors
                                                              .secondary_color)),
                                                  child: SvgPicture.asset(
                                                    'assets/Commercial_Icon_before_selection.svg',
                                                    height: 20,
                                                    width: 20,
                                                  ),
                                                )
                                              : Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 3,
                                                      vertical: 3),
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              6),
                                                      border: Border.all(
                                                          color: AppColors
                                                              .secondary_color)),
                                                  child: SvgPicture.asset(
                                                    'assets/PG_Icon_before_selection.svg',
                                                    height: 20,
                                                    width: 20,
                                                  ),
                                                ),
                                    ],
                                  ),
                                  propertyDetail!.propertyType != null
                                      ? Text(
                                          "${propertyDetail!.propertyType!.type}",
                                          style: TextStyle(color: Colors.black))
                                      : SizedBox.shrink(),
                                ],
                              ),
                              Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(5, (index) {
                                      double rating = 0.0;

                                      if (widget.rating != null &&
                                          widget.rating != "0") {
                                        try {
                                          rating = double.parse(
                                              widget.rating.toString());
                                        } catch (e) {
                                          rating =
                                              0.0; // fallback if parsing fails
                                        }
                                      } else {
                                        try {
                                          rating = double.parse(propertyDetail!
                                              .overallRating
                                              .toString());
                                        } catch (e) {
                                          rating =
                                              0.0; // fallback if parsing fails
                                        }
                                      }

                                      if (rating == 0) {
                                        return Icon(
                                          Icons.star_border,
                                          color: Colors.orange,
                                          size: 20,
                                        );
                                      } else if (index < rating.floor()) {
                                        return Icon(
                                          Icons.star,
                                          color: Colors.orange,
                                          size: 20,
                                        );
                                      } else if (index == rating.floor() &&
                                          rating % 1 != 0) {
                                        return Icon(
                                          Icons.star_half,
                                          color: Colors.orange,
                                          size: 20,
                                        );
                                      } else {
                                        return Icon(
                                          Icons.star_border,
                                          color: Colors.orange,
                                          size: 20,
                                        );
                                      }
                                    }),
                                  ),
                                  SizedBox(width: 4),
                                  Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Rated by ',
                                          style: TextStyle(
                                              fontSize: 12, color: Colors.grey),
                                        ),
                                        TextSpan(
                                          text:
                                              '${propertyDetail!.reviews.length} people',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ],
                          ),
                        ),

                        // SizedBox(height: 10,),
                        if (propertyDetail!.expectedRent != null &&
                            propertyDetail!.expectedDeposit != null &&
                            propertyDetail!.maintenance != null &&
                            propertyDetail!.category == "Home")
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12.0, vertical: 5),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Container(
                                    //height: 99,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 5, vertical: 14),
                                    //width: MediaQuery.of(context).size.width * 0.45,
                                    decoration: BoxDecoration(
                                        //border: Border.all(color: Colors.orange),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black12,
                                            blurRadius: 4,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                        borderRadius: BorderRadius.circular(8),
                                        color: Color(0xFFFFFAF5)),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                SvgPicture.asset(
                                                    'assets/rent_.svg',
                                                    height: 30,
                                                    width: 25),
                                                SizedBox(width: 4),
                                                Text("Rent",
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.black,
                                                        fontSize: 16)),
                                              ],
                                            ),
                                            SizedBox(height: 8),
                                            RichText(
                                              text: TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text:
                                                        "₹${propertyDetail!.expectedRent}",
                                                    style: TextStyle(
                                                        color: Colors.orange,
                                                        fontSize: 13.px,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                  TextSpan(
                                                    text: '/M',
                                                    style: TextStyle(
                                                        fontSize: 13.px,
                                                        fontWeight:
                                                            FontWeight.normal,
                                                        color: Colors.black),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            //Text("₹${propertyDetail!.expectedRent}/M", style: TextStyle(fontSize: 13.px, fontWeight: FontWeight.bold, color: Colors.black)),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: 77,
                                              decoration: BoxDecoration(
                                                color: Colors.orange
                                                    .withOpacity(0.1),
                                                //border: Border.all(color: Colors.orange),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Column(
                                                children: [
                                                  Text("Maintenance",
                                                      style: TextStyle(
                                                          fontSize: 11.px,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Color(
                                                              0XFFC36420))),
                                                  Text(
                                                    propertyDetail!.maintenance!= null && propertyDetail!.maintenance!.isNotEmpty  ? 
                                                      "₹${propertyDetail!.maintenance}/M":'-',
                                                      style: TextStyle(
                                                          fontSize: 11.px,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.black)),
                                                ],
                                              ),
                                            ),
                                            SizedBox(height: 8),
                                            Container(
                                              width: 77,
                                              decoration: BoxDecoration(
                                                color: Colors.orange
                                                    .withOpacity(0.1),
                                                //border: Border.all(color: Colors.orange),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Column(
                                                children: [
                                                  Text("Deposit",
                                                      style: TextStyle(
                                                          fontSize: 11.px,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Color(
                                                              0XFFC36420))),
                                                  Text(
                                                      "₹${propertyDetail!.expectedDeposit}",
                                                      style: TextStyle(
                                                          fontSize: 11.px,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.black)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 4,
                                ),
                                Expanded(
                                  child: Container(
                                    height: 99,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 5, vertical: 10),
                                    //width: MediaQuery.of(context).size.width * 0.47,
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                            color: Color(0xFFEBF0FF)),
                                        borderRadius: BorderRadius.circular(8),
                                        color: Color(0xFFEBF0FF)),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        propertyDetail!.bedroom != null
                                            ? Text(
                                                "BHK Type : ${propertyDetail!.category == "Home" ? propertyDetail!.bedroom!.name + " " : ""}",
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.black,
                                                    fontSize: 11))
                                            : SizedBox(
                                                height: 6,
                                              ),
                                        if (propertyDetail!.size != null)
                                          Text(
                                              "Built-up Area : ${propertyDetail!.size!}",
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black,
                                                  fontSize: 11)),
                                        propertyDetail!.bedroom != null
                                            ? SizedBox(height: 4)
                                            : SizedBox(
                                                height: 8,
                                              ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            propertyDetail!.bedrooms != null
                                                ? FeatureCard1(
                                                    icon: 'assets/bed.svg',
                                                    label: propertyDetail!
                                                                .bedrooms !=
                                                            null
                                                        ? propertyDetail!
                                                            .bedrooms
                                                            .toString()
                                                        : '0',
                                                    type: 'Bedroom',
                                                  )
                                                : FeatureCard1(
                                                    icon: propertyAge!.icon,
                                                    label: '',
                                                    type: propertyAge!.name,
                                                  ),
                                            SizedBox(width: 4),
                                            FeatureCard1(
                                              icon: 'assets/furniching.svg',
                                              label:
                                                  propertyDetail!.furnishing ==
                                                          1
                                                      ? ''
                                                      : propertyDetail!
                                                                  .furnishing ==
                                                              2
                                                          ? 'Semi'
                                                          : 'Un',
                                              type: 'Furnished',
                                            ),
                                            SizedBox(
                                              width: 4,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (propertyDetail!.category == "Commercial")
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12.0, vertical: 5),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 5, vertical: 14),
                                  decoration: BoxDecoration(
                                      //border: Border.all(color: Colors.orange),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 4,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                      borderRadius: BorderRadius.circular(8),
                                      color: Color(0xFFF5F7FF)),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              SvgPicture.asset(
                                                'assets/commerical_rent.svg',
                                                height: 30,
                                                width: 25,
                                              ),
                                              SizedBox(width: 4),
                                              Text("Rent",
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.black,
                                                      fontSize: 16)),
                                            ],
                                          ),
                                          SizedBox(height: 8),
                                          RichText(
                                            text: TextSpan(
                                              children: [
                                                TextSpan(
                                                  text:
                                                      "₹${propertyDetail!.expectedRent}",
                                                  style: TextStyle(
                                                      color: AppColors
                                                          .secondary_color,
                                                      fontSize: 13.px,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                                TextSpan(
                                                  text: '/M',
                                                  style: TextStyle(
                                                      fontSize: 13.px,
                                                      fontWeight:
                                                          FontWeight.normal,
                                                      color: Colors.black),
                                                ),
                                              ],
                                            ),
                                          ),
                                          //Text("₹${propertyDetail!.expectedRent}/M", style: TextStyle(fontSize: 13.px, fontWeight: FontWeight.bold, color: Colors.black)),
                                        ],
                                      ),
                                      SizedBox(width: 4),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: Color(0XFFD4DDFF),
                                              //border: Border.all(color: Colors.orange),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Column(
                                              children: [
                                                SvgPicture.asset(
                                                  'assets/Group 1801430966.svg',
                                                  height: 30,
                                                  width: 25,
                                                ),
                                                SizedBox(height: 4),
                                                Text("Maintenance",
                                                    style: TextStyle(
                                                        fontSize: 11.px,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            Color(0XFF070059))),
                                                Text(
                                                  propertyDetail!.maintenance!= null && propertyDetail!.maintenance!.isNotEmpty  ? 
                                                    "₹${propertyDetail!.maintenance}/M": '-',
                                                    style: TextStyle(
                                                        fontSize: 11.px,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.black)),
                                              ],
                                            ),
                                          ),
                                          SizedBox(width: 2),
                                          Container(
                                            padding: EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: Color(0XFFD4DDFF),
                                              //border: Border.all(color: Colors.orange),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                SvgPicture.asset(
                                                  'assets/Group 1801430969.svg',
                                                  height: 30,
                                                  width: 25,
                                                ),
                                                SizedBox(height: 4),
                                                Text("Deposit",
                                                    style: TextStyle(
                                                        fontSize: 11.px,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            Color(0XFF070059))),
                                                Text(
                                                    "₹${propertyDetail!.expectedDeposit}",
                                                    style: TextStyle(
                                                        fontSize: 11.px,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Colors.black)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                                // SizedBox(
                                //   width: 6,
                                // ),
                                Flexible(
                                  child: Container(
                                    //height: 99,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 8),
                                    //width: MediaQuery.of(context).size.width * 0.47,
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                            color: Color(0xFFEBF0FF)),
                                        borderRadius: BorderRadius.circular(8),
                                        color: Color(0xFFEBF0FF)),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.max,
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            FeatureCardCommerical(
                                              icon: 'assets/sqft.svg',
                                              label: "${propertyDetail!.size!}",
                                              type: "",
                                            ),
                                            SizedBox(width: 2),
                                            FeatureCardCommerical(
                                              icon: 'assets/funrishing1.svg',
                                              label:
                                                  propertyDetail!.furnishing ==
                                                          1
                                                      ? ''
                                                      : propertyDetail!
                                                                  .furnishing ==
                                                              2
                                                          ? 'Semi'
                                                          : 'Un',
                                              type: 'Furnished',
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        if (propertyDetail!.category == "PG")
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: SizedBox(
                              height: MediaQuery.of(context).size.height * 0.2,
                              child: PageView.builder(
                                controller: _pageController,
                                itemCount: propertyDetail!.roomCategory!.length,
                                onPageChanged: (index) {
                                  setState(() {
                                    _currentPage = index;
                                  });
                                },
                                itemBuilder: (context, index) {
                                  String category =
                                      propertyDetail!.roomCategory![index];
                                  String rent = propertyDetail!.pgRent![index]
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
                                    color: Colors.white,
                                    surfaceTintColor: Colors.white,
                                    shadowColor: Colors.white,
                                    //elevation: 10.0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: Color(0XFFFBF3C4),
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          // LEFT SECTION
                                          Container(
                                            width: 120,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                    "${getFormattedCategory(category)}",
                                                    style: GoogleFonts.nunito(
                                                      fontSize: 18.0,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0XFF7E5607),
                                                    )),
                                                SizedBox(height: 8),
                                                Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.end,
                                                  children: [
                                                    Icon(
                                                        Icons
                                                            .home_work_outlined,
                                                        size: 55,
                                                        color: Colors.brown),
                                                    SizedBox(width: 5),
                                                    Text("Rent",
                                                        style:
                                                            GoogleFonts.nunito(
                                                          fontSize: 18.0,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: Colors.black,
                                                        )),
                                                  ],
                                                ),
                                                // Text("₹ $rent/Month",
                                                //     style: AppTextStyles
                                                //         .properptyName),
                                                RichText(
                                                  text: TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text: "₹${rent}",
                                                        style: TextStyle(
                                                            color: Color(
                                                                0XFF7E5607),
                                                            fontSize: 18,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold),
                                                      ),
                                                      TextSpan(
                                                        text: '/ Month',
                                                        style: TextStyle(
                                                            color: Color(
                                                                0XFF4D4B49),
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight
                                                                    .normal),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          // RIGHT SECTION
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            //mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Wrap(
                                                spacing: 8,
                                                runSpacing: 0,
                                                children: [
                                                  _infoTile(
                                                      "₹$deposit",
                                                      "Deposit",
                                                      'assets/deposit.svg'),
                                                  // _infoTile("With", "AC", Icons.ac_unit),
                                                  _infoTile(
                                                      "Vacancy",
                                                      "$lastNumberInRent rooms",
                                                      'assets/vaccny.svg'),
                                                ],
                                              ),
                                              SizedBox(height: 5),
                                              Container(
                                                decoration: _boxDecoration(),
                                                padding: EdgeInsets.all(8),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  //mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text("Food Provided",
                                                            style: GoogleFonts
                                                                .nunito(
                                                              fontSize: 14.0,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color: Color(
                                                                  0xFF3D2C0A),
                                                            )),
                                                        SizedBox(width: 5),
                                                        Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        5),
                                                            color: Color(
                                                                0XFF5B3F07), // light yellowish
                                                          ),
                                                          padding:
                                                              EdgeInsets.all(4),
                                                          child: Center(
                                                              child: Text(
                                                            formatFoodCategory(
                                                                propertyDetail!
                                                                    .foodCategory!),
                                                            style: GoogleFonts
                                                                .nunito(
                                                              fontSize: 12.0,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                          )),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(height: 5),
                                                    Wrap(
                                                      spacing: 5,
                                                      children: propertyDetail!
                                                          .foodProvided!
                                                          .map((item) {
                                                        return Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .all(4),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: const Color(
                                                                0xFFFFF6CC), // light yellow like image
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        5),
                                                          ),
                                                          child: Text(
                                                            item.trim(), // trim to remove extra spaces
                                                            style: AppTextStyles
                                                                .depositText
                                                                .copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                        );
                                                      }).toList(),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ],
                                          )
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        if (propertyDetail!.roomCategory!.length > 1)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                                propertyDetail!.roomCategory!.length, (index) {
                              return Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _currentPage == index
                                      ? Color(0XffC9BB6D)
                                      : Color(0XFFA4ACC7),
                                ),
                              );
                            }),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 8),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBF0FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: SizedBox(
                              height: 40, // or adjust to fit content height
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  // Community
                                  if (propertyDetail!.category != "Commercial")
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(
                                          'assets/gated.svg',
                                          height: 20,
                                          width: 20,
                                          color: Colors.indigo,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          "Community : ${propertyDetail!.community ?? ''}",
                                          style: GoogleFonts.nunito(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0XFF0A053F),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                      ],
                                    ),

                                  // Preferred Tenant (Home)
                                  if (propertyDetail!.category == "Home")
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(
                                          'assets/prefred.svg',
                                          height: 18,
                                          width: 18,
                                          color: Colors.indigo,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          "Preferred Tenant : ${propertyDetail!.tenantType!.name}",
                                          style: GoogleFonts.nunito(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0XFF0A053F),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                      ],
                                    ),

                                  // Preferred Gender (PG)
                                  if (propertyDetail!.category == "PG")
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(
                                          'assets/prefred.svg',
                                          height: 20,
                                          width: 20,
                                          color: Colors.indigo,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          "Preferred Gender : ${propertyDetail!.preferredGender}",
                                          style: GoogleFonts.nunito(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0XFF0A053F),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                      ],
                                    ),

                                  // Availability
                                  if (availability != null)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(
                                          'assets/occupied.svg',
                                          height: 20,
                                          width: 20,
                                          color: Colors.indigo,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          "Availability : ${availability!.name}",
                                          style: GoogleFonts.nunito(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0XFF0A053F),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                      ],
                                    ),

                                  // Facing
                                  if (propertyDetail!.facing != null &&
                                      propertyDetail!.facing != "")
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(
                                          'assets/facing.svg',
                                          height: 20,
                                          width: 20,
                                          color: Colors.indigo,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          "Property Facing : ${propertyDetail!.facing}",
                                          style: GoogleFonts.nunito(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0XFF0A053F),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                      ],
                                    ),

                                  // Property Age
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SvgPicture.network(
                                        propertyAge!.icon,
                                        height: 20,
                                        width: 20,
                                        color: Colors.indigo,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        "Property Age : ${propertyAge!.name}",
                                        style: GoogleFonts.nunito(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0XFF0A053F),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Padding(
                        //   padding: const EdgeInsets.symmetric(
                        //       horizontal: 8, vertical: 8),
                        //   child: Container(
                        //     width: double.infinity,
                        //     padding: const EdgeInsets.symmetric(
                        //         horizontal: 12, vertical: 8),
                        //     decoration: BoxDecoration(
                        //       color: const Color(0xFFEBF0FF),
                        //       borderRadius: BorderRadius.circular(8),
                        //     ),
                        //     child: Wrap(
                        //       spacing: 16, // space between items horizontally
                        //       runSpacing: 8, // space between lines
                        //       children: [
                        //         // Gated Community
                        //         Row(
                        //           mainAxisSize: MainAxisSize.min,
                        //           children: [
                        //             SvgPicture.asset('assets/gated.svg',
                        //                 height: 20,
                        //                 width: 20,
                        //                 color: Colors.indigo),
                        //             const SizedBox(width: 6),
                        //             Text(
                        //                 "Community : ${propertyDetail!.community}",
                        //                 style: GoogleFonts.nunito(
                        //                   fontSize: 12,
                        //                   fontWeight: FontWeight.w500,
                        //                   color: Color(
                        //                     0XFF0A053F,
                        //                   ),
                        //                 )
                        //                 //nst TextStyle(fontSize: 12, color: Color(0XFF0A053F)),
                        //                 ),
                        //           ],
                        //         ),

                        //         // Family Preferred
                        //         if (propertyDetail!.category == "Home")
                        //           Row(
                        //             mainAxisSize: MainAxisSize.min,
                        //             children: [
                        //               SvgPicture.asset('assets/prefred.svg',
                        //                   height: 18,
                        //                   width: 18,
                        //                   color: Colors.indigo),
                        //               const SizedBox(width: 6),
                        //               Text(
                        //                   "Preferred Tenant : ${propertyDetail!.tenantType!.name}",
                        //                   style: GoogleFonts.nunito(
                        //                     fontSize: 12,
                        //                     fontWeight: FontWeight.w500,
                        //                     color: Color(
                        //                       0XFF0A053F,
                        //                     ),
                        //                   )),
                        //             ],
                        //           ),
                        //         if (propertyDetail!.category == "PG")
                        //           Row(
                        //             mainAxisSize: MainAxisSize.min,
                        //             children: [
                        //               SvgPicture.asset('assets/prefred.svg',
                        //                   height: 20,
                        //                   width: 20,
                        //                   color: Colors.indigo),
                        //               const SizedBox(width: 6),
                        //               Text(" Preferred Gender : ${propertyDetail!.preferredGender}",
                        //                   style: GoogleFonts.nunito(
                        //                     fontSize: 12,
                        //                     fontWeight: FontWeight.w500,
                        //                     color: Color(
                        //                       0XFF0A053F,
                        //                     ),
                        //                   )),
                        //             ],
                        //           ),

                        //         // Immediately Occupied
                        //         availability != null
                        //             ? Row(
                        //                 mainAxisSize: MainAxisSize.min,
                        //                 children: [
                        //                   SvgPicture.asset(
                        //                       'assets/occupied.svg',
                        //                       height: 20,
                        //                       width: 20,
                        //                       color: Colors.indigo),
                        //                   const SizedBox(width: 6),
                        //                   Text("Availability : ${availability!.name}",
                        //                       style: GoogleFonts.nunito(
                        //                         fontSize: 12,
                        //                         fontWeight: FontWeight.w500,
                        //                         color: Color(
                        //                           0XFF0A053F,
                        //                         ),
                        //                       ))
                        //                 ],
                        //               )
                        //             : SizedBox.shrink(),

                        //         // East Facing
                        //         if (propertyDetail!.facing != null)
                        //           Row(
                        //             mainAxisSize: MainAxisSize.min,
                        //             children: [
                        //               SvgPicture.asset('assets/facing.svg',
                        //                   height: 20,
                        //                   width: 20,
                        //                   color: Colors.indigo),
                        //               const SizedBox(width: 6),
                        //               Text("${propertyDetail!.facing}",
                        //                   style: GoogleFonts.nunito(
                        //                     fontSize: 12,
                        //                     fontWeight: FontWeight.w500,
                        //                     color: Color(
                        //                       0XFF0A053F,
                        //                     ),
                        //                   )),
                        //             ],
                        //           ),

                        //         //assets/bed.svg
                        //         // if (propertyDetail!.category == "Home" ||
                        //         //     propertyDetail!.category == "PG")
                        //           Row(
                        //             mainAxisSize: MainAxisSize.min,
                        //             children: [
                        //               SvgPicture.network(propertyAge!.icon,
                        //                   height: 20,
                        //                   width: 20,
                        //                   color: Colors.indigo),
                        //               const SizedBox(width: 6),
                        //               Text("${propertyAge!.name}",
                        //                   style: GoogleFonts.nunito(
                        //                     fontSize: 12,
                        //                     fontWeight: FontWeight.w500,
                        //                     color: Color(
                        //                       0XFF0A053F,
                        //                     ),
                        //                   )),
                        //             ],
                        //           ),
                        //       ],
                        //     ),
                        //   ),
                        // ),

                        //                 Wrap(
                        //   spacing: 12,
                        //   runSpacing: 12,
                        //   children: const [
                        //     _featureChip(Icons.security, 'Gated Community'),
                        //     _featureChip(Icons.family_restroom, 'Family preferred'),
                        //     _featureChip(Icons.event_available, 'Immediately Occupied'),
                        //     _featureChip(Icons.explore, 'East facing'),
                        //   ],
                        // ),
                        // if ( propertyDetail!.facing != null)
                        //   Padding(
                        //     padding: const EdgeInsets.symmetric(
                        //       horizontal: 12.0,
                        //     ),
                        //     child: Row(
                        //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //       crossAxisAlignment: CrossAxisAlignment.start,
                        //       children: [
                        //         if (propertyDetail!.maintenance!.isNotEmpty)
                        //           Text(
                        //             "Maintenance : ₹${propertyDetail!.maintenance}/month",
                        //             style: AppTextStyles.rentLabel,
                        //           ),
                        //         Text(
                        //           "Facing : ${propertyDetail!.facing}",
                        //           style: AppTextStyles.rentLabel,
                        //         ),
                        //       ],
                        //     ),
                        //   ),
                        // if (propertyDetail!.category == "Home")
                        //   Padding(
                        //     padding: const EdgeInsets.symmetric(
                        //         horizontal: 12.0, vertical: 5),
                        //     child: Row(
                        //       mainAxisAlignment: MainAxisAlignment.start,
                        //       crossAxisAlignment: CrossAxisAlignment.start,
                        //       children: [
                        //         Text(
                        //           "Preferred Tenants: ${propertyDetail!.tenantType!.name}",
                        //           style: AppTextStyles.rentLabel,
                        //         ),
                        //       ],
                        //     ),
                        //   ),
                        // if (propertyDetail!.category == "PG")
                        //   Padding(
                        //     padding: const EdgeInsets.symmetric(
                        //         horizontal: 12.0, vertical: 5),
                        //     child: Row(
                        //       mainAxisAlignment: MainAxisAlignment.start,
                        //       crossAxisAlignment: CrossAxisAlignment.start,
                        //       children: [
                        //         Text(
                        //           "PG type : ${propertyDetail!.preferredGender

                        //           }",
                        //           style: AppTextStyles.rentLabel,
                        //         ),
                        //       ],
                        //     ),
                        //   ),
                        // if (propertyDetail!.category == "PG") Divider(),

                        // SizedBox(
                        //   height: 10,
                        // ),

                        if (propertyDetail!.propertyVerifications.isNotEmpty &&
                            propertyDetail!
                                    .propertyVerifications.first.status ==
                                1)
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 5.0),
                            child: Text(
                              'Owner Info',
                              style: AppTextStyles.heading16,
                            ),
                          ),
                        if (propertyDetail!.propertyVerifications.isNotEmpty &&
                            propertyDetail!
                                    .propertyVerifications.first.status ==
                                1)
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 5.0),
                            child: Card(
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.orange),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Color(
                                      0xffFFE6C3), // Light orange background
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    CircleAvatar(
                                      radius: 30,
                                      backgroundColor: Colors.blue.shade100,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(30),
                                        child: CachedNetworkImage(
                                          imageUrl: propertyDetail!
                                                  .user!.profileimages ??
                                              "",
                                          fit: BoxFit.fitWidth,
                                          width: 55,
                                          errorWidget: (context, url, error) =>
                                              Icon(
                                            Icons.person,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "${propertyDetail!.user!.name ?? ""}",
                                            style: GoogleFonts.nunito(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black,
                                            ),
                                          ),
                                          // const SizedBox(height: 4),
                                          // Text(
                                          //   "Mail: ${propertyDetail!.user!.email ?? ""}",
                                          //   style: GoogleFonts.nunito(
                                          //     fontSize: 12,
                                          //     fontWeight: FontWeight.w500,
                                          //     color: Color(0xff262626),
                                          //   ),
                                          // ),
                                          const SizedBox(height: 2),
                                          Text(
                                            "Ph: +91${propertyDetail!.user!.mobileNo ?? ""}",
                                            style: GoogleFonts.nunito(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0xff262626),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: Image.asset(
                                        'assets/whatsapp_images.png', // Use your WhatsApp icon asset
                                        width: 30,
                                        height: 30,
                                      ),
                                      onPressed: () {
                                        _openWhatsAppChat(
                                            '91${propertyDetail!.user!.mobileNo}');
                                      },
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        _makePhoneCall(
                                            '${propertyDetail!.user!.mobileNo}');
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.orange,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 12),
                                      ),
                                      child: const Text("Call now"),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                        // if (propertyDetail!.propertyVerifications.isNotEmpty &&
                        //     propertyDetail!.propertyVerifications.first.status ==
                        //         1)
                        //   Divider(),
                        if (propertyDetail!.propertyVerifications.isNotEmpty &&
                            propertyDetail!
                                    .propertyVerifications.first.status ==
                                1)
                          SizedBox(
                            height: 10,
                          ),
                        // if (propertyDetail!.propertyVerifications.isEmpty)
                        //   Divider(),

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
                        // SvgPicture.network(
                        //   overviewItems![index].icon!,
                        //   height: 25,
                        //   width: 22,
                        // ),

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
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 8),
                            decoration: BoxDecoration(
                              border: Border.all(color: Color(0xFFEBF0FF)),
                              borderRadius: BorderRadius.circular(8),
                              color: Color(0xFFEBF0FF),
                            ),
                            height: 60, // or adjust based on your content
                            child: overviewItems == null ||
                                    overviewItems!.isEmpty ||
                                    overviewItems!.every((list) => list.isEmpty)
                                ? Center(
                                    child: Text(
                                      "No amenities available.",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 16,
                                      ),
                                    ),
                                  )
                                : ListView(
                                    scrollDirection: Axis.horizontal,
                                    children: overviewItems!
                                        .expand((innerList) => innerList)
                                        .map((item) {
                                      return Container(
                                        margin: const EdgeInsets.only(right: 8),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: Color(0xFFC4D1FF)),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                          color: const Color(0xFFF8F9FC),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SvgPicture.network(
                                              item.icon!,
                                              height: 20,
                                              width: 20,
                                            ),
                                            const SizedBox(width: 3.0),
                                            Text(
                                              item.name!,
                                              style:
                                                  AppTextStyles.properptyType,
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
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
                        //ivider(),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 15.0, vertical: 5.0),
                          child: Text(
                            'Nearby facilities',
                            style: AppTextStyles.heading16,
                          ),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Padding(
                          padding:
                              const EdgeInsets.only(left: 5.0, bottom: 0.0),
                          child: Container(
                            height: 50,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: nearbyPlaces.length,
                              separatorBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 18.0),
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
                                  'Accessibility Options',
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
                                          : phisically_challenged__urlList
                                              .length,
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
                            'Address & Map Location',
                            style: AppTextStyles.heading16,
                          ),
                        ),

                        if (propertyDetail!.propertyVerifications.isNotEmpty &&
                            propertyDetail!
                                    .propertyVerifications.first.status ==
                                1)
                          Container(
                            height: 80,
                            // color: Color(0xFFFFE6C3),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 8),

                            child: Stack(
                              children: [
                                propertyDetail!.location.landmark != null &&
                                        propertyDetail!
                                            .location.landmark!.isNotEmpty
                                    ? Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Container(
                                          width:
                                              MediaQuery.of(context).size.width,
                                          // margin: const EdgeInsets.only(top: 8),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 10),
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              color: Color(0xFFFFE6C3)), //
                                          child: Padding(
                                            padding:
                                                const EdgeInsets.only(top: 10),
                                            child: Text(
                                              "Landmark : ${propertyDetail!.location.landmark}",
                                              style: GoogleFonts.nunito(
                                                  color: Colors.black87,
                                                  fontSize: 12),
                                            ),
                                          ),
                                        ),
                                      )
                                    : SizedBox.shrink(),
                                Container(
                                  width: MediaQuery.of(context).size.width,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 10),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      boxShadow: [
                                        BoxShadow(
                                            color: Colors.orange.shade50,
                                            blurRadius: 6)
                                      ],
                                      color: Colors.orange.shade50),
                                  child: Text(
                                    "${propertyDetail!.location.address},${propertyDetail!.location.street}, ${propertyDetail!.location.area}, ${propertyDetail!.location.city} - ${propertyDetail!.location.pincode}",
                                    style: GoogleFonts.nunito(
                                        color: Colors.black, fontSize: 12),
                                  ),
                                ),
                                // Container()
                              ],
                            ),
                          )
                        else
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 8),
                            child: Wrap(
                              spacing:
                                  //  propertyDetail!
                                  //             .propertyVerifications.isNotEmpty &&
                                  //         propertyDetail!.propertyVerifications.first
                                  //                 .status ==
                                  //             1
                                  //     ? 0
                                  //     :
                                  4,
                              runSpacing: 0,
                              children: [
                                Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 10),
                                    decoration: BoxDecoration(
                                      color:
                                          //  propertyDetail!.propertyVerifications
                                          //             .isNotEmpty &&
                                          //         propertyDetail!.propertyVerifications
                                          //                 .first.status ==
                                          //             1
                                          //     ? Color(0xFFFFE6C3)
                                          //     :
                                          Colors.grey.shade200, // light grey
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child:
                                        //  propertyDetail!
                                        //             .propertyVerifications.isNotEmpty &&
                                        //         propertyDetail!.propertyVerifications
                                        //                 .first.status ==
                                        //             1
                                        // ?
                                        Text(
                                      " ${propertyDetail!.location.street}, ${propertyDetail!.location.area}, ${propertyDetail!.location.city} - ${propertyDetail!.location.pincode}",
                                      style: GoogleFonts.nunito(
                                          color: Colors.black, fontSize: 12),
                                    )
                                    //     :
                                    //     Text(
                                    //   "${propertyDetail!.location.area}, ${propertyDetail!.location.city}",
                                    //   style: GoogleFonts.nunito(
                                    //       color: Colors.black, fontSize: 12),
                                    // ),
                                    ),
                                if (propertyDetail!.location.landmark != null &&
                                    propertyDetail!
                                        .location.landmark!.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 10),
                                    decoration: BoxDecoration(
                                      color:

                                          //  propertyDetail!.propertyVerifications
                                          //             .isNotEmpty &&
                                          //         propertyDetail!
                                          //                 .propertyVerifications
                                          //                 .first
                                          //                 .status ==
                                          //             1
                                          //     ? Colors.orange.shade50
                                          //     :

                                          Colors.blue.shade100, // light blue
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      "Landmark : ${propertyDetail!.location.landmark}",
                                      style: GoogleFonts.nunito(
                                          color: Colors.black87, fontSize: 12),
                                    ),
                                  ),
                              ],
                            ),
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
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Container(
                            height: MediaQuery.sizeOf(context).height * 0.25,
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(
                                color: Colors.white,
                                // border: Border.all(
                                //     color:
                                //         AppColors.secondary_color.withOpacity(0.3),
                                //     width: 3),
                                borderRadius:
                                    BorderRadius.all(Radius.circular(0))),
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(0)),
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
                                        propertyDetail!.propertyVerifications[0]
                                                .status ==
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
                        ),
                        if (propertyDetail!.description != null &&
                            propertyDetail!.description
                                    .toString()
                                    .trim()
                                    .length >
                                0)
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 15.0, vertical: 5.0),
                            child: Text(
                              'Owner’s note :',
                              style: AppTextStyles.properptyName,
                            ),
                          ),
                        if (propertyDetail!.description != null &&
                            propertyDetail!.description
                                    .toString()
                                    .trim()
                                    .length >
                                0)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 15.0, vertical: 0),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                // The main container with the description
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Color(
                                        0xFFF3F1FF), // Light purple background
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  padding: const EdgeInsets.all(12),
                                  child: Text(
                                    propertyDetail!.description!,
                                    style: GoogleFonts.nunito(
                                      color: Colors.black,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                // Quotation mark floating outside top-right corner
                                Positioned(
                                    top: -10,
                                    right: 10,
                                    child: SvgPicture.asset(
                                      'assets/Quotation.svg',
                                      width: 15,
                                      height: 15,
                                      color: Colors.indigo[900], // Dark blue
                                    )
                                    // Text(
                                    //   ',,',
                                    //   style: TextStyle(
                                    //     fontSize: 28,
                                    //     fontWeight: FontWeight.bold,
                                    //     color: Colors.indigo[900], // Dark blue
                                    //   ),
                                    // ),
                                    ),
                              ],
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
                              'Reviews from previous tenants',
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
                                      if (propertyDetail!.reviews.length - 1 !=
                                          i)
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
      ),
    );
  }

  void _makePhoneCall(String number) async {
    String phoneNumber = 'tel:+91$number'; // Replace with your phone number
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

  Widget _infoTile(String title, String subtitle, String image) {
    return Container(
      padding: EdgeInsets.all(5),
      decoration: _boxDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(image, height: 20, width: 20),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.properptyName),
              Text(subtitle,
                  style: GoogleFonts.nunito(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF3D2C0A),
                  )),
            ],
          ),
        ],
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      color: Colors.white, // light yellowish
      border: Border.all(color: Color(0xFFE2C36C)),
    );
  }

  String formatFoodCategory(String category) {
    final items = category
        .toLowerCase()
        .split(',')
        .map((e) => e.trim())
        .toSet(); // Removes duplicates

    final hasVeg = items.contains('veg');
    final hasNonVeg = items.contains('non-veg');

    if (hasVeg && hasNonVeg) {
      return 'Veg / Non-Veg';
    } else if (hasVeg) {
      return 'Veg';
    } else if (hasNonVeg) {
      return 'Non-Veg';
    } else {
      return category; // fallback to original if unrecognized
    }
  }

  void _openWhatsAppChat(String phoneNumber) async {
    final url = Uri.parse("https://wa.me/$phoneNumber");
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not open WhatsApp")),
      );
    }
  }

  static Future<void> showAccountConfirmationDialog1({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onAccountSetup,
    required VoidCallback onQrCodeSetup,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: GoogleFonts.nunito(
                color: Colors.black, fontSize: 20, fontWeight: FontWeight.w400),
          ),
          content: Text(
            content,
            style: GoogleFonts.nunito(color: Colors.black),
          ), // Text(content,),
          actions: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop(); // Close the dialog
                    onQrCodeSetup(); // Call the onDelete callback
                  },
                  child: Container(
                    height: 50,
                    width: 100,
                    decoration: BoxDecoration(
                        //color: AppColors.primary_color,
                        border: Border.all(
                            color: AppColors.secondary_color, width: 1.5),
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(
                        'QR Code',
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondary_color,
                            fontSize: 16),
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop(); // Close the dialog
                    onAccountSetup(); // Call the onDelete callback
                  },
                  child: Container(
                    height: 50,
                    width: 100,
                    decoration: BoxDecoration(
                        //color: AppColors.secondary_color,
                        border: Border.all(
                            color: AppColors.secondary_color, width: 1.5),
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(
                      child: Text(
                        'Form',
                        style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w500,
                            color: AppColors.secondary_color,
                            fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class NewReviewContainer extends StatelessWidget {
  const NewReviewContainer({
    super.key,
    required this.image,
    required this.name,
    required this.rating,
    required this.review,
    required this.editable,
  });

  final String image;
  final String name;
  final double rating;
  final String review;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  width: 60,
                  height: 60,
                  color: Colors.grey[300],
                  child:
                      // CachedNetworkImage(
                      //   imageUrl: image,
                      //   fit: BoxFit.cover,
                      //   placeholder: (context, url) =>
                      //       const CircularProgressIndicator(),
                      //   errorWidget: (context, url, error) =>
                      //       const Icon(Icons.person),
                      // ),
                      CachedNetworkImage(
                    fit: BoxFit.cover,
                    // width: 73,
                    // height: 73,
                    imageUrl:
                        "${image}?v=${DateTime.now().millisecondsSinceEpoch}",
                    errorWidget: (context, url, error) => CircleAvatar(
                        radius: 58,
                        //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                        backgroundImage: AssetImage('assets/guest_profile.png')
                            as ImageProvider),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.rentLabel,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: List.generate(5, (index) {
                        if (index < rating.floor()) {
                          return const Icon(Icons.star,
                              color: Colors.amber, size: 20);
                        } else if (index == rating.floor() &&
                            rating % 1 >= 0.5) {
                          return const Icon(Icons.star_half,
                              color: Colors.amber, size: 20);
                        } else {
                          return const Icon(Icons.star_border,
                              color: Colors.amber, size: 20);
                        }
                      }),
                    ),
                  ],
                ),
              ),
              if (editable)
                InkWell(
                  onTap: () {
                    // Edit action
                  },
                  child: const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.edit_square,
                      color: Colors.blueGrey,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              review,
              textAlign: TextAlign.left,
              style: GoogleFonts.nunito(
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FeatureCard1 extends StatelessWidget {
  final String icon;
  final String label;
  final String type;
  const FeatureCard1(
      {required this.icon, required this.label, required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 75,
      padding: EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.orange),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            //mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // label.isNotEmpty || label != ''
              //     ? SvgPicture.asset(icon,
              //         height: 14, width: 14, color: Color(0XFFF3751C))
              //     :
              SvgPicture.asset(
                icon,
                height: 18,
                width: 16,
              ),
              SizedBox(width: 4),
              Text(label,
                  style: TextStyle(
                      fontSize: 12.px,
                      color: Colors.black,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          //SizedBox(height: 4),
          Text(type, style: TextStyle(fontSize: 12.px, color: Colors.black)),
        ],
      ),
    );
  }
}

class _featureChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _featureChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F3FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.indigo),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.indigo,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class FeatureCardCommerical extends StatelessWidget {
  final String icon;
  final String label;
  final String type;
  const FeatureCardCommerical(
      {required this.icon, required this.label, required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 55,
      height: 92,
      padding: EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Color(0XFF9BB1FF)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          SvgPicture.asset(
            icon,
            height: 40,
            width: 16,
            //color: Colors.amber,
          ),
          //SizedBox(height: 4),
          label.isNotEmpty || label != ''
              ? Text(label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12.px,
                      color: Colors.black,
                      fontWeight: FontWeight.bold))
              : SizedBox.shrink(),
          Text(type,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 10.px,
                  color: Colors.black,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
