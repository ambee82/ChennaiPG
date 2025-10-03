import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

import '../constants/colorconstants.dart';
import '../view/pg/state_management/pg_list_state.dart' show pgListProvider;

class FavouritesIcon extends ConsumerWidget {
  final VoidCallback onTap;

  FavouritesIcon({
    super.key,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            iconSize: 30,
            onPressed: () {
              onTap();
            },
            icon: Icon(
              ref.watch(pgListProvider).favoriteProperties.isEmpty
                  ? Icons.favorite_outline_sharp
                  : Icons.favorite,
              color: AppColors.app_primary_color,
              size: 35,
            ),
          ),
          if (ref.watch(pgListProvider).favoriteProperties.length > 0)
            Positioned(
              right: 4,
              top: 4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                child: Center(
                  child: Text(
                    ref
                        .watch(pgListProvider)
                        .favoriteProperties
                        .length
                        .toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
