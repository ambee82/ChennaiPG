import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/favouritesModal.dart' as favourites;
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/pg/model/favorite_model_hive.dart';
import 'package:who_we/view/pg/pg_details_container.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:who_we/widgets/customLoader.dart';

import '../modal/propertyListModal.dart' as propertyListModal;

final RouteObserver<PageRoute> routeWhishlistObserver =
    RouteObserver<PageRoute>();

class MyWishlists extends ConsumerStatefulWidget {
  final bool isLoggedIn;

  const MyWishlists({super.key, required this.isLoggedIn});

  @override
  ConsumerState<MyWishlists> createState() => _WishListState();
}

class _WishListState extends ConsumerState<MyWishlists> with RouteAware {
  List<Commercial> propertyTypes1 = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkLoginStatus();
    });
    loadBHKData();
  }

  void checkLoginStatus() async {
    Future.microtask(
      () {
        ref.read(pgListProvider.notifier).fetchFavorites();
      },
    );
  }

  void loadBHKData() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonBhk = await prefs.getString('bhk');

    if (jsonBhk != null) {
      String? jsonString1 = await prefs.getString('commercialpropertyTypes');
      List<dynamic> propertyCommercialTypeMaps = jsonDecode(jsonString1!);
      propertyTypes1 = propertyCommercialTypeMaps
          .map((map) => Commercial.fromJson(map))
          .toList();
    }
  }

  @override
  void dispose() {
    routeWhishlistObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    super.didChangeDependencies();
    final ModalRoute? route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeWhishlistObserver.subscribe(this, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final propertyListData = ref.watch(pgListProvider).favoriteProperties;
    final isLoading = ref.watch(pgListProvider).isFavoriteLoading;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'My favourites',
          style: TextStyle(fontSize: 20),
        ),
        leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios)),
        backgroundColor: Colors.white,
      ),
      body: isLoading
          ? const CustomLoader()
          : propertyListData.isEmpty
              ? _buildEmptyState()
              : _buildPropertyList(propertyListData),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset('assets/no_wishlist.webp', height: 200, width: 200),
          const SizedBox(height: 20),
          Text(
            'No favorite properties yet',
            style: AppTextStyles.paragraph14Black.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildPropertyList(
      List<favourites.MyFavouriteProperty> propertyListItems) {
    return ListView.builder(
      itemCount: propertyListItems.length,
      itemBuilder: (context, index) {
        var property = propertyListItems[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: PgDetailsContainer(
            isLoggedIn: widget.isLoggedIn,
            property: propertyListModal.PropertyListView(
              id: property.propertyId,
              userId: property.userId,
              tenantId: property.property?.tenantId,
              isFavorite: property.isFavorite,
              createdAt: property.createdAt,
              updatedAt: property.updatedAt,
              propertyType: property.property?.propertyType,
              category: property.property?.category,
              propertyName: property.property?.propertyName,
              shortName: property.property?.shortName,
              description: property.property?.description,
              bedrooms: property.property?.bedrooms,
              bathrooms: property.property?.bathrooms,
              size: property.property?.size,
              facing: property.property?.facing,
              age: property.property?.age,
              totalFloors: property.property?.totalFloors,
              floor: property.property?.floor,
              expectedRent: property.property?.expectedRent,
              expectedDeposit: property.property?.expectedDeposit,
              maintenance: property.property?.maintenance,
              community: property.property?.community,
              availability: property.property?.availability,
              furnishing: property.property?.furnishing,
              tenantsType: property.property?.tenantsType,
              isActive: property.property?.isActive,
              verificationStatus: propertyListItems[index]
                      .propertyVerifications
                      .isNotEmpty
                  ? propertyListItems[index].propertyVerifications[0].status!
                  : 0,
              foodProvided: [property.property?.foodprovided ?? ''],
              pgRent: [
                formatFirstAmount(
                    propertyListItems[index].property!.pgrent ?? "")
              ],
              roomCategory: [property.property?.roomcategory ?? ''],
              pgBedrooms: property.property?.pgbedrooms,
              pgDeposit: [property.property?.pgdeposit ?? ''],
              preferredGender: property.property?.preferredgender,
              shareLink: property.shareLink,
              location: propertyListModal.Location.fromJson(
                  property.location != null ? property.location!.toJson() : {}),
              media: [
                propertyListModal.Media.fromJson(
                    property.media.firstOrNull != null
                        ? property.media.firstOrNull!.toJson()
                        : {}),
              ],
              amenities: [
                propertyListModal.Amenity.fromJson(
                    property.amenities.firstOrNull != null
                        ? property.amenities.firstOrNull!.toJson()
                        : {})
              ],
              propertyVerifications: [
                propertyListModal.PropertyVerification.fromJson(
                    property.propertyVerifications.firstOrNull != null
                        ? property.propertyVerifications.firstOrNull!.toJson()
                        : {})
              ],
              overallrating:
                  property.property?.averageRating.toString() ?? '0.0',
              userCount: property.property!.userCount,
            ),
            onFavoriteToggle: () {
              if (widget.isLoggedIn)
                ref
                    .read(pgListProvider.notifier)
                    .toggleFavorite(property.property?.id ?? 0);
              else
                ref.read(pgListProvider.notifier).toggleFavoriteGuest(
                    property.property?.id ?? 0,
                    property.property?.propertyName ?? '',
                    property.shareLink ?? '',
                    property.location?.area ?? '',
                    property.media.firstOrNull?.filePath ?? '',
                    property.property?.averageRating.toString() ?? '',
                    property.property?.pgrent?.split('-').firstOrNull ?? '',
                    [property.property?.roomcategory ?? '']);
            },
          ),
        );
      },
    );
  }

  String formatFirstAmount(String input) {
    // Split the input by ',' to separate each category and amount
    List<String> categories = input.split(',');

    if (categories.isNotEmpty) {
      // Take the first category (e.g., "₹5000-Single--5")
      String firstCategory = categories[0];

      // Split by '-' to extract the amount (e.g., "₹5000")
      List<String> amountParts = firstCategory.split('-');
      if (amountParts.isNotEmpty) {
        String amount = amountParts[0];

        // Format the amount as ₹5000/month
        return "$amount";
      }
    }

    return ""; // Return empty if no valid amount is found
  }
}
