import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/pg/filtered_pg_list_screen.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';

class PgFilterScreen extends ConsumerStatefulWidget {
  final int userType;

  const PgFilterScreen({required this.userType, super.key});

  @override
  ConsumerState<PgFilterScreen> createState() => _PgFilterScreenState();
}

class _PgFilterScreenState extends ConsumerState<PgFilterScreen> {
  final minController = TextEditingController();
  final maxController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    await Future.delayed(Duration.zero);
    final model = ref.read(pgListProvider).filterModel;
    minController.text = model.min;
    maxController.text = model.max;
  }

  @override
  Widget build(BuildContext context) {
    final filterState = ref.watch(pgListProvider);
    final filterNotifier = ref.read(pgListProvider.notifier);

    final roomTypes = ['Single', 'Double Sharing', 'Triple Sharing'];
    final pgForOptions = ['Male', 'Female'];
    final foodOptions = ['Veg', 'Non-Veg', 'Both'];
    final amenities = [
      'AC',
      'Internet Services',
      'Lift',
      'Parking',
      'Power backup',
      'Common TV',
      'Refrigerator',
      'Cooking Allowed',
      'Washing machine',
      'Security'
    ];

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
          actions: [
            GestureDetector(
              onTap: () {
                filterNotifier.filterClearAll();
                minController.clear();
                maxController.clear();
              },
              child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  margin: const EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: const Text('Clear All')),
            )
          ],
          title: Text(
            'Filters',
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
        body: Container(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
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
                        Text(
                          'Price Range',
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                                child: TextField(
                              decoration: InputDecoration(
                                  hintText: 'Min Price',
                                  prefixText: '₹',
                                  contentPadding: const EdgeInsets.symmetric(
                                      vertical: 10, horizontal: 12),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      borderSide: const BorderSide(
                                          color: AppColors.app_primary_color)),
                                  focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      borderSide: const BorderSide(
                                          color: AppColors.app_primary_color)),
                                  disabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      borderSide: const BorderSide(
                                          color: Colors.grey))),
                              onChanged: (value) {
                                filterNotifier.setMin(value);
                              },
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              controller: minController,
                            )),
                            const SizedBox(
                              width: 20,
                            ),
                            Expanded(
                                child: TextField(
                              decoration: InputDecoration(
                                  hintText: 'Max Price',
                                  prefixText: '₹',
                                  contentPadding: const EdgeInsets.symmetric(
                                      vertical: 10, horizontal: 12),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      borderSide: const BorderSide(
                                          color: AppColors.app_primary_color)),
                                  focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      borderSide: const BorderSide(
                                          color: AppColors.app_primary_color)),
                                  disabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15),
                                      borderSide: const BorderSide(
                                          color: Colors.grey))),
                              onChanged: (value) {
                                filterNotifier.setMax(value);
                              },
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              controller: maxController,
                            )),
                          ],
                        ),
                        const SizedBox(height: 20),

                        Text(
                          'Room Type',
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: roomTypes.map((room) {
                            final isSelected = filterState
                                .filterModel.selectedRoomType
                                .contains(room);
                            return GestureDetector(
                              onTap: () => filterNotifier.toggleRoomType(room),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.app_primary_color
                                      : Colors.grey[200],
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  room,
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey[700],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),

                        // PG For
                        Text(
                          'PG For',
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: pgForOptions.map((pg) {
                            final isSelected = filterState
                                .filterModel.selectedPgFor
                                .contains(pg);
                            return GestureDetector(
                              onTap: () => filterNotifier.togglePgFor(pg),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.app_primary_color
                                      : Colors.grey[200],
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  pg,
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey[700],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Food Preference',
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: foodOptions.map((food) {
                            final isSelected = filterState
                                    .filterModel.selectedFoodPreference ==
                                food;
                            return GestureDetector(
                              onTap: () =>
                                  filterNotifier.toggleFoodPreference(food),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.app_primary_color
                                      : Colors.grey[200],
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  food,
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey[700],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Search PG by rating',
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: List.generate(5, (index) {
                            final starValue = (index + 1).toString();
                            final selectedRating = int.tryParse(
                                    filterState.filterModel.selectedRating) ??
                                0;
                            return GestureDetector(
                              onTap: () =>
                                  filterNotifier.toggleStarRating(starValue),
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
                        const SizedBox(height: 20),
                        Text(
                          'Amenities',
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: amenities.map((amenity) {
                            final isSelected = filterState
                                .filterModel.selectedAmenities
                                .contains(amenity);
                            return GestureDetector(
                              onTap: () =>
                                  filterNotifier.toggleAmenity(amenity),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.app_primary_color
                                      : Colors.grey[200],
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  amenity,
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey[700],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Bottom Buttons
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
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Center(
                            child: Text(
                              'Close',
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
                        onTap: () {
                          if (minController.text.trim().isNotEmpty &&
                              maxController.text.trim().isNotEmpty) {
                            if (int.parse(minController.text) >
                                int.parse(maxController.text)) {
                              SnackBarUtils.showErrorSnackBar(context,
                                  'Min price should be less than max price');
                              return;
                            }
                          }
                          if (widget.userType == 0)
                            ref
                                .read(pgListProvider.notifier)
                                .filterPropertiesGuest();
                          else
                            ref
                                .read(pgListProvider.notifier)
                                .filterPropertiesTenant();
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => FilteredPgListScreen(
                                  userType: widget.userType,
                                ),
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
      ),
    );
  }
}
