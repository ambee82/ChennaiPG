import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/imageconstants.dart';
import 'package:who_we/modal/ratingsCategoryModal.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/custom_dialog_box.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/widgets/customLoader.dart';

class PostRatings extends StatefulWidget {
  final String propertyImage;
  final String propertyType;
  final String shortName;
  final String area;
  final String city;
  final int enrollmentId;
  final int userType;
  final Enrolling enrollData;
  final String size;
  const PostRatings(
      {super.key,
      required this.propertyImage,
      required this.propertyType,
      required this.shortName,
      required this.area,
      required this.city,
      required this.enrollmentId,
      required this.userType,
      required this.enrollData,
      required this.size});

  @override
  State<PostRatings> createState() => _PostRatingsState();
}

class _PostRatingsState extends State<PostRatings> {
  bool isRated = false;
  double ratings = 0.0;
  bool _isLoading = false;
  List<Category> ratingCategory = [];
  List<Subcategory> selectedSubcategories = [];
  Enrollment? userdetail;
  bool _showSubCategoriesList = false;
  Map<int, bool> selectedCheckboxes = {};
  final TextEditingController _commentController = TextEditingController();
  String categoryName = '';
  double baseRating = 0.0;
  double finalRating = 0.0;
  double currentRating = 0.0;
  bool isLoading = false;
  String selectedQuarter = "Q1"; // default selected
  String title = '';

  double previousRoundedRating = 0.0;

  bool _isUpdatingFromFinalRating = false;

  List<Quater>? quarter;

  @override
  void initState() {
    super.initState();
    getRatingsCategory();
  }

  void getRatingsCategory() async {
    setState(() {
      isLoading = true;
    });

    var apiResult = await WebService.getRatingsCategory(widget.enrollmentId);
    if (apiResult.statuscode == 200) {
      setState(() {
        ratingCategory = apiResult.data!.category;
        userdetail = apiResult.data!.enrollment.first;
        quarter = apiResult.data!.quater;
        isLoading = false;
      });
    }
  }

  void updateSelectedSubcategories(double rating) {
    if (ratingCategory.isNotEmpty) {
      final datum = ratingCategory.firstWhere(
          (d) => d.starRating == rating.toInt(),
          orElse: () => Category(
              id: 0,
              starRating: 0,
              category: '',
              subcategories: [],
              title: ''));
      setState(() {
        selectedSubcategories = datum.subcategories;
        categoryName = datum.category!;
        title = datum.title!;
        selectedCheckboxes = {
          for (var subcategory in selectedSubcategories) subcategory.id!: true
        };
        updateFinalRating();
      });
    }
  }

//   void updateFinalRating() {
//   int selectedCount = selectedCheckboxes.values.where((v) => v).length;
//   double extraRating = (selectedCount > 0 ? selectedCount : 0) * 0.2;
//   double calculatedFinal = baseRating + extraRating;
//   setState(() {
//     finalRating = double.parse(calculatedFinal.toStringAsFixed(1));
//     currentRating = finalRating + 1; // Because RatingBar starts from 1
//   });
// }

  void updateFinalRating() {
    int selectedCount = selectedCheckboxes.values.where((v) => v).length;

    // If nothing selected, drop the rating by 1
    if (selectedCount == 0) {
      baseRating = baseRating - 1;
      if (baseRating < 0) baseRating = 0;
    }

    double extraRating = selectedCount * 0.2;
    double calculatedFinal = baseRating + extraRating;

    double newFinalRating = double.parse(calculatedFinal.toStringAsFixed(1));
    double newRoundedRating = newFinalRating.ceilToDouble();

    setState(() {
      finalRating = newFinalRating;
      currentRating = finalRating + 1;
    });

    if (newRoundedRating != previousRoundedRating) {
      previousRoundedRating = newRoundedRating;
      _isUpdatingFromFinalRating = true;
      updateSelectedSubcategories(newRoundedRating);
      _isUpdatingFromFinalRating = false;
    }
  }

