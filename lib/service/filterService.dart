

import 'dart:convert';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FilterService {
  // Singleton Pattern
  static final FilterService _instance = FilterService._internal();
  factory FilterService() => _instance;
  FilterService._internal();

  // Default filter values
  final Map<String, dynamic> _defaultFilters = {
    'selectedPropertyType': null,
    'selectedBhkType': null,
    'selectedFurnishing': null,
    'selectedTenantType': null,
    'selectedAvailability': null,
    'selectedRange': "",
    'selectedCategory': null,
    'selectedDisabled': "",
    'selectedRating': 0,
    // '_minPrice': 0,
    // '_maxPrice': 1000000,
    'selectedMinArea': "",
    'selectedMaxArea': "",
    'selectedFacing': "",
    'selectedCommunity': "",
    'selectedPropertyAge': null,
    'selectedFoodProvider': "",
    'selectedGender': "",
    'selectedRoomcategoriesTypes': [],
    'selectedPGMiaxPrice': "",
    'selectedPGMinPrice': "",
  };

  Future<void> clearAllFilters() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Clear individual fields in SharedPreferences
    for (var key in _defaultFilters.keys) {
      if (_defaultFilters[key] is int) {
        Logger().d("Clearing $key with value ${_defaultFilters[key]}");
        await prefs.setInt(key, _defaultFilters[key] ?? -1);
      } else if (_defaultFilters[key] is String) {
         Logger().d("Clearing $key with value ${_defaultFilters[key]}");
        await prefs.setString(key, _defaultFilters[key] ?? "");
      } else if (_defaultFilters[key] is List<String>) {
         Logger().d("Clearing $key with value ${_defaultFilters[key]}");
      await prefs.setStringList(key, _defaultFilters[key] as List<String>);
    } else if (_defaultFilters[key] is List) {
       Logger().d("Clearing $key with value ${_defaultFilters[key]}");
      // Handle other types of lists if necessary
      await prefs.setStringList(
          key, (_defaultFilters[key] as List).map((e) => e.toString()).toList());
    }
    }
  }

  Future<void> saveFilters(Map<String, dynamic> filters) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    for (var key in filters.keys) {
      if (filters[key] is int) {
        await prefs.setInt(key, filters[key] ?? -1);
      } else if (filters[key] is String) {
        await prefs.setString(key, filters[key] ?? "");
      } else if (filters[key] is List) {
        await prefs.setStringList(key, filters[key] ?? []);
      }
    }
  }
}
