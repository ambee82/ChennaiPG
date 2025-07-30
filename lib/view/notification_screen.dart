import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/notificationModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/timeUtils.dart';
import 'package:who_we/view/UserRatings/myRatingsOwner.dart';
import 'package:who_we/view/UserRatings/myRatingsTenant.dart';

import 'package:who_we/view/enrollment/owner_myEnrollment.dart';
import 'package:who_we/view/enrollment/tenant_myEnrollment.dart';
import 'package:who_we/view/my_properties.dart';
import 'package:who_we/view/owner_verification_list.dart';
import 'package:who_we/view/tenantVerificationList.dart';
import 'package:who_we/widgets/customLoader.dart';

class NotificationScreeng extends StatefulWidget {
  const NotificationScreeng({super.key});

  @override
  State<NotificationScreeng> createState() => _NotificationScreengState();
}

class _NotificationScreengState extends State<NotificationScreeng>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  List<NotificationG> notificationList = [];
  late TabController _tabController;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
    getNotification();
  }

  void getNotification() async {
    setState(() {
      _isLoading = true;
    });

    WebService.getNotification().then((value) {
      if (value.statuscode == 200) {
        // print("getting values===1234567890===>${value.notifications.length}");
        setState(() {
          notificationList = value.notifications.toList();
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    }).catchError((error) {
      setState(() {
        _isLoading = false;
      });
    });
  }

  void readAllNotification() async {
    setState(() {
      _isLoading = true;
    });
    WebService.ReadAllNotification(context).then((value) {
      if (value == 200) {
        setState(() {
          getNotification();
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    }).catchError((error) {
      setState(() {
        _isLoading = false;
      });
    });
    ;
  }

  Widget buildTab(String label, int index) {
    bool isSelected = _tabController.index == index;
    return Tab(
      child: Container(
        height: 40,
        width: 120,
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.secondary_color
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
      appBar: CustomAppBarHeader(
          // isBottomMenu: false,
          ),
      body: _isLoading
          ? CustomLoader()
          : notificationList.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 50.0),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 50.0),
                          child: Image.asset(
                              "assets/sampleUse/noNotification.png"),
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
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('    Notifications',
                            style: AppTextStyles.heading18,),
                          TextButton(
                              onPressed: () {
                                readAllNotification();
                              },
                              child: Text(
                                'Mark all as read',
                                textScaler: TextScaler.linear(1.1),
                                style: AppTextStyles.rentAmount,
                              ))
                        ],
                      ),
                      Container(
                        alignment: Alignment.centerLeft,
                        padding: EdgeInsets.zero,
                        child: TabBar(
                          controller: _tabController,
                          labelPadding: EdgeInsets.symmetric(horizontal: 5),
                          padding: EdgeInsets.zero,
                          indicatorPadding: EdgeInsets.zero,
                          isScrollable: true,
                          tabAlignment: TabAlignment.start,
                          tabs: [
                            buildTab('All', 0),
                            buildTab('Verification', 1),
                            buildTab('Enrollment', 2),
                            buildTab('Ratings', 3),
                          ],
                        ),
                      ),
                      _isLoading
                          ? CircularProgressIndicator()
                          : Expanded(
                              child: TabBarView(
                                controller: _tabController,
                                children: [
                                  buildNotificationList(notificationList),
                                  buildNotificationList(
                                      filterNotifications('Verification')),
                                  buildNotificationList(
                                      filterNotifications('Enrollment')),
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
          targetScreen = OwnerVerficationList(
            homeFilterIndex: 4,
            tabIndex: type,
            isBottomMenu: false,
          );
          break;
        case 'Enrollment':
          targetScreen = OwnerMyEnrollments(
            isBottomMenu: false,
            homeFilterIndex: 4,
            currentIndex: type,
          );
          break;
        case 'Rating':
          targetScreen = OwnerMyRatings(isBottomMenu: false);
          break;
          case 'MyProperty':
          targetScreen = MyProperties(tabs: 0, email:  "",);
          break;
        default:
          targetScreen = NotificationScreeng();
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
          targetScreen = VerificationTenantListScreen(
            isBottomMenu: false,
            homeFilterIndex: 4,
            tabIndex: type,
          );
          break;
        case 'Enrollment':
          targetScreen = MyEnrollments(
            currentindex: type,
            homeFilterIndex: 4,
            isBottomMenu: false,
          );
          break;
        case 'Rating':
          targetScreen = MyRatingsTenant(
            isBottomMenu: false,
          );
         
        default:
          targetScreen = NotificationScreeng();
          break;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => targetScreen,
        ),
      );
    }
    throw Exception("error");
  }

  Widget buildNotificationList(List<NotificationG> notifications) {
    return notifications.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 50.0),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50.0),
                    child: Image.asset("assets/sampleUse/noNotification.png"),
                  ),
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
                key: Key(notifications[index].id!.toString()),
                direction: DismissDirection.horizontal,
                background: Container(
                  color: Colors.red,
                  child: Icon(Icons.delete, color: Colors.white),
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.symmetric(horizontal: 20),
                ),
                onDismissed: (direction) async {
                  await WebService.deleteNotification(notifications[index].id!)
                      .then(
                    (value) {
                      if (value == 200) {
                        setState(() {
                          getNotification();
                        });
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(
                            'Notification deleted',
                          ),
                        ));
                      }
                    },
                  );
                },
                child: ListTile(
                  onTap: () async {
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    print(
                        "acceptance code====>${notification.verification_status}");
                    print(
                        "acceptance code====>${notification.enrollment_status}");
                    await prefs.remove("acceptance_code");
                    await prefs.setString('acceptance_code',
                        jsonEncode(notification.acceptance_code));

                    int statuscode = await WebService.ReadNotification(
                        context, notification.id!);
                    if (statuscode == 200) {
                      getNotification();
                      print(
                          "getting values from notification verification==>${notification.type}");
                      print(
                          "getting values from notification enrolment==>${notification.enrollment_status!}");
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
                    backgroundColor: AppColors.secondary_color.withOpacity(0.3),
                    child: ClipOval(
                      child: CachedNetworkImage(
                        fit: BoxFit.cover,
                         width: 60,
                                          height: 70,
                        imageUrl: notification.propertymedia != null
                            ? notification.propertymedia!.filePath!
                            : "",
                        errorWidget: (context, url, error) =>
                            Icon(Icons.no_photography_rounded),
                      ),
                    ),
                  ),
                  title: Text(notification.title ?? 'No Title',style: AppTextStyles.propertySize,),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(notification.message ?? 'No Message',style: AppTextStyles.noteGrey14,),
                      Row(
                        children: [
                          Icon(Icons.timer_outlined,size: 16,color: Colors.grey,),
                          Text(
                            timeAgo(notification.createdAt!),
                            // formatDateTime(notification.createdAt!),
                            style: GoogleFonts.nunito(
                                fontSize: 12, color: Colors.grey,fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: notification.read == 1
                      ? Icon(Icons.mark_email_read)
                      : Icon(Icons.mark_email_unread),
                ),
              );
            },
            separatorBuilder: (BuildContext context, int index) {
              return Divider();
            },
          );
  }

//   String formatDate(String? dateStr) {
//     if (dateStr == null || dateStr.isEmpty) return 'No Date';
//     final dateTime = DateTime.parse(dateStr);
//     return DateFormat.yMMMd().add_jm().format(dateTime);
//   }
//   String formatDateTime(String dateTimeString) {
//   // Parse the DateTime string
//   DateTime dateTime = DateTime.parse(dateTimeString);

//   // Define the desired output format
//   DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm:ss');

//   // Format the DateTime object to a string
//   String formatted = formatter.format(dateTime);

//   return formatted;
// }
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
