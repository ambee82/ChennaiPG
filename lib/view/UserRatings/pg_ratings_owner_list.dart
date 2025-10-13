import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/header_constant.dart';
import 'package:who_we/modal/propertyDetailModal.dart';
import 'package:who_we/view/UserRatings/all_reviews_page.dart';
import 'package:who_we/view/UserRatings/model/pg_owner_ratings_model.dart';
import 'package:who_we/view/UserRatings/state_management/pg_rating_state.dart';
import 'package:who_we/view/pg/pg_details_view_screen.dart';
import 'package:who_we/view/pg/ratings_view_page.dart';
import 'package:who_we/widgets/customLoader.dart';

class PgRatingsOwnerList extends ConsumerStatefulWidget {
  final bool isBottomMenu;
  final VoidCallback? onBack;

  const PgRatingsOwnerList(
      {super.key, required this.isBottomMenu, this.onBack});

  @override
  ConsumerState<PgRatingsOwnerList> createState() => _PgRatingsOwnerListState();
}

class _PgRatingsOwnerListState extends ConsumerState<PgRatingsOwnerList> {
  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    Future.microtask(
      () {
        ref.read(pgRatingProvider.notifier).getOwnersRatings();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pgRatingProvider);
    return Scaffold(
      appBar: AppBar(
          title: const Text(
            "My PG Ratings",
            style: TextStyle(fontSize: 20),
          ),
          backgroundColor: Colors.white,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios,
                color: AppColors.app_primary_color),
            onPressed: () {
              if (widget.isBottomMenu) {
                widget.onBack!();
                return;
              }
              Navigator.pop(context);
            },
          )),
      body: state.isLoading
          ? const CustomLoader()
          : state.ownerRatings.isEmpty
              ? Center(
                  child: Column(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.15,
                      ),
                      Image.asset(
                        'assets/no_ratings.jpg',
                        height: 250,
                      ),
                      const SizedBox(height: 12),
                      const Text("No ratings yet.",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: state.ownerRatings.length,
                  itemBuilder: (context, index) {
                    final pg = state.ownerRatings[index];
                    final ratings = pg.ratings;

                    return Card(
                      surfaceTintColor: AppColors.app_primary_color,
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 20),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () {
                                Get.to(() => PgDetailsViewScreen(
                                      propertyId: pg.propertyId,
                                      userType: 2,
                                      isLoggedIn: true,
                                    ));
                              },
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: CachedNetworkImage(
                                      imageUrl: pg.filePath ?? '',
                                      width: 70,
                                      height: 70,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(pg.propertyName,
                                            style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            const Icon(Icons.star,
                                                color:
                                                    AppColors.app_primary_color,
                                                size: 18),
                                            const SizedBox(width: 4),
                                            Text(
                                                "${pg.overallRating} (${pg.reviewCount} ${pg.reviewCount == 1 ? "review" : "reviews"})"),
                                          ],
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                            const Divider(height: 20),
                            ...ratings
                                .take(2)
                                .map((r) => buildReviewCard(r, pg)),
                            if (ratings.length > 2)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AllReviewsPage(
                                          pgName: pg.propertyName,
                                          pgAddress: '${pg.area}, ${pg.city}',
                                          pgImage: pg.filePath ?? '',
                                          ratings: ratings,
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    "See all reviews →",
                                    style: TextStyle(
                                        color: AppColors.app_primary_color),
                                  ),
                                ),
                              )
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget buildStarRow(double rating) {
    return Row(
      children: List.generate(5, (index) {
        IconData icon;
        if (index + 1 <= rating) {
          icon = Icons.star;
        } else if (index + 0.5 <= rating) {
          icon = Icons.star_half;
        } else {
          icon = Icons.star_border;
        }
        return Icon(
          icon,
          color: AppColors.app_primary_color,
          size: 16,
        );
      }),
    );
  }

  Widget buildReviewCard(RatingModel r, PgOwnerRatingsModel pg) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) {
          return RatingsViewPage(
            pgName: pg.propertyName,
            pgAddress: '${pg.area}, ${pg.city}',
            pgImage: pg.filePath ?? '',
            rating: Ratings(
                id: r.id,
                rating: r.rating,
                cleanliness: r.cleanliness.toDouble(),
                food: r.food.toDouble(),
                safety: r.safety.toDouble(),
                amenities: r.amenities.toDouble(),
                owners_behaviour: r.ownersBehaviour.toDouble(),
                reviews: r.review ?? '',
                createdAt:
                    r.createdAt?.toIso8601String() ?? DateTime.now().toString(),
                updatedAt:
                    r.createdAt?.toIso8601String() ?? DateTime.now().toString(),
                tenant: Tenant(
                    id: 1, firstName: '', lastName: '', profile_images: '')),
            tenantName: r.username,
            tenantImage: r.profileImage ?? '',
          );
        }));
      },
      child: Card(
        color: Colors.white,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: 10,
              vertical: r.review != null && r.review!.isNotEmpty ? 10 : 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.grey[200],
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: r.profileImage ?? "",
                        fit: BoxFit.cover,
                        width: 36,
                        height: 36,
                        placeholder: (context, url) => const Icon(Icons.person,
                            size: 18, color: Colors.grey),
                        errorWidget: (context, url, error) => Image.asset(
                            'assets/no_profile.jpg',
                            fit: BoxFit.cover,
                            width: 36,
                            height: 36),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.username.toString(),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                        Text(HeaderConstant.formatDate(r.createdAt),
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                  ),
                  buildStarRow(r.rating),
                ],
              ),
              if (r.review != null && r.review!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(r.review ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, height: 1.3)),
              ]
            ],
          ),
        ),
      ),
    );
  }
}
