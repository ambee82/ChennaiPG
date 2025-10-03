import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:who_we/modal/favouritesModal.dart';
import 'package:who_we/modal/guestHomeModal.dart';
import 'package:who_we/modal/myPropertyModal.dart';
import 'package:who_we/modal/propertyListModal.dart';
import 'package:who_we/modal/tenantHomeModal.dart';
import 'package:who_we/view/pg/model/filter_model.dart';
import 'package:who_we/view/pg/state_management/pg_list_notifier.dart';

class PgListState {
  final bool isLoading;
  final bool isNearLoading;
  final List<PropertyListView> properties;
  final List<PropertyListView> searchProperties;
  final List<PropertyListView> filteredProperties;
  final List<PropertyListView> customizedPgList;
  final List<GNearbyProperty> homePagePgList;
  final List<NearbyProperty> homePageTenantPgList;
  final List<Map<String, dynamic>> pgLocations;
  final FilterModel filterModel;
  final bool isLoggedIn;
  final List<PayingGest> myProperties;
  final bool isPropertyLoading;
  final List<PropertyListView> nearByProperties;
  final List<PropertyListView> nearByPGs;
  final List<MyFavouriteProperty> favoriteProperties;
  final bool isFavoriteLoading;
  final bool isCustomizeLoading;
  final bool isFilterLoading;
  final int notificationCount;

  PgListState({
    this.isLoading = false,
    this.properties = const [],
    this.nearByProperties = const [],
    this.pgLocations = const [],
    this.filteredProperties = const [],
    this.searchProperties = const [],
    this.customizedPgList = const [],
    this.homePagePgList = const [],
    this.homePageTenantPgList = const [],
    this.filterModel = const FilterModel(),
    this.myProperties = const [],
    this.isLoggedIn = false,
    this.isPropertyLoading = false,
    this.isNearLoading = false,
    this.nearByPGs = const [],
    this.isCustomizeLoading = false,
    this.isFilterLoading = false,
    this.favoriteProperties = const [],
    this.isFavoriteLoading = false,
    this.notificationCount = 0,
  });

  PgListState copyWith({
    bool? isLoading,
    bool? isNearLoading,
    List<PropertyListView>? properties,
    List<Map<String, dynamic>>? pgLocations,
    List<PropertyListView>? searchProperties,
    List<PropertyListView>? filteredProperties,
    List<PropertyListView>? customizedPgList,
    List<PropertyListView>? nearByProperties,
    List<PropertyListView>? nearByPGs,
    List<GNearbyProperty>? homePagePgList,
    List<NearbyProperty>? homePageTenantPgList,
    FilterModel? filterModel,
    bool? isLoggedIn,
    List<PayingGest>? myProperties,
    bool? isPropertyLoading,
    bool? isCustomizeLoading,
    bool? isFilterLoading,
    List<MyFavouriteProperty>? favoriteProperties,
    bool? isFavoriteLoading,
    int? notificationCount,
  }) {
    return PgListState(
      isLoading: isLoading ?? this.isLoading,
      isNearLoading: isNearLoading ?? this.isNearLoading,
      properties: properties ?? this.properties,
      pgLocations: pgLocations ?? this.pgLocations,
      homePagePgList: homePagePgList ?? this.homePagePgList,
      homePageTenantPgList: homePageTenantPgList ?? this.homePageTenantPgList,
      filteredProperties: filteredProperties ?? this.filteredProperties,
      searchProperties: searchProperties ?? this.searchProperties,
      customizedPgList: customizedPgList ?? this.customizedPgList,
      filterModel: filterModel ?? this.filterModel,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      myProperties: myProperties ?? this.myProperties,
      isPropertyLoading: isPropertyLoading ?? this.isPropertyLoading,
      nearByProperties: nearByProperties ?? this.nearByProperties,
      nearByPGs: nearByPGs ?? this.nearByPGs,
      isCustomizeLoading: isCustomizeLoading ?? this.isCustomizeLoading,
      isFilterLoading: isFilterLoading ?? this.isFilterLoading,
      favoriteProperties: favoriteProperties ?? this.favoriteProperties,
      isFavoriteLoading: isFavoriteLoading ?? this.isFavoriteLoading,
      notificationCount: notificationCount ?? this.notificationCount,
    );
  }
}

final pgListProvider = StateNotifierProvider<PGListNotifier, PgListState>(
  (ref) => PGListNotifier(ref: ref),
);
