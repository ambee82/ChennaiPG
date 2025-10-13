import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart' as provider;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/view/accountsetup.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/pg/pg_details_container_home.dart';
import 'package:who_we/view/pg/ratings_view_page.dart';
import 'package:who_we/view/pg/state_management/pg_detail_state.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:who_we/view/verification/verifyPreview.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';
import 'package:who_we/widgets/360degreeImageCapture.dart';
import 'package:who_we/widgets/customLoader.dart';

import '../../modal/tenantHomeModal.dart' as tenants;
import '../../modal/tenantHomeModal.dart';

class PgDetailsViewScreen extends ConsumerStatefulWidget {
  final int propertyId;
  final int userType;
  final bool isLoggedIn;
  final int? verificationId;

  PgDetailsViewScreen({
    super.key,
    required this.propertyId,
    required this.userType,
    required this.isLoggedIn,
    this.verificationId,
  });

  @override
  _PgDetailsViewScreenState createState() => _PgDetailsViewScreenState();
}

class _PgDetailsViewScreenState extends ConsumerState<PgDetailsViewScreen> {
  int _currentImageIndex = 0;
  GoogleMapController? mapController;

  final List<String> _categories = [
    "Colleges",
    "Companies",
    "Schools",
    "Hotels",
    "Hospitals",
    "Lifestyle",
    "Transports",
  ];

  @override
  void initState() {
    super.initState();
    initialLoad();
  }