  _submitOwnerRatings() async {
    List<int> selectedSubcategoryIds = selectedCheckboxes.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();
    setState(() {
      _isLoading = true;
    });

    await WebService.submitOwnerRatings(
            context,
            widget.enrollmentId,
            1,
            finalRating,
            selectedSubcategories.isNotEmpty
                ? selectedSubcategories.first.categoryId!
                : 0,
            selectedSubcategoryIds,
            _commentController.text)
        .then((value) {
      if (value == 200) {
        // showDialog(
        //   context: context,
        //   builder: (BuildContext context) => RatingsSubmitted(
        //     onTap: () {
        // Navigator.push(
        //     context,
        //     MaterialPageRoute(
        //         builder: (context) => NewDashBoard(
        //             isRegistered: true, isTenant: false, isOwner: true)));
        //     },
        //   ),
        // );
        showModalBottomSheet(
          backgroundColor: Colors.transparent,
          isDismissible: false,
          enableDrag: false,
          context: context,
          builder: (context) {
            return CustomDialogBox(
                isRegister: true,
                title1: 'Thanks!',
                title2: '',
                subtitle: 'Your rating has been submitted successfully.',
                btnName: 'Okay',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => NewDashBoard(
                              isRegistered: true,
                              isTenant: false,
                              isOwner: true)));
                },
                icon: Icon(
                  Icons.check,
                  color: Colors.white,
                ),
                color: Colors.green,
                singleBtn: true);
          },
        );
      }
    });
  }

  _submitTenantRatings() async {
    List<int> selectedSubcategoryIds = selectedCheckboxes.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();
    setState(() {
      _isLoading = true;
    });

    await WebService.submitTenantRatings(
            context,
            widget.enrollmentId,
            1,
            finalRating,
            selectedSubcategories.isNotEmpty
                ? selectedSubcategories.first.categoryId!
                : 0,
            selectedSubcategoryIds,
            _commentController.text)
        .then((value) {
      if (value == 200) {
        // showDialog(
        //   context: context,
        //   builder: (BuildContext context) => RatingsSubmitted(
        //     onTap: () {
        // Navigator.push(
        //     context,
        //     MaterialPageRoute(
        //         builder: (context) => NewDashBoard(
        //             isRegistered: true, isTenant: true, isOwner: false)));
        //     },
        //   ),
        // );
        showModalBottomSheet(
            backgroundColor: Colors.transparent,
            isDismissible: false,
            enableDrag: false,
            context: context,
            builder: (context) {
              return CustomDialogBox(
                  isRegister: true,
                  title1: 'Thanks!',
                  title2: '',
                  subtitle: 'Your rating has been submitted successfully.',
                  btnName: 'Okay',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => NewDashBoard(
                                isRegistered: true,
                                isTenant: true,
                                isOwner: false)));
                  },
                  icon: Icon(
                    Icons.check,
                    color: Colors.white,
                  ),
                  color: Colors.green,
                  singleBtn: true);
            });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    double widthPadding = MediaQuery.of(context).size.width;
    double heightPadding = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBarHeader(
          // isBottomMenu: true,
          ),
      body: isLoading
          ? CustomLoader()
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: widthPadding * 0.02),
              child: Column(
                children: [
                  SizedBox(
                    height: 12,
                  ),
                  Text(
                    'Ratings & Reviews',
                    textScaler: TextScaler.linear(1.2),
                    style: AppTextStyles.properptyName,
                  ),
                  SizedBox(
                    height: heightPadding * 0.02,
                  ),
                  // Container(
                  //   //padding: EdgeInsets.all(widthPadding * 0.04),
                  //   decoration: BoxDecoration(
                  //       color: Colors.white,
                  //       borderRadius: BorderRadius.circular(12)),
                  //   child: Stack(
                  //     alignment: Alignment.centerLeft,
                  //     children: [
                  //       ClipRRect(
                  //         borderRadius: BorderRadius.circular(12),
                  //         child: Container(
                  //           width: double.infinity,
                  //           height: heightPadding * 0.24,
                  //           child: CachedNetworkImage(
                  //             imageUrl: "${widget.propertyImage}",
                  //             // height: 286.0,
                  //             width: MediaQuery.of(context).size.width,
                  //             fit: BoxFit.fill,
                  //             placeholder: (context, url) =>
                  //                 CircularProgressIndicator(),
                  //             errorWidget: (context, url, error) =>
                  //                 Icon(Icons.person),
                  //           ),
                  //         ),
                  //       ),
                  //       Positioned(
                  //         bottom: 10,
                  //         child: Container(
                  //           width: MediaQuery.of(context).size.width * 0.9 ,
                  //           margin: EdgeInsets.symmetric(horizontal: 10),
                  //           padding: EdgeInsets.symmetric(
                  //               vertical: 8, horizontal: 16),
                  //           decoration: BoxDecoration(
                  //               borderRadius: BorderRadius.circular(8),
                  //               color: Colors.black.withOpacity(0.57)),
                  //           child: Column(
                  //             crossAxisAlignment: CrossAxisAlignment.start,
                  //             children: [
                  //               Row(
                  //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //                 children: [
                  //                   Text('${userdetail!.property!.propertyName}',
                  //                   textScaler: TextScaler.linear(1.10),
                  //                   style: AppTextStyles.buttonWhite16Bold),
                  //                         Text('${widget.size}',
                  //                   textScaler: TextScaler.linear(1.10),
                  //                   style: AppTextStyles.rentWhite),

                  //                 ],
                  //               ),
                  //                   Row(
                  //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //                 crossAxisAlignment: CrossAxisAlignment.start,
                  //                 children: [
                  //                    Text(
                  //                   '${userdetail!.property!.location!.street},${userdetail!.property!.location!.city},\n${userdetail!.property!.location!.state}.',
                  //                   textScaler: TextScaler.linear(1.0),
                  //                   maxLines: 3,
                  //                   overflow: TextOverflow.ellipsis,
                  //                   style: AppTextStyles.rentWhite),
                  //                         Text('${widget.propertyType}',
                  //                   textScaler: TextScaler.linear(1.10),
                  //                   style: AppTextStyles.rentWhite),

                  //                 ],
                  //               ),
                  //               SizedBox(height: heightPadding * .006),
                  //             ],
                  //           ),
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),

                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,

                      ///const Color(0xFFF4F4FE),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start, // Align children at the top
                      children: [
                        // Property Image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 105,
                            height: 105,
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: AppColors.secondary_color,
                                  width: 1.5,
                                ),
                                left: BorderSide(
                                  color: AppColors.secondary_color,
                                  width: 1.5,
                                ),
                                right: BorderSide(
                                  color: AppColors.secondary_color,
                                  width: 1.5,
                                ),
                                bottom: BorderSide.none,
                              ),
                            ),
                            child:
                             CachedNetworkImage(
                              imageUrl: "${widget.propertyImage}",
                              fit: BoxFit.cover,
                              placeholder: (context, url) =>
                                  const CircularProgressIndicator(),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Text Content Column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Property Name and Icon
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    '${userdetail!.property!.propertyName}',
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  SvgPicture.asset(
                                    'assets/home.svg',
                                    height: 16,
                                    width: 16,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),

                              // Location
                              Text(
                                '${userdetail!.property!.location!.street}, ${userdetail!.property!.location!.city}, ${userdetail!.property!.location!.state} - ${userdetail!.property!.location!.pincode}',
                                style: GoogleFonts.nunito(
                                  fontSize:
                                      10, // Removed .px assuming it's a custom extension
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xff333333),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),

                              // Owner Card
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 5),
                                decoration: BoxDecoration(
                                  color: widget.userType == 0
                                      ? const Color(0xFFCDD6FF)
                                      : const Color(0xFFFFE9CB),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        // Avatar or Emoji
                                        CircleAvatar(
                                          radius: 20,
                                          backgroundColor:
                                              Colors.grey.withOpacity(0.75),
                                          child: CircleAvatar(
                                            radius: 18,
                                            backgroundColor: AppColors
                                                .secondary_color
                                                .withOpacity(0.8),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(45),
                                              child: 
                                              CachedNetworkImage(
          fit: BoxFit.fitWidth,
          // width: 73,
          // height: 73,
          imageUrl:
              "${userdetail!.owner!.profileImages ?? ""}",
          errorWidget: (context, url, error) =>     CircleAvatar(
                                radius: 58,
                                //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                                backgroundImage:  AssetImage('assets/guest_profile.png') as ImageProvider
                              ),
        ),
                                              // CachedNetworkImage(
                                              //   imageUrl:
                                              //       "${userdetail!.owner!.profileImages ?? ""}",
                                              //   fit: BoxFit.fitWidth,
                                              //   errorWidget:
                                              //       (context, url, error) =>
                                              //           const Icon(
                                              //     Icons.person,
                                              //     color: Colors.white,
                                              //   ),
                                              // ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        // Owner Info
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "${userdetail!.owner!.firstName} ${userdetail!.owner!.lastName}",
                                              style: AppTextStyles.heading16,
                                            ),
                                            Text(
                                              widget.userType == 0
                                                  ? "Tenant"
                                                  : "Property owner",
                                              style: GoogleFonts.nunito(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xff333333),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    SvgPicture.asset(
                                      widget.userType == 0
                                          ? "assets/tenant.svg"
                                          : "assets/owner_profile.svg",
                                      width: 40,
                                      height: 50,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Container(
                  //   padding:
                  //       const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  //   decoration: BoxDecoration(
                  //     color: Color(0xFFF4F4FE),
                  //     borderRadius: BorderRadius.circular(16),
                  //   ),
                  //   child: Row(
                  //     children: [
                  //       // Property Image
                  //       ClipRRect(
                  //         borderRadius: BorderRadius.circular(8),
                  //         child: Container(
                  //           width: 105,
                  //           height: 97,
                  //           decoration: BoxDecoration(
                  //             border: Border(
                  //               top: BorderSide(
                  //                 color: AppColors.secondary_color,
                  //                 width: 1.5,
                  //               ),
                  //               left: BorderSide(
                  //                 color: AppColors.secondary_color,
                  //                 width: 1.5,
                  //               ),
                  //               right: BorderSide(
                  //                 color: AppColors.secondary_color,
                  //                 width: 1.5,
                  //               ),
                  //               bottom: BorderSide.none, // No bottom border
                  //             ),
                  //           ),
                  //           child: CachedNetworkImage(
                  //             imageUrl: "${widget.propertyImage}",
                  //             fit: BoxFit.cover,
                  //             placeholder: (context, url) =>
                  //                 CircularProgressIndicator(),
                  //             errorWidget: (context, url, error) =>
                  //                 Icon(Icons.error),
                  //           ),
                  //         ),
                  //       ),
                  //       SizedBox(width: 10),

                  //       // Text Content Column
                  //       Expanded(
                  //         child: Column(
                  //           crossAxisAlignment: CrossAxisAlignment.start,
                  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //           children: [
                  //             // Property Name and Icon
                  //             Expanded(
                  //               child: Row(
                  //                 mainAxisAlignment: MainAxisAlignment.start,
                  //                 children: [
                  //                   Text('${userdetail!.property!.propertyName}',
                  //                       style: GoogleFonts.nunito(
                  //                         fontWeight: FontWeight.w600,
                  //                         fontSize: 16,
                  //                         color: Colors.black,
                  //                       )),
                  //                   SizedBox(width: 4),
                  //                   Expanded(
                  //                     child: SvgPicture.asset(
                  //                       'assets/home.svg',
                  //                       height: 16,
                  //                       width: 16,
                  //                     ),
                  //                   )
                  //                 ],
                  //               ),
                  //             ),

                  //             // SizedBox(height: 4),

                  //             // Location
                  //             Expanded(
                  //               child: Text(
                  //                 '${userdetail!.property!.location!.street}, ${userdetail!.property!.location!.city}, ${userdetail!.property!.location!.state} - ${userdetail!.property!.location!.pincode}',
                  //                 style: GoogleFonts.nunito(
                  //                   fontSize: 10.px,
                  //                   fontWeight: FontWeight.w700,
                  //                   color: Color(0xff333333),
                  //                 ),
                  //                 maxLines: 2,
                  //                 overflow: TextOverflow.ellipsis,
                  //               ),
                  //             ),

                  //             // SizedBox(height: 8),

                  //             // Owner Card
                  //             // Stack(
                  //             //   children: [
                  //                 Expanded(
                  //                   child: Container(
                  //                     padding: const EdgeInsets.symmetric(
                  //                         horizontal: 8, vertical: 5),
                  //                     decoration: BoxDecoration(
                  //                       color: Color(0xFFFFE9CB),
                  //                       borderRadius: BorderRadius.circular(12),
                  //                     ),
                  //                     child: Row(
                  //                         mainAxisAlignment:
                  //                               MainAxisAlignment.spaceBetween,
                  //                       children: [
                  //                         Row(
                  //                           mainAxisAlignment:
                  //                               MainAxisAlignment.spaceBetween,
                  //                           // crossAxisAlignment: CrossAxisAlignment.center,
                  //                           children: [
                  //                             // Avatar or Emoji
                  //                             CircleAvatar(
                  //                               radius: 20,
                  //                               backgroundColor:
                  //                                   Colors.grey.withOpacity(0.75),
                  //                               child: CircleAvatar(
                  //                                 radius: 30,
                  //                                 backgroundColor: AppColors
                  //                                     .secondary_color
                  //                                     .withOpacity(0.8),
                  //                                 // backgroundImage: CachedNetworkImageProvider(url),
                  //                                 child: ClipRRect(
                  //                                   borderRadius:
                  //                                       BorderRadius.circular(45),
                  //                                   child: CachedNetworkImage(
                  //                                     imageUrl:
                  //                                         "${userdetail!.owner!.profileImages ?? ""}",
                  //                                     fit: BoxFit.fitWidth,
                  //                                     errorWidget:
                  //                                         (context, url, error) =>
                  //                                             Icon(
                  //                                       Icons.person,
                  //                                       color: Colors.white,
                  //                                     ),
                  //                                   ),
                  //                                 ),
                  //                               ),
                  //                             ),
                  //                             SizedBox(width: 8),
                  //                             // Owner Info
                  //                             Expanded(
                  //                               child: Column(
                  //                                 crossAxisAlignment:
                  //                                     CrossAxisAlignment.start,
                  //                                 children: [
                  //                                   Text(
                  //                                       "${userdetail!.owner!.firstName} ${userdetail!.owner!.lastName}",
                  //                                       style:
                  //                                           AppTextStyles.heading16),
                  //                                   Text(
                  //                                     widget.userType == 0
                  //                                         ? "Tenant"
                  //                                         : "Property owner",
                  //                                     style: GoogleFonts.nunito(
                  //                                       fontSize: 10.px,
                  //                                       fontWeight: FontWeight.w700,
                  //                                       color: Color(0xff333333),
                  //                                     ),
                  //                                   ),
                  //                                 ],
                  //                               ),
                  //                             ),
                  //                             //SizedBox(width: 4),
                  //                           ],
                  //                         ),
                  //                         SvgPicture.asset(
                  //                       "assets/owner_profile.svg",
                  //                       width: 40,
                  //                       height: 50,
                  //                     )
                  //                       ],
                  //                     ),
                  //                   ),
                  //                 ),
                  //                 // Positioned(
                  //                 //   bottom: 0,
                  //                 //   right: 0,
                  //                 //   child: SvgPicture.asset(
                  //                 //     "assets/owner_profile.svg",
                  //                 //     width: 40,
                  //                 //     height: 50,
                  //                 //   ),
                  //                 // ),
                  //             //   ],
                  //             // ),
                  //           ],
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),

                  SizedBox(
                    height: 5,
                  ),
                  Divider(),
                  // Align(
                  //   alignment: Alignment.centerLeft,
                  //   child: Padding(
                  //     padding: const EdgeInsets.only(bottom: 10),
                  //     child: Text(
                  //         widget.userType == 0 ? "Tenant info" : "Owner info",
                  //         style: AppTextStyles.properptyName),
                  //   ),
                  // ),
                  // Row(
                  //   children: [
                  //     CircleAvatar(
                  //       radius: 40,
                  //       backgroundColor: Colors.grey.withOpacity(0.75),
                  //       child: CircleAvatar(
                  //         radius: 35,
                  //         backgroundColor:
                  //             AppColors.secondary_color.withOpacity(0.8),
                  //         // backgroundImage: CachedNetworkImageProvider(url),
                  //         child: ClipRRect(
                  //           borderRadius: BorderRadius.circular(45),
                  //           child: CachedNetworkImage(
                  //             imageUrl:
                  //                 "${userdetail!.owner!.profileImages ?? ""}",
                  //             fit: BoxFit.fitWidth,
                  //             errorWidget: (context, url, error) => Icon(
                  //               Icons.person,
                  //               color: Colors.white,
                  //             ),
                  //           ),
                  //         ),
                  //       ),
                  //     ),

                  //     // CircleAvatar(
                  //     //   radius: 40,
                  //     //   backgroundColor: Colors.grey[200],
                  //     //   child: CachedNetworkImage(
                  //     //     imageUrl: userdetail!.owner!.profileImages,
                  //     //     fit: BoxFit.fill,
                  //     //     placeholder: (context, url) => CircularProgressIndicator(),
                  //     //     errorWidget: (context, url, error) => Icon(Icons.person),
                  //     //   ),
                  //     // ),
                  //     SizedBox(
                  //       width: 10,
                  //     ),
                  //     Column(
                  //       crossAxisAlignment: CrossAxisAlignment.start,
                  //       children: [
                  //         Text(
                  //             "${userdetail!.owner!.firstName} ${userdetail!.owner!.lastName}",
                  //             style: AppTextStyles.userDetails),
                  //         Text("${userdetail!.owner!.email}",
                  //             style: AppTextStyles.userDetails),
                  //         Text("${userdetail!.owner!.mobileNo}",
                  //             style: AppTextStyles.userDetails),
                  //             //          Text("${userdetail!.owner!.id}",
                  //             // style: GoogleFonts.nunito(
                  //             //     fontWeight: FontWeight.w800,
                  //             //     color: Colors.black.withOpacity(.5))),
                  //         Text(
                  //             "${userdetail!.owner!.city}, ${userdetail!.owner!.state}",
                  //             style: AppTextStyles.userDetails)
                  //       ],
                  //     )
                  //   ],
                  // ),
                  // Divider(),

                  // Container(
                  //   decoration: BoxDecoration(
                  //       color: Colors.white,
                  //       borderRadius: BorderRadius.circular(8.0)),
                  //   padding: EdgeInsets.symmetric(vertical: 10),
                  //   child: Column(
                  //     children: [
                  //       Center(
                  //         child: Text(' Please Rate Your Experience!!!',
                  //             textScaler: TextScaler.linear(1.30),
                  //             style: AppTextStyles.paragraph14Black),
                  //       ),
                  //       SizedBox(
                  //         height: 60,
                  //         child: Center(
                  // child: RatingBar.builder(
                  //   initialRating: 0.0,
                  //   minRating: 1,
                  //   direction: Axis.horizontal,
                  //   allowHalfRating: false,
                  //   itemCount: 5,
                  //   itemPadding:
                  //       EdgeInsets.symmetric(horizontal: 4.0),
                  //   itemBuilder: (context, _) => Icon(
                  //     Icons.star,
                  //     color: Colors.amber,
                  //   ),
                  //   onRatingUpdate: (rating) {
                  //     setState(() {
                  //       baseRating = rating - 1;
                  //       updateSelectedSubcategories(rating);
                  //     });
                  //     if (rating == 0.0) {
                  //       setState(() {
                  //         _showSubCategoriesList = false;
                  //       });
                  //     } else {
                  //       _showSubCategoriesList = true;
                  //     }
                  //   },
                  // ),
                  //         ),
                  //       ),
                  //       Center(
                  //         child: Container(
                  //           padding: EdgeInsets.symmetric(
                  //               horizontal: widthPadding * .02,
                  //               vertical: heightPadding * .004),
                  //           decoration: BoxDecoration(
                  //             color: Colors.green,
                  //             borderRadius: BorderRadius.circular(8.0),
                  //           ),
                  //           child: Row(
                  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //             mainAxisSize: MainAxisSize.min,
                  //             children: [
                  //               Text(finalRating.toString(),
                  //                   textScaler: TextScaler.linear(1.40),
                  //                   style: GoogleFonts.nunito(
                  //                       fontWeight: FontWeight.w700,
                  //                       color: Colors.white)),
                  //               SizedBox(
                  //                 width: widthPadding * .010,
                  //               ),
                  //               Image.asset(
                  //                 AppImages().startrating,
                  //                 color: Colors.white,
                  //                 scale: 2.2,
                  //               ),
                  //             ],
                  //           ),
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Quarter Tabs
                        // Row(
                        //   mainAxisAlignment: MainAxisAlignment.center,
                        //   children: [
                        //     _quarterTab("Q1",
                        //         isSelected: selectedQuarter == "Q1", onTap: () {
                        //       setState(() {
                        //         selectedQuarter = "Q1";
                        //       });
                        //     }),
                        //     SizedBox(width: 8),
                        //     _quarterTab("Q2",
                        //         isSelected: selectedQuarter == "Q2", onTap: () {
                        //       setState(() {
                        //         selectedQuarter = "Q2";
                        //       });
                        //     }),
                        //     SizedBox(width: 8),
                        //     _quarterTab("Q3",
                        //         isSelected: selectedQuarter == "Q3", onTap: () {
                        //       setState(() {
                        //         selectedQuarter = "Q3";
                        //       });
                        //     }),
                        //     SizedBox(width: 8),
                        //     _quarterTab("Q4",
                        //         isSelected: selectedQuarter == "Q4", onTap: () {
                        //       setState(() {
                        //         selectedQuarter = "Q4";
                        //       });
                        //     }),
                        //   ],
                        // ),
                        // Assuming `quarters` is your API response list
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (int i = 0; i < quarter!.length; i++)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: i == activeQuarterIndex
                                    ? _quarterTab(
                                        "Q${quarter![i].quarter}",
                                        isSelected: true,
                                        onTap: () {
                                          setState(() {
                                            selectedQuarter =
                                                "Q${quarter![i].quarter}";
                                          });
                                        },
                                      )
                                    : _lockedQuarterTab(
                                        "Q${quarter![i].quarter}"),
                              ),
                          ],
                        ),

                        SizedBox(height: 5),

                        // Only show this announcement for Q2, Q3, Q4 with allowForRating == true
                        if (quarter![activeQuarterIndex].allowForRating ==
                                true &&
                            quarter![activeQuarterIndex].quarter != 1)
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12.0),
                            child: Container(
                              margin: EdgeInsets.symmetric(vertical: 16),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: Color(0xFFFFF3E0),
                                borderRadius: BorderRadius.circular(40),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Icon circle
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: Color(0xFFFF9E14),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: SvgPicture.asset(
                                          'assets/campaign.svg',
                                          height: 25),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  // Text
                                  Expanded(
                                    child: Text(
                                      'Next quarter rating (Q${quarter![activeQuarterIndex].quarter}) will open on '
                                      '${_getPreviousQuarterDate(quarter!, activeQuarterIndex)}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        // Feedback title
                        Text(
                          "How was your experience with ${widget.userType == 0 ? "Tenant" : "Owner"}?",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16),

                        // Emoji / Avatar
                        // CircleAvatar(
                        //   radius: 60,
                        //   backgroundColor: Colors.green.shade100,
                        //   child: SvgPicture.asset('assets/rating_star.svg',height: 50,)
                        //   // Text(
                        //   //   "😍", // Replace with Image.asset or NetworkImage if needed
                        //   //   style: TextStyle(fontSize: 48),
                        //   // ),
                        // ),
                        if (baseRating >= 0 && baseRating <= 5)
                          Image.asset(
                            getEmojiForRating(baseRating.toInt()),
                            height: 80,
                            width: 80,
                          ),
                        SizedBox(height: 16),

                        // Rating bar
                        RatingBar.builder(
                          itemSize: 50,
                          initialRating: finalRating,
                          minRating: 1,
                          direction: Axis.horizontal,
                          allowHalfRating: false,
                          itemCount: 5,
                          itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                          itemBuilder: (context, _) => Icon(
                            Icons.star,
                            color: Colors.amber,
                          ),
                          onRatingUpdate: (rating) {
                            setState(() {
                              baseRating = rating - 1;
                              updateSelectedSubcategories(rating);
                            });
                            if (rating == 0.0) {
                              setState(() {
                                _showSubCategoriesList = false;
                              });
                            } else {
                              _showSubCategoriesList = true;
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  Visibility(
                    visible: _showSubCategoriesList,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (selectedSubcategories.isNotEmpty)
                            Align(
                              alignment:
                                  Alignment.center, // or use center if needed
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 5),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Color(0xFF0A053F)),
                                  borderRadius: BorderRadius.circular(4),
                                  color: Color(0xFFB4C4FF),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  //mainAxisAlignment: MainAxisAlignment.center, // Ensures Row takes only needed width
                                  children: [
                                    Text(
                                      finalRating.toString(),
                                      style: AppTextStyles.heading18BlackBold,
                                    ),
                                    Text(
                                      ' - $categoryName',
                                      style: AppTextStyles.heading18BlackBold,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          SizedBox(
                            height: 10,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Text(
                              '$title',
                              style: AppTextStyles.heading18BlackBold,
                            ),
                          ),
                          ListView.builder(
                              // padding: EdgeInsets.all(8),
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: selectedSubcategories.length,
                              itemBuilder: (context, index) {
                                final subcategory =
                                    selectedSubcategories[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 3, horizontal: 8),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                        height: 28,
                                        width: 28,
                                        padding: EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: selectedCheckboxes[
                                                      subcategory.id] ??
                                                  false
                                              ? Color(
                                                  0xFF64CE3D) // green when selected
                                              : Colors
                                                  .white, // white when unselected
                                          border: Border.all(
                                            color: Color(0xFF2D7812),
                                            width: 2,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              final currentValue =
                                                  selectedCheckboxes[
                                                          subcategory.id] ??
                                                      false;
                                              selectedCheckboxes[subcategory
                                                  .id!] = !currentValue;
                                              updateFinalRating();
                                            });
                                          },
                                          child: selectedCheckboxes[
                                                      subcategory.id] ??
                                                  false
                                              ? Theme(
                                                  data: Theme.of(context)
                                                      .copyWith(
                                                    unselectedWidgetColor:
                                                        Colors.transparent,
                                                    checkboxTheme:
                                                        CheckboxThemeData(
                                                      shape:
                                                          RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          4)),
                                                      side: BorderSide.none,
                                                    ),
                                                  ),
                                                  child: Checkbox(
                                                    checkColor:
                                                        Color(0xff2D7812),
                                                    fillColor:
                                                        MaterialStateProperty
                                                            .all(Color(
                                                                0xFF64CE3D)),
                                                    value: true,
                                                    onChanged: (bool? value) {
                                                      setState(() {
                                                        selectedCheckboxes[
                                                            subcategory
                                                                .id!] = value!;
                                                        updateFinalRating();
                                                      });
                                                    },
                                                  ),
                                                )
                                              : Center(
                                                  child: Icon(
                                                    Icons.close_rounded,
                                                    color: Color(0XFF444444),
                                                    size: 18,
                                                  ),
                                                ),
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      SizedBox(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.8,
                                          child: Text(
                                            subcategory.subcategory ?? '',
                                            overflow: TextOverflow.clip,
                                            style: GoogleFonts.nunito(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600),
                                          )),
                                    ],
                                  ),
                                );
                              }),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12.0, vertical: 4),
                            child: Text(
                              "Note: Please unselect anything that doesn’t apply.",
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Color.fromARGB(255, 48, 47, 47)),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Visibility(
                  //   visible: _showSubCategoriesList,
                  //   child: SizedBox(
                  //     height: heightPadding * 0.01,
                  //   ),
                  // ),
                  // Visibility(
                  //   visible: _showSubCategoriesList,
                  //   child: SizedBox(
                  //     height: 18,
                  //     child: Center(
                  //       child: Divider(),
                  //     ),
                  //   ),
                  // ),
                  SizedBox(
                    height: 10,
                  ),
                  // Visibility(
                  //   visible: _showSubCategoriesList,
                  //   child: Align(
                  //     alignment: Alignment.centerLeft,
                  //     child: Text(' Comments (if any)',
                  //         style: AppTextStyles.heading18BlackBold),
                  //   ),
                  // ),
                  // Visibility(
                  //   visible: _showSubCategoriesList,
                  //   child: SizedBox(
                  //     height: heightPadding * 0.010,
                  //   ),
                  // ),
                  // Visibility(
                  //   visible: _showSubCategoriesList,
                  //   child: Container(
                  //     decoration: BoxDecoration(
                  //       borderRadius: BorderRadius.circular(12),
                  //       border: Border.all(
                  //         width: 0.75,
                  //         color: Colors.grey.withOpacity(0.75),
                  //       ),
                  //     ),
                  //     child: TextFormField(
                  //       textInputAction: TextInputAction.done,
                  //       controller: _commentController,
                  //       maxLines: 4,
                  //       decoration: InputDecoration(
                  //         hintText: 'Type comment',
                  //         fillColor: Colors.white,
                  //         filled: true,
                  //         border: OutlineInputBorder(
                  //           borderRadius: BorderRadius.circular(12),
                  //           borderSide: BorderSide.none,
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                  SizedBox(
                    height: heightPadding * 0.020,
                  ),
                  Visibility(
                    visible: _showSubCategoriesList,
                    child: Center(
                        child: InkWell(
                      onTap: () {
                        if (finalRating == 0.0) {
                          SnackBarUtils.showErrorSnackBar(
                              context, "Please select the star ratings");
                        } else if (selectedCheckboxes.isEmpty) {
                          SnackBarUtils.showErrorSnackBar(
                              context, "Please select the rate experience");
                        } else {
                          // ✅ Get API date string
                          //final dateString = quarter![activeQuarterIndex].date;
                          if(activeQuarterIndex == 0){
                                  showModalBottomSheet(
                                barrierColor: Colors.black.withOpacity(0.8),
                                context: context,
                                isScrollControlled: true,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(0.0)),
                                ),
                                builder: (BuildContext context) {
                                  return RemoveVerificationModal(
                                    okBtnText: "Submit",
                                    onAccept: () {
                                      if (widget.userType == 0) {
                                        _submitOwnerRatings();
                                      } else {
                                        _submitTenantRatings();
                                      }
                                    },
                                  );
                                },
                              );
                          }
                          else{

                          
                          try {
                            // ✅ Parse API date (format: yyyy-MM-dd HH:mm:ss)
                            final dateString =
                                quarter![activeQuarterIndex - 1].date;
                            print('API date string: $dateString');

                            final parsedDate = DateFormat("yyyy-MM-dd HH:mm:ss")
                                .parse(dateString);
                            final validDate =
                                parsedDate.add(Duration(days: 90));
                            final now = DateTime.now();

                            if (now.isBefore(validDate)) {
                              // ✅ Date is not valid yet
                              SnackBarUtils.showErrorSnackBar(
                                  context, "Not a valid date for submission");
                            } else {
                              // ✅ Valid date — proceed with bottom sheet
                              showModalBottomSheet(
                                barrierColor: Colors.black.withOpacity(0.8),
                                context: context,
                                isScrollControlled: true,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(0.0)),
                                ),
                                builder: (BuildContext context) {
                                  return RemoveVerificationModal(
                                    okBtnText: "Submit",
                                    onAccept: () {
                                      if (widget.userType == 0) {
                                        _submitOwnerRatings();
                                      } else {
                                        _submitTenantRatings();
                                      }
                                    },
                                  );
                                },
                              );
                            }
                          } catch (e) {
                            SnackBarUtils.showErrorSnackBar(
                                context, "Invalid date format");
                          }
                          }
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: widthPadding * 0.10,
                            vertical: heightPadding * 0.020,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xffFF9E14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('Submit', style: AppTextStyles.quoteMark),
                        ),
                      ),
                    )),
                  ),
                ],
              ),
            ),
    );
  }

  String _getPreviousQuarterDate(List<Quater> quarterList, int activeIndex) {
    if (activeIndex > 0) {
      final dateString = quarterList[activeIndex - 1].date;
      print('API date string: $dateString');

      try {
        final prevDate = DateFormat("yyyy-MM-dd HH:mm:ss").parse(dateString);
        final futureDate = prevDate.add(Duration(days: 90));
        return DateFormat('MMM dd yyyy').format(futureDate);
      } catch (e) {
        print('Date parsing error: $e');
      }
    }
    return '';
  }

  Widget _quarterTab(String shortName,
      {required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary_color : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          isSelected ? getFullQuarterName(shortName) : shortName,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  String getFullQuarterName(String q) {
    switch (q) {
      case "Q1":
        return "1st Quarter";
      case "Q2":
        return "2nd Quarter";
      case "Q3":
        return "3rd Quarter";
      case "Q4":
        return "4th Quarter";
      default:
        return q;
    }
  }

  String getEmojiForRating(int rating) {
    switch (rating) {
      case 0:
        return 'assets/sad.png'; // Replace with your actual image path
      case 1:
        return 'assets/poor.jpg';
      case 2:
        return 'assets/avg.jpg';
      case 3:
        return 'assets/good.jpg';
      case 4:
        return 'assets/rating_star.jpg';
      default:
        return '';
    }
  }

  Widget _lockedQuarterTab(String shortName) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            shortName,
            style: TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          SizedBox(width: 4),
          Icon(
            Icons.lock,
            size: 16,
            color: Colors.black54,
          ),
        ],
      ),
    );
  }

  int get activeQuarterIndex {
    return quarter!.indexWhere((q) => q.allowForRating!);
  }
}

class RemoveVerificationModal extends StatelessWidget {
  final VoidCallback onAccept;
  final String? okBtnText;
  const RemoveVerificationModal(
      {super.key, required this.onAccept, this.okBtnText});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            height: 8,
            width: 60,
            decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(12)),
          ),
          SizedBox(
            height: 15,
          ),
          // Text(
          //   'Rating confirmation',
          //   style: AppTextStyles.heading18,
          // ),
          // SizedBox(
          //   height: 10,
          // ),
          Text(
            'Are you sure you want to submit this rating?',
            textAlign: TextAlign.center,
            style: AppTextStyles.heading16,
          ),
          SizedBox(
            height: 15,
          ),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    // height: 50,
                    // width: ,
                    padding: EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.secondary_color)),
                    child: Center(
                      child: Text(
                        "Cancel",
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppColors.secondary_color,
                        ),
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    onAccept();
                  },
                  child: Container(
                    // height: 50,
                    // width: ,
                    padding: EdgeInsets.symmetric(horizontal: 35, vertical: 15),
                    decoration: BoxDecoration(
                      color: AppColors.secondary_color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        okBtnText ?? "Submit",
                        style: AppTextStyles.quoteMark,
                      ),
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
