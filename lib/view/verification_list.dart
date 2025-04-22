import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/imageconstants.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/buttonUtils.dart';

import 'package:who_we/utils/tabBarNewUtils.dart';

//Replace container with sExpanded as listed in enrollmentslist.PLEASE
class VerificationListScreen extends StatefulWidget {
  const VerificationListScreen({super.key});

  @override
  State<VerificationListScreen> createState() => _VerificationListScreenState();
}

class _VerificationListScreenState extends State<VerificationListScreen>
    with TickerProviderStateMixin {
  int currentindex = 1;

  TabController? verifyController;
  @override
  void initState() {
    super.initState();

    verifyController = TabController(length: 4, vsync: this);
    getVerificationList();
  }

  Future<void> getVerificationList() async {
    await WebService.getVerificationList().then((value) {
      print('verificatiolIst ===== >${value.commercial!.pending.length}');
    });
  }

  @override
  void dispose() {
    verifyController!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarHeader(
          // isBottomMenu: false,
          ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                    vertical: MediaQuery.sizeOf(context).height * 0.01),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'My Verification',
                      style: GoogleFonts.nunito(
                          fontSize: 20, fontWeight: FontWeight.w600),
                    ),
                    GestureDetector(
                      onTap: () {},
                      child: Image.asset(
                        AppImages().filterIcon,
                        height: 25,
                        width: 25,
                      ),
                    )
                  ],
                ),
              ),
              TabBarUtils(
                onTabSelected: (int index) {
                  setState(() {
                    print('index==>$index');
                    currentindex = index;
                  });
                },
                title_01: "Home ",
                title_02: "Commercial",
                currentIndex: currentindex,
              ),
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.01,
              ),
              if (currentindex == 1)
                TabBar(isScrollable: true, controller: verifyController, tabs: [
                  Tab(
                    text: 'Pending',
                  ),
                  Tab(
                    text: 'Accepted',
                  ),
                  Tab(
                    text: 'Rejected',
                  ),
                  Tab(
                    text: 'No-Action',
                  ),
                ]),
              if (currentindex == 1)
                Container(
                  height: MediaQuery.sizeOf(context).height,
                  child: TabBarView(
                    controller: verifyController,
                    children: [
                      ListView.separated(
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return VerificationContainer(
                              title: 'Remind',
                            );
                          },
                          separatorBuilder: (context, index) {
                            return SizedBox(
                              height: 10,
                            );
                          },
                          itemCount: 10),
                      ListView.separated(
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return VerificationContainer(
                              title: 'ENROLL',
                            );
                          },
                          separatorBuilder: (context, index) {
                            return SizedBox(
                              height: 10,
                            );
                          },
                          itemCount: 1),
                      ListView.separated(
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return VerificationContainer(
                              title: 'REASON',
                            );
                          },
                          separatorBuilder: (context, index) {
                            return SizedBox(
                              height: 10,
                            );
                          },
                          itemCount: 2),
                      ListView.separated(
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return VerificationContainer(
                              title: 'Remind',
                            );
                          },
                          separatorBuilder: (context, index) {
                            return SizedBox(
                              height: 10,
                            );
                          },
                          itemCount: 1),
                    ],
                  ),
                ),
              Visibility(
                visible: currentindex == 2,
                child: TabBar(controller: verifyController, tabs: [
                  Tab(
                    text: 'Pending',
                  ),
                  Tab(
                    text: 'Accepted',
                  ),
                  Tab(
                    text: 'Rejected',
                  ),
                  Tab(
                    text: 'No-Action',
                  ),
                ]),
              ),
              Visibility(
                visible: currentindex == 2,
                child: Container(
                  height: MediaQuery.sizeOf(context).height,
                  child: TabBarView(
                    controller: verifyController,
                    children: [
                      ListView.separated(
                          itemBuilder: (context, index) {
                            return VerificationContainer(
                              title: 'Remind',
                            );
                          },
                          separatorBuilder: (context, index) {
                            return SizedBox(
                              height: 10,
                            );
                          },
                          itemCount: 10),
                      ListView.separated(
                          itemBuilder: (context, index) {
                            return VerificationContainer(
                              title: 'ENROLL',
                            );
                          },
                          separatorBuilder: (context, index) {
                            return SizedBox(
                              height: 10,
                            );
                          },
                          itemCount: 2),
                      ListView.separated(
                          itemBuilder: (context, index) {
                            return VerificationContainer(
                              title: 'REASON',
                            );
                          },
                          separatorBuilder: (context, index) {
                            return SizedBox(
                              height: 10,
                            );
                          },
                          itemCount: 1),
                      ListView.separated(
                          itemBuilder: (context, index) {
                            return VerificationContainer(
                              title: 'Remind',
                            );
                          },
                          separatorBuilder: (context, index) {
                            return SizedBox(
                              height: 10,
                            );
                          },
                          itemCount: 2),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VerificationContainer extends StatelessWidget {
  VerificationContainer({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      child: Card(
        elevation: 3.0,

        // color: Colors.amber,
        surfaceTintColor: Colors.white,
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 133.px,
                    height: MediaQuery.sizeOf(context).width * 0.32,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: Image.asset(
                        AppImages().p_image,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.sizeOf(context).width * 0.06,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '3 BHK Flat',
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.px,
                                color: Colors.black),
                          ),
                          SizedBox(
                            width: MediaQuery.sizeOf(context).width * 0.1,
                          ),
                          Text(
                            '1200 sqft',
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w500,
                                fontSize: 12.px,
                                color: Colors.black.withOpacity(.5)),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: MediaQuery.sizeOf(context).height * 0.008,
                      ),
                      Text('Aditiya Gold Apartment,\nGuind,Chennai',
                          textAlign: TextAlign.left,
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w500,
                              fontSize: 12.px,
                              color: Colors.black)),
                      SizedBox(
                        height: MediaQuery.sizeOf(context).height * 0.01,
                      ),
                      RichText(
                        text: TextSpan(
                          style: GoogleFonts.nunito(
                            fontSize: 16.0.px,
                            color: Colors.black,
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: '70,000/',
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.px,
                                  color: Color(0xff0024A5)),
                            ),
                            TextSpan(
                              text: 'Month',
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12.px,
                                  color: Colors.black.withOpacity(0.5)),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                            vertical: MediaQuery.sizeOf(context).height * 0.01),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 5,
                              backgroundColor: Colors.orange,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              'Inprogress',
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.px,
                                  color: AppColors.secondary_color),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: MediaQuery.sizeOf(context).height * 0.01),
              CustomButtons(
                  title: title,
                  buttonTypeOutline: false,
                  borderPriColor: false,
                  onPress: () {},
                  buttonfullwidth: true),
              SizedBox(height: MediaQuery.sizeOf(context).height * 0.01),
            ],
          ),
        ),
      ),
    );
  }
}
