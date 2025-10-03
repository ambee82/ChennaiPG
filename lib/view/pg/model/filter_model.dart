class FilterModel {
  final String min;
  final String max;
  final List<String> selectedRoomType;
  final List<String> selectedAmenities;
  final String selectedPgFor;
  final String selectedRating;
  final String selectedFoodPreference;

  const FilterModel({
    this.min = '',
    this.max = '',
    this.selectedRoomType = const [],
    this.selectedAmenities = const [],
    this.selectedPgFor = '',
    this.selectedRating = '',
    this.selectedFoodPreference = '',
  });

  FilterModel copyWith({
    String? min,
    String? max,
    List<String>? selectedRoomType,
    List<String>? selectedAmenities,
    String? selectedPgFor,
    String? selectedRating,
    String? selectedFoodPreference,
  }) {
    return FilterModel(
      min: min ?? this.min,
      max: max ?? this.max,
      selectedRoomType: selectedRoomType ?? this.selectedRoomType,
      selectedAmenities: selectedAmenities ?? this.selectedAmenities,
      selectedPgFor: selectedPgFor ?? this.selectedPgFor,
      selectedRating: selectedRating ?? this.selectedRating,
      selectedFoodPreference:
          selectedFoodPreference ?? this.selectedFoodPreference,
    );
  }
}
