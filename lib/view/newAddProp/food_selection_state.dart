import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:who_we/view/newAddProp/food_selection_notifier.dart';

class FoodSelectionState extends Equatable {
  final List<String> selectedMeals;
  final String? foodType;
  final bool isFoodProvided;

  const FoodSelectionState({
    this.selectedMeals = const [],
    this.foodType,
    this.isFoodProvided = false,
  });

  FoodSelectionState copyWith({
    List<String>? selectedMeals,
    String? foodType,
    bool? isFoodProvided,
  }) {
    return FoodSelectionState(
      selectedMeals: selectedMeals ?? this.selectedMeals,
      foodType: foodType,
      isFoodProvided: isFoodProvided ?? this.isFoodProvided,
    );
  }

  @override
  List<Object?> get props =>
      [selectedMeals, foodType, isFoodProvided];
}

final foodSelectionProvider =
    StateNotifierProvider<FoodSelectionNotifier, FoodSelectionState>(
  (ref) => FoodSelectionNotifier(),
);
