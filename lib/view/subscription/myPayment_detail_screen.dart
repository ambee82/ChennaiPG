import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/mypaymentModal.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/widgets/pdf_viewer.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class MyPaymentDetailScreen extends StatefulWidget {
  final Datum paymentDetail;
  const MyPaymentDetailScreen({super.key, required this.paymentDetail});

  @override
  State<MyPaymentDetailScreen> createState() => _MyPaymentDetailScreenState();
}

class _MyPaymentDetailScreenState extends State<MyPaymentDetailScreen> {
  bool isDownloading = false;
  String? downloadedFilePath;
  // Initialize FlutterLocalNotificationsPlugin
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  // Initialize notifications
  void _initializeNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
    );

    // await flutterLocalNotificationsPlugin.initialize(initializationSettings);
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        _onNotificationTap(response.payload);
      },
    );
  }

  // Show notification with file path
  void _showDownloadCompleteNotification(String filePath) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'download_channel', // Channel ID
      'Download Notifications', // Channel name
      channelDescription: 'Notifications for downloaded files',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: false,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.show(
      0, // Notification ID
      'Download Complete', // Title
      'Tap to open the file', // Body
      platformChannelSpecifics,
      payload: filePath, // Pass the file path as payload
    );
  }

  @override
  Widget build(BuildContext context) {
    var paymentDetail = widget.paymentDetail;
    Logger().d(paymentDetail.toJson());
    // Logger().d(paymentDetail.id);
    // Logger().d(paymentDetail.method);
    return Scaffold(
      backgroundColor: const Color(0XFFF4F6FF),
      appBar: const CustomAppBarHeader(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(
                height: 40,
              ),
              Align(
                alignment: Alignment.center,
                child: CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.secondary_color,
                    child: CircleAvatar(
                        radius: 47,
                        backgroundColor: Colors.white,
                        child:
                            // CachedNetworkImage(
                            //   imageUrl: "",
                            //   fit: BoxFit.cover,
                            //   placeholder: (context, url) =>
                            //       CircularProgressIndicator(),
                            //   errorWidget: (context, url, error) => Icon(
                            //     Icons.shopping_bag_outlined,
                            //   ),
                            // ),
                            paymentDetail.name.isNotEmpty
                                ? SvgPicture.asset(
                                    paymentDetail.name == 'Bronze'
                                        ? 'assets/bronze_plan.svg'
                                        : paymentDetail.name == 'Silver'
                                            ? 'assets/sliver_plan.svg'
                                            : 'assets/gold_plan.svg',
                                    height: 60,
                                    //fit: BoxFit.contain,
                                  )
                                : const Icon(Icons.star_border_rounded,
                                    size: 80, color: Colors.amber))),
              ),
              const SizedBox(
                height: 20,
              ),
              paymentDetail.postName.isNotEmpty &&
                      paymentDetail.verificationName.isNotEmpty
                  ? const SizedBox.shrink()
                  : paymentDetail.name.isNotEmpty
                      ? Text(
                          "Plan name : ${paymentDetail.name}",
                          style: GoogleFonts.nunito(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.black),
                        )
                      : const SizedBox.shrink(),
              const SizedBox(
                height: 20,
              ),
              Text(
                "₹ ${paymentDetail.price}",
                style: GoogleFonts.nunito(
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    color: Colors.black),
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (paymentDetail.status == "Paid")
                    const Icon(
                      Icons.check_circle_outline,
                      color: Colors.green,
                    )
                  else
                    const Icon(
                      Icons.cancel_presentation_outlined,
                      color: Colors.red,
                    ),
                  const SizedBox(
                    width: 10,
                  ),
                  Text(
                    "${paymentDetail.status}",
                    style: GoogleFonts.nunito(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.black),
                  ),
                ],
              ),
              const Divider(
                color: Colors.black,
                indent: 80,
                endIndent: 80,
              ),
              const SizedBox(
                height: 10,
              ),
              if (paymentDetail.status == "Paid")
                Text(DateFormat("d MMM yyyy")
                    .format(DateTime.parse(paymentDetail.purchaseDate!))),
              const SizedBox(
                height: 20,
              ),
              Container(
                // height: 200,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: AppColors.secondary_color, width: 1.0)),
                padding: const EdgeInsets.all(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    // crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.assignment),
                          Text(
                            paymentDetail.invoice,
                            style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.black),
                          )
                        ],
                      ),
                      if (paymentDetail.status == "Paid") const Divider(),
                      if (paymentDetail.status == "Paid")
                        paymentDetail.expiryDate != null &&
                                paymentDetail.expiryDate!.isNotEmpty
                            ? _buildDetail(
                                "Expiry date",
                                (paymentDetail.expiryDate != null &&
                                        paymentDetail.expiryDate!.isNotEmpty)
                                    ? DateFormat("d MMM yyyy").format(
                                        DateTime.parse(
                                            paymentDetail.expiryDate!))
                                    : 'N/A',
                              )
                            : const SizedBox.shrink(),
                      paymentDetail.verificationName != '' &&
                              paymentDetail.verificationName.isNotEmpty
                          ? _buildDetail1("Add-on", paymentDetail.postName,
                              paymentDetail.verificationName)
                          : const SizedBox.shrink(),
                      const SizedBox(
                        height: 3,
                      ),
                      if (paymentDetail.status == "Paid")
                        paymentDetail.method.isNotEmpty
                            ? _buildDetail(
                                "Method",
                                paymentDetail.method.isNotEmpty
                                    ? paymentDetail.method
                                    : "N/A")
                            : const SizedBox.shrink(),
                      paymentDetail.propertyName.isNotEmpty
                          ? _buildDetail(
                              "Property name",
                              paymentDetail.propertyName.isNotEmpty
                                  ? paymentDetail.propertyName
                                  : "")
                          : const SizedBox.shrink(),
                      const SizedBox(
                        height: 3,
                      ),
                      _buildDetail(
                          "Plan status",
                          paymentDetail.status.isNotEmpty
                              ? paymentDetail.status
                              : "Failed"),
                      paymentDetail.durationType.isNotEmpty
                          ? _buildDetail("Package", paymentDetail.durationType)
                          : const SizedBox.shrink(),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              if (paymentDetail.status == "Paid")
                isDownloading
                    ? const Center(child: CircularProgressIndicator())
                    : CustomButtons(
                        title: "Download & View",
                        buttonTypeOutline: false,
                        borderPriColor: false,
                        onPress: () async {
                          Get.to(
                            PDFScreen(
                              path: paymentDetail.invoiceUrl,
                            ),
                            transition: Transition.rightToLeft,
                            duration: const Duration(milliseconds: 500),
                          );
                          // setState(() {
                          //   isDownloading = true;
                          // });

                          //   try {
                          //     Directory? directory;
                          //     if (Platform.isAndroid) {
                          //       directory =
                          //           Directory('/storage/emulated/0/Download');
                          //     } else {
                          //       directory =
                          //           await getApplicationDocumentsDirectory();
                          //     }
                          //     String filePath =
                          //         "${directory.path}/downloaded_file.pdf";

                          //     Dio dio = Dio();
                          //     await dio.download(
                          //         paymentDetail.invoiceUrl ?? "", filePath);

                          //     setState(() {
                          //       isDownloading = false;
                          //       downloadedFilePath = filePath;
                          //     });
                          //     _showDownloadCompleteNotification(filePath);

                          //     ScaffoldMessenger.of(context).showSnackBar(
                          //         SnackBar(
                          //             content:
                          //                 Text("Download Complete $filePath")));
                          //     Get.to(
                          //       PDFScreen(
                          //         path: downloadedFilePath,
                          //       ),
                          //       transition: Transition.rightToLeft,
                          //       duration: Duration(milliseconds: 500),
                          //     );
                          //   } catch (e) {
                          //     setState(() {
                          //       isDownloading = false;
                          //     });
                          //     ScaffoldMessenger.of(context).showSnackBar(
                          //         SnackBar(content: Text("Download Failed")));
                          //   }

                          // var pdf =
                          //     "https://www.ocean.washington.edu/courses/oc410/reading/RogerAnderson/Planet_Earth_Topic_3.pdf";
                        },
                        buttonfullwidth: true)
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetail(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: GoogleFonts.nunito(
              fontSize: 14, fontWeight: FontWeight.w700, color: Colors.black),
        ),
        Text(
          value,
          style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.black.withOpacity(0.5)),
        )
      ],
    );
  }

  Widget _buildDetail1(String title, String value, value1) {
    return Column(
      children: [
        Text(
          title,
          style: GoogleFonts.nunito(
              fontSize: 14, fontWeight: FontWeight.w700, color: Colors.black),
        ),
        Text(
          value,
          style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.black.withOpacity(0.5)),
        ),
        Text(
          value1,
          style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.black.withOpacity(0.5)),
        )
      ],
    );
  }

  void _onNotificationTap(String? payload) async {
    if (payload != null) {
      // Open the downloaded file
      Get.to(
        PDFScreen(
          path: payload,
        ),
        transition: Transition.rightToLeft,
        duration: const Duration(milliseconds: 500),
      );
    }
  }
}
