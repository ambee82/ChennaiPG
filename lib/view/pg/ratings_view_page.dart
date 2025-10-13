import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/propertyDetailModal.dart';

class RatingsViewPage extends ConsumerStatefulWidget {
  final String pgName;
  final String pgAddress;
  final String pgImage;
  final Ratings rating;
  final String tenantName;
  final String tenantImage;

  const RatingsViewPage({
    super.key,
    required this.pgName,
    required this.pgAddress,
    required this.pgImage,
    required this.rating,
    required this.tenantName,
    required this.tenantImage,
  });

  @override
  ConsumerState<RatingsViewPage> createState() => _RatingsViewPageState();
}

class _RatingsViewPageState extends ConsumerState<RatingsViewPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new)),
        backgroundColor: Colors.white,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CachedNetworkImage(
                imageUrl: widget.tenantImage,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                placeholder: (context, url) => const SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                      child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.app_primary_color,
                  )),
                ),
                errorWidget: (context, url, error) => const CircleAvatar(
                    radius: 40,
                    backgroundImage: AssetImage('assets/no_profile.jpg')),
              ),
            ),
            const SizedBox(width: 8),
            Text(widget.tenantName,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                        width: 60,
                        height: 60,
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(widget.pgName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(width: 8),
                              Text(
                                formatDate(widget.rating.createdAt),
                                style: const TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.location_on,
                                  size: 18, color: Colors.grey),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(widget.pgAddress,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: Colors.grey[700])),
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
            StarRatingRow(
              icon: Icons.cleaning_services,
              label: "Cleanliness",
              category: "cleanliness",
              value: widget.rating.cleanliness,
            ),
            StarRatingRow(
                icon: Icons.restaurant,
                label: "Food",
                category: "food",
                value: widget.rating.food),
            StarRatingRow(
              icon: Icons.security,
              label: "Safety",
              category: "safety",
              value: widget.rating.safety,
            ),
            StarRatingRow(
              icon: Icons.bed,
              label: "Amenities",
              category: "amenities",
              value: widget.rating.amenities,
            ),
            StarRatingRow(
              icon: Icons.person,
              label: "Owners behaviour",
              category: "ownersBehaviour",
              value: widget.rating.owners_behaviour,
            ),
            if (widget.rating.reviews.isNotEmpty) ...[
              const Divider(height: 30),
              const Text("Tenants review 📝",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                maxLines: 4,
                readOnly: true,
                decoration: InputDecoration(
                  hintText: widget.rating.reviews.isEmpty
                      ? "No reviews..."
                      : widget.rating.reviews,
                  hintStyle: TextStyle(
                      color: widget.rating.reviews.isEmpty
                          ? Colors.grey
                          : Colors.black),
                  filled: widget.rating.reviews.isEmpty ? true : false,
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
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  String formatDate(String dateStr) {
    if (dateStr.isEmpty) return '';
    final date = DateTime.parse(dateStr);
    return DateFormat("d MMM yyyy").format(date);
  }
}

class StarRatingRow extends ConsumerWidget {
  final IconData icon;
  final String label;
  final String category;
  final double value;

  const StarRatingRow({
    super.key,
    required this.icon,
    required this.label,
    required this.category,
    this.value = 0.0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              return Padding(
                padding: const EdgeInsets.all(6.0),
                child: Icon(filled ? Icons.star : Icons.star_border,
                    color: AppColors.app_primary_color, size: 25),
              );
            }),
          )
        ],
      ),
    );
  }
}
