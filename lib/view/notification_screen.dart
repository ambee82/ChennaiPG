import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/notificationModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/timeUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/UserRatings/myRatingsOwner.dart';
import 'package:who_we/view/UserRatings/myRatingsTenant.dart';
import 'package:who_we/view/UserRatings/pg_ratings_owner_list.dart';
import 'package:who_we/view/UserRatings/pg_ratings_tenant_list.dart';

import 'package:who_we/view/enrollment/owner_myEnrollment.dart';
import 'package:who_we/view/enrollment/tenant_myEnrollment.dart';
import 'package:who_we/view/my_properties.dart';
import 'package:who_we/view/owner_verification_list.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';
import 'package:who_we/view/tenantVerificationList.dart';
import 'package:who_we/view/verification/owner_enquiries_list.dart';
import 'package:who_we/view/verification/tenant_enquiries_list.dart';
import 'package:who_we/widgets/customLoader.dart';

class NotificationScreeng extends ConsumerStatefulWidget {
  final bool isTenant;

  const NotificationScreeng({super.key, required this.isTenant});

  @override
  ConsumerState<NotificationScreeng> createState() =>
      _NotificationScreengState();
}

class _NotificationScreengState extends ConsumerState<NotificationScreeng>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  List<NotificationG> notificationList = [];
  late TabController _tabController;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
    getNotification(true);
  }

  void getNotification(bool loadingTrue) async {
    if (loadingTrue) {
      setState(() {
        _isLoading = true;
      });
    }

    WebService.getNotification().then((value) {
      if (value.statuscode == 200) {
        final count = value.notifications.where((e) {
          return e.read == 0;
        }).length;
        ref.read(pgListProvider.notifier).setNotificationCount(count);
        setState(() {
          notificationList = value.notifications.toList();
          if (loadingTrue) {
            _isLoading = false;
          }
        });
      } else {
        if (loadingTrue) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }).catchError((error) {
      if (loadingTrue) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  void readAllNotification() async {
    WebService.ReadAllNotification(context).then((value) {
      if (value == 200) {
        getNotification(true);
      }
    }).catchError((error) {
      print(error);
    });
  }

  Widget buildTab(String label, int index) {
    bool isSelected = _tabController.index == index;
    return Tab(
      child: Container(
        height: 40,
        width: 120,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.app_primary_color
              : Colors.black.withOpacity(0.10),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.nunito(
              fontWeight: FontWeight.w600,
              fontSize: 18,
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarHeader(),
      body: _isLoading
          ? const CustomLoader()
          : notificationList.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 50.0),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 50.0),
                          child: Image.asset("assets/no_notification.webp"),
                        ),
                      ),
                      Text(
                        "No notification yet!",
                        style: AppTextStyles.heading18,
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '  Notifications',
                            style: AppTextStyles.heading18,
                          ),
                          TextButton(
                              onPressed: () {
                                if (ref.read(pgListProvider).notificationCount >
                                    0) readAllNotification();
                              },
                              child: Text(
                                'Mark all as read',
                                textScaler: const TextScaler.linear(1.1),
                                style: AppTextStyles.rentAmount.copyWith(
                                    color: ref
                                                .read(pgListProvider)
                                                .notificationCount >
                                            0
                                        ? AppColors.app_primary_color
                                        : Colors.grey),
                              ))
                        ],
                      ),
                      if (!widget.isTenant)
                        Container(
                          alignment: Alignment.centerLeft,
                          padding: EdgeInsets.zero,
                          child: TabBar(
                            indicatorColor: AppColors.app_primary_color,
                            controller: _tabController,
                            labelPadding:
                                const EdgeInsets.symmetric(horizontal: 5),
                            padding: EdgeInsets.zero,
                            indicatorPadding: EdgeInsets.zero,
                            isScrollable: true,
                            tabAlignment: TabAlignment.start,
                            tabs: [
                              buildTab('All', 0),
                              buildTab('Verification', 1),
                              buildTab('Ratings', 2),
                            ],
                          ),
                        ),
                      _isLoading
                          ? const CircularProgressIndicator()
                          : widget.isTenant
                              ? Expanded(
                                  child:
                                      buildNotificationList(notificationList),
                                )
                              : Expanded(
                                  child: TabBarView(
                                    controller: _tabController,
                                    children: [
                                      buildNotificationList(notificationList),
                                      buildNotificationList(
                                          filterNotifications('Verification')),
                                      buildNotificationList(
                                          filterNotifications('Rating')),
                                    ],
                                  ),
                                ),
                    ],
                  ),
                ),
    );
  }

  List<NotificationG> filterNotifications(String module) {
    return notificationList
        .where((notification) => notification.module == module)
        .toList();
  }

  _onNotificationTap(BuildContext context, String module, int sendRole,
      String notification, int status, int type) {
    Widget targetScreen;

    if (sendRole == 2) {
      switch (module) {
        case 'Verification':
          targetScreen = const OwnerEnquiriesList(
            isBottomMenu: false,
          );
          //     OwnerVerficationList(
          //   homeFilterIndex: 4,
          //   tabIndex: type,
          //   isBottomMenu: false,
          // );
          break;
        case 'Enrollment':
          targetScreen = OwnerMyEnrollments(
            isBottomMenu: false,
            homeFilterIndex: 4,
            currentIndex: type,
          );
          break;
        case 'Rating':
          targetScreen = const PgRatingsOwnerList(isBottomMenu: false);
          break;
        case 'MyProperty':
          targetScreen = MyProperties(
            tabs: 0,
            email: "",
            isBottomMenu: false,
          );
          break;
        default:
          targetScreen = NotificationScreeng(isTenant: widget.isTenant);
          break;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => targetScreen,
        ),
      );
    } else {
      switch (module) {
        case 'Verification':
          targetScreen = const TenantEnquiriesList(
            isBottomMenu: false,
          );
          //     VerificationTenantListScreen(
          //   isBottomMenu: false,
          //   homeFilterIndex: 4,
          //   tabIndex: type,
          // );
          break;
        case 'Enrollment':
          targetScreen = MyEnrollments(
            currentindex: type,
            homeFilterIndex: 4,
            isBottomMenu: false,
          );
          break;
        case 'Rating':
          targetScreen = const PgRatingsTenantList(
            isBottomMenu: false,
          );

        default:
          targetScreen = NotificationScreeng(isTenant: widget.isTenant);
          break;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => targetScreen,
        ),
      );
    }
  }

  Widget buildNotificationList(List<NotificationG> notifications) {
    return notifications.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 100.0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50.0),
                    child: Image.asset("assets/no_notification.webp"),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Text(
                  "No notification yet!",
                  style: AppTextStyles.heading18,
                ),
              ],
            ),
          )
        : ListView.separated(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];

              return Dismissible(
                key: Key(notification.id!.toString()),
                direction: DismissDirection.horizontal,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                secondaryBackground: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) async {
                  setState(() {
                    notifications.removeAt(index);
                  });

                  final statusCode =
                      await WebService.deleteNotification(notification.id!);
                  if (statusCode == 200) {
                    getNotification(false);
                    SnackBarUtils.showSuccessSnackBar(
                        context, 'Notification deleted successfully');
                  } else {
                    setState(() {
                      notifications.insert(index, notification);
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Failed to delete notification')),
                    );
                  }
                },
                child: ListTile(
                  onTap: () async {
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    await prefs.remove("acceptance_code");
                    await prefs.setString('acceptance_code',
                        jsonEncode(notification.acceptance_code));

                    int statuscode = await WebService.ReadNotification(
                        context, notification.id!);
                    if (statuscode == 200) {
                      getNotification(false);

                      _onNotificationTap(
                          context,
                          notification.module!,
                          notification.send_role!,
                          notification.acceptance_code,
                          notification.module == 'Verification'
                              ? notification.verification_status!
                              : notification.module == 'Enrollment'
                                  ? notification.enrollment_status!
                                  : 0,
                          notification.type == "Home"
                              ? 1
                              : notification.type == "Commercial"
                                  ? 2
                                  : notification.type == "PG"
                                      ? 3
                                      : 1);
                    } else {
                      print("error occured");
                    }
                  },
                  leading: CircleAvatar(
                    radius: 35,
                    backgroundColor: AppColors.secondary_color.withOpacity(0.1),
                    child: ClipOval(
                      child: CachedNetworkImage(
                        fit: BoxFit.cover,
                        width: 60,
                        height: 70,
                        imageUrl: notification.propertymedia != null
                            ? notification.propertymedia!.filePath!
                            : "",
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.house_rounded),
                      ),
                    ),
                  ),
                  title: Text(
                    notification.title ?? 'No Title',
                    style: AppTextStyles.propertySize,
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.message ?? 'No Message',
                        style: AppTextStyles.noteGrey14,
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            size: 16,
                            color: Colors.grey,
                          ),
                          Text(
                            timeAgo(notification.createdAt!),
                            style: GoogleFonts.nunito(
                                fontSize: 12,
                                color: Colors.grey,
                                fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: notification.read == 1
                      ? const Icon(
                          Icons.mark_email_read,
                          color: Colors.green,
                        )
                      : const Icon(
                          Icons.circle,
                          size: 15,
                          color: Colors.red,
                        ),
                ),
              );
            },
            separatorBuilder: (BuildContext context, int index) {
              return const Divider();
            },
          );
  }

  String formatDateTime(String dateTimeString) {
    // Define the input format
    DateFormat inputFormat = DateFormat('yyyy-MM-dd hh:mm a');

    // Parse the DateTime string
    DateTime dateTime = inputFormat.parse(dateTimeString);

    // Define the desired output format
    DateFormat outputFormat = DateFormat('MMM d, yyyy, hh:mm a');

    // Format the DateTime object to a string
    String formatted = outputFormat.format(dateTime);

    return formatted;
  }
}
