import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/modal/favouritesModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:http/http.dart' as http;
import 'package:who_we/utils/newListPropContainer.dart';
import 'package:who_we/utils/tabBarNewUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/propertydetails.dart';
import 'package:who_we/widgets/customLoader.dart';

final RouteObserver<PageRoute> routeWhishlistObserver =
    RouteObserver<PageRoute>();

class MyWishlists extends StatefulWidget {
  const MyWishlists({super.key});

  @override
  State<MyWishlists> createState() => _WishListState();
}

class _WishListState extends State<MyWishlists> with RouteAware {
  Future<List<PropertyFavouriteModal>>? propertyListData;
  int isFavorite = 0;
  bool isLogggedin = false;
  int selectedIndex = 0;
  bool isLoading = false;

  List<Commercial> propertyTypes = [];
  List<Commercial> propertyTypes1 = [];
  String? name;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkLoginStatus(context);
    });
    loadBHKData();
  }

  void checkLoginStatus(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    isLogggedin = prefs.getBool('isLoggedIn') ?? false;

    print("isloggedIn====>$isLogggedin");

    if (isLogggedin) {
      setState(() {
        propertyListData = getSearchedProperty();
      });
    } else {
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => LoginSignup()));
      // _loginBottomModal(context);
    }
  }

  void getProperties() {
    // Fetch the properties
    propertyListData = getSearchedProperty();
  }

  Future<List<PropertyFavouriteModal>> getSearchedProperty() async {
    print("value.message======?>");
    // setState(() {
    //   _isLoading = true;

    // });

    SharedPreferences prefs = await SharedPreferences.getInstance();

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };

    final response = await http
        .get(Uri.parse('${WebService.baseUrl}myFavorites'), headers: headers);
    print("=====>${prefs.getString('user_token')}");
    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = json.decode(response.body);
      print("=====>${response.body}");
      var data = PropertyFavouriteModal.fromJson(responseData);
      List<MyFavouriteProperty> homeList = (responseData["home"] as List)
          .map((data) => MyFavouriteProperty.fromJson(data))
          .toList();

      List<MyFavouriteProperty> commercialList =
          (responseData["commercial"] as List)
              .map((data) => MyFavouriteProperty.fromJson(data))
              .toList();
      List<MyFavouriteProperty> pgList = (responseData["PG"] as List)
          .map((data) => MyFavouriteProperty.fromJson(data))
          .toList();

      return [
        PropertyFavouriteModal(
            home: homeList, commercial: commercialList, pg: pgList)
      ];
    } else {
      final Map<String, dynamic> responseData = json.decode(response.body);
      SnackBarUtils.showErrorSnackBar(context, "${responseData["message"]}");

      throw Exception('Failed to sendOtp: ${response.body}');
    }
  }

  Future<void> fetchPostFav(int propertyId, bool isFavorite) async {
    final int statusCode = await WebService.postFavourite(propertyId);
    if (statusCode == 200) {
      // If successful, update UI to reflect deselection
      setState(() {
        propertyListData =
            getSearchedProperty(); // Refresh data after deselection
      });
    } else {
      SnackBarUtils.showErrorSnackBar(
          context, "Error encountered while performing the operation");
    }
  }

  // Future<int> fetchPostFav(int propertyId) async {
  //   int? finalresult;
  //   await WebService.postFavourite(propertyId).then((value) {
  //     if (value == 200) {
  //       setState(() {
  //         finalresult = value;
  //       });
  //     } else {
  //         SnackBarUtils.showErrorSnackBar(context, "error encountering while the operation");

  //     }
  //   });
  //   return finalresult ?? 0;
  // }

  bool intToBool(int value) {
    return value == 1;
  }

  void updateFavoriteStatus(int index, bool newStatus) {
    setState(() {
      isFavorite = newStatus ? 1 : 0;
    });
  }

  List<BHK> bhkTypes = [];
  void loadBHKData() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonBhk = await prefs.getString('bhk');

    if (jsonBhk != null) {
      List<dynamic> bhkTypeMaps = jsonDecode(jsonBhk);
      setState(() {
        bhkTypes = bhkTypeMaps.map((map) => BHK.fromJson(map)).toList();
      });
      String? jsonString = await prefs.getString('propertyTypes');
       List<dynamic> propertyTypeMaps = jsonDecode(jsonString!);
      propertyTypes =
        propertyTypeMaps.map((map) => Commercial.fromJson(map)).toList();
    String? jsonString1 = await prefs.getString('commercialpropertyTypes');
    List<dynamic> propertyCommercialTypeMaps = jsonDecode(jsonString1!);
    propertyTypes1 = propertyCommercialTypeMaps
        .map((map) => Commercial.fromJson(map))
        .toList();
    }
  }

  String? getBHKName(int bhkId) {
    for (var bhk in bhkTypes) {
      if (bhk.id == bhkId) {
        return bhk.name;
      }
    }
    return "";
  }

  int currentindex = 1;

  @override
  void dispose() {
    // Unregistering the RouteObserver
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
  void didPopNext() {
    // Reload the wishlist data when returning to this screen
    setState(() {
      propertyListData = getSearchedProperty();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarHeader(),
      body: isLoading
          ? CustomLoader()
          : FutureBuilder<List<PropertyFavouriteModal>>(
              future: propertyListData,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CustomLoader();
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (snapshot.hasData) {
                  var propertyListItems = selectedIndex == 0
                      ? snapshot.data![0].home
                      : selectedIndex == 1
                          ? snapshot.data![0].commercial
                          : snapshot.data![0].pg;

                  return Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 20,
                        ),
                        child: Text(
                          'My favourites',
                          textScaler: TextScaler.linear(1.4),
                          style: AppTextStyles.properptyName,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: TabBarUtils(
                          onTabSelected: (int index) {
                            //print("wwwwwwwwwwwwww $index");
                            setState(() {
                              selectedIndex = index - 1;
                              //print("rrrrrrrrrrrrrrrr $selectedIndex");
                            });
                          },
                          title_01: 'Home',
                          title_02: 'Commercial',
                          title_03: "PG",
                          // icon_01: 'assets/icons/hovee_rent_profile_info.svg',
                          // icon_02: 'assets/icons/hovee_rent_address.svg',
                          currentIndex: selectedIndex + 1,
                        ),
                      ),
                      if (propertyListItems.isEmpty)
                        _buildEmptyState()
                      else
                        Expanded(child: _buildPropertyList(propertyListItems))
                    ],
                  );

                  // return propertyListItems.isEmpty
                  //   ? _buildEmptyState()
                  //   : _buildPropertyList(propertyListItems);
                }
                return _buildEmptyState();
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/decorationImage/wishlist.png',
            height: 200, width: 200),
        Text(
          'No favorite properties yet',
          style: AppTextStyles.paragraph14Black,
        ),
      ],
    );
  }

  String? findObjectNameById(int id, List<Commercial> list) {
    print('Searching for ID: $id in List: ${list.map((e) => e.id).toList()}');

    var foundItem = list.cast<Commercial?>().firstWhere(
          (item) => item?.id == id,
          orElse: () => null,
        );

    return foundItem?.type;
  }

  Widget _buildPropertyList(List<MyFavouriteProperty> propertyListItems) {
    return ListView.builder(
      itemCount: propertyListItems.length,
      itemBuilder: (context, index) {
        var property = propertyListItems[index];
        bool isFav = intToBool(property.isFavorite ?? 0);
        String? matchingBhk = getBHKName(property.property?.bedrooms ?? 0);
        var category = propertyListItems[index].property!.category;
          name = findObjectNameById(
                                        property.property?.propertyType ?? 0,
                                        category == 'Home'
                                            ? propertyTypes
                                            : propertyTypes1);
        return InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PropertyDetails(
                propertyId: property.propertyId ?? 0,
                userType: 1,
                verificationId: property.propertyVerifications.isNotEmpty
                    ? property.propertyVerifications.first.id ?? 0
                    : 0,
                rating:
                    propertyListItems[index].property!.averageRating.toString(), isLogggedin: isLogggedin,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: NewListPropContainer(
              rent: category == "PG"
                  ? formatFirstAmount(
                      propertyListItems[index].property!.pgrent ?? "")
                  : propertyListItems[index].property!.expectedRent!,
              shortNmae: property.property?.propertyName ?? '',
              fullAddress:
                  "${property.location?.area}, ${property.location?.city}",
              city: property.location?.city ?? '',
              propertyImage: property.media.first.filePath ?? '',
              bhkType: matchingBhk,
              isFavourite: isFav,
              tapToFav: () => fetchPostFav(property.propertyId ?? 0, !isFav),
              isEnroll: false,
              propertySize: category == "PG"
                  ? propertyListItems[index].property!.roomcategory!
                  : propertyListItems[index].property!.size!,
              buttonValue: '',
              verificationStatus: propertyListItems[index]
                      .propertyVerifications
                      .isNotEmpty
                  ? propertyListItems[index].propertyVerifications[0].status!
                  : 0,
              maintainanceAmt: propertyListItems[index].property!.averageRating.toString(),
              userrCount: propertyListItems[index].property!.userCount ?? 0,
              selectedTab:
                  propertyListItems[index].property!.category == "Home" ? 1 : 2,
              propertyName:  name ?? '',
              bedrooms:
                  propertyListItems[index].property!.bedrooms.toString() ?? '',
              bathrooms: '',
              rating: propertyListItems[index].property!.averageRating.toString(),
              furinishing: propertyListItems[index].property!.furnishing ?? 0,
              category: category!, isLogggedin: isLogggedin, shareLink: propertyListItems[index].shareLink ?? '',
            ),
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
