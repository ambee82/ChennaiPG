import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:who_we/view/pg/state_management/pg_request_state.dart';

class PgRequestNotifier extends StateNotifier<PgRequestState> {
  PgRequestNotifier() : super(PgRequestState());

  void addLocation(LocationSelected location) {
    if (!state.selectedLocations.contains(location)) {
      state = state.copyWith(
        selectedLocations: [...state.selectedLocations, location],
      );
    }
  }

  void removeLocation(String area) {
    state = state.copyWith(
      selectedLocations:
          state.selectedLocations.where((l) => l.area != area).toList(),
    );
  }

  void setMin(int min) {
    state = state.copyWith(minPrice: min);
  }

  void setMax(int max) {
    state = state.copyWith(maxPrice: max);
  }

  void setPgFor(String value) {
    if (state.pgFor == value) {
      state = state.copyWith(pgFor: '');
      return;
    }
    state = state.copyWith(pgFor: value);
  }

  void setRoomType(String value) {
    final newList = [...state.selectedRoomType];
    if (newList.contains(value)) {
      newList.remove(value);
    } else {
      newList.add(value);
    }
    state = state.copyWith(selectedRoomType: newList);
  }

  void setFoodCategory(String value) {
    if (state.foodCategory == value) {
      state = state.copyWith(foodCategory: '');
      return;
    }
    state = state.copyWith(foodCategory: value);
  }

  void toggleAmenity(String amenity) {
    final newList = [...state.amenities];
    if (newList.contains(amenity)) {
      newList.remove(amenity);
    } else {
      newList.add(amenity);
    }
    state = state.copyWith(amenities: newList);
  }

  void setRating(String rating) {
    if (state.selectedRating == rating) {
      state = state.copyWith(selectedRating: '');
      return;
    }
    state = state.copyWith(selectedRating: rating);
  }

  void setBathroom(String value) {
    if (state.bathroom == value) {
      state = state.copyWith(bathroom: '');
      return;
    }
    state = state.copyWith(bathroom: value);
  }

  void toggleBill(String bill) {
    final newList = [...state.bills];
    if (newList.contains(bill)) {
      newList.remove(bill);
    } else {
      newList.add(bill);
    }
    state = state.copyWith(bills: newList);
  }

  void toggleMeal(String meal) {
    final newList = [...state.meals];
    if (newList.contains(meal)) {
      newList.remove(meal);
    } else {
      newList.add(meal);
    }
    state = state.copyWith(meals: newList);
  }

  void setGuestAllowed(String value) {
    if (state.guestAllowed == value) {
      state = state.copyWith(guestAllowed: '');
      return;
    }
    state = state.copyWith(guestAllowed: value);
  }

  void setDepositMin(int min) {
    state = state.copyWith(depositMinPrice: min);
  }

  void setDepositMax(int max) {
    state = state.copyWith(depositMaxPrice: max);
  }

  void reset() {
    state = PgRequestState();
  }
}
