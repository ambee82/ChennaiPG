import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/dialogUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/UserRatings/pg_ratings_page.dart';
import 'package:who_we/view/UserRatings/state_management/pg_rating_state.dart';
import 'package:who_we/view/pg/pg_details_view_screen.dart';
import 'package:who_we/widgets/customLoader.dart';

class PgRatingsTenantList extends ConsumerStatefulWidget {
  final bool isBottomMenu;

  const PgRatingsTenantList({super.key, required this.isBottomMenu});

  @override
  ConsumerState<PgRatingsTenantList> createState() =>
      _PgRatingsTenantListState();
}

class _PgRatingsTenantListState extends ConsumerState<PgRatingsTenantList> {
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
          size: 22,
        );
      }),
    );
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    Future.microtask(
      () {
        ref.read(pgRatingProvider.notifier).getTenantsRatings();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(pgRatingProvider.select((s) => s.isLoading));
    final tenantRatings =
        ref.watch(pgRatingProvider.select((s) => s.tenantRatings));
    return Scaffold(
      appBar: AppBar(
          title: const Text(
            "My Ratings",
            style: TextStyle(fontSize: 20),
          ),
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          leading: widget.isBottomMenu
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back_ios,
                      color: AppColors.app_primary_color),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                )),
      body: isLoading
          ? const CustomLoader()
          : tenantRatings.isEmpty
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
                  padding: const EdgeInsets.all(12),
                  itemCount: tenantRatings.length,
                  itemBuilder: (context, index) {
                    final pg = tenantRatings[index];
                    return GestureDetector(
                      onTap: () {
                        Get.to(() => PgDetailsViewScreen(
                              propertyId: pg.propertyId,
                              userType: 1,
                              isLoggedIn: true,
                            ));
                      },
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        shadowColor: AppColors.app_primary_color,
                        surfaceTintColor: AppColors.app_primary_color,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: CachedNetworkImage(
                                      imageUrl: pg.filePath ?? '',
                                      width: 70,
                                      height: 70,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Container(
                                        width: 70,
                                        height: 70,
                                        color: Colors.grey[200],
                                        child: const Center(
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2)),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Container(
                                        width: 70,
                                        height: 70,
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.broken_image,
                                            size: 36, color: Colors.grey),
                                      ),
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
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(Icons.location_on,
                                                size: 16, color: Colors.grey),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                  '${pg.area}, ${pg.city}',
                                                  style: TextStyle(
                                                      color: Colors.grey[700])),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        buildStarRow(pg.rating ?? 0.0),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == "edit") {
                                        Get.to(
                                          PgRatingsPage(
                                            pgName: pg.propertyName,
                                            pgAddress: '${pg.area}, ${pg.city}',
                                            pgImage: pg.filePath ?? '',
                                            verificationId: pg.verificationId,
                                            isEdit: true,
                                            rating: pg,
                                          ),
                                          transition: Transition.rightToLeft,
                                          duration:
                                              const Duration(milliseconds: 500),
                                        );
                                      } else if (value == "delete") {
                                        print(pg.id);
                                        modals.showDeleteConfirmationDialog(
                                          context: context,
                                          title: 'Confirm Delete',
                                          content:
                                              'Are you sure you want to delete this rating?',
                                          onDelete: () async {
                                            final result = await ref
                                                .read(pgRatingProvider.notifier)
                                                .deleteRating(pg.id);
                                            if (result == 'success') {
                                              SnackBarUtils.showSuccessSnackBar(
                                                  context,
                                                  'Rating deleted successfully.');
                                            } else {
                                              SnackBarUtils.showErrorSnackBar(
                                                  context,
                                                  'Something went wrong.');
                                            }
                                          },
                                        );
                                      }
                                    },
                                    itemBuilder: (context) => const [
                                      PopupMenuItem(
                                          value: "edit", child: Text("Edit")),
                                      PopupMenuItem(
                                          value: "delete",
                                          child: Text("Delete")),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (pg.review != null && pg.review!.isNotEmpty)
                                Text(pg.review!,
                                    style: const TextStyle(
                                        fontSize: 14, height: 1.4))
                              else
                                Text("No comments given.",
                                    style: TextStyle(color: Colors.grey[600])),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

class PgRating {
  final String pgName;
  final String pgAddress;
  final String pgImage;
  final double rating;
  final String? review;

  PgRating({
    required this.pgName,
    required this.pgAddress,
    required this.pgImage,
    required this.rating,
    this.review,
  });
}
