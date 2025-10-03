import 'package:flutter/material.dart';
import 'package:who_we/modal/propertyDetailModal.dart';
import 'package:who_we/service/webservice.dart';

class PropertyProvider extends ChangeNotifier {
  bool isLoading = false;
  PropertyDetail? property;
  PropertyDetail? get propertyDetail => property;

  // Fetch Property Details
  Future<void> fetchPropertyDetails(int propertyId) async {
    try {
      property = null;
      isLoading = true;
      notifyListeners();
      property = await WebService.propertyDetailUser(propertyId);
      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      notifyListeners();
      print("Error fetching property details: $e");
    }
  }
}
