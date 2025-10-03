import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';

class EnrolledPropertyCard extends StatefulWidget {
  final dynamic propertyRR;
  final int selectedTabIndex;
  const EnrolledPropertyCard(
      {super.key, required this.propertyRR, required this.selectedTabIndex});

  @override
  State<EnrolledPropertyCard> createState() => _EnrolledPropertyCardState();
}

class _EnrolledPropertyCardState extends State<EnrolledPropertyCard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    int tabLength = [
      widget.propertyRR.reviews?.quarter1,
      widget.propertyRR.reviews?.quarter2,
      widget.propertyRR.reviews?.quarter3,
      widget.propertyRR.reviews?.quarter4
    ].where((q) => q != null).length;
    _tabController = TabController(length: tabLength, vsync: this);
    _tabController.addListener(() {
      setState(() {
        setState(() {
          _selectedTabIndex = _tabController.index;
        });
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double minHeight = 200.0; // Minimum height
    final double maxHeight = 300.0; // Maximum height
    final widthPadding = size.width;
    final heightPadding = size.height;
    final tenantDetails = widget.propertyRR.tenantDetails;

    final formattedDateStr = formatDateString(tenantDetails?.updatedAt ?? "");

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
//
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.sizeOf(context).width * 0.04,
                vertical: MediaQuery.sizeOf(context).height * 0.01),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.grey.withOpacity(0.75),
                      radius: 22,
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor:
                            AppColors.secondary_color.withOpacity(0.8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child:
                              // CachedNetworkImage(
                              //   imageUrl: tenantDetails?.profileImage ?? "",
                              //   fit: BoxFit.cover,
                              //   placeholder: (context, url) =>
                              //       CircularProgressIndicator(),
                              //   errorWidget: (context, url, error) =>
                              //       Icon(Icons.person, color: Colors.white),
                              // ),
                              CachedNetworkImage(
                            fit: BoxFit.cover,
                            // width: 73,
                            // height: 73,
                            imageUrl: "${tenantDetails?.profileImage ?? ""}",
                            errorWidget: (context, url, error) =>
                                const CircleAvatar(
                                    // radius: 58,
                                    //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                                    backgroundImage:
                                        AssetImage('assets/no_profile.jpg')
                                            as ImageProvider),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: size.width * 0.030),
                    Text(
                      "${tenantDetails?.firstName ?? ''} ${tenantDetails?.lastName ?? ''}",
                      textScaleFactor: 1.2,
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                Text(
                  formattedDateStr,
                  textScaleFactor: 1.2,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
          const Divider(thickness: 2.0),
          //  TabBar(
          //         controller: _tabController,
          //         indicatorColor: Color(0xff0024A5),
          //         indicatorSize: TabBarIndicatorSize.label,
          //         indicatorWeight: 5.0,
          //         tabs: buildTabs(),
          //       ),
          buildTabViewContent(widthPadding, heightPadding),
        ],
      ),
    );
  }

  String formatDateString(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "N/A";
    try {
      final date = DateTime.parse(dateStr);
      return "${date.day}/${date.month}/${date.year}";
    } catch (e) {
      return "N/A";
    }
  }

  // Building the TabBar manually with Tab Buttons

  // Building the TabView content based on selected tab
  Widget buildTabViewContent(double widthPadding, double heightPadding) {
    final reviews = widget.propertyRR.reviews;
    switch (widget.selectedTabIndex) {
      case 0:
        return _buildTabContainer(
          heightPadding: heightPadding,
          text: reviews?.quarter1.category ?? "",
          widthPadding: widthPadding,
          ratingCount: reviews?.quarter1.rating.toString() ?? "",
          ratings: reviews?.quarter1?.subcategory ?? [],
          reviewText: reviews?.quarter1?.review,
        );

      case 1:
        return _buildTabContainer(
          heightPadding: heightPadding,
          text: reviews?.quarter2.category ?? "",
          widthPadding: widthPadding,
          ratingCount: reviews?.quarter2.rating.toString() ?? "",
          ratings: reviews?.quarter2?.subcategory ?? [],
          reviewText: reviews?.quarter2?.review,
        );

      case 2:
        return _buildTabContainer(
          heightPadding: heightPadding,
          text: reviews?.quarter3.category ?? "",
          widthPadding: widthPadding,
          ratingCount: reviews?.quarter3.rating.toString() ?? "",
          ratings: reviews?.quarter3?.subcategory ?? [],
          reviewText: reviews?.quarter3?.review,
        );

      case 3:
        return _buildTabContainer(
          heightPadding: heightPadding,
          text: reviews?.quarter4.category ?? "",
          widthPadding: widthPadding,
          ratingCount: reviews?.quarter4.rating.toString() ?? "",
          ratings: reviews?.quarter4?.subcategory ?? [],
          reviewText: reviews?.quarter4?.review,
        );

      default:
        return Container();
    }
  }

  // Helper method to build content for each tab

  List<Widget> buildTabs() {
    return [
      widget.propertyRR.reviews?.quarter1,
      widget.propertyRR.reviews?.quarter2,
      widget.propertyRR.reviews?.quarter3,
      widget.propertyRR.reviews?.quarter4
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
                  textScaleFactor: 1.2,
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500, color: Colors.black),
                ),
              ),
            ),
          ),
        )
        .toList();
  }

  Widget _buildTabContainer(
      {required double widthPadding,
      required double heightPadding,
      required String ratingCount,
      required List<String> ratings,
      required String text,
      String? reviewText}) {
    EdgeInsetsGeometry padding = const EdgeInsets.only(left: 10, top: 10);

    return ratingCount.isEmpty
        ? const Center(
            child: Text("Ratings will be updated on a three-month cycle."))
        : Padding(
            padding: const EdgeInsets.only(left: 10, top: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    RatingBarIndicator(
                      rating: double.tryParse(ratingCount) ?? 0.0,
                      itemBuilder: (context, index) => const Icon(
                        Icons.star,
                        color: Colors.amber,
                      ),
                      itemCount: 5,
                      itemSize: 55.0,
                      direction: Axis.horizontal,
                    ),
                    // SizedBox(
                    //   width: 8,
                    // ),
                    // Container(
                    //   padding: EdgeInsets.symmetric(
                    //       horizontal: widthPadding * .02,
                    //       vertical: heightPadding * .004),
                    //   decoration: BoxDecoration(
                    //     color: Colors.green,
                    //     borderRadius: BorderRadius.circular(8.0),
                    //   ),
                    //   child: Row(
                    //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //     mainAxisSize: MainAxisSize.min,
                    //     children: [
                    //       Text(
                    //         '${ratingCount}',
                    //         textScaler: TextScaler.linear(1.0),
                    //         style: GoogleFonts.nunito(
                    //             fontWeight: FontWeight.w700,
                    //             color: Colors.white),
                    //       ),
                    //       SizedBox(
                    //         width: widthPadding * .010,
                    //       ),
                    //       Image.asset(
                    //         AppImages().startrating,
                    //         color: Colors.white,
                    //         scale: 2.4,
                    //       ),
                    //     ],
                    //   ),
                    // ),
                  ],
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                      border: Border.all(color: const Color(0XFFADADAD)),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text('${text}',
                      textScaler: const TextScaler.linear(1.2),
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Colors.black)),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// Add spacing before comment list
                        // SizedBox(height: 12),

                        /// Ratings list inside a container
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0XFFF4F6FF),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(ratings.length, (index) {
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 5),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 5),
                                      child: SvgPicture.asset(
                                        'assets/comments.svg',
                                        color: const Color(0XFFD9D9D9),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      width: widthPadding * 0.8,
                                      child: Text(
                                        ratings[index],
                                        textScaleFactor: 1.1,
                                        style: GoogleFonts.nunito(
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0XFF2E2E2E),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                        ),
                        //             SizedBox(height: 12),
                        //                         reviewText != ""
                        //   ?
                        //             Text('Comments',
                        //                // textScaleFactor: 1.2,
                        //                 style: GoogleFonts.nunito(
                        //   fontSize: 18,
                        //   color: Colors.black,
                        //   fontWeight: FontWeight.w700,
                        // )):SizedBox.shrink(),
                        //             SizedBox(height: MediaQuery.sizeOf(context).height * 0.010),

                        //             /// Review text container
                        //            reviewText != ""
                        //   ?
                        //             Container(
                        //               padding: EdgeInsets.symmetric(
                        //                   horizontal: widthPadding * 0.04,
                        //                   vertical: heightPadding * 0.02),
                        //               width: MediaQuery.of(context).size.width,
                        //               decoration: BoxDecoration(
                        //                 color: Colors.grey.shade200,
                        //                 borderRadius: BorderRadius.circular(12.0),
                        //               ),
                        //               child: Text(
                        //                 reviewText!,
                        //                 textScaleFactor: 1.2,
                        //                 style: GoogleFonts.nunito(
                        //                     fontWeight: FontWeight.w400, color: Colors.black),
                        //               ),
                        //             ):SizedBox.shrink(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                )
              ],
            ),
          );
  }
}
