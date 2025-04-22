// import 'package:custom_sliding_segmented_control/custom_sliding_segmented_control.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:who_we/constants/colorconstants.dart';

// class TabBarUtils extends StatefulWidget {
//   final Function(int) onTabSelected;
//   final String title_01;
//   final String title_02;

//   final int currentIndex;
//   final Function(int)? updateProfileData;

//   TabBarUtils({
//     super.key,
//     required this.onTabSelected,
//     required this.title_01,
//     required this.title_02,
//     this.updateProfileData,
//     required this.currentIndex,
//   });

//   @override
//   State<TabBarUtils> createState() => _TabBarUtilsState();
// }

// class _TabBarUtilsState extends State<TabBarUtils> {
//   late int _currentIndex; // Track current index

//   @override
//   void initState() {
//     super.initState();
//     _currentIndex = 1; // Set initial index
//   }

//   // Method to update selected tab externally
//   void updateSelectedTab(int index) {
//     setState(() {
//       _currentIndex = index;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return CustomSlidingSegmentedControl<int>(
//       initialValue: widget.currentIndex,

//       // padding: 90,
//       innerPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
//       fromMax: true,
//       // height: 50,
//       isStretch: true,
//       children: {
//         1: Row(
//           mainAxisSize: MainAxisSize.min,
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             Image.asset(
//               'assets/icons/home_2413074.png',
//               height: 20,
//               color: _currentIndex == 1 ? Colors.white : Colors.black,
//             ),
//             SizedBox(
//               width: 5,
//             ),
//             Text(
//               widget.title_01,
//               // textAlign: TextAlign.center,
//               style: GoogleFonts.nunito(
//                   fontWeight: FontWeight.w500,
//                   fontSize: 14,
//                   color: Colors.white),
//             ),
//           ],
//         ),
//         2: Row(
//           mainAxisSize: MainAxisSize.min,
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             Image.asset(
//               'assets/icons/skyline_269947.png',
//               height: 20,
//               color: _currentIndex == 2 ? Colors.white : Colors.black,
//             ),
//             SizedBox(
//               width: 5,
//             ),
//             Text(
//               widget.title_02,
//               // textAlign: TextAlign.center,
//               style: GoogleFonts.nunito(
//                   fontWeight: FontWeight.w500,
//                   fontSize: 14,
//                   color: Colors.white),
//             ),
//           ],
//         ),
//       },
//       decoration: BoxDecoration(
//         color: Colors.black.withOpacity(0.2),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       thumbDecoration: BoxDecoration(
//         color: AppColors.secondary_color,
//         borderRadius: BorderRadius.circular(8),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(.3),
//             blurRadius: 4.0,
//             spreadRadius: 1.0,
//             offset: const Offset(
//               0.0,
//               2.0,
//             ),
//           ),
//         ],
//       ),
//       onValueChanged: (int value) {
//         print(value);
//         setState(() {
//           _currentIndex = value;
//         });
//         print("-=-=-=-${_currentIndex}=-=-=-=-");
//         widget.onTabSelected(value);
//         // widget.updateProfileData!(value) ?? null;
//       },
//     );
//   }
// }

import 'package:custom_sliding_segmented_control/custom_sliding_segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';

class TabBarUtils extends StatefulWidget {
  final Function(int) onTabSelected;
  final String title_01;
  final String title_02;
  final String? icon_01;
  final String? icon_02;
  final String? title_03;

  int currentIndex;
  final Function(int)? updateProfileData;

  TabBarUtils({
    super.key,
    required this.onTabSelected,
    required this.title_01,
    required this.title_02,
    this.updateProfileData,
    required this.currentIndex,
    this.icon_01,
    this.icon_02,
    this.title_03,
  });

  @override
  State<TabBarUtils> createState() => _TabBarUtilsState();
}

class _TabBarUtilsState extends State<TabBarUtils> {
  // late int _currentIndex; // Track current index

  @override
  void initState() {
    super.initState();

    print("getting selected index===>${widget.currentIndex}");
    // _currentIndex =
    //     widget.currentIndex; // Initialize with provided current index
  }

  // Method to update selected tab externally
  void updateSelectedTab(int index) {
    if (mounted) {
      setState(() {
        widget.currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CustomSlidingSegmentedControl<int>(
        initialValue: widget.currentIndex,
        padding: 10, // Smaller padding for narrower tabs
        innerPadding: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        fromMax: false, // Ensuring the control doesn't stretch
        children: {
          1: Container(
            width: widget.title_03 == null ? 120 : 70, //120
            padding: EdgeInsets.symmetric(
                horizontal: 2), // Ensure some padding within each tab
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                widget.icon_01 != null && widget.icon_01 != ""
                    ? SvgPicture.asset(
                        widget.icon_01!,
                        height: 20,
                       color: widget.currentIndex == 1 ? Colors.white :AppColors.secondary_color,
                      )
                    : Image.asset(
                        'assets/icons/home_2413074.png',
                        height: 20,
                        color: widget.currentIndex == 1 ? Colors.white :AppColors.secondary_color,
                      ),
                SizedBox(
                  width: 5,
                ),
                Expanded(
                  child: Text(
                    widget.title_01,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                     color: widget.currentIndex == 1 ? Colors.white :AppColors.secondary_color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          2: Container(
            width: widget.title_03 == null ? 120 : 110,
            padding: EdgeInsets.symmetric(horizontal: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                widget.icon_02 != null && widget.icon_02 != ""
                    ? SvgPicture.asset(
                        widget.icon_02!,
                        height: 20,
                       color: widget.currentIndex == 2 ? Colors.white :AppColors.secondary_color,
                      )
                    : Image.asset(
                        widget.icon_02 ?? 'assets/icons/skyline_269947.png',
                        height: 20,
                        color: widget.currentIndex == 2 ? Colors.white :AppColors.secondary_color,
                      ),
                SizedBox(
                  width: 5,
                ),
                Expanded(
                  child: Text(
                    widget.title_02,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: widget.currentIndex == 2 ? Colors.white :AppColors.secondary_color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.title_03 != null)
            3: Container(
              width: 50,
              padding: EdgeInsets.symmetric(
                  horizontal: 2), // Ensure some padding within each tab
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  widget.icon_01 != null && widget.icon_01 != ""
                      ? SvgPicture.asset(
                          widget.icon_01!,
                          height: 20,
                           color: widget.currentIndex == 3 ? Colors.white :AppColors.secondary_color,
                        )
                      : Image.asset(
                          'assets/icons/home_2413074.png',
                          height: 20,
                         color: widget.currentIndex == 3 ? Colors.white :AppColors.secondary_color,
                        ),
                  SizedBox(
                    width: 5,
                  ),
                  Expanded(
                    child: Text(
                      widget.title_03!,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: widget.currentIndex == 3 ? Colors.white :AppColors.secondary_color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        },
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        thumbDecoration: BoxDecoration(
          color: AppColors.secondary_color,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.3),
              blurRadius: 4.0,
              spreadRadius: 1.0,
              offset: const Offset(0.0, 2.0),
            ),
          ],
        ),
        onValueChanged: (int value) {
          if (mounted)
            setState(() {
              widget.currentIndex = value;
            });
          widget.onTabSelected(value);
          if (widget.updateProfileData != null) {
            widget.updateProfileData!(value);
          }
        },
      ),
    );
  }
}
