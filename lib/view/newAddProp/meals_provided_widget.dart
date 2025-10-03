import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/view/newAddProp/addPropHome.dart';

class MealsProvidedWidget extends StatefulWidget {
  final List<TenantType> foodProviderdata;
  final Function(bool) foodChoic;

  final bool? initialIsFoodProvided;
  final List<String>? initialMeals;
  final String? initialFoodProvider;

  const MealsProvidedWidget({
    super.key,
    required this.foodProviderdata,
    required this.foodChoic,
    this.initialIsFoodProvided,
    this.initialMeals,
    this.initialFoodProvider,
  });

  @override
  State createState() => _MealsProvidedWidgetState();
}

class _MealsProvidedWidgetState extends State<MealsProvidedWidget> {
  late bool isFoodProvided;
  late Map<String, bool> meals;
  String? foodSelectionQ;

  @override
  void initState() {
    super.initState();
    print('Jara');
    print(widget.initialIsFoodProvided);
    print(widget.initialMeals);
    print(widget.initialFoodProvider);
    isFoodProvided = widget.initialIsFoodProvided ?? false;

    meals = {
      'Breakfast': widget.initialMeals?.contains('Breakfast') ?? false,
      'Lunch': widget.initialMeals?.contains('Lunch') ?? false,
      'Dinner': widget.initialMeals?.contains('Dinner') ?? false,
    };

    foodSelectionQ = widget.initialFoodProvider ??
        (widget.foodProviderdata.isNotEmpty
            ? widget.foodProviderdata[0].name
            : null);
    Future.microtask(() {
      final foodSelection = Provider.of<FoodSelection>(context, listen: false);
      foodSelection.setisFoodProvided(isFoodProvided);

      if (isFoodProvided) {
        meals.forEach((meal, selected) {
          if (selected) foodSelection.addMeal(meal);
        });
        if (foodSelectionQ != null) {
          foodSelection.setFoodProvider(foodSelectionQ!);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    FoodSelection foodSelection =
        Provider.of<FoodSelection>(context, listen: false);

    return Padding(
      padding: const EdgeInsets.only(
          left: 16.0, right: 10.0, top: 16.0, bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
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
                  value: isFoodProvided,
                  activeColor: AppColors.app_primary_color,
                  onChanged: (value) {
                    setState(() {
                      isFoodProvided = value;
                      widget.foodChoic(value);
                      foodSelection.setisFoodProvided(value);
                    });
                  },
                ),
              ),
            ],
          ),

          // Show meals & dropdown only if switch is ON
          if (isFoodProvided)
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
                      title: Text(
                        meal,
                        style: GoogleFonts.nunito(fontSize: 16.0),
                      ),
                      value: meals[meal],
                      onChanged: (bool? value) {
                        setState(() {
                          meals[meal] = value ?? false;
                          if (value == true) {
                            foodSelection.addMeal(meal);
                          } else {
                            foodSelection.removeMeal(meal);
                          }
                        });
                      },
                    ),
                  ),
                ),

                // Dropdown row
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
                          child: DropdownButtonFormField<String>(
                            isDense: true,
                            value: foodSelectionQ,
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              constraints: const BoxConstraints(maxWidth: 140),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                    color: AppColors.app_primary_color),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                    color: AppColors.app_primary_color),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                    color: AppColors.app_primary_color),
                              ),
                            ),
                            dropdownColor: Colors.white,
                            items: widget.foodProviderdata.map((foodType) {
                              return DropdownMenuItem<String>(
                                value: foodType.name,
                                child: SizedBox(
                                  height: 24,
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      foodType.name,
                                      style: GoogleFonts.nunito(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                foodSelectionQ = value;
                                if (value != null) {
                                  foodSelection.setFoodProvider(value);
                                }
                              });
                            },
                          ),
                        ),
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
