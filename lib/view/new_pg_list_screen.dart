import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:share_plus/share_plus.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/controllers/propertyMaps.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/pg/model/favorite_model_hive.dart';
import 'package:who_we/view/pg/naer_to_you_tab.dart';
import 'package:who_we/view/pg/no_recent_search.dart';
import 'package:who_we/view/pg/pg_details_container.dart';
import 'package:who_we/view/pg/pg_details_view_screen.dart';
import 'package:who_we/view/pg/pg_filter_screen.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:who_we/widgets/customLoader.dart';
import 'package:who_we/view/propertydetails.dart';
import 'filter_screen.dart';
import 'listPropertyMapScreen.dart';
import 'newLoginSignup/loginSignUp.dart';
import 'package:who_we/utils/no_leading_space_formatter.dart';

class NewPgListScreen extends ConsumerStatefulWidget {
  final String currentLocation;
  final int userType;

  NewPgListScreen({
    Key? key,
    required this.currentLocation,
    required this.userType,
  }) : super(key: key);

  @override
  ConsumerState<NewPgListScreen> createState() => _NewPgListScreenState();
}

class _NewPgListScreenState extends ConsumerState<NewPgListScreen>
    with SingleTickerProviderStateMixin {
  TextEditingController searchController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    loadData();
  }

  Future<void> loadData() async {
    await Future.delayed(Duration.zero);
    await ref.read(pgListProvider.notifier).setLoggedIn();
    ref.read(pgListProvider.notifier).clearAll(widget.userType);
  }

  @override
  void dispose() {
    searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pgListState = ref.watch(pgListProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Icon(
                        Icons.arrow_back_ios,
                        color: AppColors.app_primary_color,
                      )),
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: TextField(
                        controller: searchController,
                        inputFormatters: [NoLeadingSpaceFormatter()],
                        decoration: InputDecoration(
                          hintText: 'Search by city or area',
                          hintStyle: GoogleFonts.poppins(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                          focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: AppColors.app_primary_color),
                              borderRadius: BorderRadius.circular(12)),
                          enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: AppColors.app_primary_color),
                              borderRadius: BorderRadius.circular(12)),
                          disabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: AppColors.app_primary_color),
                              borderRadius: BorderRadius.circular(12)),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppColors.app_primary_color,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                        onChanged: (value) {
                          ref.read(pgListProvider.notifier).searchProperties(
                              value, _tabController.index == 1);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      Get.to(
                        PgFilterScreen(userType: widget.userType),
                        transition: Transition.rightToLeft,
                        duration: const Duration(milliseconds: 500),
                      );
                    },
                    child: Container(
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.app_primary_color),
                      ),
                      child: Transform.rotate(
                        angle: 90 * 3.1415926535 / 180,
                        child: const Icon(
                          Icons.tune,
                          color: AppColors.app_primary_color,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
            TabBar(
              controller: _tabController,
              labelColor: AppColors.app_primary_color,
              unselectedLabelColor: Colors.grey[500],
              onTap: (value) {
                switch (value) {
                  case 0:
                    ref
                        .read(pgListProvider.notifier)
                        .searchProperties(searchController.text, false);
                    break;
                }
              },
              indicatorColor: AppColors.app_primary_color,
              padding: const EdgeInsets.only(left: 8, right: 8, bottom: 15),
              tabs: const [
                Tab(
                  icon: Icon(Icons.home_outlined),
                  text: '      Recommended     ',
                ),
                Tab(
                  icon: Icon(Icons.person_outline),
                  text: '      Near to you     ',
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  pgListState.isLoading
                      ? const Center(child: CustomLoader())
                      : pgListState.properties.isEmpty
                          ? const NoRecentSearch(
                              title: 'No properties available',
                            )
                          : searchController.text.isNotEmpty &&
                                  pgListState.searchProperties.isEmpty
                              ? const NoRecentSearch(
                                  title: 'No search results found',
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  itemCount: searchController.text.isNotEmpty
                                      ? pgListState.searchProperties.length
                                      : pgListState.properties.length,
                                  itemBuilder: (context, index) {
                                    final property = searchController
                                            .text.isNotEmpty
                                        ? pgListState.searchProperties[index]
                                        : pgListState.properties[index];
                                    return PgDetailsContainer(
                                      property: property,
                                      isLoggedIn: pgListState.isLoggedIn,
                                      onFavoriteToggle: () async {
                                        if (pgListState.isLoggedIn) {
                                          ref
                                              .read(pgListProvider.notifier)
                                              .toggleFavorite(property.id ?? 0);
                                        } else {
                                          ref
                                              .read(pgListProvider.notifier)
                                              .toggleFavoriteGuest(
                                                property.id ?? 0,
                                                property.propertyName ?? '',
                                                property.shareLink ?? '',
                                                property.location?.area ?? '',
                                                property.media.first.filePath ??
                                                    '',
                                                property.overallrating ?? '',
                                                property.pgRent?.firstOrNull
                                                        ?.split('-')
                                                        .firstOrNull ??
                                                    '',
                                                property.roomCategory,
                                              );
                                        }
                                      },
                                    );
                                  },
                                ),
                  NearToYouTab(
                    isGuest: pgListState.isLoggedIn,
                    searchController: searchController,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: pgListState.isLoading ||
              MediaQuery.of(context).viewInsets.bottom != 0
          ? const SizedBox()
          : Container(
              margin: const EdgeInsets.only(bottom: 16),
              height: 43,
              child: FloatingActionButton.extended(
                onPressed: () {
                  if (pgListState.pgLocations.isNotEmpty) {
                    Get.delete<PropertyMapController>();
                    Get.to(() =>
                        PropertyMapScreen(properties: pgListState.pgLocations));
                  } else {
                    SnackBarUtils.showErrorSnackBar(
                        context, "No properties available");
                  }
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                label: const Text(
                  "Maps",
                  style: TextStyle(color: Colors.white),
                ),
                extendedPadding: const EdgeInsets.symmetric(horizontal: 8),
                icon: const Icon(
                  Icons.map,
                  color: Colors.white,
                ),
                backgroundColor: AppColors.app_primary_color,
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
