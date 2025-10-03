import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:who_we/view/pg/pg_details_container.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:who_we/widgets/customLoader.dart';

class CustomizedPgListScreen extends ConsumerStatefulWidget {
  final int userType;

  CustomizedPgListScreen({
    Key? key,
    required this.userType,
  }) : super(key: key);

  @override
  ConsumerState<CustomizedPgListScreen> createState() =>
      _CustomizedPgListScreenState();
}

class _CustomizedPgListScreenState extends ConsumerState<CustomizedPgListScreen>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    Future.microtask(
      () {},
    );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pgListState = ref.watch(pgListProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Customized PG List',
          style: TextStyle(fontSize: 20),
        ),
        leading: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: pgListState.isCustomizeLoading
                  ? const Center(child: CustomLoader())
                  : pgListState.customizedPgList.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text('🏠', style: TextStyle(fontSize: 100)),
                              Text(
                                'No Customized PG\'s available\n Adjust your filters and try again',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 18),
                              ),
                              SizedBox(height: 50),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: pgListState.customizedPgList.length,
                          itemBuilder: (context, index) {
                            final property =
                                pgListState.customizedPgList[index];
                            return PgDetailsContainer(
                              property: property,
                              isLoggedIn: widget.userType == 1,
                              recommended: index == 0 || index == 1,
                              onFavoriteToggle: () async {
                                if (widget.userType == 1) {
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
                                        property.media.first.filePath ?? '',
                                        property.overallrating ?? '',
                                        property.pgRent?.firstOrNull
                                                ?.split('-')
                                                .firstOrNull ??
                                            '',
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
