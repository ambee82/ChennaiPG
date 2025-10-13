import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/header_constant.dart';
import 'package:who_we/view/UserRatings/model/pg_owner_ratings_model.dart';
import 'package:who_we/view/pg/ratings_view_page.dart';

import '../../modal/propertyDetailModal.dart';

class AllReviewsPage extends StatelessWidget {
  final String pgName;
  final String pgAddress;
  final String pgImage;
  final List<RatingModel> ratings;

  const AllReviewsPage(
      {super.key,
      required this.pgName,
      required this.ratings,
      required this.pgAddress,
      required this.pgImage});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "$pgName - All Reviews",
          style: const TextStyle(fontSize: 20),
        ),
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios)),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: ratings.length,
        itemBuilder: (context, index) {
          final r = ratings[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) {
                return RatingsViewPage(
                  pgName: pgName,
                  pgAddress: pgAddress,
                  pgImage: pgImage,
                  rating: Ratings(
                      id: r.id,
                      rating: r.rating,
                      cleanliness: r.cleanliness.toDouble(),
                      food: r.food.toDouble(),
                      safety: r.safety.toDouble(),
                      amenities: r.amenities.toDouble(),
                      owners_behaviour: r.ownersBehaviour.toDouble(),
                      reviews: r.review ?? '',
                      createdAt: r.createdAt?.toIso8601String() ??
                          DateTime.now().toString(),
                      updatedAt: r.createdAt?.toIso8601String() ??
                          DateTime.now().toString(),
                      tenant: Tenant(
                          id: 1,
                          firstName: '',
                          lastName: '',
                          profile_images: '')),
                  tenantName: r.username,
                  tenantImage: r.profileImage ?? '',
                );
              }));
            },
            child: Card(
              surfaceTintColor: AppColors.app_primary_color,
              color: Colors.white,
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                contentPadding: const EdgeInsets.only(left: 6, right: 10),
                leading: CircleAvatar(
                  radius: 30,
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: r.profileImage ?? "",
                      fit: BoxFit.cover,
                      width: 55,
                      height: 55,
                      placeholder: (context, url) => const Icon(Icons.person,
                          size: 18, color: Colors.grey),
                      errorWidget: (context, url, error) => Image.asset(
                          'assets/no_profile.jpg',
                          fit: BoxFit.cover,
                          width: 55,
                          height: 55),
                    ),
                  ),
                ),
                title: Text(r.username.toString()),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(HeaderConstant.formatDate(r.createdAt),
                        style:
                            const TextStyle(fontSize: 11, color: Colors.grey)),
                    if (r.review != null && r.review!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        r.review ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ]
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(5, (i) {
                    final index = i + 1;
                    return Icon(
                      r.rating >= index
                          ? Icons.star
                          : r.rating >= index - 0.5
                              ? Icons.star_half
                              : Icons.star_border,
                      color: AppColors.app_primary_color,
                      size: 16,
                    );
                  }),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
