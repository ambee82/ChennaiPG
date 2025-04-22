import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/imageconstants.dart';
import 'package:who_we/modal/ratingsCategoryModal.dart';
import 'package:who_we/modal/tenantMyEnrollmentsModal.dart';
import 'package:who_we/service/webservice.dart';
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
      required this.userType, required this.enrollData, required this.size});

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
  bool isLoading = false;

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
        isLoading = false;
      });
    }
  }

  void updateSelectedSubcategories(double rating) {
    if (ratingCategory.isNotEmpty) {
      final datum = ratingCategory.firstWhere(
          (d) => d.starRating == rating.toInt(),
          orElse: () =>
              Category(id: 0, starRating: 0, category: '', subcategories: []));
      setState(() {
        selectedSubcategories = datum.subcategories;
        categoryName = datum.category!;
        selectedCheckboxes = {
          for (var subcategory in selectedSubcategories) subcategory.id!: true
        };
        updateFinalRating();
      });
    }
  }

  void updateFinalRating() {
    int selectedCount = selectedCheckboxes.values.where((v) => v).length;
    double extraRating = (selectedCount > 0 ? selectedCount : 1) * 0.2;
    setState(() {
      finalRating = double.parse((baseRating + extraRating).toStringAsFixed(1));
    });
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
                title1: 'Thanks!',
                title2: 'Your rating has been posted successfully',
                subtitle: '',
                btnName: 'Got it',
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
                  title1: 'Thanks!',
                  title2: 'Your rating has been posted successfully',
                  subtitle: '',
                  btnName: 'Got it',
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
          ?CustomLoader()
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
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w700, color: Colors.black),
                  ),
                  SizedBox(
                    height: heightPadding * 0.02,
                  ),
                  Container(
                    //padding: EdgeInsets.all(widthPadding * 0.04),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12)),
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: double.infinity,
                            height: heightPadding * 0.24,
                            child: CachedNetworkImage(
                              imageUrl: "${widget.propertyImage}",
                              // height: 286.0,
                              width: MediaQuery.of(context).size.width,
                              fit: BoxFit.fill,
                              placeholder: (context, url) =>
                                  CircularProgressIndicator(),
                              errorWidget: (context, url, error) =>
                                  Icon(Icons.person),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 10,
                          child: Container(
                            width: MediaQuery.of(context).size.width * 0.9 ,
                            margin: EdgeInsets.symmetric(horizontal: 10),
                            padding: EdgeInsets.symmetric(
                                vertical: 8, horizontal: 16),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.black.withOpacity(0.57)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('${userdetail!.property!.propertyName}',
                                    textScaler: TextScaler.linear(1.10),
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white)),  
                                          Text('${widget.size}',
                                    textScaler: TextScaler.linear(1.10),
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white.withOpacity(.75))),
                                    

                                  ],
                                ),
                                    Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                     Text(
                                    '${userdetail!.property!.location!.street},${userdetail!.property!.location!.city},\n${userdetail!.property!.location!.state}.',
                                    textScaler: TextScaler.linear(1.0),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white.withOpacity(.75))), 
                                          Text('${widget.propertyType}',
                                    textScaler: TextScaler.linear(1.10),
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white.withOpacity(.75))),
                                    

                                  ],
                                ),
                              
                                // Text(
                                //     '${userdetail!.property!.location!.street},\n${userdetail!.property!.location!.city},\n${userdetail!.property!.location!.state}.',
                                //     textScaler: TextScaler.linear(1.0),
                                //     maxLines: 3,
                                //     overflow: TextOverflow.ellipsis,
                                //     style: GoogleFonts.nunito(
                                //         fontWeight: FontWeight.w600,
                                //         color: Colors.white.withOpacity(.75))),
                                SizedBox(height: heightPadding * .006),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Divider(),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                          widget.userType == 0 ? "Tenant info" : "Owner info",
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w700,
                              color: Colors.black)),
                    ),
                  ),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.grey.withOpacity(0.75),
                        child: CircleAvatar(
                          radius: 35,
                          backgroundColor:
                              AppColors.secondary_color.withOpacity(0.8),
                          // backgroundImage: CachedNetworkImageProvider(url),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(45),
                            child: CachedNetworkImage(
                              imageUrl:
                                  "${userdetail!.owner!.profileImages ?? ""}",
                              fit: BoxFit.fitWidth,
                              errorWidget: (context, url, error) => Icon(
                                Icons.person,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // CircleAvatar(
                      //   radius: 40,
                      //   backgroundColor: Colors.grey[200],
                      //   child: CachedNetworkImage(
                      //     imageUrl: userdetail!.owner!.profileImages,
                      //     fit: BoxFit.fill,
                      //     placeholder: (context, url) => CircularProgressIndicator(),
                      //     errorWidget: (context, url, error) => Icon(Icons.person),
                      //   ),
                      // ),
                      SizedBox(
                        width: 10,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              "${userdetail!.owner!.firstName} ${userdetail!.owner!.lastName}",
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black.withOpacity(.5))),
                          Text("${userdetail!.owner!.email}",
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black.withOpacity(.5))),
                          Text("${userdetail!.owner!.mobileNo}",
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black.withOpacity(.5))),
                              //          Text("${userdetail!.owner!.id}",
                              // style: GoogleFonts.nunito(
                              //     fontWeight: FontWeight.w800,
                              //     color: Colors.black.withOpacity(.5))),
                          Text(
                              "${userdetail!.owner!.city}, ${userdetail!.owner!.state}",
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black.withOpacity(.5)))
                        ],
                      )
                    ],
                  ),
                  Divider(),

                  Container(
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.0)),
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      children: [
                        Center(
                          child: Text(' Please Rate Your Experience!!!',
                              textScaler: TextScaler.linear(1.30),
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black)),
                        ),
                        SizedBox(
                          height: 60,
                          child: Center(
                            child: RatingBar.builder(
                              initialRating: 0.0,
                              minRating: 1,
                              direction: Axis.horizontal,
                              allowHalfRating: false,
                              itemCount: 5,
                              itemPadding:
                                  EdgeInsets.symmetric(horizontal: 4.0),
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
                          ),
                        ),
                        Center(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: widthPadding * .02,
                                vertical: heightPadding * .004),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(finalRating.toString(),
                                    textScaler: TextScaler.linear(1.40),
                                    style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white)),
                                SizedBox(
                                  width: widthPadding * .010,
                                ),
                                Image.asset(
                                  AppImages().startrating,
                                  color: Colors.white,
                                  scale: 2.2,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 15,
                    child: Center(
                      child: Divider(),
                    ),
                  ),
                  Visibility(
                    visible: _showSubCategoriesList,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (selectedSubcategories.isNotEmpty)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Align(
                                alignment: Alignment.center,
                                child: Text(
                                  categoryName,
                                  style: GoogleFonts.nunito(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black),
                                ),
                              ),
                            ),
                          ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: selectedSubcategories.length,
                              itemBuilder: (context, index) {
                                final subcategory =
                                    selectedSubcategories[index];
                                return Row(
                                  children: [
                                    Container(
                                      //color: Colors.yellow,
                                      height: 36,
                                      child: Checkbox(
                                        activeColor: AppColors.secondary_color,
                                        // title: Text(subcategory.subcategory ?? ''),
                                        value: selectedCheckboxes[
                                                subcategory.id] ??
                                            false,
                                        onChanged: (bool? value) {
                                          setState(() {
                                            selectedCheckboxes[
                                                subcategory.id!] = value!;
                                            updateFinalRating();
                                          });
                                        },
                                      ),
                                    ),
                                    SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.8,
                                        child: Text(
                                          subcategory.subcategory ?? '',
                                          overflow: TextOverflow.clip,
                                        )),
                                  ],
                                );

                                /*ListTile(
                            minVerticalPadding: 0.0,
                            minLeadingWidth: 2.0,
                            horizontalTitleGap: 0,
                            leading: Checkbox(
                              activeColor: AppColors.secondary_color,
                              // title: Text(subcategory.subcategory ?? ''),
                              value:
                                  selectedCheckboxes[subcategory.id] ?? false,
                              onChanged: (bool? value) {
                                setState(() {
                                  selectedCheckboxes[subcategory.id!] =
                                      value!;
                                  updateFinalRating();
                                });
                              },
                            ),
                            title: Text(subcategory.subcategory ?? ''),
                          );*/
                              }),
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
                  Visibility(
                    visible: _showSubCategoriesList,
                    child: SizedBox(
                      height: 18,
                      child: Center(
                        child: Divider(),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 6,
                  ),
                  Visibility(
                    visible: _showSubCategoriesList,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(' Comments (if any)',
                          style: GoogleFonts.nunito(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.black)),
                    ),
                  ),
                  Visibility(
                    visible: _showSubCategoriesList,
                    child: SizedBox(
                      height: heightPadding * 0.010,
                    ),
                  ),
                  Visibility(
                    visible: _showSubCategoriesList,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          width: 0.75,
                          color: Colors.grey.withOpacity(0.75),
                        ),
                      ),
                      child: TextFormField(
                        textInputAction: TextInputAction.done,
                        controller: _commentController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: 'Type comment',
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),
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
                            showModalBottomSheet(
                                // useRootNavigator: true,
                                barrierColor: Colors.black.withOpacity(0.8),
                                context: context,
                                isScrollControlled: true,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(
                                          0.0)), // Set border radius
                                ),
                                builder: (BuildContext context) {
                                  return RemoveVerificationModal(
                                    okBtnText: "Submit",
                                    onAccept: () {
                                      if (widget.userType == 0) {
                                        _submitOwnerRatings();

                                        // _submitOwnerRatings();
                                      } else {
                                        _submitTenantRatings();
                                      }
                                    },
                                  );
                                });
                          }
                          // Navigator.pushReplacement(context,
                          //     MaterialPageRoute(builder: (context) => RatingHome()));
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10.0),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: widthPadding * 0.10,
                                vertical: heightPadding * 0.020),
                            decoration: BoxDecoration(
                                color: AppColors.primary_color,
                                borderRadius: BorderRadius.circular(8)),
                            child: Text('Submit',
                                style: GoogleFonts.nunito(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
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
          Text(
            'Post rating confirmation',
            style: GoogleFonts.nunito(
                fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
          ),
          SizedBox(
            height: 10,
          ),
          Text(
            'Are you sure you want to post this rating?',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
                fontSize: 16, fontWeight: FontWeight.w400, color: Colors.black),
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
                        border: Border.all(color: AppColors.primary_color)),
                    child: Center(
                      child: Text(
                        "Cancel",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary_color),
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
                      color: AppColors.primary_color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        okBtnText ?? "Submit",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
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
