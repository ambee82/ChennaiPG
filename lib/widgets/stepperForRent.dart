import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/stepModal.dart';
import 'package:who_we/utils/app_theme.dart';

class HorizontalTimeline extends StatefulWidget {
  @override
  _HorizontalTimelineState createState() => _HorizontalTimelineState();
}

class _HorizontalTimelineState extends State<HorizontalTimeline> {
  final List<StepModal> stepsRent = [
    StepModal(
      title: 'Registration',
      description: 'Register to access all features and listings.',
      icon: 'assets/icons/Enrollment.png',
      stepvalue: 'Step 1',
    ),
    StepModal(
      title: 'Search /\nAdd Property',
      description: 'List your property or find your ideal rental.',
      icon: 'assets/property 1.png', //assets/Vector (6).png
      stepvalue: 'Step 2',
    ),
    // StepModal(
    //   title: 'Search',
    //   description: '',
    //   icon: 'assets/Vector (6).png',
    //   stepvalue: 'Step 3',
    // ),
    StepModal(
      title: 'Verification ',
      description: 'Tenants submit it and owners review it .',
      icon:
          "assets/icons/Verification_Icon_after_Hover.png", //assets/property 1.png
      stepvalue: 'Step 3',
    ),
    StepModal(
      title: 'Enrollment',
      description: 'Address queries, finalize terms, and finish enrolling .',
      icon:
          'assets/icons/Enrollment_Icon_after_Hover.png', //assets/icons/Enrollment.png
      stepvalue: 'Step 4',
    ),
    StepModal(
      title: 'Rating',
      description: 'Every quarter, tenants and owners rate each other .',
      icon: 'assets/icons/Star_Icon_after_Hover.png', //assets/property 1.png
      stepvalue: 'Step 5',
    ),
    StepModal(
      title: 'Subscription',
      description: 'Choose a plan to enjoy additional benefits .',
      icon:
          'assets/sampleUse/Subscription_Icon_before_Hover.png', //assets/property 1.png
      stepvalue: 'Step 6',
    ),
  ];

  int expandedIndex = 0; // Initialize to 0 to expand the first item by default
  ScrollController _scrollController = ScrollController();
  GlobalKey _listKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Scroll to the initial expandedIndex
    _scrollToIndex(expandedIndex);
  }

  void _scrollToIndex(int index) {
    // Calculate the position to scroll to
    double totalWidth = 0.0;
    for (int i = 0; i < index; i++) {
      totalWidth += MediaQuery.of(context).size.width * 0.25 + 00.0;
    }
    _scrollController.animateTo(
      totalWidth,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      controller: _scrollController,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        key: _listKey,
        children: List.generate(stepsRent.length, (index) {
          return Row(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (expandedIndex == index)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // SizedBox(
                        //   height: 8.0,
                        // ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: expandedIndex == index
                                    ? AppColors.secondary_color
                                    : Colors.white,
                                child: Center(
                                  child: Image.asset(
                                    stepsRent[index].icon,
                                    color: expandedIndex == index
                                        ? Colors.white
                                        : AppColors.secondary_color,
                                    height: 20,
                                    width: 20,
                                  ),
                                ),
                              ),
                              SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    stepsRent[index].title,
                                   style: AppTextStyles.stepTitle,
                                  ),
                                  // SizedBox(height: 4),
                                  // Container(
                                  //   // color: Colors.amber,
                                  //   width: 120,
                                  //   child: Text(
                                  //     stepsRent[index].description,
                                  //     style: TextStyle(fontSize: 10.0),
                                  //   ),
                                  // ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // SizedBox(
                        //   height: 8.0,
                        // ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                expandedIndex =
                                    expandedIndex == index ? -1 : index;
                                // Scroll to the expandedIndex
                                _scrollToIndex(expandedIndex);
                              });
                            },
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.secondary_color,
                              child: Center(
                                child: Image.asset(
                                  stepsRent[index].icon,
                                  color: Colors.white,
                                  height: 20,
                                  width: 20,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 15.0,
                            height: 15.0,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF000000).withOpacity(0.2),
                            ),
                            child: Center(
                              child: Container(
                                width: 08.0,
                                height: 08.0,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: expandedIndex == index
                                      ? AppColors.secondary_color
                                      : Color(0xFF000000).withOpacity(0.2),
                                ),
                              ),
                            ),
                          ),
                          Center(
                            child: Text(
                              stepsRent[index].stepvalue,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.stepValue,
                            ),
                          ),
                        ],
                      ),
                      if (index < stepsRent.length - 1)
                        Container(
                          width: expandedIndex == index
                              ? MediaQuery.of(context).size.width * 0.3
                              : 50.0,
                          height: 1.0,
                          color: Colors.black,
                          margin: EdgeInsets.symmetric(horizontal: 8.0),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}
