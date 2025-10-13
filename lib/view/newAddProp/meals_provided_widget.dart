import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import '../../modal/appconfigModal.dart';
import 'food_selection_state.dart';

class MealsProvidedWidget extends ConsumerStatefulWidget {
  final List<TenantType> foodProviderdata;

  const MealsProvidedWidget({
    super.key,
    required this.foodProviderdata,
  });

  @override
  ConsumerState<MealsProvidedWidget> createState() =>
      _MealsProvidedWidgetState();
}

class _MealsProvidedWidgetState extends ConsumerState<MealsProvidedWidget> {
  final meals = {
    'Breakfast': false,
    'Lunch': false,
    'Dinner': false,
  };

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final foodSelection = ref.watch(foodSelectionProvider);

    return Padding(
      padding: const EdgeInsets.only(
          left: 16.0, right: 10.0, top: 16.0, bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Meals Provided',
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              Transform.scale(
                scale: 0.6,
                child: Switch(
                  value: foodSelection.isFoodProvided,
                  activeColor: AppColors.app_primary_color,
                  onChanged: (value) {
                    ref
                        .read(foodSelectionProvider.notifier)
                        .setIsFoodProvided(value);
                  },
                ),
              ),
            ],
          ),
          if (foodSelection.isFoodProvided)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...meals.keys.map(
                  (meal) => SizedBox(
                    height: 30,
                    child: CheckboxListTile(
                      checkColor: Colors.white,
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.app_primary_color,
                      side: WidgetStateBorderSide.resolveWith(
                        (Set<WidgetState> states) {
                          if (states.contains(WidgetState.selected)) {
                            return const BorderSide(
                                color: AppColors.secondary_color);
                          }
                          return BorderSide(
                            width: 1.5,
                            color: Colors.grey.withOpacity(0.8),
                          );
                        },
                      ),
                      title: Text(meal),
                      value: foodSelection.selectedMeals.contains(meal),
                      onChanged: (bool? value) {
                        final notifier =
                            ref.read(foodSelectionProvider.notifier);
                        if (value == true) {
                          notifier.addMeal(meal);
                        } else {
                          notifier.removeMeal(meal);
                        }
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 15, right: 8),
                  child: Row(
                    children: [
                      Text(
                        'Food Offered:',
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const Spacer(),
                      Expanded(
                        child: Align(
                            alignment: Alignment.topRight,
                            child: DropdownButtonFormField2<String>(
                              isExpanded: true,
                              value: (foodSelection.foodType != null &&
                                      foodSelection.foodType!.isNotEmpty)
                                  ? foodSelection.foodType
                                  : null,
                              hint: const Text(
                                "Select",
                                style:
                                    TextStyle(color: Colors.grey, fontSize: 13),
                              ),
                              decoration: InputDecoration(
                                  contentPadding: EdgeInsets.zero,
                                  constraints:
                                      const BoxConstraints(maxHeight: 35),
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(3),
                                      borderSide: const BorderSide(
                                          color: AppColors.app_primary_color)),
                                  focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(3),
                                      borderSide: const BorderSide(
                                          color: AppColors.app_primary_color)),
                                  enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(3),
                                      borderSide: const BorderSide(
                                          color: AppColors.app_primary_color)),
                                  disabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(3),
                                      borderSide: const BorderSide(
                                          color: AppColors.app_primary_color))),
                              items: widget.foodProviderdata.map((foodType) {
                                return DropdownMenuItem<String>(
                                  value: foodType.name,
                                  child: Text(foodType.name,
                                      overflow: TextOverflow.ellipsis),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  ref
                                      .read(foodSelectionProvider.notifier)
                                      .setFoodProvider(value);
                                }
                              },
                              dropdownStyleData: DropdownStyleData(
                                maxHeight: 200,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                              ),
                              menuItemStyleData: const MenuItemStyleData(
                                height: 30,
                              ),
                            )),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
