import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/config/app_config_state.dart';
import 'package:who_we/constants/header_constant.dart';
import 'package:who_we/modal/favouritesModal.dart';
import 'package:who_we/modal/myPropertyModal.dart' show PayingGest;
import 'package:who_we/modal/favouritesModal.dart' as favourites;
import 'package:who_we/modal/propertyListModal.dart';
import 'package:who_we/modal/tenantHomeModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/view/pg/model/favorite_model_hive.dart';
import 'package:who_we/view/pg/model/filter_model.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:http/http.dart' as http;
import 'package:who_we/view/pg/state_management/pg_request_state.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/guestHomeModal.dart';

class PGListNotifier extends StateNotifier<PgListState> {
  final Ref ref;

  PGListNotifier({required this.ref}) : super(PgListState());

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }

  Future<void> setLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool('isLoggedIn') ?? false;
    state = state.copyWith(isLoggedIn: loggedIn);
  }

  Future<void> setHomeProperties(List<GNearbyProperty> properties) async {
    List<GNearbyProperty> finalValue = [];
    final box = await Hive.openBox<FavoriteModelHive>('favorites');
    for (final property in properties) {
      finalValue.add(property.copyWith(
          property: property.property?.copyWith(
              isFavorite: box.values.any(
        (element) => element.propertyId == property.property?.id,
      )
                  ? 1
                  : 0)));
    }
    state = state.copyWith(homePagePgList: finalValue);
  }

  Future<void> setHomePropertiesTenant(List<NearbyProperty> properties) async {
    state = state.copyWith(homePageTenantPgList: properties);
  }

  void setNotificationCount(int count) {
    state = state.copyWith(notificationCount: count);
  }

  Future<void> setPropertiesGuest() async {
    try {
      state = state.copyWith(isLoading: true);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var headers = {
        'Content-Type': 'application/json',
      };
      var data = await json.encode({
        "locality": [],
        "property_type": '',
        "bedrooms": '',
        "tenants_type": '',
        "min_rent": "",
        "max_rent": "",
        "furnishing": "",
        "availability": "",
        "category": "PG",
        "displed_person": "",
        "rating": state.filterModel.selectedRating,
        "propertyage": "",
        "amenities": state.filterModel.selectedAmenities,
        "community": "",
        "room_category": state.filterModel.selectedRoomType,
        "preferred_gender": state.filterModel.selectedPgFor,
        "food_category": state.filterModel.selectedFoodPreference,
        "min_pg_rent": state.filterModel.min,
        "max_pg_rent": state.filterModel.max,
        "property_name": '',
      });

      final response = await http.post(
          Uri.parse('${WebService.baseUrl}properties/guestsearch'),
          body: data,
          headers: headers);
      print('${WebService.baseUrl}properties/guestsearch');
      print(data);
      List<Commercial> propertyTypes = [];
      String? jsonString1 = await prefs.getString('commercialpropertyTypes');
      List<dynamic> propertyCommercialTypeMaps = jsonDecode(jsonString1!);
      propertyTypes = propertyCommercialTypeMaps
          .map((map) => Commercial.fromJson(map))
          .toList();
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        var data = PropertyListModal.fromJson(responseData);
        List<Map<String, dynamic>> propertyLocations = [];
        List<PropertyListView> finalValue = [];
        final box = await Hive.openBox<FavoriteModelHive>('favorites');
        for (final property in data.data) {
          String Bhk = "";
          finalValue.add(property.copyWith(
              isFavorite: box.values.any(
            (element) => element.propertyId == property.id,
          )
                  ? 1
                  : 0));
          propertyLocations.add({
            "id": property.id,
            "lat": double.parse(property.location?.latitude ?? "0.0"),
            "long": double.parse(property.location?.longitude ?? "0.0"),
            "name": property.propertyName ?? "Unknown Property",
            "type": "${property.category}",
            "img": property.media.isNotEmpty ? property.media[0].filePath! : "",
            "sqft": property.roomCategory!.join(', '),
            "rent": property.pgRent!.first,
            "verificationId": property.propertyVerifications.isNotEmpty
                ? property.propertyVerifications.first.id
                : null,
            "bhkType": Bhk,
            "area": property.location?.area,
            "city": property.location?.city,
            "propertyType":
                findObjectNameById(property.propertyType!, propertyTypes),
          });
        }
        state = state.copyWith(
            properties: finalValue, pgLocations: propertyLocations);
      } else {}
    } catch (e) {
      print(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> setPropertiesHome() async {
    try {
      state = state.copyWith(isLoading: true);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${await prefs.getString('user_token')}'
      };
      var data = await json.encode({
        "locality": [],
        "property_type": '',
        "bedrooms": '',
        "tenants_type": '',
        "min_rent": "",
        "max_rent": "",
        "furnishing": "",
        "availability": "",
        "category": "PG",
        "displed_person": "",
        "rating": state.filterModel.selectedRating,
        "min_squarefit": "",
        "max_squarefit": "",
        "facing": "",
        "propertyage": "",
        "amenities": state.filterModel.selectedAmenities,
        "community": "",
        "room_category": state.filterModel.selectedRoomType,
        "preferred_gender": state.filterModel.selectedPgFor,
        "food_category": state.filterModel.selectedFoodPreference,
        "min_pg_rent": state.filterModel.min,
        "max_pg_rent": state.filterModel.max,
        "property_name": '',
      });

      Logger().d('Datata $data');

      final response = await http.post(
        Uri.parse('${WebService.baseUrl}properties/search'),
        body: data,
        headers: headers,
      );
      List<Commercial> propertyTypes = [];
      String? jsonString1 = await prefs.getString('commercialpropertyTypes');
      List<dynamic> propertyCommercialTypeMaps = jsonDecode(jsonString1!);
      propertyTypes = propertyCommercialTypeMaps
          .map((map) => Commercial.fromJson(map))
          .toList();
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        var data = PropertyListModal.fromJson(responseData);
        List<Map<String, dynamic>> propertyLocations = [];

        for (final property in data.data) {
          String Bhk = "";
          propertyLocations.add({
            "id": property.id,
            "lat": double.parse(property.location?.latitude ?? "0.0"),
            "long": double.parse(property.location?.longitude ?? "0.0"),
            "name": property.propertyName ?? "Unknown Property",
            "type": "${property.category}",
            "img": property.media.isNotEmpty ? property.media[0].filePath! : "",
            "sqft": property.roomCategory!.join(', '),
            "rent": property.pgRent!.first,
            "verificationId": property.propertyVerifications.isNotEmpty
                ? property.propertyVerifications.first.id
                : null,
            "bhkType": Bhk,
            "area": property.location?.area,
            "city": property.location?.city,
            "propertyType":
                findObjectNameById(property.propertyType!, propertyTypes),
          });
        }
        state = state.copyWith(
            properties: data.data, pgLocations: propertyLocations);
      } else {}
    } catch (e) {
      print(e);
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> filterPropertiesGuest() async {
    try {
      state = state.copyWith(isFilterLoading: true);
      var headers = {
        'Content-Type': 'application/json',
      };

      final Map<String, bool> amenities = {};
      final amenitiesList = ref.read(appConfigProvider).amenities;

      for (final amenity in amenitiesList) {
        if (state.filterModel.selectedAmenities.contains(amenity.name)) {
          if (amenity.category == 'PG') {
            amenities[amenity.id.toString()] = true;
          }
        }
      }

      var data = json.encode({
        "locality": [],
        "property_type": '',
        "bedrooms": '',
        "tenants_type": '',
        "min_rent": "",
        "max_rent": "",
        "furnishing": "",
        "availability": "",
        "category": "PG",
        "displed_person": "",
        "rating": state.filterModel.selectedRating,
        "propertyage": "",
        "amenities": amenities,
        "community": "",
        "room_category": state.filterModel.selectedRoomType,
        "preferred_gender": state.filterModel.selectedPgFor,
        "food_category": state.filterModel.selectedFoodPreference,
        "min_pg_rent": state.filterModel.min,
        "max_pg_rent": state.filterModel.max,
        "property_name": '',
      });

      final response = await http.post(
          Uri.parse('${WebService.baseUrl}properties/guestsearch'),
          body: data,
          headers: headers);
      print(data);
      print('${WebService.baseUrl}properties/guestsearch');
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        var data = PropertyListModal.fromJson(responseData);
        List<PropertyListView> finalValue = [];
        final box = await Hive.openBox<FavoriteModelHive>('favorites');
        for (final property in data.data) {
          finalValue.add(property.copyWith(
              isFavorite: box.values.any(
            (element) => element.propertyId == property.id,
          )
                  ? 1
                  : 0));
        }
        state = state.copyWith(filteredProperties: finalValue);
      } else {
        state = state.copyWith(filteredProperties: []);
      }
    } catch (e) {
      print(e);
    } finally {
      state = state.copyWith(isFilterLoading: false);
    }
  }

  Future<void> filterPropertiesTenant() async {
    try {
      state = state.copyWith(isFilterLoading: true);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${await prefs.getString('user_token')}'
      };
      final Map<String, bool> amenities = {};
      final amenitiesList = ref.read(appConfigProvider).amenities;

      for (final amenity in amenitiesList) {
        if (state.filterModel.selectedAmenities.contains(amenity.name)) {
          if (amenity.category == 'PG') {
            amenities[amenity.id.toString()] = true;
          }
        }
      }
      var data = await json.encode({
        "locality": [],
        "property_type": '',
        "bedrooms": '',
        "tenants_type": '',
        "min_rent": "",
        "max_rent": "",
        "furnishing": "",
        "availability": "",
        "category": "PG",
        "displed_person": "",
        "rating": state.filterModel.selectedRating,
        "min_squarefit": "",
        "max_squarefit": "",
        "facing": "",
        "propertyage": "",
        "amenities": amenities,
        "community": "",
        "room_category": state.filterModel.selectedRoomType,
        "preferred_gender": state.filterModel.selectedPgFor,
        "food_category": state.filterModel.selectedFoodPreference,
        "min_pg_rent": state.filterModel.min,
        "max_pg_rent": state.filterModel.max,
        "property_name": '',
      });

      final response = await http.post(
        Uri.parse('${WebService.baseUrl}properties/search'),
        body: data,
        headers: headers,
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        var data = PropertyListModal.fromJson(responseData);

        state = state.copyWith(filteredProperties: data.data);
      } else {
        state = state.copyWith(filteredProperties: []);
      }
    } catch (e) {
      print(e);
    } finally {
      state = state.copyWith(isFilterLoading: false);
    }
  }

  Future<void> customizePgGuest(PgRequestState pgRequestState) async {
    try {
      state = state.copyWith(isCustomizeLoading: true);
      var headers = {
        'Content-Type': 'application/json',
      };
      final Map<String, bool> amenities = {};
      final amenitiesList = ref.read(appConfigProvider).amenities;

      final cleanedAmenities =
          pgRequestState.amenities.map(removeEmojis).toList();
      for (final amenity in amenitiesList) {
        if (cleanedAmenities.contains(amenity.name)) {
          if (amenity.category == 'PG') {
            amenities[amenity.id.toString()] = true;
          }
        }
      }
      var data = await json.encode({
        "property_type": '',
        "bedrooms": '',
        "tenants_type": '',
        "min_rent": "",
        "max_rent": "",
        "furnishing": "",
        "availability": "",
        "category": "PG",
        "displed_person": "",
        "locality": pgRequestState.selectedLocations.map((loc) {
          return {
            "area": removeEmojis(loc.area ?? ''),
            "city": removeEmojis(loc.city ?? ''),
          };
        }).toList(),
        "amenities": amenities,
        "room_category":
            pgRequestState.selectedRoomType.map(removeEmojis).toList(),
        "preferred_gender": removeEmojis(pgRequestState.pgFor),
        "food_category": removeEmojis(pgRequestState.foodCategory),
        "bathroom": removeEmojis(pgRequestState.bathroom),
        "bills": pgRequestState.bills.map(removeEmojis).toList(),
        "guestAllowed":
            removeEmojis(pgRequestState.guestAllowed).toLowerCase() == 'yes'
                ? 1
                : 0,
        "meals": pgRequestState.meals.map(removeEmojis).toList(),
        "min_pg_rent": pgRequestState.minPrice > 0
            ? pgRequestState.minPrice.toString()
            : '',
        "max_pg_rent": pgRequestState.maxPrice > 0
            ? pgRequestState.maxPrice.toString()
            : '',
        "min_deposit_rent": pgRequestState.depositMinPrice > 0
            ? pgRequestState.depositMinPrice.toString()
            : '',
        "max_deposit_rent": pgRequestState.depositMaxPrice > 0
            ? pgRequestState.depositMaxPrice.toString()
            : '',
        "rating": pgRequestState.selectedRating.toString(),
        "property_name": '',
      });

      final response = await http.post(
          Uri.parse('${WebService.baseUrl}properties/guestsearch'),
          body: data,
          headers: headers);
      print(data);
      print('${WebService.baseUrl}properties/guestsearch');
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        var data = PropertyListModal.fromJson(responseData);
        List<PropertyListView> finalValue = [];
        final box = await Hive.openBox<FavoriteModelHive>('favorites');
        for (final property in data.data) {
          finalValue.add(property.copyWith(
              isFavorite: box.values.any(
            (element) => element.propertyId == property.id,
          )
                  ? 1
                  : 0));
        }
        state = state.copyWith(customizedPgList: finalValue);
      } else {
        state = state.copyWith(customizedPgList: []);
      }
    } catch (e) {
      print(e);
    } finally {
      state = state.copyWith(isCustomizeLoading: false);
    }
  }

  Future<void> customizePgTenant(PgRequestState pgRequestState) async {
    try {
      state = state.copyWith(isCustomizeLoading: true);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${await prefs.getString('user_token')}'
      };
      final Map<String, bool> amenities = {};
      final amenitiesList = ref.read(appConfigProvider).amenities;

      final cleanedAmenities =
          pgRequestState.amenities.map(removeEmojis).toList();
      for (final amenity in amenitiesList) {
        if (cleanedAmenities.contains(amenity.name)) {
          if (amenity.category == 'PG') {
            amenities[amenity.id.toString()] = true;
          }
        }
      }
      var data = await json.encode({
        "property_type": '',
        "bedrooms": '',
        "tenants_type": '',
        "min_rent": "",
        "max_rent": "",
        "furnishing": "",
        "availability": "",
        "category": "PG",
        "displed_person": "",
        "locality": pgRequestState.selectedLocations.map((loc) {
          return {
            "area": removeEmojis(loc.area ?? ''),
            "city": removeEmojis(loc.city ?? ''),
          };
        }).toList(),
        "amenities": amenities,
        "room_category":
            pgRequestState.selectedRoomType.map(removeEmojis).toList(),
        "preferred_gender": removeEmojis(pgRequestState.pgFor),
        "food_category": removeEmojis(pgRequestState.foodCategory),
        "bathroom": removeEmojis(pgRequestState.bathroom),
        "bills": pgRequestState.bills.map(removeEmojis).toList(),
        "guestAllowed":
            removeEmojis(pgRequestState.guestAllowed).toLowerCase() == 'yes'
                ? 1
                : 0,
        "meals": pgRequestState.meals.map(removeEmojis).toList(),
        "min_pg_rent": pgRequestState.minPrice > 0
            ? pgRequestState.minPrice.toString()
            : '',
        "max_pg_rent": pgRequestState.maxPrice > 0
            ? pgRequestState.maxPrice.toString()
            : '',
        "min_deposit_rent": pgRequestState.depositMinPrice > 0
            ? pgRequestState.depositMinPrice.toString()
            : '',
        "max_deposit_rent": pgRequestState.depositMaxPrice > 0
            ? pgRequestState.depositMaxPrice.toString()
            : '',
        "rating": pgRequestState.selectedRating.toString(),
        "property_name": '',
      });

      final response = await http.post(
        Uri.parse('${WebService.baseUrl}properties/search'),
        body: data,
        headers: headers,
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        var data = PropertyListModal.fromJson(responseData);

        state = state.copyWith(customizedPgList: data.data);
      } else {
        state = state.copyWith(customizedPgList: []);
      }
    } catch (e) {
      print(e);
    } finally {
      state = state.copyWith(isCustomizeLoading: false);
    }
  }

  void setNearLoading(bool isLoading) =>
      state = state.copyWith(isNearLoading: isLoading);

  Future<void> fetchNearByProperties(
    double latitude,
    double longitude, {
    bool isPGDetailPage = false,
    bool isGuest = false,
  }) async {
    try {
      final headers = {'Content-Type': 'application/json'};
      final headersUser = await HeaderConstant.headers();
      final requestBody = json.encode({
        "latitude": latitude,
        "longitude": longitude,
      });

      final response = await http.post(
        Uri.parse(
          "${WebService.baseUrl}${isGuest ? 'guestNearbyproperties' : 'nearbyproperties'}",
        ),
        body: requestBody,
        headers: isGuest ? headers : headersUser,
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final propertyList = List<PropertyListView>.from(responseData["data"]
                ["properties"]
            .map((x) => PropertyListView.fromJson(x)));
        List<PropertyListView> finalPropertyList = [];
        if (isGuest) {
          final box = await Hive.openBox<FavoriteModelHive>('favorites');
          for (final property in propertyList) {
            finalPropertyList.add(property.copyWith(
                isFavorite: box.values.any(
              (element) => element.propertyId == property.id,
            )
                    ? 1
                    : 0));
          }
        } else {
          finalPropertyList = propertyList;
        }

        state = state.copyWith(
          nearByProperties:
              isPGDetailPage ? state.nearByProperties : finalPropertyList,
          nearByPGs: isPGDetailPage ? finalPropertyList : state.nearByPGs,
        );
      } else {
        state = state.copyWith(
          nearByProperties: isPGDetailPage ? state.nearByProperties : [],
          nearByPGs: isPGDetailPage ? [] : state.nearByPGs,
        );
      }
    } catch (e) {
      print(e);
    } finally {
      state = state.copyWith(isNearLoading: false);
    }
  }

  Future<void> searchProperties(String query, bool isNearTab) async {
    try {
      state = state.copyWith(isLoading: true);

      final lowerQuery = query.toLowerCase();
      if (lowerQuery.isEmpty) {
        state = state.copyWith(searchProperties: []);
        return;
      }
      if (isNearTab) {
        final updated = state.nearByProperties.where((e) {
          final city = e.location?.city?.toLowerCase() ?? '';
          final area = e.location?.area?.toLowerCase() ?? '';
          final property = e.propertyName?.toLowerCase() ?? '';

          return city.contains(lowerQuery) ||
              area.contains(lowerQuery) ||
              property.contains(lowerQuery);
        }).toList();
        state = state.copyWith(searchProperties: updated);
      } else {
        final updated = state.properties.where((e) {
          final city = e.location?.city?.toLowerCase() ?? '';
          final area = e.location?.area?.toLowerCase() ?? '';
          final property = e.propertyName?.toLowerCase() ?? '';

          return city.contains(lowerQuery) ||
              area.contains(lowerQuery) ||
              property.contains(lowerQuery);
        }).toList();
        state = state.copyWith(searchProperties: updated);
      }
    } catch (e) {
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void removeProperty(int propertyId) {
    state = state.copyWith(
      myProperties: state.myProperties
          .where((property) => property.id != propertyId)
          .toList(),
    );
  }

  Future<void> fetchFavorites({bool isLoading = true}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    state = state.copyWith(isFavoriteLoading: isLoading);
    try {
      if (!isLoggedIn) {
        var box = Hive.box<FavoriteModelHive>('favorites');

        List<FavoriteModelHive> favoriteModels = box.values.toList();

        List<MyFavouriteProperty> pgList = favoriteModels
            .map((model) => MyFavouriteProperty(
                userId: 0,
                propertyId: model.propertyId,
                isFavorite: 1,
                id: 0,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
                propertyVerifications: [],
                media: [
                  favourites.Media(
                      id: 0,
                      propertyId: model.propertyId,
                      filePath: model.image,
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                      fileName: ''),
                ],
                amenities: [],
                shareLink: model.shareLink,
                location: favourites.Location(
                  id: 0,
                  propertyId: model.propertyId,
                  address: '',
                  area: model.area,
                  city: '',
                  country: '',
                  createdAt: DateTime.now(),
                  buildingName: '',
                  buildingname: '',
                  landmark: '',
                  latitude: '',
                  longitude: '',
                  pincode: '',
                  state: '',
                  street: '',
                  updatedAt: DateTime.now(),
                  icon: '',
                ),
                property: favourites.Property(
                    id: model.propertyId,
                    pgrent: model.rent,
                    userId: 0,
                    tenantId: 0,
                    propertyType: 0,
                    category: 'PG',
                    propertyName: model.propertyName,
                    shortName: model.propertyName,
                    description: '',
                    bedrooms: 0,
                    bathrooms: 0,
                    size: null,
                    facing: null,
                    age: null,
                    totalFloors: null,
                    floor: null,
                    expectedRent: null,
                    expectedDeposit: null,
                    maintenance: null,
                    community: null,
                    availability: null,
                    roomcategory: model.roomCategory?.toString(),
                    furnishing: null,
                    tenantsType: null,
                    status: null,
                    isActive: null,
                    isFavorite: 1,
                    draftstep: null,
                    reason: null,
                    query: null,
                    createdAt: null,
                    updatedAt: null,
                    idProof: null,
                    disabledPerson: null,
                    subscriptionPlanId: null,
                    rememberProperty: null,
                    bedroom: null,
                    averageRating: model.rating,
                    userCount: 0)))
            .toList();
        state = state.copyWith(favoriteProperties: pgList.reversed.toList());
        return;
      }

      var headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${prefs.getString('user_token')}'
      };

      final response = await http
          .get(Uri.parse('${WebService.baseUrl}myFavorites'), headers: headers);
      print("=====>${prefs.getString('user_token')}");
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        List<favourites.MyFavouriteProperty> pgList =
            (responseData["PG"] as List)
                .map((data) => favourites.MyFavouriteProperty.fromJson(data))
                .toList();
        state = state.copyWith(favoriteProperties: pgList.reversed.toList());
      } else {
        state = state.copyWith(favoriteProperties: []);
      }
    } catch (e) {
      print(e);
    } finally {
      state = state.copyWith(isFavoriteLoading: false);
    }
  }

  Future<void> toggleFavorite(int propertyId) async {
    final value = await WebService.postFavourite(propertyId);
    if (value == 200) {
      state = state.copyWith(
        properties: state.properties.map((property) {
          if (property.id == propertyId) {
            return property.copyWith(
              isFavorite: property.isFavorite == 0 ? 1 : 0,
            );
          }
          return property;
        }).toList(),
        nearByProperties: state.nearByProperties.map((property) {
          if (property.id == propertyId) {
            return property.copyWith(
              isFavorite: property.isFavorite == 0 ? 1 : 0,
            );
          }
          return property;
        }).toList(),
        nearByPGs: state.nearByPGs.map((property) {
          if (property.id == propertyId) {
            return property.copyWith(
              isFavorite: property.isFavorite == 0 ? 1 : 0,
            );
          }
          return property;
        }).toList(),
        filteredProperties: state.filteredProperties.map((property) {
          if (property.id == propertyId) {
            return property.copyWith(
              isFavorite: property.isFavorite == 0 ? 1 : 0,
            );
          }
          return property;
        }).toList(),
        customizedPgList: state.customizedPgList.map((property) {
          if (property.id == propertyId) {
            return property.copyWith(
              isFavorite: property.isFavorite == 0 ? 1 : 0,
            );
          }
          return property;
        }).toList(),
        homePagePgList: state.homePagePgList.map((property) {
          if (property.id == propertyId) {
            return property.copyWith(
              property: property.property?.copyWith(
                isFavorite: property.property?.isFavorite == 0 ? 1 : 0,
              ),
            );
          }
          return property;
        }).toList(),
        homePageTenantPgList: state.homePageTenantPgList.map((property) {
          if (property.property?.id == propertyId) {
            return property.copyWith(
              property: property.property?.copyWith(
                isFavorite: property.property?.isFavorite == 0 ? 1 : 0,
              ),
            );
          }
          return property;
        }).toList(),
      );
      fetchFavorites(isLoading: false);
    }
  }

  Future<void> toggleFavoriteGuest(
      int propertyId,
      String propertyName,
      String shareLink,
      String area,
      String image,
      String rating,
      String rent,
      List<String>? room) async {
    final box = await Hive.openBox<FavoriteModelHive>('favorites');

    final existingKey = box.keys.firstWhere(
      (key) => box.get(key)!.propertyId == propertyId,
      orElse: () => null,
    );

    if (existingKey != null) {
      await box.delete(existingKey);
    } else {
      await box.add(FavoriteModelHive(
          propertyId: propertyId,
          propertyName: propertyName,
          shareLink: shareLink,
          area: area,
          image: image,
          rating: rating,
          rent: rent,
          roomCategory: room));
    }

    state = state.copyWith(
      properties: state.properties.map((property) {
        if (property.id == propertyId) {
          return property.copyWith(
            isFavorite: property.isFavorite == 0 ? 1 : 0,
          );
        }
        return property;
      }).toList(),
      nearByProperties: state.nearByProperties.map((property) {
        if (property.id == propertyId) {
          return property.copyWith(
            isFavorite: property.isFavorite == 0 ? 1 : 0,
          );
        }
        return property;
      }).toList(),
      nearByPGs: state.nearByPGs.map((property) {
        if (property.id == propertyId) {
          return property.copyWith(
            isFavorite: property.isFavorite == 0 ? 1 : 0,
          );
        }
        return property;
      }).toList(),
      filteredProperties: state.filteredProperties.map((property) {
        if (property.id == propertyId) {
          return property.copyWith(
            isFavorite: property.isFavorite == 0 ? 1 : 0,
          );
        }
        return property;
      }).toList(),
      customizedPgList: state.customizedPgList.map((property) {
        if (property.id == propertyId) {
          return property.copyWith(
            isFavorite: property.isFavorite == 0 ? 1 : 0,
          );
        }
        return property;
      }).toList(),
      homePagePgList: state.homePagePgList.map((property) {
        if (property.property?.id == propertyId) {
          return property.copyWith(
            property: property.property?.copyWith(
              isFavorite: property.property?.isFavorite == 0 ? 1 : 0,
            ),
          );
        }
        return property;
      }).toList(),
    );
    fetchFavorites(isLoading: false);
  }

  void setMin(String min) {
    state = state.copyWith(
      filterModel: state.filterModel.copyWith(min: min),
    );
  }

  void setMax(String max) {
    state = state.copyWith(
      filterModel: state.filterModel.copyWith(max: max),
    );
  }

  void toggleRoomType(String room) {
    final updated = [...state.filterModel.selectedRoomType];
    if (updated.contains(room)) {
      updated.remove(room);
    } else {
      updated.add(room);
    }
    state = state.copyWith(
      filterModel: state.filterModel.copyWith(selectedRoomType: updated),
    );
  }

  void togglePgFor(String pg) {
    final current = state.filterModel.selectedPgFor;
    final updated = current == pg ? '' : pg;

    state = state.copyWith(
      filterModel: state.filterModel.copyWith(selectedPgFor: updated),
    );
  }

  void toggleFoodPreference(String food) {
    final current = state.filterModel.selectedFoodPreference;

    final updated = current == food ? '' : food;

    state = state.copyWith(
      filterModel: state.filterModel.copyWith(
        selectedFoodPreference: updated,
      ),
    );
  }

  void toggleAmenity(String amenity) {
    final updated = [...state.filterModel.selectedAmenities];
    if (updated.contains(amenity)) {
      updated.remove(amenity);
    } else {
      updated.add(amenity);
    }
    state = state.copyWith(
      filterModel: state.filterModel.copyWith(selectedAmenities: updated),
    );
  }

  void toggleStarRating(String rating) {
    final current = state.filterModel.selectedRating;
    final updated = current == rating ? "" : rating;

    state = state.copyWith(
      filterModel: state.filterModel.copyWith(selectedRating: updated),
    );
  }

  void clearAll(int userType) {
    state = state.copyWith(filterModel: const FilterModel());
    if (userType == 0)
      setPropertiesGuest();
    else
      setPropertiesHome();
  }

  void filterClearAll() {
    state = state.copyWith(filterModel: const FilterModel());
  }

  Future<void> loadMyProperties({bool isLoading = true}) async {
    try {
      state = state.copyWith(isPropertyLoading: isLoading);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var headers = {
        'Authorization': 'Bearer ${prefs.getString('user_token')}'
      };
      final response = await http.get(
        Uri.parse('${WebService.baseUrl}properties'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        List<PayingGest> pgList = (jsonResponse['PG'] as List)
            .map((data) => PayingGest.fromJson(data))
            .toList();
        state = state.copyWith(myProperties: pgList);
      } else {}
    } catch (e) {
      print(e);
    } finally {
      state = state.copyWith(isPropertyLoading: false);
    }
  }

  String? findObjectNameById(int id, List<Commercial> list) {

    var foundItem = list.cast<Commercial?>().firstWhere(
          (item) => item?.id == id,
          orElse: () => null,
        );

    return foundItem?.type;
  }

  String removeEmojis(String input) {
    final regex = RegExp(
      r'[\u{1F600}-\u{1F64F}' // Emoticons
      r'\u{1F300}-\u{1F5FF}' // Symbols & Pictographs
      r'\u{1F680}-\u{1F6FF}' // Transport & Map
      r'\u{2600}-\u{26FF}' // Misc symbols
      r'\u{2700}-\u{27BF}' // Dingbats
      r'\u{1F900}-\u{1F9FF}' // Supplemental Symbols
      r'\u{1FA70}-\u{1FAFF}' // Symbols & Pictographs Extended
      r'\u{200D}' // Zero Width Joiner
      r'\u{FE0F}' // Variation Selector
      r']+', // Match one or more
      unicode: true,
    );
    return input.replaceAll(regex, '').trim();
  }
}
