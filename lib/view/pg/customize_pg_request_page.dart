import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/text_constants.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:who_we/view/pg/state_management/pg_request_state.dart';
import 'package:who_we/widgets/placeSearchContainer.dart';

import 'customized_pg_list_screen.dart';

class CustomizePgRequestPage extends ConsumerStatefulWidget {
  final int userType;

  const CustomizePgRequestPage({required this.userType, super.key});

  @override
  ConsumerState<CustomizePgRequestPage> createState() =>
      _CustomizePgRequestPageState();
}

class _CustomizePgRequestPageState
    extends ConsumerState<CustomizePgRequestPage> {
  final minController = TextEditingController();
  final maxController = TextEditingController();
  final depositMinController = TextEditingController();
  final depositMaxController = TextEditingController();
  final GlobalKey<SearchContainerState> searchContainerKey =
      GlobalKey<SearchContainerState>();
  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    await Future.delayed(Duration.zero);
    ref.read(pgRequestProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final pgRequestState = ref.watch(pgRequestProvider);
    final pgRequestNotifier = ref.read(pgRequestProvider.notifier);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          title: Text(
            'Customize PG',
            style: GoogleFonts.nunito(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(
              height: 1,
              color: Colors.grey[200],
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      ),
                    ],
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppColors.app_primary_color),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _titleText('Location'),
                      const SizedBox(height: 10),
                      SearchContainer(
                        key: searchContainerKey,
                        controller: searchController,
                        width: MediaQuery.of(context).size.width * 0.90,
                        selectedDistrict: 'Chennai',
                        onLocationLatLng: (lat, long) async {
                          final placeMarks =
                              await placemarkFromCoordinates(lat, long);
                          String area = '';
                          String city = '';
                          if (placeMarks.isNotEmpty) {
                            searchController.text = '';
                            area = (placeMarks.first.subLocality ?? '').isEmpty
                                ? placeMarks.first.locality ?? ''
                                : placeMarks.first.subLocality ?? '';
                            city = placeMarks.first.locality ?? '';
                          }
                          pgRequestNotifier.addLocation(LocationSelected(
                              area: area, city: city, lat: lat, long: long));
                        },
                      ),
                      const SizedBox(height: 15),
                      if (pgRequestState.selectedLocations.isNotEmpty) ...[
                        SizedBox(
                            height: 40,
                            child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount:
                                    pgRequestState.selectedLocations.length,
                                itemBuilder: (context, index) {
                                  final location =
                                      pgRequestState.selectedLocations[index];
                                  return Container(
                                      margin: const EdgeInsets.only(right: 10),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              location.area,
                                              style: GoogleFonts.nunito(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.black,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            GestureDetector(
                                              onTap: () {
                                                pgRequestNotifier
                                                    .removeLocation(
                                                        location.area);
                                              },
                                              child: const Icon(
                                                Icons.close,
                                                size: 18,
                                              ),
                                            ),
                                          ]));
                                })),
                        const SizedBox(height: 15),
                      ],
                      _titleText('Rent Price Range'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              decoration: _inputDecoration('Min Price'),
                              onChanged: (value) {
                                if (value.isNotEmpty) {
                                  pgRequestNotifier.setMin(int.parse(value));
                                }
                              },
                              controller: minController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: TextField(
                              decoration: _inputDecoration('Max Price'),
                              onChanged: (value) {
                                if (value.isNotEmpty) {
                                  pgRequestNotifier.setMax(int.parse(value));
                                }
                              },
                              controller: maxController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      _titleText('Deposit Price Range'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              decoration: _inputDecoration('Min Price'),
                              onChanged: (value) {
                                if (value.isNotEmpty) {
                                  pgRequestNotifier
                                      .setDepositMin(int.parse(value));
                                }
                              },
                              controller: depositMinController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: TextField(
                              decoration: _inputDecoration('Max Price'),
                              onChanged: (value) {
                                if (value.isNotEmpty) {
                                  pgRequestNotifier
                                      .setDepositMax(int.parse(value));
                                }
                              },
                              controller: depositMaxController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                            ),
                          ),
                        ],
                      ),
                      _buildChipExpansion(
                        title: 'Room Type',
                        items: TextConstants.roomTypes,
                        selectedItems: pgRequestState.selectedRoomType,
                        onTap: pgRequestNotifier.setRoomType,
                      ),
                      _buildChipExpansion(
                        title: 'PG For',
                        items: TextConstants.pgForOptions,
                        selectedItems: [pgRequestState.pgFor],
                        onTap: pgRequestNotifier.setPgFor,
                      ),
                      _buildChipExpansion(
                        title: 'Food Preference',
                        items: TextConstants.foodOptions,
                        selectedItems: [pgRequestState.foodCategory],
                        onTap: pgRequestNotifier.setFoodCategory,
                      ),
                      _buildChipExpansion(
                        title: 'Meals',
                        items: TextConstants.meals,
                        selectedItems: pgRequestState.meals,
                        onTap: pgRequestNotifier.toggleMeal,
                      ),
                      Theme(
                        data: Theme.of(context).copyWith(
                          dividerColor: Colors.transparent,
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          hoverColor: Colors.transparent,
                        ),
                        child: ExpansionTile(
                          title: _titleText('Search PG by rating'),
                          tilePadding: EdgeInsets.zero,
                          iconColor: AppColors.app_primary_color,
                          collapsedIconColor: AppColors.app_primary_color,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Wrap(
                                alignment: WrapAlignment.start,
                                crossAxisAlignment: WrapCrossAlignment.start,
                                spacing: 8,
                                children: List.generate(5, (index) {
                                  final starValue = (index + 1).toString();
                                  final selectedRating = int.tryParse(
                                          pgRequestState.selectedRating) ??
                                      0;
                                  return GestureDetector(
                                    onTap: () =>
                                        pgRequestNotifier.setRating(starValue),
                                    child: Icon(
                                      Icons.star,
                                      size: 32,
                                      color: index < selectedRating
                                          ? AppColors.app_primary_color
                                          : Colors.grey[400],
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildChipExpansion(
                        title: 'Amenities',
                        items: TextConstants.amenities,
                        selectedItems: pgRequestState.amenities,
                        onTap: pgRequestNotifier.toggleAmenity,
                      ),
                      _buildChipExpansion(
                        title: 'Bathroom',
                        items: TextConstants.bathroom,
                        selectedItems: [pgRequestState.bathroom],
                        onTap: pgRequestNotifier.setBathroom,
                      ),
                      _buildChipExpansion(
                        title: 'Bills',
                        items: TextConstants.bills,
                        selectedItems: pgRequestState.bills,
                        onTap: pgRequestNotifier.toggleBill,
                      ),
                      _buildChipExpansion(
                        title: 'Guest Allowed',
                        items: TextConstants.guestAllowed,
                        selectedItems: [pgRequestState.guestAllowed],
                        onTap: pgRequestNotifier.setGuestAllowed,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (MediaQuery.of(context).viewInsets.bottom == 0)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          pgRequestNotifier.reset();
                          minController.text = '';
                          maxController.text = '';
                          depositMinController.text = '';
                          depositMaxController.text = '';
                        },
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Center(
                            child: Text(
                              'Reset',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          if (minController.text.trim().isNotEmpty &&
                              maxController.text.trim().isNotEmpty) {
                            if (int.parse(minController.text) >
                                int.parse(maxController.text)) {
                              SnackBarUtils.showErrorSnackBar(
                                context,
                                'Min price should be less than max price',
                              );
                              return;
                            }
                          }
                          if (depositMinController.text.trim().isNotEmpty &&
                              depositMaxController.text.trim().isNotEmpty) {
                            if (int.parse(depositMinController.text) >
                                int.parse(depositMaxController.text)) {
                              SnackBarUtils.showErrorSnackBar(
                                context,
                                'Min price should be less than max price',
                              );
                              return;
                            }
                          }
                          if (widget.userType == 1)
                            ref
                                .read(pgListProvider.notifier)
                                .customizePgTenant(pgRequestState);
                          else
                            ref
                                .read(pgListProvider.notifier)
                                .customizePgGuest(pgRequestState);

                          Navigator.push(context, MaterialPageRoute(
                            builder: (context) {
                              return CustomizedPgListScreen(
                                userType: widget.userType,
                              );
                            },
                          ));
                        },
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.app_primary_color,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Center(
                            child: Text(
                              'Apply',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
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
      ),
    );
  }

  Widget _titleText(String title) {
    return Text(
      title,
      style: GoogleFonts.nunito(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      prefixText: '₹',
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: AppColors.app_primary_color),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: AppColors.app_primary_color),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.grey),
      ),
    );
  }

  Widget _buildChipExpansion({
    required String title,
    required List<String> items,
    required List<String> selectedItems,
    required Function(String) onTap,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
      ),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: _titleText(title),
        iconColor: AppColors.app_primary_color,
        collapsedIconColor: AppColors.app_primary_color,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.start,
              alignment: WrapAlignment.start,
              spacing: 8,
              runSpacing: 8,
              children: items.map((item) {
                final isSelected = selectedItems.contains(item);
                return GestureDetector(
                  onTap: () => onTap(item),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.app_primary_color
                          : Colors.grey[200],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      item,
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? Colors.white : Colors.grey[700],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
