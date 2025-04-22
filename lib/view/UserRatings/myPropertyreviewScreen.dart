import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/modal/propertyRateReview.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';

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

class _MyPropertyReviewScreenState extends State<MyPropertyReviewScreen> {

    int currentTab = 1;
  bool _isLoading = false;
  Data? propertyRR;

  @override
  void initState() {
    super.initState();
    _fetchPropertyReviews();
  }

  Future<void> _fetchPropertyReviews() async {
    setState(() => _isLoading = true);
    try {
      final response = await WebService.getPropertyRateReview(widget.propertyId);
      if (response.statuscode == 200) {
        setState(() => propertyRR = response.data);
      } else {
        _showErrorSnackbar("Failed to load reviews.");
      }
    } catch (e) {
      _showErrorSnackbar("An error occurred: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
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
              ? Center(child: Text("No data available", style: GoogleFonts.nunito(fontSize: 16)))
              : SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: MediaQuery.sizeOf(context).width * 0.024),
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
                      propertyCategory: propertyRR!.propertyDetails!.category!,
                    ),
                      const SizedBox(height: 20),
                      _buildUserTypeSection(),
                      ListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          if (widget.userType == 1) _buildTenantSection() else  _buildTenantList(propertyRR!.tenants!.current!),   
                        ]),
                   
                    ],
                  ),
                ),
    
    );
  }


    Widget _buildHeader() {
    return Text(
      'My Properties | Reviews',
      style: GoogleFonts.nunito(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Colors.black,
      ),
    );
  }

 Widget _buildUserTypeSection() {
    return Text(
      widget.userType == 1 ? 'Tenants list' : 'Owner',
      style: GoogleFonts.nunito(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: Colors.black,
      ),
    );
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
        const SizedBox(height: 20),
        currentTab == 1
            ? _buildTenantList(propertyRR!.tenants!.current!)
            : _buildHistoryReviewsList(propertyRR!.tenants!.history),
      ],
    );
  }

  Widget _buildTenantList(Current? tenantData) {
    return tenantData == null
        ? _buildNoDataPlaceholder("No current tenants found")
        : EnrolledPropertyCard(propertyRR: tenantData);
  }

  Widget _buildHistoryReviewsList(List<Current> history) {
    return history.isEmpty
        ? _buildNoDataPlaceholder("No history found")
        : SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.5,
            child: ListView.builder(
              itemCount: history.length,
              itemBuilder: (context, index) => EnrolledPropertyCard(propertyRR: history[index]),
            ),
          );
  }

  Widget _buildNoDataPlaceholder(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset('assets/logo/No_Property_Found_Image_1x.png', height: 200),
          const SizedBox(height: 10),
          Text(message, style: GoogleFonts.nunito(fontSize: 14)),
        ],
      ),
    );
  }


}
