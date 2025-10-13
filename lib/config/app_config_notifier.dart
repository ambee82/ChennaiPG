import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../modal/appconfigModal.dart';
import 'app_config_state.dart';

class AppConfigNotifier extends StateNotifier<AppConfigState> {
  AppConfigNotifier() : super(const AppConfigState());

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }

  void setLoginLoading(bool loading) {
    state = state.copyWith(loginLoading: loading);
  }

  void setAmenities(List<Amenity> list) {
    state = state.copyWith(amenities: list);
  }

  Future<void> fetchAmenities() async {
    setLoading(true);
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? jsonString = await prefs.getString('amenities');
      if (jsonString == null) return;
      List<dynamic> amenitiesMaps = jsonDecode(jsonString);
      final fetched = amenitiesMaps.map((map) => Amenity.fromJson(map)).toList();
      setAmenities(fetched);
    } finally {
      setLoading(false);
    }
  }
}
