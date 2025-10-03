import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:who_we/view/pg/no_recent_search.dart';
import 'package:who_we/view/pg/pg_details_container.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:who_we/widgets/customLoader.dart';

class FilteredPgListScreen extends ConsumerWidget {
  final int userType;

  const FilteredPgListScreen({
    Key? key,
    required this.userType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pgListState = ref.watch(pgListProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Filtered Properties',
          style: TextStyle(fontSize: 20),
        ),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            Expanded(
              child: pgListState.isFilterLoading
                  ? const Center(child: CustomLoader())
                  : pgListState.filteredProperties.isEmpty
                      ? const NoRecentSearch(
                          title: 'No filtered properties available',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: pgListState.filteredProperties.length,
                          itemBuilder: (context, index) {
                            final property =
                                pgListState.filteredProperties[index];
                            return PgDetailsContainer(
                              property: property,
                              isLoggedIn: userType == 1,
                              onFavoriteToggle: () async {
                                if (userType == 1) {
                                  ref
                                      .read(pgListProvider.notifier)
                                      .toggleFavorite(property.id ?? 0);
                                } else {
                                  ref
                                      .read(pgListProvider.notifier)
                                      .toggleFavoriteGuest(
                                        property.id ?? 0,
                                        property.propertyName ?? '',
                                        property.shareLink ?? '',
                                        property.location?.area ?? '',
                                        property.media.isNotEmpty
                                            ? property.media.first.filePath ??
                                                ''
                                            : '',
                                        property.overallrating ?? '',
                                        property.pgRent?.isNotEmpty == true
                                            ? property.pgRent!.first
                                                .split('-')
                                                .first
                                            : '',
                                        property.roomCategory,
                                      );
                                }
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
