import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/UserRatings/model/pg_ratings_model.dart';
import 'package:who_we/view/UserRatings/state_management/pg_rating_state.dart';

class PgRatingsPage extends ConsumerStatefulWidget {
  final String pgName;
  final String pgAddress;
  final String pgImage;
  final int verificationId;
  final bool isEdit;
  final PGRatingModel? rating;

  const PgRatingsPage({
    super.key,
    required this.pgName,
    required this.pgAddress,
    required this.pgImage,
    required this.verificationId,
    this.isEdit = false,
    this.rating,
  });

  @override
  ConsumerState<PgRatingsPage> createState() => _PgRatingsPageState();

  static void showCustomBottomSheet({
    required String title,
    required String message,
    String buttonText = "OK",
    VoidCallback? onConfirm,
  }) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        width: 300,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(title,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Get.back();
                onConfirm?.call();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.app_primary_color,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              ),
              child: Text(buttonText,
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ],
        ),
      ),
      isDismissible: false,
      enableDrag: false,
    );
  }
}

class _PgRatingsPageState extends ConsumerState<PgRatingsPage> {
  late final TextEditingController _reviewController;

  @override
  void initState() {
    super.initState();
    _reviewController = TextEditingController();
    Future.microtask(() {
      if (widget.isEdit && widget.rating != null) {
        ref.read(pgRatingProvider.notifier).setEditedRating(widget.rating!);
        _reviewController.text = widget.rating?.review ?? '';
      } else {
        ref.read(pgRatingProvider.notifier).reset();
      }
    });
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pgRatingProvider);

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(FocusNode());
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("Rate this PG",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios_new)),
          backgroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// PG Info card
              Card(
                margin: EdgeInsets.zero,
                color: Colors.white,
                shadowColor: AppColors.app_primary_color,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: widget.pgImage,
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            width: 90,
                            height: 90,
                            color: Colors.grey[200],
                          ),
                          errorWidget: (context, url, error) => const Icon(
                              Icons.broken_image,
                              size: 40,
                              color: Colors.grey),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.pgName,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    size: 18, color: Colors.grey),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(widget.pgAddress,
                                      style:
                                          TextStyle(color: Colors.grey[700])),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 30),
              const StarRatingRow(
                  icon: Icons.cleaning_services,
                  label: "Cleanliness",
                  category: "cleanliness"),
              const StarRatingRow(
                  icon: Icons.restaurant, label: "Food", category: "food"),
              const StarRatingRow(
                  icon: Icons.security, label: "Safety", category: "safety"),
              const StarRatingRow(
                  icon: Icons.bed, label: "Amenities", category: "amenities"),
              const StarRatingRow(
                  icon: Icons.person,
                  label: "Owners behaviour",
                  category: "ownersBehaviour"),
              const Divider(height: 30),
              const Text("Write your review📝 (optional)",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: _reviewController,
                maxLines: 4,
                onChanged: (value) =>
                    ref.read(pgRatingProvider.notifier).updateReview(value),
                decoration: InputDecoration(
                  hintText: "Share your experience...",
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.app_primary_color),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.app_primary_color),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 14),
                    backgroundColor: AppColors.app_primary_color,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 3,
                  ),
                  onPressed: () async {
                    FocusScope.of(context).requestFocus(FocusNode());
                    if (state.isSubmitLoading) return;

                    if (state.hasAnyRating) {
                      if (widget.isEdit) {
                        final result = await ref
                            .read(pgRatingProvider.notifier)
                            .updateRatings(
                              widget.rating!.id,
                              widget.verificationId,
                            );
                        if (result == 'success') {
                          PgRatingsPage.showCustomBottomSheet(
                            title: 'Thanks for rating!',
                            message:
                                'Your rating has been updated successfully.',
                            onConfirm: () {
                              Navigator.pop(context);
                            },
                          );
                        } else {
                          PgRatingsPage.showCustomBottomSheet(
                            title: 'Oops!',
                            message: result,
                          );
                        }
                      } else {
                        final result = await ref
                            .read(pgRatingProvider.notifier)
                            .submitRating(
                              widget.verificationId,
                            );
                        if (result == 'success') {
                          PgRatingsPage.showCustomBottomSheet(
                            title: 'Thanks for rating!',
                            message:
                                'Your rating has been submitted successfully.',
                            onConfirm: () {
                              Navigator.pop(context);
                            },
                          );
                        } else {
                          PgRatingsPage.showCustomBottomSheet(
                            title: 'Oops!',
                            message: result,
                          );
                        }
                      }
                    } else {
                      SnackBarUtils.showErrorSnackBar(
                          context, 'Please select at least one rating.');
                    }
                  },
                  child: state.isSubmitLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(widget.isEdit ? "UPDATE RATING" : "SUBMIT RATING",
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StarRatingRow extends ConsumerWidget {
  final IconData icon;
  final String label;
  final String category;

  const StarRatingRow(
      {super.key,
      required this.icon,
      required this.label,
      required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref
        .watch(pgRatingProvider.select((state) => state.getRating(category)));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: AppColors.app_primary_color),
          const SizedBox(width: 8),
          Expanded(
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          Row(
            children: List.generate(5, (index) {
              final filled = index < value;
              return IconButton(
                icon: Icon(filled ? Icons.star : Icons.star_border,
                    color: AppColors.app_primary_color, size: 30),
                onPressed: () {
                  ref
                      .read(pgRatingProvider.notifier)
                      .updateRating(category, index + 1.0);
                },
              );
            }),
          )
        ],
      ),
    );
  }
}