  Future<void> initialLoad() async {
    await Future.delayed(Duration.zero);
    ref
        .read(pgDetailProvider.notifier)
        .getPropertyDetail(widget.propertyId, context, widget.verificationId);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pgDetailProvider);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: state.isLoading
            ? const Center(child: CustomLoader())
            : state.propertyDetail == null
                ? const Center(
                    child: CustomLoader(),
                  )
                : Stack(
                    children: [
                      SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildImageCarousel(),
                            _build360ImageCarousel(),
                            Padding(
                              padding: EdgeInsets.only(
                                  left: 20,
                                  right: 20,
                                  bottom: 20,
                                  top: state.propertyDetail?.image360.isEmpty ??
                                          false
                                      ? 20
                                      : 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildRoomInfo(),
                                  if (state.propertyDetail!
                                          .propertyVerifications.isNotEmpty &&
                                      state
                                              .propertyDetail!
                                              .propertyVerifications
                                              .first
                                              .status ==
                                          1 &&
                                      widget.userType == 1) ...[
                                    _buildDivider(),
                                    _buildOwnerInfo(),
                                  ],
                                  _buildDivider(),
                                  _buildRoomTypesSection(),
                                  _buildDivider(),
                                  _buildFoodProvidedSection(),
                                  _buildAmenitiesSection(),
                                  _buildDivider(),
                                  if (state.propertyDetail != null &&
                                      state.propertyDetail!.bathroomTypes
                                          .isNotEmpty) ...[
                                    _buildBathroomSection(),
                                    _buildDivider(),
                                  ],
                                  if (state.propertyDetail != null &&
                                      state.propertyDetail!.bills
                                          .isNotEmpty) ...[
                                    _buildBillSection(),
                                    _buildDivider(),
                                  ],
                                  if (state.propertyDetail?.guestAllowed !=
                                      null) ...[
                                    _buildGuestAllowedSection(
                                        state.propertyDetail?.guestAllowed == 1
                                            ? true
                                            : false),
                                    _buildDivider(),
                                  ],
                                  _buildReviewsSection(),
                                  _buildDivider(),
                                  _buildLocationSection(),
                                  _buildDivider(),
                                  _buildNearbyPlacesSection(context),
                                  _buildDivider(),
                                  if (widget.userType == 1 ||
                                      widget.userType == 0)
                                    _buildNearByPgList(),
                                  if (widget.userType == 0 ||
                                      (widget.userType == 1 &&
                                          state.propertyDetail!
                                              .propertyVerifications.isEmpty))
                                    const SizedBox(height: 50),
                                  if (state.propertyDetail!
                                          .propertyVerifications.isNotEmpty &&
                                      (state
                                                  .propertyDetail!
                                                  .propertyVerifications
                                                  .first
                                                  .status ==
                                              0 ||
                                          state
                                                  .propertyDetail!
                                                  .propertyVerifications
                                                  .first
                                                  .status ==
                                              3 ||
                                          state
                                                  .propertyDetail!
                                                  .propertyVerifications
                                                  .first
                                                  .status ==
                                              2) &&
                                      widget.userType == 1)
                                    const SizedBox(height: 50),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildAppBar(),
                      if (state.propertyDetail!.propertyVerifications.isEmpty &&
                          widget.userType != 2)
                        _buildBottomReserveBar(),
                      if (state.propertyDetail!.propertyVerifications
                              .isNotEmpty &&
                          (state.propertyDetail!.propertyVerifications.first
                                      .status ==
                                  0 ||
                              state.propertyDetail!.propertyVerifications.first
                                      .status ==
                                  3 ||
                              state.propertyDetail!.propertyVerifications.first
                                      .status ==
                                  2) &&
                          widget.userType == 1) ...[
                        _buildMessageRequest(state.propertyDetail!
                            .propertyVerifications.first.status),
                      ],
                    ],
                  ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                padding: const EdgeInsets.only(
                    top: 8, right: 8, bottom: 8, left: 12),
                decoration: const BoxDecoration(
                  color: Colors.black26,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios,
                    color: Colors.white, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCarousel() {
    final state = ref.watch(pgDetailProvider);
    final mediaList = state.propertyDetail?.media ?? [];

    if (mediaList.isEmpty) {
      return const SizedBox(
        height: 300,
        child: Center(child: Text("No images available")),
      );
    }

    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: mediaList.length,
            onPageChanged: (index) {
              setState(() {
                _currentImageIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final imageUrl = mediaList[index].filePath ?? '';

              return CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (context, url) => Container(
                  color: Colors.grey[200],
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.app_primary_color,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.broken_image,
                      size: 50, color: Colors.grey),
                ),
              );
            },
          ),
          Positioned(
            right: 20,
            top: 15,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    sharePgDetails(
                        state.propertyDetail?.propertyName ?? '',
                        state.propertyDetail?.location?.area ?? '',
                        state.propertyDetail?.location?.city ?? '',
                        state.propertyDetail?.roomCategory ?? [],
                        state.propertyDetail?.foodProvided ?? [],
                        state.propertyDetail?.foodCategory ?? '',
                        state.propertyDetail?.location?.latitude ?? '',
                        state.propertyDetail?.location?.longitude ?? '',
                        state.propertyDetail?.shareLink ?? '',
                        state.propertyDetail?.media.firstOrNull?.filePath ?? '',
                        state.propertyDetail?.overallRating ?? '0.0');
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.black26,
                      shape: BoxShape.circle,
                    ),
                    child:
                        const Icon(Icons.share, color: Colors.white, size: 23),
                  ),
                ),
                if (widget.userType != 2) ...[
                  const SizedBox(width: 15),
                  GestureDetector(
                    onTap: () {
                      ref
                          .read(pgDetailProvider.notifier)
                          .updateFavoriteStatus(widget.propertyId);
                      if (widget.userType == 1) {
                        ref
                            .read(pgListProvider.notifier)
                            .toggleFavorite(widget.propertyId);
                      } else if (widget.userType == 0) {
                        ref.read(pgListProvider.notifier).toggleFavoriteGuest(
                              widget.propertyId,
                              state.propertyDetail?.propertyName ?? '',
                              state.propertyDetail?.shareLink ?? '',
                              state.propertyDetail?.location?.area ?? '',
                              state.propertyDetail?.media.firstOrNull
                                      ?.filePath ??
                                  '',
                              state.propertyDetail?.overallRating ?? '0.0',
                              state.propertyDetail?.pgRent?.firstOrNull ?? '',
                              state.propertyDetail?.roomCategory ?? [],
                            );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.black26,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                          state.propertyDetail?.isFavorite == 0
                              ? Icons.favorite_border
                              : Icons.favorite,
                          color: state.propertyDetail?.isFavorite == 0
                              ? Colors.white
                              : Colors.red,
                          size: 23),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            bottom: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_currentImageIndex + 1}/${mediaList.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _build360ImageCarousel() {
    final state = ref.watch(pgDetailProvider);
    final mediaList = state.propertyDetail?.image360 ?? [];
    if (mediaList.isEmpty) {
      return const SizedBox();
    } else {
      return Container(
        height: 80,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
        child: SizedBox(
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            itemCount: mediaList.length,
            itemBuilder: (BuildContext context, int index) {
              final urlPath = mediaList[index].filePath360;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: GestureDetector(
                  onTap: () async {
                    if (urlPath.toString().trim() != "")
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Image360View(
                            imageFile: urlPath,
                          ),
                        ),
                      );
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          height: 90,
                          width: 90,
                          imageUrl: urlPath,
                          placeholder: (context, url) => const Center(
                              child: SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    color: AppColors.app_primary_color,
                                  ))),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (urlPath.trim() != "")
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Container(
                              height: 50,
                              width: 60,
                              child: Image.asset(
                                'assets/icons/360_overlay_icon.png',
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      );
    }
  }

  Widget _buildRoomInfo() {
    final state = ref.watch(pgDetailProvider);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${state.propertyDetail?.propertyName ?? ''}',
                overflow: TextOverflow.ellipsis,
                maxLines: 1, // very important!
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${state.propertyDetail?.location?.area ?? ''}, ${state.propertyDetail?.location?.city ?? ''}',
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                double rating = 0.0;

                if (state.propertyDetail != null &&
                    state.propertyDetail?.overallRating != "0" &&
                    widget.userType != 0) {
                  try {
                    rating = double.parse(
                        state.propertyDetail!.overallRating.toString());
                  } catch (e) {
                    rating = 0.0;
                  }
                } else {
                  try {
                    rating = double.parse(
                        state.propertyDetail?.overallRating ?? 0.toString());
                  } catch (e) {
                    rating = 0.0;
                  }
                }

                if (rating == 0) {
                  return const Icon(Icons.star_border,
                      color: AppColors.app_primary_color, size: 22);
                } else if (index < rating.floor()) {
                  return const Icon(Icons.star,
                      color: AppColors.app_primary_color, size: 22);
                } else if (index == rating.floor() && rating % 1 != 0) {
                  return const Icon(Icons.star_half,
                      color: AppColors.app_primary_color, size: 22);
                } else {
                  return const Icon(Icons.star_border,
                      color: AppColors.app_primary_color, size: 22);
                }
              }),
            ),
            const SizedBox(height: 5),
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text: 'Rated by ',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  TextSpan(
                    text: '${state.propertyDetail?.reviews.length} people',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      height: 1,
      color: Colors.grey[300],
      margin: const EdgeInsets.symmetric(vertical: 16),
    );
  }

  Widget _buildAmenitiesSection() {
    final state = ref.watch(pgDetailProvider);
    final amenities = state.propertyDetail?.propertyAmenity ?? [];

    final amenityIcons = {
      'Internet Services': {
        'title': 'Internet',
        'desc': 'High-speed Wi-Fi for work & streaming.',
      },
      'AC': {
        'title': 'Air Conditioning',
        'desc': 'Stay cool & comfortable all year.',
      },
      'Security': {
        'title': 'Security',
        'desc': '24/7 CCTV & staff on site.',
      },
      'Washing machine': {
        'title': 'Washing Machine',
        'desc': 'Laundry made easy.',
      },
      'Parking': {
        'title': 'Parking',
        'desc': 'Safe parking space for vehicles.',
      },
      'Lift': {
        'title': 'Lift',
        'desc': 'Convenient floor access.',
      },
      'Power backup': {
        'title': 'Power Backup',
        'desc': 'Uninterrupted electricity supply.',
      },
      'Common TV': {
        'title': 'Television',
        'desc': 'Entertainment anytime.',
      },
      'Refrigerator': {
        'title': 'Refrigerator',
        'desc': 'Keep food & drinks fresh.',
      },
      'Cooking Allowed': {
        'title': 'Cooking Allowed',
        'desc': 'Freedom to cook your meals.',
      },
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'What this place offers',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        if (amenities.isEmpty) ...[
          const SizedBox(height: 5),
          const Center(
            child: Text(
              'No amenities available',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ] else
          Column(
            children: amenities.expand((element) => element).map((amenity) {
              final name = amenity.name ?? '';
              final icon = amenity.icon ?? '';
              if (amenityIcons.containsKey(name)) {
                final item = amenityIcons[name]!;
                return _buildAmenityItem(
                  icon,
                  item['title'] as String,
                  item['desc'] as String,
                );
              }
              return const SizedBox.shrink();
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildOwnerInfo() {
    final state = ref.watch(pgDetailProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        'Owner Info',
        style: AppTextStyles.heading16,
      ),
      Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.app_primary_color.withOpacity(0.2),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: CachedNetworkImage(
                  imageUrl: state.propertyDetail!.user!.profileimages ?? "",
                  fit: BoxFit.fitWidth,
                  width: 52,
                  errorWidget: (context, url, error) => const Icon(
                    Icons.person,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${state.propertyDetail!.user!.name ?? ""}",
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Ph: +91${state.propertyDetail!.user!.mobileNo ?? ""}",
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xff262626),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Image.asset(
                'assets/whatsapp_images.png',
                width: 30,
                height: 30,
              ),
              onPressed: () {
                _openWhatsAppChat('91${state.propertyDetail!.user!.mobileNo}');
              },
            ),
            ElevatedButton(
              onPressed: () {
                _makePhoneCall('${state.propertyDetail!.user!.mobileNo}');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.app_primary_color,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: const Text("Call now"),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildRoomTypesSection() {
    final state = ref.watch(pgDetailProvider);
    final roomCategories = state.propertyDetail?.roomCategory ?? [];
    final rents = state.propertyDetail?.pgRent ?? [];
    final deposits = state.propertyDetail?.pgDeposit ?? [];

    if (roomCategories.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Available Room Types',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const Spacer(),
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey)),
              child: Row(
                children: [
                  const Icon(
                    Icons.person,
                    size: 15,
                    color: AppColors.app_primary_color,
                  ),
                  const SizedBox(width: 4),
                  Text(
                      state.propertyDetail?.preferredGender == '1'
                          ? 'Male'
                          : state.propertyDetail?.preferredGender == '2'
                              ? 'Female'
                              : state.propertyDetail?.preferredGender ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                      )),
                ],
              ),
            )
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: null,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(roomCategories.length, (index) {
                final category = roomCategories[index];
                final price = (rents.length > index)
                    ? "₹${rents[index].split('-')[0]}"
                    : "₹ -";
                final deposit = (deposits.length > index)
                    ? "₹${deposits[index].split('-')[0]}"
                    : "₹ -";

                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 160),
                    child: _buildRoomTypeCard(
                        icon: index == 0
                            ? Icons.person
                            : index == 1
                                ? Icons.people
                                : Icons.groups,
                        title: category,
                        price: price,
                        period: "/Month",
                        deposit: deposit),
                  ),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFoodProvidedSection() {
    final state = ref.watch(pgDetailProvider);
    final foodCategory = state.propertyDetail?.foodCategory ?? '';
    final foodProvided = state.propertyDetail?.foodProvided ?? [];

    final categories = (foodCategory
        .toLowerCase()
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)).toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Foods Provided',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        if (categories.isEmpty && foodProvided.isEmpty) ...[
          const SizedBox(height: 5),
          const Center(
            child: Text(
              'No food options available',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ] else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (categories.contains('veg')) _buildChip('🥗 Veg'),
                if (categories.contains('non-veg')) _buildChip('🍗 Non-Veg'),
                if ((categories.contains('veg') ||
                        categories.contains('non-veg')) &&
                    foodProvided.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      height: 24,
                      child: const VerticalDivider(
                        color: Colors.grey,
                        thickness: 1.5,
                        width: 1,
                      ),
                    ),
                  ),
                ...foodProvided.map((food) => _buildChip(food)).toList(),
              ],
            ),
          ),
        _buildDivider(),
      ],
    );
  }

  Widget _buildBathroomSection() {
    final state = ref.watch(pgDetailProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bathroom Types',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ...state.propertyDetail!.bathroomTypes
                  .map((bathroom) => _buildChip(
                      bathroom == 'Attached' ? '🛁 Attached' : '🚻 Common'))
                  .toList(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBillSection() {
    final state = ref.watch(pgDetailProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Bills',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ...state.propertyDetail!.bills
                  .map((bill) => _buildChip(
                      bill == 'Electricity' ? '⚡ Electricity' : '💧 Water'))
                  .toList(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGuestAllowedSection(bool isGuestAllowed) {
    final guestAllowed = [isGuestAllowed ? '✅ Yes' : '❌ No'];

    return Row(
      children: [
        const Text(
          'Guest Allowed',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(width: 16),
        _buildChip(guestAllowed.first),
      ],
    );
  }

  Widget _buildChip(String label) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.app_primary_color),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style:
            const TextStyle(color: AppColors.app_primary_color, fontSize: 14),
      ),
    );
  }

  Widget _buildReviewsSection() {
    final state = ref.watch(pgDetailProvider);
    final reviews = state.propertyDetail?.ratings ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.star,
                color: AppColors.app_primary_color, size: 20),
            const SizedBox(width: 4),
            Text(
              '${double.parse(state.propertyDetail?.overallRating.toString() ?? '0.0').toStringAsFixed(1)} Reviews',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (reviews.isEmpty)
          const Center(
              child: Text(
            "No reviews yet",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ))
        else
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: reviews.length > 5 ? 6 : reviews.length,
              itemBuilder: (context, index) {
                if (index == 5 && reviews.length > 5) {
                  return GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.white,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        builder: (context) {
                          return FractionallySizedBox(
                            heightFactor: 0.6,
                            child: Column(
                              children: [
                                Container(
                                  width: 40,
                                  height: 4,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[400],
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const Text(
                                  "All Reviews",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: reviews.length,
                                    itemBuilder: (context, index) {
                                      final review = reviews[index];
                                      final tenant = review.tenant;

                                      return ListTile(
                                        onTap: () {
                                          Navigator.push(context,
                                              MaterialPageRoute(
                                                  builder: (context) {
                                            return RatingsViewPage(
                                              pgName: state.propertyDetail
                                                      ?.propertyName ??
                                                  "",
                                              pgAddress:
                                                  '${state.propertyDetail?.location?.area}, ${state.propertyDetail?.location?.city}',
                                              pgImage: state
                                                      .propertyDetail
                                                      ?.media
                                                      .firstOrNull
                                                      ?.filePath ??
                                                  "",
                                              rating: review,
                                              tenantName:
                                                  '${tenant.firstName} ${tenant.lastName}' ??
                                                      "",
                                              tenantImage:
                                                  tenant.profile_images ?? "",
                                            );
                                          }));
                                        },
                                        leading: CircleAvatar(
                                          backgroundImage: review.tenant
                                                          .profile_images !=
                                                      null &&
                                                  review.tenant.profile_images!
                                                      .isNotEmpty
                                              ? CachedNetworkImageProvider(
                                                  review.tenant.profile_images!)
                                              : const AssetImage(
                                                  'assets/no_profile.jpg',
                                                ) as ImageProvider,
                                        ),
                                        title: Text(
                                          '${tenant.firstName} ${tenant.lastName}',
                                          style: AppTextStyles.rentLabel,
                                        ),
                                        subtitle: Column(
                                          children: [
                                            Row(
                                              children: [
                                                ...List.generate(5, (i) {
                                                  if (i <
                                                      review.rating.floor()) {
                                                    return const Icon(
                                                        Icons.star,
                                                        color: Colors.amber,
                                                        size: 20);
                                                  } else if (i ==
                                                          review.rating
                                                              .floor() &&
                                                      review.rating % 1 >=
                                                          0.5) {
                                                    return const Icon(
                                                        Icons.star_half,
                                                        color: Colors.amber,
                                                        size: 20);
                                                  } else {
                                                    return const Icon(
                                                        Icons.star_border,
                                                        color: Colors.amber,
                                                        size: 20);
                                                  }
                                                }),
                                                const SizedBox(width: 8),
                                                if (review.reviews.isNotEmpty)
                                                  Expanded(
                                                    child: Text(
                                                      '| ${review.reviews}',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors.grey[600],
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            )
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey[100],
                      ),
                      child: const Center(
                        child: Text(
                          "See all",
                          style: TextStyle(
                            color: AppColors.app_primary_color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                }

                final review = reviews[index];
                final tenant = review.tenant;
                final fullName = '${tenant.firstName} ${tenant.lastName}';
                final displayName = fullName.length > 14
                    ? '${fullName.substring(0, 14)}...'
                    : fullName;
                return GestureDetector(
                  onTap: () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (context) {
                      return RatingsViewPage(
                        pgName: state.propertyDetail?.propertyName ?? "",
                        pgAddress:
                            '${state.propertyDetail?.location?.area}, ${state.propertyDetail?.location?.city}',
                        pgImage:
                            state.propertyDetail?.media.firstOrNull?.filePath ??
                                "",
                        rating: review,
                        tenantName:
                            '${tenant.firstName} ${tenant.lastName}' ?? "",
                        tenantImage: tenant.profile_images ?? "",
                      );
                    }));
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.only(
                        top: 12, bottom: 12, right: 16, left: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(33),
                          child: CachedNetworkImage(
                            fit: BoxFit.cover,
                            imageUrl: "${tenant.profile_images}",
                            width: 60,
                            height: 60,
                            errorWidget: (context, url, error) =>
                                const CircleAvatar(
                              radius: 33,
                              backgroundImage:
                                  AssetImage('assets/no_profile.jpg'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              displayName,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: AppTextStyles.rentLabel,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(5, (i) {
                                if (i < review.rating.floor()) {
                                  return const Icon(Icons.star,
                                      color: Colors.amber, size: 18);
                                } else if (i == review.rating.floor() &&
                                    review.rating % 1 >= 0.5) {
                                  return const Icon(Icons.star_half,
                                      color: Colors.amber, size: 18);
                                } else {
                                  return const Icon(Icons.star_border,
                                      color: Colors.amber, size: 18);
                                }
                              }),
                            ),
                            if (review.reviews.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                review.reviews.length > 20
                                    ? '${review.reviews.substring(0, 20)}...'
                                    : review.reviews,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildLocationSection() {
    final state = ref.watch(pgDetailProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Address & Map Location',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Find the room easily. Let\'s track it down right away.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 16),
        if (state.initialPosition != null)
          Container(
            height: MediaQuery.of(context).size.height * 0.3,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: state.initialPosition!,
                    onMapCreated: (controller) {
                      ref
                          .read(pgDetailProvider.notifier)
                          .setMapController(controller);
                      _onMapCreated(controller);
                    },
                    markers: state.markers,
                    polylines: state.polylines,
                    mapType: MapType.normal,
                    zoomGesturesEnabled: true,
                    scrollGesturesEnabled: true,
                    compassEnabled: true,
                    rotateGesturesEnabled: true,
                    tiltGesturesEnabled: true,
                    zoomControlsEnabled: false,
                    gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                      Factory<OneSequenceGestureRecognizer>(
                        () => EagerGestureRecognizer(),
                      ),
                    },
                  ),
                  if (state.loadingMapPlaces) ...[
                    Container(
                      color: Colors.black.withOpacity(0.3),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: state.loadingMapPlaces ? 1 : 0,
                        child: const DotLoadingText(
                          text: "Loading",
                          duration: Duration(milliseconds: 500),
                        ),
                      ),
                    ),
                  ],
                  if (!state.loadingMapPlaces)
                    Positioned(
                      bottom: 20,
                      right: 15,
                      child: FloatingActionButton(
                        mini: true,
                        backgroundColor: Colors.white,
                        child: const Icon(Icons.my_location,
                            color: AppColors.app_primary_color),
                        onPressed: () async {
                          mapController?.animateCamera(
                            CameraUpdate.newCameraPosition(
                              CameraPosition(
                                target: LatLng(
                                  state.initialPosition!.target.latitude,
                                  state.initialPosition!.target.longitude,
                                ),
                                zoom: 16.5,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          )
      ],
    );
  }

  Widget _buildNearbyPlacesSection(BuildContext context) {
    final state = ref.watch(pgDetailProvider);
    final selectedIndex =
        ref.watch(pgDetailProvider.select((s) => s.selectedCategoryIndex));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 35,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final isSelected = index == selectedIndex;
              return GestureDetector(
                onTap: () {
                  ref.read(pgDetailProvider.notifier).fetchNearbyPgPlaces(
                        double.parse(state.propertyDetail!.location?.latitude ??
                            "13.0466764"),
                        double.parse(
                            state.propertyDetail!.location?.longitude ??
                                '80.2134936'),
                        _categories[index],
                        index,
                      );
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.orange : Colors.grey[200],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _categories[index],
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (state.isLoadingMaps)
          const SizedBox(
              height: 200,
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.app_primary_color,
                ),
              ))
        else if (state.nearByPlace.isEmpty)
          SizedBox(
              height: 150,
              child: Center(
                child: Text(
                  'No nearby ${_categories[selectedIndex]} found.',
                  style: const TextStyle(color: Colors.black, fontSize: 16),
                ),
              ))
        else if (state.nearByPlace.isNotEmpty)
          Column(
            children: [
              ...state.nearByPlace.take(5).map((place) {
                return ListTile(
                  title: Text(
                    place.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  contentPadding: const EdgeInsets.all(0),
                  trailing: Text(
                    "${place.distance.toStringAsFixed(1)} km • ${place.duration.toStringAsFixed(0)} min",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  leading: const Icon(Icons.location_on_rounded),
                );
              }),
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: () => _showAllNearbyPlaces(
                      context, state, _categories[selectedIndex]),
                  child: const Text(
                    "See All",
                    style: TextStyle(color: AppColors.app_primary_color),
                  ),
                ),
              )
            ],
          ),
      ],
    );
  }

  Widget _buildBottomReserveBar() {
    final state = ref.watch(pgDetailProvider);
    final rents = state.propertyDetail?.pgRent ?? [];
    final prices =
        rents.map((e) => int.tryParse(e.split('-').first) ?? 0).toList();
    final lowestPrice =
        prices.isNotEmpty ? prices.reduce((a, b) => a < b ? a : b) : 0;
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Starts from',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                    ),
                  ),
                  Text(
                    '₹${lowestPrice}/Month',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                height: 48,
                child: ElevatedButton(
                  onPressed: () async {
                    if (widget.userType == 0) {
                      Get.to(() => const LoginSignup());
                      return;
                    }
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: Colors.white,
                        title: const Text("Contact Owner"),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        contentPadding:
                            const EdgeInsets.fromLTRB(24, 20, 24, 0),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                                "Do you really want to contact the owner? \nYour details will be shared to the owner."),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(8)),
                                        side: const BorderSide(
                                            color:
                                                AppColors.app_primary_color)),
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text(
                                      "No",
                                      style: TextStyle(
                                          color: AppColors.app_primary_color),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          AppColors.app_primary_color,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                    ),
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text(
                                      "Yes",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    );

                    if (confirm != true) return;

                    if (state.viewProfile?.data!.userdetails!.email == null) {
                      final parentContext =
                          Navigator.of(context, rootNavigator: true).context;
                      showAccountConfirmationDialog(
                        context: parentContext,
                        title: 'Profile Setup Incomplete',
                        content: 'Please complete your profile to continue',
                        onAccountSetup: () async {
                          Navigator.pushReplacement(
                            parentContext,
                            MaterialPageRoute(
                              builder: (context) => AccountSetUp(
                                otpViewModal:
                                    provider.Provider.of<OtpViewModal>(
                                  parentContext,
                                  listen: false,
                                ),
                                type: 1,
                                isGoogleLogin: false,
                                userData: const {},
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      _verificationBottomModal();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.app_primary_color,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Contact Owner',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageRequest(int? status) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  status == 0
                      ? 'Your enquiry has been sent to the owner. The owner is reviewing it.'
                      : status == 2
                          ? 'You have received a query from the owner.'
                          : 'Your enquiry has been rejected by the owner.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: status == 3
                        ? Colors.red
                        : status == 2
                            ? Colors.orange
                            : Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAllNearbyPlaces(
    BuildContext context,
    PgDetailState state,
    String title,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        final list = state.nearByPlace;
        final maxHeight = MediaQuery.of(context).size.height * 0.7;

        final estimatedHeight = (list.length * 70.0) + 60;
        final sheetHeight =
            estimatedHeight > maxHeight ? maxHeight : estimatedHeight;

        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: maxHeight,
            minHeight: 100,
          ),
          child: SizedBox(
            height: sheetHeight,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Text(
                        "Nearby $title",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.app_primary_color,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final place = list[index];
                      return ListTile(
                        leading: const Icon(Icons.location_on_rounded),
                        title: Text(
                          place.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          "${place.distance.toStringAsFixed(1)} km • ${place.duration.toStringAsFixed(0)} min",
                        ),
                        trailing: IconButton(
                          onPressed: () async {
                            final url =
                                "https://www.google.com/maps/dir/?api=1&origin=${double.parse(state.propertyDetail!.location?.latitude ?? '13.0466764')},${double.parse(state.propertyDetail!.location?.longitude ?? '80.2134936')}&destination=${place.lat},${place.lng}&travelmode=driving";
                            if (await canLaunchUrl(Uri.parse(url))) {
                              await launchUrl(
                                Uri.parse(url),
                                mode: LaunchMode.externalApplication,
                              );
                            }
                          },
                          icon: const Icon(
                            Icons.directions,
                            color: AppColors.app_primary_color,
                          ),
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 15),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAmenityItem(String icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
              child: SvgPicture.network(icon,
                  width: 25, height: 25, color: AppColors.app_primary_color),
              width: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNearByPgList() {
    final state = ref.watch(pgListProvider);
    final filteredPGs =
        state.nearByPGs.where((p) => p.id != widget.propertyId).toList();

    return filteredPGs.isNotEmpty
        ? Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'Nearby PG\'s',
                      style: AppTextStyles.heading18,
                    ),
                  ],
                ),
              ),
              Container(
                height: MediaQuery.sizeOf(context).height * 0.27,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    itemCount: filteredPGs.length,
                    itemBuilder: (context, index) {
                      final property = filteredPGs[index];
                      return Container(
                        width: MediaQuery.sizeOf(context).width * 0.6,
                        child: PgDetailsContainerHome(
                            property: NearbyProperty(
                                id: property.id,
                                propertyId: null,
                                property: Property(
                                    id: property.id,
                                    bedrooms: property.bedrooms,
                                    category: property.category,
                                    expectedRent: property.expectedRent,
                                    isActive: property.isActive,
                                    isFavorite: 0,
                                    media: [
                                      tenants.Media(
                                          id: property.media.first.id,
                                          propertyId:
                                              property.media.first.propertyId,
                                          filePath:
                                              property.media.first.filePath)
                                    ],
                                    overallRating: num.tryParse(property
                                                .overallrating
                                                ?.toString() ??
                                            '') ??
                                        0.0,
                                    propertyName: property.propertyName,
                                    propertyType: property.propertyType,
                                    shortName: property.shortName,
                                    size: property.size,
                                    propertyVerifications: [],
                                    userId: property.userId,
                                    verificationStatus: null,
                                    foodcategory: null,
                                    foodprovided:
                                        property.foodProvided?.firstOrNull,
                                    pgbedrooms: property.pgBedrooms,
                                    pgdeposit: property.pgDeposit?.firstOrNull,
                                    pgrent: property.pgRent?.firstOrNull,
                                    preferredgender: property.preferredGender,
                                    roomcategory:
                                        property.roomCategory?.firstOrNull),
                                area: property.location?.area,
                                city: property.location?.city,
                                country: property.location?.country,
                                pincode: property.location?.pincode,
                                state: property.location?.state,
                                street: property.location?.street,
                                address: property.location?.address),
                            onTap: () async {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PgDetailsViewScreen(
                                    propertyId: property.id!,
                                    userType: widget.userType,
                                    isLoggedIn: widget.isLoggedIn,
                                    verificationId: property
                                            .propertyVerifications.isNotEmpty
                                        ? property
                                            .propertyVerifications.first.id
                                        : null,
                                  ),
                                ),
                              );
                            },
                            onFavoriteToggle: null,
                            onShare: null
                            //     () {
                            //   sharePgDetails(
                            //     property.propertyName ?? '',
                            //     property.location?.area ?? '',
                            //     property.location?.city ?? '',
                            //     property.roomCategory ?? [],
                            //     property.foodProvided ?? [],
                            //     '',
                            //     property.location?.latitude ?? '',
                            //     property.location?.longitude ?? '',
                            //     property.shareLink ?? '',
                            //     property.media.firstOrNull?.filePath ?? '',
                            //     property.overallrating?.toString() ?? '0.0',
                            //   );
                            // },
                            ),
                      );
                    },
                  ),
                ),
              ),
            ],
          )
        : const SizedBox();
  }

  Widget _buildRoomTypeCard({
    required IconData icon,
    required String title,
    required String price,
    required String period,
    required String deposit,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              style: const TextStyle(color: Colors.black),
              children: [
                TextSpan(
                  text: price,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: period,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              style: const TextStyle(color: Colors.black),
              children: [
                const TextSpan(
                  text: 'Deposit: ',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: deposit,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _verificationBottomModal() {
    final propertyDetail = ref.watch(pgDetailProvider);
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(0.0)),
      ),
      builder: (BuildContext context) {
        return VerifyPreview(
          category: 'PG',
          isResubmit: false,
          ishandleShow: false,
          isFreeze: false,
          isHighlight: true,
          propertyroomCategry:
              propertyDetail.propertyDetail!.roomCategory!.isNotEmpty
                  ? propertyDetail.propertyDetail?.roomCategory!
                  : [],
          propertyId: widget.propertyId,
          userId: propertyDetail.viewProfile!.data!.userdetails!.id!,
          resubmitCount: 0,
          onReSubmitCalculation: () => null,
          savedVerificationData: null,
        );
      },
    );
  }

  static Future<void> showAccountConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onAccountSetup,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: GoogleFonts.nunito(
                color: Colors.black, fontSize: 20, fontWeight: FontWeight.w600),
          ),
          content: Text(
            content,
            style: GoogleFonts.nunito(color: Colors.black, fontSize: 15),
          ), // Text(content,),
          actions: <Widget>[
            InkWell(
              onTap: () {
                Navigator.of(context).pop(); // Close the dialog
                onAccountSetup(); // Call the onDelete callback
              },
              child: Container(
                height: 50,
                width: 150,
                decoration: BoxDecoration(
                    color: AppColors.secondary_color,
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'Complete Now',
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        );
      },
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

  void _onMapCreated(GoogleMapController controller) {
    final initialPosition = ref.watch(pgDetailProvider).initialPosition;
    setState(() {
      mapController = controller;
      if (initialPosition != null) {
        mapController!.animateCamera(
          CameraUpdate.newCameraPosition(initialPosition),
        );
      }
    });
  }

  void _openWhatsAppChat(String phoneNumber) async {
    final url = Uri.parse("https://wa.me/$phoneNumber");
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open WhatsApp")),
      );
    }
  }

  void _makePhoneCall(String number) async {
    String phoneNumber = 'tel:+91$number';
    // ignore: deprecated_member_use
    if (await canLaunch(phoneNumber)) {
      // ignore: deprecated_member_use
      await launch(phoneNumber);
    } else {
      throw 'Could not launch $phoneNumber';
    }
  }
}

class DotLoadingText extends StatefulWidget {
  final String text;
  final Duration duration;

  const DotLoadingText({
    Key? key,
    this.text = "Loading",
    this.duration = const Duration(milliseconds: 500),
  }) : super(key: key);

  @override
  _DotLoadingTextState createState() => _DotLoadingTextState();
}

class _DotLoadingTextState extends State<DotLoadingText> {
  int dotCount = 0;
  late final Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(widget.duration, (_) {
      if (mounted)
        setState(() {
          dotCount = (dotCount + 1) % 4;
        });
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dots = '.' * dotCount;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "${widget.text}  ",
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        Text(
          dots,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w600,
            color: AppColors.app_primary_color,
          ),
        ),
      ],
    );
  }
}
