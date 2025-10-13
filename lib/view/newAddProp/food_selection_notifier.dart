// food_selection_notifier.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'food_selection_state.dart';

class FoodSelectionNotifier extends StateNotifier<FoodSelectionState> {
  FoodSelectionNotifier() : super(const FoodSelectionState());

  void addMeal(String meal) {
    final orderedMeals = ['Breakfast', 'Lunch', 'Dinner'];
    if (!state.selectedMeals.contains(meal)) {
      final updatedMeals = [...state.selectedMeals, meal];

      updatedMeals.sort(
        (a, b) => orderedMeals.indexOf(a).compareTo(orderedMeals.indexOf(b)),
      );

      state = state.copyWith(
        selectedMeals: updatedMeals,
        foodType: state.foodType,
      );
    }
  }

  void removeMeal(String meal) {
    state = state.copyWith(
        selectedMeals: state.selectedMeals.where((m) => m != meal).toList(),
        foodType: state.foodType);
  }

  void setFoodProvider(String provider) {
    state = state.copyWith(foodType: provider);
  }

  void setIsFoodProvided(bool value) {
    state = state
        .copyWith(isFoodProvided: value, foodType: null, selectedMeals: []);
  }

  void reset() {
    state = const FoodSelectionState();
  }

  void initState(
      {required bool isFoodProvided,
      String? foodType,
      required List<String> selectedMeals}) {
    state = FoodSelectionState(
      isFoodProvided: isFoodProvided,
      foodType: foodType,
      selectedMeals: selectedMeals,
    );
  }
}
