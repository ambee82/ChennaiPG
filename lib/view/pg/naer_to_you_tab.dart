import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/pg/no_recent_search.dart';
import 'package:who_we/view/pg/pg_details_container.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:who_we/widgets/customLoader.dart';

class NearToYouTab extends ConsumerStatefulWidget {
  final bool isGuest;
  final TextEditingController searchController;

  const NearToYouTab(
      {super.key, required this.isGuest, required this.searchController});

  @override
  ConsumerState<NearToYouTab> createState() => _NearToYouTabState();
}

class _NearToYouTabState extends ConsumerState<NearToYouTab>
    with WidgetsBindingObserver {
  bool locationEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkLocationStatus(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkLocationStatus(false);
    }
  }

  Future<void> _checkLocationStatus(bool isLoading) async {
    if (isLoading)
      Future.microtask(
        () {
          ref.read(pgListProvider.notifier).setNearLoading(true);
        },
      );
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    final permission = await Geolocator.checkPermission();

    if (serviceEnabled &&
        (permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse)) {
      setState(() {
        locationEnabled = true;
      });
      _getCurrentLocation(isLoading);
    } else {
      ref.read(pgListProvider.notifier).setNearLoading(false);
      setState(() {
        locationEnabled = false;
      });
    }
  }

  Future<void> _getCurrentLocation(bool isLoading) async {
    try {
      Future.microtask(
        () {
          if (isLoading) ref.read(pgListProvider.notifier).setNearLoading(true);
        },
      );

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      await ref.read(pgListProvider.notifier).fetchNearByProperties(
            position.latitude,
            position.longitude,
            isGuest: !widget.isGuest,
          );
      ref
          .read(pgListProvider.notifier)
          .searchProperties(widget.searchController.text, true);
    } catch (e) {
      if (mounted) {
        ref.read(pgListProvider.notifier).setNearLoading(false);
        SnackBarUtils.showErrorSnackBar(
            context, "Please turn on location to find nearby PGs.");
      }
    }
  }

  Future<void> _requestPermission() async {
    LocationPermission permission = await Geolocator.requestPermission();

    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      setState(() => locationEnabled = true);
      _getCurrentLocation(true);
    } else {
      if (mounted) {
        SnackBarUtils.showErrorSnackBar(
            context, "Please turn on location to find nearby PGs.");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pgListState = ref.watch(pgListProvider);

    if (!locationEnabled) {
      return Center(
        child: ElevatedButton(
          onPressed: _requestPermission,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.app_primary_color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            "Turn on Location",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    if (pgListState.isNearLoading) {
      return const Center(child: CustomLoader());
    }

    if (pgListState.nearByProperties.isEmpty) {
      return const NoRecentSearch(
        title: 'No nearby properties available',
      );
    }

    if (widget.searchController.text.isNotEmpty &&
        pgListState.searchProperties.isEmpty) {
      return const NoRecentSearch(
        title: 'No search results found',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: widget.searchController.text.isNotEmpty
          ? pgListState.searchProperties.length
          : pgListState.nearByProperties.length,
      itemBuilder: (context, index) {
        final property = widget.searchController.text.isNotEmpty
            ? pgListState.searchProperties[index]
            : pgListState.nearByProperties[index];
        return PgDetailsContainer(
            property: property,
            isLoggedIn: pgListState.isLoggedIn,
            onFavoriteToggle: () async {
              if (pgListState.isLoggedIn) {
                ref
                    .read(pgListProvider.notifier)
                    .toggleFavorite(property.id ?? 0);
              } else {
                ref.read(pgListProvider.notifier).toggleFavoriteGuest(
                      property.id ?? 0,
                      property.propertyName ?? '',
                      property.shareLink ?? '',
                      property.location?.area ?? '',
                      property.media.first.filePath ?? '',
                      property.overallrating ?? '',
                      property.pgRent?.firstOrNull?.split('-').firstOrNull ??
                          '',
                      property.roomCategory,
                    );
              }
            });
      },
    );
  }
}
