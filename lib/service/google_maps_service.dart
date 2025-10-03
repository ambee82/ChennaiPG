import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:who_we/utils/app_constance.dart';

import '../view/pg/model/nearby_place.dart';

class GooglePlacesService {
  static String _apiKey = AppConstants().googleMapApk;

  Future<List<NearByPlace>> getNearby(
    double lat,
    double lng,
    String type,
  ) async {
    final List<NearByPlace> results = [];
    final Set<String> seen = {};

    try {
      List<String> keywords = [];
      if (type == "Transports") {
        keywords = ["Bus stand", "Metro station", "Railway station"];
      } else if (type == "Lifestyle") {
        keywords = ["Gym", "Salon", "Spa", "Shopping mall", "Fitness center"];
      } else if (type == 'Hospitals') {
        keywords = ["Medicals", "Hospital", "Clinic", "Pharmacy"];
      } else {
        keywords = [type];
      }

      for (final keyword in keywords) {
        final nearbyUrl = Uri.parse(
          "https://maps.googleapis.com/maps/api/place/nearbysearch/json"
          "?location=$lat,$lng"
          "&radius=2500"
          "&keyword=$keyword"
          "&key=$_apiKey",
        );

        final nearbyRes = await http.get(nearbyUrl);
        final nearbyData = jsonDecode(nearbyRes.body);

        if (nearbyData["status"] != "OK" || nearbyData["results"] == null) {
          continue;
        }

        final places = nearbyData["results"] as List;
        if (places.isEmpty) continue;

        final destinations = places
            .map((p) =>
                "${p["geometry"]["location"]["lat"]},${p["geometry"]["location"]["lng"]}")
            .join("|");

        final distanceUrl = Uri.parse(
          "https://maps.googleapis.com/maps/api/distancematrix/json"
          "?origins=$lat,$lng"
          "&destinations=$destinations"
          "&mode=driving"
          "&key=$_apiKey",
        );

        final distanceRes = await http.get(distanceUrl);
        final distanceData = jsonDecode(distanceRes.body);

        if (distanceData["status"] != "OK") continue;

        final rows = distanceData["rows"] as List;
        final elements = rows.first["elements"] as List;

        for (int i = 0; i < places.length; i++) {
          final place = places[i];
          final loc = place["geometry"]["location"];
          final element = elements[i];

          if (element["status"] != "OK") continue;

          final distanceValue = element["distance"]["value"] / 1000.0; // km
          final durationValue = element["duration"]["value"] / 60.0; // min

          final uniqueKey = "${place["name"]}_${loc["lat"]}_${loc["lng"]}";
          if (seen.contains(uniqueKey)) continue;

          seen.add(uniqueKey);

          results.add(
            NearByPlace(
              name: place["name"],
              distance: distanceValue,
              duration: durationValue,
              lat: loc["lat"],
              lng: loc["lng"],
            ),
          );
        }
      }

      results.sort((a, b) => a.distance.compareTo(b.distance));
    } catch (e) {
      print("Nearby fetch error: $e");
    }

    return results;
  }
}
