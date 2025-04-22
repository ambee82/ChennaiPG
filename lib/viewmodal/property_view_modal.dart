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
      // property = null;
      notifyListeners(); // Notify UI to show loading
      property = await WebService.propertyDetail(propertyId);
      // Handle your logic here to split, format, or bind data.
      isLoading = false;
      notifyListeners(); // Notify UI to update with new data
    } catch (e) {
      isLoading = false;
      notifyListeners(); // Notify UI to stop loading even in error case
      print("Error fetching property details: $e");
    }
  }
}
