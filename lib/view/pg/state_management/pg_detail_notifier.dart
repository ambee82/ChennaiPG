import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/nearByfacilityModal.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/modal/propertyDetailModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_constance.dart';
import 'package:who_we/view/pg/model/favorite_model_hive.dart';
import 'package:who_we/view/pg/state_management/pg_detail_state.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import '../../../service/google_maps_service.dart';
import '../model/profile_model.dart';
import '../model/selected_place.dart';

class PgDetailNotifier extends StateNotifier<PgDetailState> {
  final Ref ref;

  PgDetailNotifier({
    required this.ref,
  }) : super(const PgDetailState());

  void setLoading(bool value) {
    state = state.copyWith(isLoading: value);
  }

  Future<void> getViewProfileData(
      BuildContext context, int? verificationId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      String? user_details = await prefs.getString('user_details');
      await WebService.viewProfile(context).then((value) async {
        state = state.copyWith(viewProfile: value);
        await WebService.getSavedVerificationDetails(context).then((value) {
          state = state.copyWith(savedVerificationData: value.data);
        });
        if (verificationId != null && verificationId != 0) {
          await WebService.getSavedVerificationDetail(context, verificationId)
              .then((value) {
            state = state.copyWith(savedVerification: value);
          });
        }
      });

      if (user_details != null) {
        state = state.copyWith(
            userDetails: UserData.fromJson(jsonDecode(user_details)));
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> getPropertyDetail(
      int propertyId, BuildContext context, int? verificationId) async {
    setLoading(true);
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
      double lat;
      double lng;
      if (!isLoggedIn) {
        bool isFavorite = false;
        var box = await Hive.openBox<FavoriteModelHive>('favorites');
        for (var element in box.values) {
          if (element.propertyId == propertyId) {
            isFavorite = true;
            break;
          }
        }

        final property = await WebService.propertyDetailGuest(propertyId);
        lat = double.tryParse(property.location.latitude) ?? 13.0466764;
        lng = double.tryParse(property.location.longitude) ?? 80.2134936;
        state = state.copyWith(
            propertyDetail: property.copyWith(isFavorite: isFavorite ? 1 : 0));

        state = state.copyWith(
            initialPosition: CameraPosition(
          target: LatLng(
            double.tryParse(property.location.latitude) ??
                double.parse("13.0466764"),
            double.tryParse(property.location.longitude) ??
                double.parse("80.2134936"),
          ),
          zoom: 14.0,
        ));
        state = state.copyWith(
            marker: Marker(
          markerId: const MarkerId('current-location'),
          position: LatLng(
            double.tryParse(property.location.latitude) ??
                double.parse("13.0466764"),
            double.tryParse(property.location.longitude) ??
                double.parse("80.2134936"),
          ),
          draggable: true,
        ));
      } else {
        final value = await WebService.propertyDetailUser(propertyId);
        lat = double.tryParse(value.location.latitude) ?? 13.0466764;
        lng = double.tryParse(value.location.longitude) ?? 80.2134936;
        state = state.copyWith(propertyDetail: value);
        state = state.copyWith(
            initialPosition: CameraPosition(
          target: LatLng(
            double.parse(
                "${value.location.latitude.isNotEmpty ? value.location.latitude : 13.0466764}"),
            double.parse(
                "${value.location.longitude.isNotEmpty ? value.location.longitude : 80.2134936}"),
          ),
          zoom: 14.0,
        ));
        state = state.copyWith(
            marker: Marker(
          markerId: const MarkerId('current-location'),
          position: LatLng(
            double.parse(
                "${value.location.latitude.isNotEmpty ? value.location.latitude : 13.0466764}"),
            double.parse(
                "${value.location.longitude.isNotEmpty ? value.location.longitude : 80.2134936}"),
          ),
          draggable: true,
        ));
      }
      initPgLocation(lat, lng);
      fetchNearbyPgPlaces(lat, lng, 'Colleges', 0);
      ref.read(pgListProvider.notifier).fetchNearByProperties(lat, lng,
          isPGDetailPage: true, isGuest: !isLoggedIn);
      if (isLoggedIn) {
        await getViewProfileData(context, verificationId);
      }
    } catch (e) {
      print(e);
    } finally {
      setLoading(false);
    }
  }

  Future<PropertyDetail?> getMobileNo(int propertyId) async {
    try {
      final value = await WebService.propertyDetailUser(propertyId);
      return value;
    } catch (e) {
      print(e);
    } finally {}
    return null;
  }

  Future<void> _fetchNearbyPlaces(double lat, double long) async {
    final key = "${lat.toStringAsFixed(6)},${long.toStringAsFixed(6)}";

    if (state.placesCache.containsKey(key)) {
      print("Using cached nearby places for: $key");
      state = state.copyWith(nearbyPlaces: state.placesCache[key]);
      return;
    }
    try {
      List<PlaceInfo> places = await WebService.fetchNearbyPlaces(lat, long);
      state = state.copyWith(nearbyPlaces: places, placesCache: {
        ...state.placesCache,
        key: places,
      });
    } catch (e) {
      print('Error fetching nearby places: $e');
    }
  }

  void updateFavoriteStatus(int propertyId) {
    state = state.copyWith(
      propertyDetail: state.propertyDetail!.copyWith(
        isFavorite: state.propertyDetail!.isFavorite == 0 ? 1 : 0,
      ),
    );
  }

  void reset() {
    state = const PgDetailState();
  }

  void setProfile(ProfileModel profile) {
    state = state.copyWith(profile: profile, isValid: false);
  }

  void validateProfile(
      String door,
      String street,
      String city,
      String states,
      String pincode,
      String country,
      String firstName,
      String lastName,
      String email) {
    if (state.profile == null) {
      state = state.copyWith(isValid: false);
      return;
    }
    if (door != state.profile!.doorNo ||
        street != state.profile!.street ||
        city != state.profile!.city ||
        states != state.profile!.state ||
        pincode != state.profile!.pincode ||
        country != state.profile!.country ||
        firstName != state.profile!.firstName ||
        lastName != state.profile!.lastName ||
        email != state.profile!.email) {
      state = state.copyWith(isValid: true);
    } else {
      state = state.copyWith(isValid: false);
    }
  }

  final String apiKey = AppConstants().googleMapApk;
  GoogleMapController? _mapController;

  List<Map<String, dynamic>> _nearbyPlacesCache = [];

  void setMapController(GoogleMapController controller) {
    _mapController = controller;
  }

  Future<void> initPgLocation(double lat, double lng) async {
    final initial = CameraPosition(target: LatLng(lat, lng), zoom: 15);
    final pgMarker = Marker(
      markerId: const MarkerId("pg"),
      position: LatLng(lat, lng),
      infoWindow: const InfoWindow(title: "Your PG"),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    );

    state = state.copyWith(
        initialPosition: initial,
        markers: {pgMarker},
        polylines: {},
        routeActive: false);
    await fetchNearbyPlaces(lat, lng);
  }

  Future<void> fetchNearbyPlaces(double lat, double lng) async {
    final categories = {
      "bus_station": 4,
      "pharmacy": 4,
      "hotel": 4,
      "shopping_mall": 4,
      "cafe": 4,
      "metro": 2,
      "train_station": 2
    };
    try {
      state = state.copyWith(loadingMapPlaces: true);

      final allResults = <Map<String, dynamic>>[];

      for (final entry in categories.entries) {
        final type = entry.key;
        final limit = entry.value;

        final placesUrl =
            "https://maps.googleapis.com/maps/api/place/nearbysearch/json"
            "?location=$lat,$lng&radius=1500&type=$type&key=$apiKey";

        final response = await http.get(Uri.parse(placesUrl));
        if (response.statusCode != 200) continue;

        final map = jsonDecode(response.body);
        if (map['status'] != 'OK') continue;

        final results = (map['results'] as List).take(limit).toList();
        allResults.addAll(results.cast<Map<String, dynamic>>());
      }
      if (allResults.isEmpty) return;
      final destinations = allResults
          .map((p) =>
              "${p['geometry']['location']['lat']},${p['geometry']['location']['lng']}")
          .join('|');

      final dmUrl =
          "https://maps.googleapis.com/maps/api/distancematrix/json?origins=$lat,$lng&destinations=$destinations&mode=driving&key=$apiKey";

      final dmResp = await http.get(Uri.parse(dmUrl));
      List dmElements = [];
      if (dmResp.statusCode == 200) {
        final dmMap = jsonDecode(dmResp.body);
        if (dmMap['status'] == 'OK') {
          dmElements = dmMap['rows'][0]['elements'] as List;
        }
      }

      final newMarkers = <Marker>{};
      newMarkers.add(Marker(
        markerId: const MarkerId("pg"),
        position: LatLng(lat, lng),
        infoWindow: const InfoWindow(title: "Your PG"),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ));

      _nearbyPlacesCache = [];

      for (var i = 0; i < allResults.length; i++) {
        final place = allResults[i];
        final placeId = place['place_id'] as String;
        final placeName = place['name'] as String;
        final placeLat = place['geometry']['location']['lat'] as double;
        final placeLng = place['geometry']['location']['lng'] as double;

        final dm = (i < dmElements.length) ? dmElements[i] : null;
        final distanceText = (dm != null && dm['status'] == 'OK')
            ? dm['distance']['text']
            : 'N/A';
        final durationText = (dm != null && dm['status'] == 'OK')
            ? dm['duration']['text']
            : 'N/A';

        String? photoRef;
        if (place['photos'] != null && (place['photos'] as List).isNotEmpty) {
          photoRef = place['photos'][0]['photo_reference'] as String?;
        }
        final photoUrl = photoRef != null
            ? "https://maps.googleapis.com/maps/api/place/photo?maxwidth=400&photo_reference=$photoRef&key=$apiKey"
            : null;

        _nearbyPlacesCache.add({
          'place_id': placeId,
          'name': placeName,
          'lat': placeLat,
          'lng': placeLng,
          'distance': distanceText,
          'duration': durationText,
          'photoUrl': photoUrl,
        });

        final marker = Marker(
          markerId: MarkerId(placeId),
          position: LatLng(placeLat, placeLng),
          infoWindow: InfoWindow(
            title: placeName,
            snippet: "$distanceText • $durationText",
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          onTap: () {
            onPlaceTapped(placeId);
          },
        );

        newMarkers.add(marker);
      }

      state = state.copyWith(markers: newMarkers, loadingMapPlaces: false);
    } catch (e) {
      print('Error fetching nearby places: $e');
      state = state.copyWith(loadingMapPlaces: false);
    }
  }

  Future<void> fetchNearbyPgPlaces(
      double lat, double lng, String type, int selectedIndex) async {
    state = state.copyWith(
        selectedCategoryIndex: selectedIndex, isLoadingMaps: true);
    final places = await GooglePlacesService().getNearby(lat, lng, type);
    state = state.copyWith(nearByPlace: places, isLoadingMaps: false);
  }

  Future<void> onPlaceTapped(String placeId) async {
    if (state.routeActive && state.selectedPlace?.placeId == placeId) {
      await clearRouteAndRestoreMarkers();
      return;
    }

    final idx = _nearbyPlacesCache.indexWhere((e) => e['place_id'] == placeId);
    if (idx == -1) return;

    final p = _nearbyPlacesCache[idx];
    final selected = SelectedPlace(
      placeId: p['place_id'],
      name: p['name'],
      lat: p['lat'],
      lng: p['lng'],
      distance: p['distance'],
      duration: p['duration'],
      photoUrl: p['photoUrl'],
    );

    // 3) Build a fresh PG marker (don't rely on state.markers content)
    final pgPosition =
        state.initialPosition?.target ?? LatLng(selected.lat, selected.lng);
    final pgMarker = Marker(
      markerId: const MarkerId('pg'),
      position: pgPosition,
      infoWindow: const InfoWindow(title: 'Your PG'),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    );

    // 4) Selected marker (include onTap so it toggles if tapped again)
    final selectedMarker = Marker(
      markerId: MarkerId(selected.placeId),
      position: LatLng(selected.lat, selected.lng),
      infoWindow: InfoWindow(
        title: selected.name,
        snippet: "${selected.distance} • ${selected.duration}",
      ),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      onTap: () {
        onPlaceTapped(selected.placeId);
      },
    );

    state = state.copyWith(
      selectedPlace: selected,
      markers: {pgMarker, selectedMarker},
      polylines: {},
      routeActive: true,
    );

    await drawRoute(selected);
  }

  Future<void> drawRoute(SelectedPlace selected) async {
    if (state.initialPosition == null) return;

    final originLat = state.initialPosition!.target.latitude;
    final originLng = state.initialPosition!.target.longitude;
    final destLat = selected.lat;
    final destLng = selected.lng;

    final url =
        "https://maps.googleapis.com/maps/api/directions/json?origin=$originLat,$originLng&destination=$destLat,$destLng&mode=driving&key=$apiKey";

    final r = await http.get(Uri.parse(url));
    if (r.statusCode != 200) return;
    final data = jsonDecode(r.body);
    if (data['status'] != 'OK') {
      debugPrint(
          'Directions API error: ${data['status']} ${data['error_message']}');
      return;
    }

    final route = data['routes'][0];
    final overview = route['overview_polyline']['points'] as String;
    final legs = route['legs'] as List;
    final leg = legs.isNotEmpty ? legs[0] : null;
    final distanceText =
        leg != null ? leg['distance']['text'] : selected.distance;
    final durationText =
        leg != null ? leg['duration']['text'] : selected.duration;

    final decoded = PolylinePoints.decodePolyline(overview);
    final coords = decoded.map((p) => LatLng(p.latitude, p.longitude)).toList();

    final polyline = Polyline(
      polylineId: PolylineId(selected.placeId),
      points: coords,
      color: AppColors.app_primary_color,
      width: 5,
    );

    // Build updated markers (PG + selected) and ensure selected marker still toggles
    final pgMarker = Marker(
      markerId: const MarkerId('pg'),
      position: state.initialPosition!.target,
      infoWindow: const InfoWindow(title: 'Your PG'),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    );

    final selectedMarker = Marker(
      markerId: MarkerId(selected.placeId),
      position: LatLng(selected.lat, selected.lng),
      infoWindow: InfoWindow(
        title: selected.name,
        snippet: "$distanceText • $durationText",
      ),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      onTap: () {
        // toggle off if tapped again
        onPlaceTapped(selected.placeId);
      },
    );

    // Update selectedPlace with fresh distance/duration
    final updatedSelected = selected.copyWith(
      distance: distanceText,
      duration: durationText,
    );

    state = state.copyWith(
      polylines: {polyline},
      selectedPlace: updatedSelected,
      markers: {pgMarker, selectedMarker},
      routeActive: true,
    );

    // Zoom to show full route
    if (_mapController != null && coords.isNotEmpty) {
      _zoomToFitCoords(coords);
    }
  }

  Future<void> clearRouteAndRestoreMarkers() async {
    if (_mapController != null && state.selectedPlace != null) {
      _mapController!
          .hideMarkerInfoWindow(MarkerId(state.selectedPlace!.placeId));
    }
    final pgPos = state.initialPosition?.target;
    if (pgPos == null) return;

    final pgMarker = Marker(
      markerId: const MarkerId('pg'),
      position: pgPos,
      infoWindow: const InfoWindow(title: 'Your PG'),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
    );

    final restored = <Marker>{pgMarker};

    for (final p in _nearbyPlacesCache) {
      final pid = p['place_id'] as String;
      final name = p['name'] as String;
      final lat = p['lat'] as double;
      final lng = p['lng'] as double;
      final distance = p['distance'] as String? ?? 'N/A';
      final duration = p['duration'] as String? ?? 'N/A';

      final placeIdLocal = pid;
      final marker = Marker(
        markerId: MarkerId(placeIdLocal),
        position: LatLng(lat, lng),
        infoWindow: InfoWindow(title: name, snippet: "$distance • $duration"),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        onTap: () {
          onPlaceTapped(placeIdLocal);
        },
      );
      restored.add(marker);
    }

    state = state.copyWith(
      markers: restored,
      polylines: {},
      selectedPlace: null,
      routeActive: false,
    );

    // final coords = <LatLng>[pgPos] +
    //     _nearbyPlacesCache
    //         .map((e) => LatLng(e['lat'] as double, e['lng'] as double))
    //         .toList();
    // if (_mapController != null && coords.isNotEmpty) {
    //   _zoomToFitCoords(coords);
    // }
  }

  void _zoomToFitCoords(List<LatLng> coords) {
    if (_mapController == null || coords.isEmpty) return;
    double minLat = coords.first.latitude, maxLat = coords.first.latitude;
    double minLng = coords.first.longitude, maxLng = coords.first.longitude;
    for (final p in coords) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    final sw = LatLng(minLat, minLng);
    final ne = LatLng(maxLat, maxLng);
    final bounds = LatLngBounds(southwest: sw, northeast: ne);
    _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
  }
}

// state = state.copyWith(
//     propertyDetail: PropertyDetail(
//         roomCategory: ['Single', 'Double Sharing'],
//         pgRent: ['10000-Single', '8500-Double Sharing'],
//         pgDeposit: ['10000-Single-2', '10000-Double Sharing-3'],
//         shortName: 'Chennai PG',
//         preferredGender: 'Male',
//         foodProvided: ['Breakfast', 'Lunch', 'Dinner'],
//         foodCategory: 'Veg, Non-Veg',
//         id: 0,
//         userId: 0,
//         category: "PG",
//         propertyName:
//             propertyName.isNotEmpty ? propertyName : 'Chennai PG',
//         description: '',
//         age: 1,
//         isFavorite: isFavorite == true ? 1 : 0,
//         disabled_person: '',
//         overallRating: '4.4',
//         overview: [],
//         user: User(
//             id: 0,
//             mobileNo: '',
//             email: '',
//             name: '',
//             profileimages: ''),
//         propertyAge: PropertyAge(
//             id: 0, name: '', icon: '', createdAt: '', updatedAt: ''),
//         location: Location(
//             id: 0,
//             street: 'Raja street',
//             state: 'Tamil nadu',
//             pincode: '600120',
//             country: 'India',
//             city: 'Chennai',
//             area: city.isNotEmpty ? city : 'Vadapalani',
//             propertyId: 0,
//             address: '10',
//             createdAt: '',
//             updatedAt: '',
//             latitude: '13.04660210',
//             longitude: '80.21345140'),
//         media: [
//           Media(
//               id: 0,
//               propertyId: 0,
//               filePath: image.isNotEmpty
//                   ? image
//                   : 'https://hoveerent.com/api/public/property_media/1756899309_0.jpg',
//               createdAt: '',
//               updatedAt: '')
//         ],
//         image360: [],
//         physically_challenged_images: [],
//         propertyVerifications: [],
//         reviews: [
//           Review(
//               id: 0,
//               rating: 4.4,
//               reviews: '',
//               createdAt: '',
//               updatedAt: '',
//               tenant: Tenant(
//                   id: 0,
//                   firstName: 'Sakthi',
//                   lastName: 'vel',
//                   profile_images: ''))
//         ],
//         qrImageList: [],
//         status: 1,
//         enrollmentList: [],
//         amenities: [
//           Amenity(
//               id: 0,
//               propertyId: 0,
//               amenityId: 0,
//               isSelected: 0,
//               quantity: null,
//               description: '',
//               isActive: 1,
//               createdAt: null,
//               updatedAt: null,
//               amenity: null)
//         ],
//         verificationLimit: VerificationLimit(),
//         propertyInfo: [],
//         propertyAmenity: [
//           [
//             Availabilities(
//                 id: 0,
//                 name: 'Lift',
//                 category: 'PG',
//                 description: '',
//                 icon:
//                     'https://hoveerent.com/dev/Admin/public/icon/1753171333_lift.svg',
//                 isActive: 1),
//             Availabilities(
//                 id: 0,
//                 name: 'Parking',
//                 category: 'PG',
//                 description: '',
//                 icon:
//                     'http://hoveerent.com/Admin/public/icon/1748842450_Group 1801430867.svg',
//                 isActive: 1),
//           ]
//         ],
//         allowEnrollment: true,
//         allowEnrollmentReason: '',
//         shareLink: shareLink));
