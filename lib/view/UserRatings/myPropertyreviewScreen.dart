import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/propertyRateReview.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/responsiveUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/view/UserRatings/myReviews.dart';
import 'package:who_we/utils/myRatingsModal.dart';
import 'package:who_we/view/UserRatings/ratingPropertyContainer.dart';
import 'package:who_we/view/UserRatings/enrolledPropertyCard.dart';
import 'package:who_we/widgets/customLoader.dart';

class MyPropertyReviewScreen extends StatefulWidget {
  final int propertyId;
  final int userType;
  const MyPropertyReviewScreen({
    super.key,
    required this.propertyId,
    required this.userType,
  });

  @override
  State<MyPropertyReviewScreen> createState() => _MyPropertyReviewScreenState();
}

class _MyPropertyReviewScreenState extends State<MyPropertyReviewScreen>
    with SingleTickerProviderStateMixin {
  int currentTab = 1;
  bool _isLoading = false;
  Data? propertyRR;
  final controller = PageController(viewportFraction: 1.0);
  Data1? myratings;
  late TabController _tabController;
  int _selectedTabIndex = 0;
  String selectedQuarter = "Q1";
  List<String> availableQuarters = [];
  @override
  void initState() {
    super.initState();
    _fetchPropertyReviews();
    _getMyRatings();
  }

  Future<void> _fetchPropertyReviews() async {
    setState(() => _isLoading = true);
    try {
      final response =
          await WebService.getPropertyRateReview(widget.propertyId);
      if (response.statuscode == 200) {
        setState(() => propertyRR = response.data);
        int tabLength = [
          propertyRR!.tenants!.current!.reviews?.quarter1,
          propertyRR!.tenants!.current!.reviews?.quarter2,
          propertyRR!.tenants!.current!.reviews?.quarter3,
          propertyRR!.tenants!.current!.reviews?.quarter4
        ].where((q) => q != null).length;
        propertyRR!.tenants!.current!.reviews?.quarter1 != null
            ? availableQuarters.add("Q1")
            : availableQuarters.add("R");
        propertyRR!.tenants!.current!.reviews?.quarter2 != null
            ? availableQuarters.add("Q2")
            : availableQuarters.add("R");
        propertyRR!.tenants!.current!.reviews?.quarter3 != null
            ? availableQuarters.add("Q3")
            : availableQuarters.add("R");
        propertyRR!.tenants!.current!.reviews?.quarter4 != null
            ? availableQuarters.add("Q4")
            : availableQuarters.add("R");

        _tabController =
            TabController(length: availableQuarters.length, vsync: this);
        _tabController.addListener(() {
          setState(() {
            setState(() {
              _selectedTabIndex = _tabController.index;
              selectedQuarter = availableQuarters[_selectedTabIndex];
            });
          });
        });
      } else {
        _showErrorSnackbar("Failed to load reviews.");
      }
    } catch (e) {
      _showErrorSnackbar("An error occurred: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _getMyRatings() async {
    setState(() {
      _isLoading = true;
    });

    await WebService.getOwnerRatings().then((value) {
      try {
        if (value.statuscode == 200) {
          setState(() {
            myratings = value.data!;
            _isLoading = false;
          });
        } else {
          setState(() {
            _isLoading = false;
          });
          print("error while fetching get rating");
        }
        setState(() {
          _isLoading = false;
        });
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        print(e);
      }
    }).catchError((error) {
      setState(() {
        _isLoading = false;
      });
      print("error while fetching get rating: $error");
    });
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    print("binding UI");
    return Scaffold(
      appBar: CustomAppBarHeader(
          // isBottomMenu: false,
          ),
      body: _isLoading
          ? const CustomLoader()
          : propertyRR == null
              ? Center(
                  child: Text("No data available",
                      style: GoogleFonts.nunito(fontSize: 16)))
              : SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.sizeOf(context).width * 0.024),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 10),
                      RatingPropertyConatiner(
                        propertyImage:
                            propertyRR!.propertyDetails!.media[0].filePath!,
                        propertyAddress:
                            '${propertyRR!.propertyDetails!.location!.street!},${propertyRR!.propertyDetails!.location!.city!}',
                        propertyShortName:
                            propertyRR!.propertyDetails!.propertyName!,
                        expectedRent:
                            propertyRR!.propertyDetails!.expectedRent != null
                                ? propertyRR!.propertyDetails!.expectedRent!
                                : propertyRR!.propertyDetails!.preferredgender!,
                        userRatedCount: propertyRR!.tenantCount!,
                        userRating: propertyRR!.overallRating != null
                            ? propertyRR!.overallRating
                            // ? propertyRR!
                            //     .tenants!.current!.reviews?.quarter1?.rating
                            : "0.0", //propertyRR!.overallRating!.toDouble()
                        propertyCategory:
                            propertyRR!.propertyDetails!.category!,
                      ),
                      const SizedBox(height: 20),
                      Align(
                        alignment: Alignment.center,
                        child: Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15)),
                          height: 15.px,
                          child: SmoothPageIndicator(
                            controller: controller,
                            count: 1,
                            effect: ExpandingDotsEffect(
                                dotHeight:
                                    ScreenUtils.calculateHeightPercentage(
                                        context, 60),
                                dotWidth: ScreenUtils.calculateWidthPercentage(
                                    context, 40),
                                dotColor: Color.fromRGBO(237, 181, 46, 0.4),
                                activeDotColor: AppColors.secondary_color,
                                radius: 0),
                          ),
                        ),
                      ),
                      // _buildUserTypeSection(),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          //_buildUserTypeSection(),
                          Row(
                            children:
                                List.generate(_tabController.length, (index) {
                              String quarter = availableQuarters[index];
                              return Row(
                                children: [
                                  _quarterTab(
                                    quarter,
                                    isSelected: selectedQuarter == quarter,
                                    onTap: quarter != 'R'
                                        ? () {
                                            setState(() {
                                              selectedQuarter = quarter;
                                              _selectedTabIndex = index;
                                              _tabController.index = index;
                                            });
                                          }
                                        : null, // Disable tap if quarter is 'R'
                                  ),
                                  if (index != _tabController.length - 1)
                                    SizedBox(width: 4),
                                ],
                              );
                            }),
                          ),
                        ],
                      ),
                      ListView(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            if (widget.userType == 1)
                              _buildTenantSection()
                            else
                              _buildTenantList(propertyRR!.tenants!.current!),
                          ]),
                      //  Stack(children: [
                      //     Divider(),
                      //      Align(
                      //       alignment: Alignment.center,
                      //        child: Container(
                      //         decoration: BoxDecoration(
                      //           borderRadius: BorderRadius.circular(
                      //             15
                      //           )
                      //         ),
                      //                    height: 15.px,
                      //                    child: SmoothPageIndicator(
                      //                      controller: controller,
                      //                      count: 1,
                      //                      effect: ExpandingDotsEffect(
                      //                        dotHeight: ScreenUtils.calculateHeightPercentage(context, 60),
                      //                        dotWidth: ScreenUtils.calculateWidthPercentage(context, 40),
                      //                        dotColor: Color.fromRGBO(237, 181, 46, 0.4),
                      //                        activeDotColor: AppColors.secondary_color,
                      //                        radius: 0
                      //                      ),
                      //                    ),
                      //                  ),
                      //      ),
                      //     ]),
                    ],
                  ),
                ),
    );
  }

  List<Widget> buildTabs() {
    return [
      propertyRR!.tenants!.current!.reviews?.quarter1,
      propertyRR!.tenants!.current!.reviews?.quarter2,
      propertyRR!.tenants!.current!.reviews?.quarter3,
      propertyRR!.tenants!.current!.reviews?.quarter4
    ]
        .asMap()
        .entries
        .where((entry) => entry.value != null)
        .map(
          (entry) => GestureDetector(
            onTap: () {
              setState(() {
                _selectedTabIndex =
                    entry.key; // Update the selected tab index on tap
              });
            },
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: _selectedTabIndex == entry.key
                        ? AppColors.secondary_color
                        : Colors.transparent,
                    width: 3.0,
                  ),
                ),
              ),
              child: Tab(
                child: Text(
                  'Q${entry.key + 1}',
                  textAlign: TextAlign.center,
                  // textScaleFactor: 1.2,
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500, color: Colors.black),
                ),
              ),
            ),
          ),
        )
        .toList();
  }

  Widget _quarterTab(String shortName,
      {required bool isSelected, required VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary_color : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(6),
        ),
        child: shortName != 'R'
            ? Text(
                isSelected ? getFullQuarterName(shortName) : shortName,
                style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: 12),
              )
            : Icon(
                Icons.lock,
                size: 16,
                color: Colors.black54,
              ),
      ),
    );
  }

  String getFullQuarterName(String q) {
    switch (q) {
      case "Q1":
        return "Q1";
      case "Q2":
        return "Q2";
      case "Q3":
        return "Q3";
      case "Q4":
        return "Q4";
      default:
        return q;
    }
  }

  Widget _buildHeader() {
    return Text('Property Ratings & Feedback',
        style: AppTextStyles.heading18BlackBold);
  }

  Widget _buildUserTypeSection() {
    return Text(widget.userType == 1 ? 'Tenants list' : 'Owner',
        style: AppTextStyles.heading18BlackBold);
  }

  Widget _buildTenantSection() {
    return Column(
      children: [
        const SizedBox(height: 20),
        TabBarUtils(
          title_01: 'Current',
          title_02: 'History',
          icon_01: 'assets/icons/hovee_rent_recent.svg',
          icon_02: 'assets/icons/hovee_rent_history.svg',
          onTabSelected: (index) => setState(() => currentTab = index),
          currentIndex: currentTab,
        ),
        const SizedBox(height: 10),
        currentTab == 1
            ? _buildTenantList(propertyRR!.tenants!.current!)
            : _buildHistoryReviewsList(propertyRR!.tenants!.history),
      ],
    );
  }

  Widget _buildTenantList(Current? tenantData) {
    return tenantData == null
        ? _buildNoDataPlaceholder("No current tenants found")
        : EnrolledPropertyCard(
            propertyRR: tenantData,
            selectedTabIndex: _selectedTabIndex,
          );
  }

  Widget _buildHistoryReviewsList(List<Current> history) {
    return history.isEmpty
        ? _buildNoDataPlaceholder("No history found")
        : SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.5,
            child: ListView.builder(
              itemCount: history.length,
              itemBuilder: (context, index) => EnrolledPropertyCard(
                propertyRR: history[index],
                selectedTabIndex: _selectedTabIndex,
              ),
            ),
          );
  }

  Widget _buildNoDataPlaceholder(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/logo/No_Property_Found_Image_1x.png',
              height: 200),
          const SizedBox(height: 10),
          Text(message, style: GoogleFonts.nunito(fontSize: 14)),
        ],
      ),
    );
  }
}
