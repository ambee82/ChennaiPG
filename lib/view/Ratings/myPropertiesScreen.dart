import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/modal/tenantEnrolledPropertiesModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/view/UserRatings/ratingPropertyContainer.dart';

class MyPropertiesScreen extends StatefulWidget {
  const MyPropertiesScreen({super.key});

  @override
  State<MyPropertiesScreen> createState() => _MyPropertiesScreenState();
}

class _MyPropertiesScreenState extends State<MyPropertiesScreen> {
  static bool _isLoading = false;
  Data? enrolledProperties;

  @override
  void initState() {
    super.initState();
    _getEnrolledProperties();
  }

  void _getEnrolledProperties() async {
    setState(() {
      _isLoading = true;
    });

    await WebService.getTenantEnrollmentList().then((value) {
      if (value.statuscode == 200) {
        setState(() {
          enrolledProperties = value.data!;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    double widthPadding = MediaQuery.of(context).size.width;
    double heightPadding = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: const CustomAppBarHeader(
          // isBottomMenu: false,
          ),
      body: DefaultTabController(
        length: 2, // Total number of tabs
        initialIndex: 0,
        child: SingleChildScrollView(
            child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: widthPadding * 0.02, vertical: heightPadding * 0.02),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('My Rated Properties',
                  textScaler: const TextScaler.linear(1.40),
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w700, color: Colors.black)),
              Padding(
                padding: EdgeInsets.symmetric(vertical: heightPadding * 0.02),
                child: const TabBar(
                  indicatorColor: Colors.blue,
                  tabs: [
                    Tab(text: 'Current'),
                    Tab(text: 'History'),
                  ],
                ),
              ),
              Container(
                height: MediaQuery.of(context).size.height * 0.75,
                // color: Colors.amber,
                child: TabBarView(
                  children: [
                    _buildPropertyList(enrolledProperties?.current ?? []),
                    _buildPropertyList(enrolledProperties?.history ?? []),
                  ],
                ),
              ),
            ],
          ),
        )),
      ),
    );
  }

  Widget _buildPropertyList(List<Current>? properties) {
    if (properties == null || properties.isEmpty) {
      return Center(
          child: Column(
        children: [
          Image.asset(
            'assets/logo/No_Property_Found_Image_1x.png',
            height: 200,
          ),
          const SizedBox(
            height: 10,
          ),
          const Text("No listing found")
        ],
      ));
    } else
      return ListView.builder(
        shrinkWrap: true,
        physics:
            const NeverScrollableScrollPhysics(), // Disable scrolling in TabBarView
        itemCount: properties.length ?? 0,
        itemBuilder: (context, index) {
          var property = properties[index];
          return RatingPropertyConatiner(
            propertyImage: property.media[0].filePath!,
            propertyAddress:
                '${property.location!.street} ${property.location!.city}',
            propertyShortName: property.shortName!,
            expectedRent: property.expectedRent!,
            userRatedCount: property.userCount!,
            userRating: property.overallRating!,
            propertyCategory: property.category!,
          );
        },
      );
  }
}
