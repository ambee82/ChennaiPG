import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/ratingsCategoryModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/custom_dialog_box.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/widgets/customLoader.dart';

class PostRatings extends StatefulWidget {
  final String propertyImage;
  final int verificationId;
  final int userType;

  const PostRatings(
      {super.key,
      required this.propertyImage,
      required this.verificationId,
      required this.userType});

  @override
  State<PostRatings> createState() => _PostRatingsState();
}

class _PostRatingsState extends State<PostRatings> {
  bool isRated = false;
  double ratings = 0.0;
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
  String selectedQuarter = "Q1";
  String title = '';

  double previousRoundedRating = 0.0;

  List<Quater>? quarter;

  @override
  void initState() {
    super.initState();
    // getRatingsCategory();
  }

  void getRatingsCategory() async {
    setState(() {
      isLoading = true;
    });

    var apiResult = await WebService.getRatingsCategory(widget.verificationId);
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

  void updateFinalRating() {
    int selectedCount = selectedCheckboxes.values.where((v) => v).length;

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
      updateSelectedSubcategories(newRoundedRating);
    }
  }

  _submitOwnerRatings() async {
    List<int> selectedSubcategoryIds = selectedCheckboxes.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();
    setState(() {});

    await WebService.submitOwnerRatings(
            context,
            widget.verificationId,
            1,
            finalRating,
            selectedSubcategories.isNotEmpty
                ? selectedSubcategories.first.categoryId!
                : 0,
            selectedSubcategoryIds,
            _commentController.text)
        .then((value) {
      if (value == 200) {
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
                isprimaryColor: true,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const NewDashBoard(
                              isRegistered: true,
                              isTenant: false,
                              isOwner: true)));
                },
                icon: const Icon(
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
    setState(() {});

    await WebService.submitTenantRatings(
            context,
            widget.verificationId,
            1,
            finalRating,
            selectedSubcategories.isNotEmpty
                ? selectedSubcategories.first.categoryId!
                : 0,
            selectedSubcategoryIds,
            _commentController.text)
        .then((value) {
      if (value == 200) {
        showModalBottomSheet(
            backgroundColor: Colors.transparent,
            isDismissible: false,
            enableDrag: false,
            context: context,
            builder: (context) {
              return CustomDialogBox(
                  isRegister: true,
                  title1: 'Thanks!',
                  isprimaryColor: true,
                  title2: '',
                  subtitle: 'Your rating has been submitted successfully.',
                  btnName: 'Okay',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const NewDashBoard(
                                isRegistered: true,
                                isTenant: true,
                                isOwner: false)));
                  },
                  icon: const Icon(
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
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Ratings & Reviews',
          style: TextStyle(fontSize: 20),
        ),
        leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_ios)),
      ),
      body: isLoading
          ? const CustomLoader()
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: widthPadding * 0.02),
              child: Column(
                children: [
                  const SizedBox(
                    height: 12,
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 105,
                            height: 105,
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                  color: AppColors.app_primary_color,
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
                            child: CachedNetworkImage(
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    '${userdetail?.property?.propertyName ?? ''}',
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${userdetail?.property?.location?.street}, ${userdetail?.property?.location?.city}, ${userdetail?.property?.location?.state} - ${userdetail?.property?.location?.pincode}',
                                style: GoogleFonts.nunito(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xff333333),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 8),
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
                                              child: CachedNetworkImage(
                                                fit: BoxFit.fitWidth,
                                                imageUrl:
                                                    "${userdetail?.owner?.profileImages ?? ""}",
                                                errorWidget: (context, url,
                                                        error) =>
                                                    const CircleAvatar(
                                                        radius: 58,
                                                        backgroundImage: AssetImage(
                                                            'assets/no_profile.jpg')),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "${userdetail?.owner?.firstName} ${userdetail?.owner?.lastName}",
                                              style: AppTextStyles.heading16,
                                            ),
                                            Text(
                                              widget.userType == 0
                                                  ? "Tenant"
                                                  : "PG owner",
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
                                    Image.asset(
                                      'assets/chennai_pg.png',
                                      height: 50,
                                      width: 50,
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
                  const SizedBox(
                    height: 5,
                  ),
                  const Divider(),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (int i = 0; i < (quarter?.length ?? 0); i++)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: i == activeQuarterIndex
                                    ? _quarterTab(
                                        "Q${quarter?[i].quarter}",
                                        isSelected: true,
                                        onTap: () {
                                          setState(() {
                                            selectedQuarter =
                                                "Q${quarter?[i].quarter}";
                                          });
                                        },
                                      )
                                    : _lockedQuarterTab(
                                        "Q${quarter?[i].quarter}"),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        if (quarter?[activeQuarterIndex].allowForRating ==
                                true &&
                            quarter?[activeQuarterIndex].quarter != 1)
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12.0),
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 16),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF3E0),
                                borderRadius: BorderRadius.circular(40),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Icon circle
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFFF9E14),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: SvgPicture.asset(
                                          'assets/campaign.svg',
                                          height: 25),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Text
                                  Expanded(
                                    child: Text(
                                      'Next quarter rating (Q${quarter?[activeQuarterIndex].quarter}) will open on '
                                      '${_getPreviousQuarterDate(quarter ?? [], activeQuarterIndex)}',
                                      style: const TextStyle(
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
                        Text(
                          "How was your experience with ${widget.userType == 0 ? "Tenant" : "Owner"}?",
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        if (baseRating >= 0 && baseRating <= 5)
                          Image.asset(
                            getEmojiForRating(baseRating.toInt()),
                            height: 80,
                            width: 80,
                          ),
                        const SizedBox(height: 16),
                        RatingBar.builder(
                          itemSize: 50,
                          initialRating: finalRating,
                          minRating: 1,
                          direction: Axis.horizontal,
                          allowHalfRating: false,
                          itemCount: 5,
                          itemPadding:
                              const EdgeInsets.symmetric(horizontal: 4.0),
                          itemBuilder: (context, _) => const Icon(
                            Icons.star,
                            color: AppColors.app_primary_color,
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
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (selectedSubcategories.isNotEmpty)
                            Align(
                              alignment:
                                  Alignment.center, // or use center if needed
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 5),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: const Color(0xFF0A053F)),
                                  borderRadius: BorderRadius.circular(4),
                                  color: const Color(0xFFB4C4FF),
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
                          const SizedBox(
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
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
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
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: selectedCheckboxes[
                                                      subcategory.id] ??
                                                  false
                                              ? const Color(0xFF64CE3D)
                                              : Colors.white,
                                          border: Border.all(
                                            color: const Color(0xFF2D7812),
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
                                              selectedCheckboxes[
                                                      subcategory.id ?? 0] =
                                                  !currentValue;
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
                                                        const Color(0xff2D7812),
                                                    fillColor:
                                                        WidgetStateProperty.all(
                                                            const Color(
                                                                0xFF64CE3D)),
                                                    value: true,
                                                    onChanged: (bool? value) {
                                                      setState(() {
                                                        selectedCheckboxes[
                                                            subcategory.id ??
                                                                0] = value!;
                                                        updateFinalRating();
                                                      });
                                                    },
                                                  ),
                                                )
                                              : const Center(
                                                  child: Icon(
                                                    Icons.close_rounded,
                                                    color: Color(0XFF444444),
                                                    size: 18,
                                                  ),
                                                ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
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
                          const Padding(
                            padding: EdgeInsets.symmetric(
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
                  const SizedBox(
                    height: 10,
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
                          if (activeQuarterIndex == 0) {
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
                          } else {
                            try {
                              final dateString =
                                  quarter?[activeQuarterIndex - 1].date;

                              final parsedDate =
                                  DateFormat("yyyy-MM-dd HH:mm:ss")
                                      .parse(dateString ?? '');
                              final validDate =
                                  parsedDate.add(const Duration(days: 90));
                              final now = DateTime.now();

                              if (now.isBefore(validDate)) {
                                SnackBarUtils.showErrorSnackBar(
                                    context, "Not a valid date for submission");
                              } else {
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
                            color: AppColors.secondary_color,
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
        final futureDate = prevDate.add(const Duration(days: 90));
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
        return 'assets/sad.png';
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            shortName,
            style: const TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.lock,
            size: 16,
            color: Colors.black54,
          ),
        ],
      ),
    );
  }

  int get activeQuarterIndex {
    if (quarter == null) {
      return 0;
    }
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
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
          const SizedBox(
            height: 15,
          ),
          Text(
            'Are you sure you want to submit this rating?',
            textAlign: TextAlign.center,
            style: AppTextStyles.heading16,
          ),
          const SizedBox(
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
                    padding: const EdgeInsets.symmetric(
                        horizontal: 35, vertical: 15),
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
                    padding: const EdgeInsets.symmetric(
                        horizontal: 35, vertical: 15),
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
