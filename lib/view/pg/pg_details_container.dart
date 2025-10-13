import 'dart:io';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/propertyListModal.dart';
import 'package:who_we/view/pg/pg_details_view_screen.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

class PgDetailsContainer extends StatelessWidget {
  final PropertyListView property;
  final VoidCallback onFavoriteToggle;
  final bool isLoggedIn;
  final bool recommended;

  const PgDetailsContainer({
    Key? key,
    required this.property,
    required this.onFavoriteToggle,
    required this.isLoggedIn,
    this.recommended = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PgDetailsViewScreen(
                propertyId: property.id!,
                userType: isLoggedIn ? 1 : 0,
                verificationId: property.propertyVerifications.isNotEmpty
                    ? property.propertyVerifications.first.id
                    : null,
                isLoggedIn: isLoggedIn,
              ),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.all(8),
                height: 200,
                width: double.infinity,
                child: Stack(
                  children: [
                    ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                          bottomRight: Radius.circular(16),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: property.media.first.filePath ?? '',
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            width: double.infinity,
                            height: 200,
                            color: Colors.grey[200],
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            width: double.infinity,
                            height: 200,
                            color: Colors.grey[300],
                            child: const Center(
                              child: Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                                size: 50,
                              ),
                            ),
                          ),
                        )),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: onFavoriteToggle,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.3),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: Colors.white.withOpacity(0.4),
                                        width: 1),
                                  ),
                                  child: Icon(
                                    property.isFavorite == 1
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: property.isFavorite == 1
                                        ? Colors.red
                                        : Colors.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (property.shareLink != null &&
                              property.shareLink!.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                sharePgDetails(
                                  property.propertyName ?? '',
                                  property.location!.area ?? '',
                                  property.location!.city ?? '',
                                  property.roomCategory ?? [],
                                  property.foodProvided ?? [],
                                  '',
                                  property.location!.latitude ?? '',
                                  property.location!.longitude ?? '',
                                  property.shareLink ?? '',
                                  property.media.firstOrNull?.filePath ?? '',
                                  property.overallrating ?? '0.0',
                                );
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(50),
                                child: BackdropFilter(
                                  filter:
                                      ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.3),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: Colors.white.withOpacity(0.4),
                                          width: 1),
                                    ),
                                    child: const Icon(
                                      Icons.share,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${property.propertyName ?? ''}, ${property.location!.area}',
                            style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.black,
                              size: 14,
                            ),
                            const SizedBox(width: 2),
                            Column(
                              children: [
                                Text(
                                  property.overallrating == null ||
                                          property.overallrating!.isEmpty
                                      ? '0.0'
                                      : double.tryParse(
                                              property.overallrating.toString())
                                          .toString(),
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black,
                                  ),
                                ),
                                Container(
                                  height: 2,
                                  width: 20,
                                  color: Colors.black,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Room Type: ${property.roomCategory?.join(', ').replaceAll('[', '').replaceAll(']', '')}",
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.nunito(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(
                                    '₹${(property.pgRent?.firstOrNull ?? '').split('-').firstOrNull ?? ''}',
                                    style: GoogleFonts.nunito(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black,
                                    ),
                                  ),
                                  Text(
                                    '/Month',
                                    style: GoogleFonts.nunito(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w300,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (recommended)
                          Container(
                            margin: const EdgeInsets.only(left: 8, top: 15),
                            decoration: BoxDecoration(
                              color: AppColors.app_primary_color,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 5),
                            child: const Text(
                              'Recommended',
                              style: TextStyle(color: Colors.white),
                            ),
                          )
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> sharePgDetails(
      String propertyName,
      String area,
      String city,
      List<String> room,
      List<String> foodProvided,
      String foodCate,
      String lati,
      String lang,
      String shareLink,
      String image,
      String overAllRating) async {
    try {
      final pgName = propertyName;
      final location = "$area, ${city}";

      final roomTypes = (room).map((e) => e).join(', ');

      final foods = (foodProvided).join(', ');

      final foodCategory = (foodCate).toLowerCase();
      final foodType =
          foodCategory.contains('veg') && foodCategory.contains('non-veg')
              ? '(Veg/Non-Veg)'
              : foodCategory.contains('veg')
                  ? '(Veg)'
                  : foodCategory.contains('non-veg')
                      ? '(Non-Veg)'
                      : '';

      final lat = double.tryParse(lati) ?? 13.0827;
      final lng = double.tryParse(lang) ?? 80.2707;
      final mapsLink = "https://www.google.com/maps?q=$lat,$lng";

      final ratings =
          double.tryParse(overAllRating)?.toStringAsFixed(1) ?? '0.0';

      final pgLink = shareLink;

      final shareText = """
PG Name: $pgName
Location: $location
Available Room Types: $roomTypes
Foods Provided: $foods $foodType ${foods.isEmpty && foodType.isEmpty ? 'N/A' : ''}
Map Location: $mapsLink
Ratings: $ratings ⭐
""";
      final imageUrl = image;

      if (imageUrl.isNotEmpty) {
        final response = await http.get(Uri.parse(imageUrl));
        if (response.statusCode == 200) {
          final bytes = response.bodyBytes;

          final tempDir = await getTemporaryDirectory();
          final file = File('${tempDir.path}/pg_image.jpg');
          await file.writeAsBytes(bytes);

          final imageFile = XFile(file.path);

          await Share.shareXFiles(
            [imageFile],
            text: shareText,
            subject: "Awesome Property for Rent",
          );
          return;
        }
      }

      await Share.share(
        shareText,
        subject: "Awesome Property for Rent",
      );
    } catch (e) {
      debugPrint("Error sharing PG details: $e");
      await Share.share(
        "Check out this PG!\n\n${shareLink}",
        subject: "Awesome Property for Rent",
      );
    }
  }
}
