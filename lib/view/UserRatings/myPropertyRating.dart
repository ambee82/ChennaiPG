import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/modal/myPropertyModal.dart';
import 'package:http/http.dart' as http;

import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/UserRatings/myPropertyreviewScreen.dart';
import 'package:who_we/view/UserRatings/ratingPropertyContainer.dart';
import 'package:who_we/widgets/customLoader.dart';

class MyPropertyRatings extends StatefulWidget {
  final int tabs;
  const MyPropertyRatings({super.key, required this.tabs});

  @override
  State<MyPropertyRatings> createState() => _MyPropertyRatingsState();
}

class _MyPropertyRatingsState extends State<MyPropertyRatings>
    with TickerProviderStateMixin {
  int currentindex = 1;
  late Future<List<Myproperty>> properties;

  TabController? verifyController;
  bool isLoading = false;
  Widget? loadingWidget;
  List<Map<String, dynamic>> propertyTypes = [];
  List<Map<String, dynamic>> commercialpropertyTypes = [];
  @override
  void initState() {
    super.initState();
    currentindex = widget.tabs;

    verifyController = TabController(length: 2, vsync: this);
    properties = getProperty();
    getSource();
  }

  void getSource() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? jsonString = await prefs.getString('propertyTypes');
    String? jsonCommercialPropertyType =
        await await prefs.getString('commercialpropertyTypes');
    if (jsonString != null && jsonCommercialPropertyType != null) {
      setState(() {
        propertyTypes = List<Map<String, dynamic>>.from(jsonDecode(jsonString));
        commercialpropertyTypes = List<Map<String, dynamic>>.from(
            jsonDecode(jsonCommercialPropertyType));
      });
    }
  }

  List<int> activeLists = [];
  Future<List<Myproperty>> getProperty() async {
    setState(() {
      isLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var headers = {'Authorization': 'Bearer ${prefs.getString('user_token')}'};

    try {
      final response = await http.get(
        Uri.parse(
            '${WebService.baseUrl}properties'), // Make sure to adjust the endpoint according to your API
        headers: headers,
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> jsonResponse = json.decode(response.body);
        List<Home> homeList = (jsonResponse['home'] as List)
            .map((data) => Home.fromJson(data))
            .toList();

        List<Commercial> commercialList = (jsonResponse['commercial'] as List)
            .map((data) => Commercial.fromJson(data))
            .toList();
        List<PayingGest> pgList = (jsonResponse['PG'] as List)
            .map((data) => PayingGest.fromJson(data))
            .toList();
        setState(() {
          isLoading = false;
        });

        return [
          Myproperty(
              home: homeList, commercial: commercialList, payingGest: pgList)
        ];
      } else {
        setState(() {
          isLoading = false;
        });
        throw Exception('Failed to get properties: ${response.body}');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print('Error in get properties: $e');
      throw Exception('Failed to get properties: $e');
    }
  }

  @override
  void dispose() {
    verifyController!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarHeader(
          // isBottomMenu: false,
          ),
      body: isLoading
          ? CustomLoader()
          : FutureBuilder<List<Myproperty>>(
              future: properties,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (snapshot.hasData) {
                  return DefaultTabController(
                    length: 3,
                    child: Column(
                      children: [
                        TabBar(
                          tabs: [
                            Tab(text: 'Home'),
                            Tab(text: 'Commercial'),
                            Tab(text: 'PG'),
                          ],
                        ),
                        Expanded(
                          child: TabBarView(
                            children: [
                              if (snapshot.data![0].home!.isNotEmpty)
                                _buildHomeTab(
                                  snapshot.data![0].home,
                                )
                              else
                                Padding(
                                  padding: const EdgeInsets.only(top: 80),
                                  child: Center(
                                      child: Column(
                                    children: [
                                      Image.asset(
                                        'assets/logo/No_Property_Found_Image_1x.png',
                                        height: 200,
                                      ),
                                      SizedBox(
                                        height: 10,
                                      ),
                                      Text("No listing found")
                                    ],
                                  )),
                                ),
                              if (snapshot.data![0].commercial!.isNotEmpty)
                                _buildCommercialTab(
                                    snapshot.data![0].commercial)
                              else
                                Padding(
                                  padding: const EdgeInsets.only(top: 80),
                                  child: Center(
                                      child: Column(
                                    children: [
                                      Image.asset(
                                        'assets/logo/No_Property_Found_Image_1x.png',
                                        height: 200,
                                      ),
                                      SizedBox(
                                        height: 10,
                                      ),
                                      Text("No listing found")
                                    ],
                                  )),
                                ),
                              if (snapshot.data![0].payingGest!.isNotEmpty)
                                _buildPGTab(snapshot.data![0].payingGest)
                              else
                                Padding(
                                  padding: const EdgeInsets.only(top: 80),
                                  child: Center(
                                      child: Column(
                                    children: [
                                      Image.asset(
                                        'assets/logo/No_Property_Found_Image_1x.png',
                                        height: 200,
                                      ),
                                      SizedBox(
                                        height: 10,
                                      ),
                                      Text("No listing found")
                                    ],
                                  )),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  return Center(child: Text('No listing found'));
                }
              },
            ),
    );
  }

  Widget _buildCommercialTab(
    List<Commercial>? commercials,
  ) {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      itemBuilder: (context, index) {
        final home = commercials[index];
        String propertyType = home.propertyTypes!.type ?? "";
        // if (home.propertyType != null) {
        //   propertyType = commercialpropertyTypes.firstWhere(
        //       (element) => element['id'] == home.propertyType,
        //       orElse: () => {'type': ''})['type'];
        // }
        return commercials.length != 0
            ? InkWell(
                onTap: () {
                  if (home.userCount != 0) {
                    Get.to(
                      MyPropertyReviewScreen(
                        propertyId: home.location!.propertyId!,
                        userType: 1,
                      ),
                      transition: Transition
                          .rightToLeft, // Choose from various transition options
                      duration: Duration(milliseconds: 500),
                    );
                    // Navigator.push(
                    //     context,
                    //     MaterialPageRoute(
                    //         builder: (context) => MyPropertyReviewScreen(
                    //               propertyId: home.location!.propertyId!,
                    //               userType: 1,
                    //             )));
                  } else {
                    SnackBarUtils.showInfoSnackBar(
                        context, "This property hasn’t been rated yet.");
                  }
                },
                child: RatingPropertyConatiner(
                  propertyImage:
                      home.media!.isNotEmpty ? home.media![0].filePath! : "",
                  propertyAddress:
                      "${home.location!.area ?? ""},${home.location!.city ?? ""}",
                  propertyShortName: home.propertyName!,
                  expectedRent: home.expectedRent!,
                  userRatedCount: home.userCount!,
                  userRating: home.overallRating!,
                  isEnrolled: home.isEnrolled,
                  propertyCategory: propertyType,
                ),
              )
            : Center(
                child: Text(
                  "'No listing found'",
                  style: GoogleFonts.nunito(color: Colors.black),
                ),
              );
      },
      separatorBuilder: (BuildContext context, int index) {
        return SizedBox(
          height: 10,
        );
      },
      itemCount: commercials!.length,
    );
  }

  Widget _buildHomeTab(
    List<Home>? homes,
  ) {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      itemBuilder: (context, index) {
        final home = homes[index];
        String propertyType = home.propertyTypes!.type ?? "";
        // if (home.propertyType != null) {
        //   propertyType = propertyTypes.firstWhere(
        //       (element) => element['id'] == home.propertyType,
        //       orElse: () => {'type': ''})['type'];
        // }
        return homes.length != 0
            ? InkWell(
                onTap: () {
                  if (home.userCount != 0) {
                    Get.to(
                      MyPropertyReviewScreen(
                        propertyId: home.location!.propertyId!,
                        userType: 1,
                      ),
                      transition: Transition
                          .rightToLeft, // Choose from various transition options
                      duration: Duration(milliseconds: 500),
                    );
                    // Navigator.push(
                    //     context,
                    //     MaterialPageRoute(
                    //         builder: (context) => MyPropertyReviewScreen(
                    //               propertyId: home.location!.propertyId!,
                    //               userType: 1,
                    //             )));
                  } else {
                    SnackBarUtils.showInfoSnackBar(
                        context, "This property hasn’t been rated yet.");
                  }
                },
                child: RatingPropertyConatiner(
                    propertyImage:
                        home.media!.isNotEmpty ? home.media![0].filePath! : "",
                    propertyAddress:
                        "${home.location!.area ?? ""},${home.location!.city ?? ""}",
                    propertyShortName: home.propertyName!,
                    expectedRent: home.expectedRent!,
                    userRatedCount: home.userCount!,
                    userRating: home.overallRating!,
                    isEnrolled: home.isEnrolled,
                    propertyCategory: propertyType),
              )
            : Center(
                child: Text(
                  "'No properties found'",
                  style: GoogleFonts.nunito(color: Colors.black),
                ),
              );
      },
      separatorBuilder: (BuildContext context, int index) {
        return SizedBox(
          height: 10,
        );
      },
      itemCount: homes!.length,
    );
  }

  Widget _buildPGTab(
    List<PayingGest>? pg,
  ) {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      itemBuilder: (context, index) {
        final pgItem = pg[index];
        String propertyType = '';
        // if (home.propertyType != null) {
        //   propertyType = propertyTypes.firstWhere(
        //       (element) => element['id'] == home.propertyType,
        //       orElse: () => {'type': ''})['type'];
        // }
        return pg.length != 0
            ? InkWell(
                onTap: () {
                  print("pgrent id==>${pgItem.id}");
                  if (pgItem.userCount != 0) {
                    Get.to(
                      MyPropertyReviewScreen(
                        propertyId: pgItem.id!,
                        userType: 1,
                      ),
                      transition: Transition
                          .rightToLeft, // Choose from various transition options
                      duration: Duration(milliseconds: 500),
                    );
                    // Navigator.push(
                    //     context,
                    //     MaterialPageRoute(
                    //         builder: (context) => MyPropertyReviewScreen(
                    //               propertyId: pgItem.id!,
                    //               userType: 1,
                    //             )));
                  } else {
                    SnackBarUtils.showInfoSnackBar(
                        context, "This property hasn’t been rated yet.");
                  }
                },
                child: RatingPropertyConatiner(
                    propertyImage: pgItem.media.isNotEmpty
                        ? pgItem.media[0].filePath!
                        : "",
                    propertyAddress:
                        "${pgItem.location!.area ?? ""},${pgItem.location!.city ?? ""}",
                    propertyShortName: pgItem.propertyName ?? "",
                    expectedRent: pgItem.foodCategory ?? "",
                    userRatedCount: pgItem.userCount ?? 0,
                    userRating: pgItem.overallRating ?? 0.0,
                    isEnrolled: pgItem.isEnrolled,
                    propertyCategory: propertyType ?? ""),
              )
            : Center(
                child: Text(
                  "'No properties found'",
                  style: GoogleFonts.nunito(color: Colors.black),
                ),
              );
      },
      separatorBuilder: (BuildContext context, int index) {
        return SizedBox(
          height: 10,
        );
      },
      itemCount: pg!.length,
    );
  }
}
