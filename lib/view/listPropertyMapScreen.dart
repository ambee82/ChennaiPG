import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:who_we/controllers/propertyMaps.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';

class PropertyMapScreen extends StatelessWidget {
  final List<Map<String, dynamic>> properties;
  // final int propertyId;
  // final int? verificationId;

  const PropertyMapScreen({
    Key? key,
    required this.properties,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final PropertyMapController controller =
        Get.put(PropertyMapController(properties));

    return Scaffold(
      appBar: CustomAppBarHeader(),
      body: Stack(
        children: [
          GestureDetector(
            onVerticalDragStart: (start) {},
            child: Obx(
              () => GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(
                    properties[0]['lat'],
                    properties[0]['long'],
                  ),
                  zoom: 15,
                ),
                markers: Set<Marker>.of(controller.markers),
                onMapCreated: (GoogleMapController mapController) {
                  controller.mapController = mapController;
                },
                zoomGesturesEnabled: true,
                scrollGesturesEnabled: true,
                compassEnabled: true,
                rotateGesturesEnabled: true,
                mapToolbarEnabled: true,
                tiltGesturesEnabled: true,
                zoomControlsEnabled: false,
                gestureRecognizers: Set()
                  ..add(Factory<OneSequenceGestureRecognizer>(
                      () => new EagerGestureRecognizer()))
                  ..add(Factory<PanGestureRecognizer>(
                      () => PanGestureRecognizer()))
                  ..add(Factory<ScaleGestureRecognizer>(
                      () => ScaleGestureRecognizer()))
                  ..add(Factory<TapGestureRecognizer>(
                      () => TapGestureRecognizer()))
                  ..add(Factory<VerticalDragGestureRecognizer>(
                      () => VerticalDragGestureRecognizer())),
              ),
            ),
          ),
          Obx(
            () {
              if (controller.selectedProperty.value == null) {
                return SizedBox.shrink();
              }
              final property = controller.selectedProperty.value!;
              return Align(
                alignment: Alignment.bottomCenter,
                child: InkWell(
                  onTap: () {
                    controller.getNavigation(
                        property["id"], property["verificationId"]);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    height: 130,
                    width: 350,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 5,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 150,
                          height: MediaQuery.of(context).size.height,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CachedNetworkImage(
                              imageUrl: property["img"] ?? "",
                              // width: 80,
                              // height: 80,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.no_photography),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                property["name"],
                                style: AppTextStyles.heading18BlackBold
                              ),
                              property["type"] == "Home"?
                               Text(
                                property["bhkType"],
                                style: AppTextStyles.wowId()
                              )
                              : property["type"] == "Commercial"?
                              Text(
                                property["propertyType"],
                                style: AppTextStyles.wowId()
                              ):SizedBox.shrink(),
                              Text(
                                property["sqft"],
                               style: AppTextStyles.wowId()
                              ),
                              // Text(
                              //   "₹ ${property["rent"]}/month",
                              //   style: GoogleFonts.nunito(
                              //     color: Colors.black,
                              //     fontSize: 14,
                              //     fontWeight: FontWeight.w500,
                              //   ),
                              // ),
                              RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                                text:"₹ ${property["rent"]}",
                                style: AppTextStyles.rentAmount),
                            TextSpan(
                                text: '/ Month', style: AppTextStyles.perMonth),
                          ],
                        ),
                      ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class MarkerWidget extends StatelessWidget {
  final String imagePath;

  const MarkerWidget({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      imagePath,
      // height: 80,
      // width: 80,
      // // color: AppColors.primary_color,
      // colorBlendMode: BlendMode.multiply,
    );
  }
}
