
import 'package:custom_sliding_segmented_control/custom_sliding_segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:who_we/constants/colorconstants.dart';

// class TabBarUtils extends StatefulWidget {
//   final Function(int) onTabSelected;
//   final String title_01;
//   final String title_02;
//   final String? icon_01;
//   final String? icon_02;
//   final String? title_03;
//   final bool? isFilter;

//   int currentIndex;
//   final Function(int)? updateProfileData;

//   TabBarUtils({
//     super.key,
//     required this.onTabSelected,
//     required this.title_01,
//     required this.title_02,
//     this.updateProfileData,
//     required this.currentIndex,
//     this.icon_01,
//     this.icon_02,
//     this.title_03,
//     this.isFilter = false,
//   });

//   @override
//   State<TabBarUtils> createState() => _TabBarUtilsState();
// }




// class _TabBarUtilsState extends State<TabBarUtils> {
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: CustomSlidingSegmentedControl<int>(
//         initialValue: widget.currentIndex,
//         padding: 4,
//         innerPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 2),
//         fromMax: false,
//         children: {
//           1: _buildTabItem(
//             title: widget.title_01,
//             iconPath: 'assets/Home_Icon_before_selection.svg',
//             isSelected: widget.currentIndex == 1,
//           ),
//           2: _buildTabItem(
//             title: widget.title_02,
//             iconPath: 'assets/Commercial_Icon_before_selection.svg',
//             isSelected: widget.currentIndex == 2,
//           ),
//           if (widget.title_03 != null)
//             3: _buildTabItem(
//               title: widget.title_03!,
//               iconPath: 'assets/PG_Icon_before_selection.svg', // or you can add icon_03 separately if needed
//               isSelected: widget.currentIndex == 3,
//             ),
//         },
//         decoration: BoxDecoration(
//           color: Colors.transparent,
//           borderRadius: BorderRadius.circular(12),
//         ),
//         thumbDecoration: BoxDecoration(
//           color: Colors.transparent,
//         ),
//         onValueChanged: (int value) {
//           if (mounted) {
//             setState(() {
//               widget.currentIndex = value;
//             });
//           }
//           widget.onTabSelected(value);
//           if (widget.updateProfileData != null) {
//             widget.updateProfileData!(value);
//           }
//         },
//       ),
//     );
//   }

//   Widget _buildTabItem({required String title, String? iconPath, required bool isSelected}) {
//     return Container(
//       height: 40,
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//       decoration: BoxDecoration(
//        color: isSelected ? AppColors.secondary_color : Colors.transparent,
//         borderRadius: BorderRadius.circular(10),
//              border: Border.all(
//         color: AppColors.secondary_color,
//         width: 1.5,
//       ),
//       ),
//       child: Row(
//         children: [
//                iconPath != null
//             ? SvgPicture.asset(
//                 iconPath,
//                 height: 24,
//                 color: isSelected ? Colors.white : AppColors.secondary_color,
//               )
//             : Icon(Icons.home, size: 24, color: isSelected ? Colors.white : AppColors.secondary_color),
//           const SizedBox(width: 6),
//           Text(
//             title,
//             style: TextStyle(
//               color: isSelected ? Colors.white : AppColors.secondary_color,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:custom_sliding_segmented_control/custom_sliding_segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:who_we/constants/colorconstants.dart';

class TabBarUtils extends StatefulWidget {
  final Function(int) onTabSelected;
  final String title_01;
  final String title_02;
  final String? icon_01;
  final String? icon_02;
  final String? title_03;
  final bool? isFilter;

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
    this.isFilter = false,
  });

  @override
  State<TabBarUtils> createState() => _TabBarUtilsState();
}

class _TabBarUtilsState extends State<TabBarUtils> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: CustomSlidingSegmentedControl<int>(
        initialValue: widget.currentIndex,
        padding: 4,
        innerPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 2),
        fromMax: false,
        children: {
          1: _buildTabItem(
            index: 1,
            title: widget.title_01,
            iconPath: 'assets/Home_Icon_before_selection.svg',
            isSelected: widget.currentIndex == 1,
          ),
          2: _buildTabItem(
            index: 2,
            title: widget.title_02,
            iconPath: 'assets/Commercial_Icon_before_selection.svg',
            isSelected: widget.currentIndex == 2,
          ),
          if (widget.title_03 != null)
            3: _buildTabItem(
              index: 3,
              title: widget.title_03!,
              iconPath: 'assets/PG_Icon_before_selection.svg',
              isSelected: widget.currentIndex == 3,
            ),
        },
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        thumbDecoration: BoxDecoration(
          color: Colors.transparent,
        ),
        onValueChanged: (int value) {
          if (!widget.isFilter! || value == widget.currentIndex) {
            if (mounted) {
              setState(() {
                widget.currentIndex = value;
              });
            }
            widget.onTabSelected(value);
            if (widget.updateProfileData != null) {
              widget.updateProfileData!(value);
            }
          }
        },
      ),
    );
  }

  Widget _buildTabItem({
    required int index,
    required String title,
    String? iconPath,
    required bool isSelected,
  }) {
    final bool isDisabled = widget.isFilter! && index != widget.currentIndex;

    return GestureDetector(
      onTap: isDisabled ? () {} : null,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary_color : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isDisabled ? Colors.grey : AppColors.secondary_color,
            width: 1.5,
          ),
        ),
        child: Opacity(
          opacity: isDisabled ? 0.5 : 1.0,
          child: Row(
            children: [
              iconPath != null
                  ? SvgPicture.asset(
                      iconPath,
                      height: 24,
                      color: isSelected
                          ? Colors.white
                          : (isDisabled ? Colors.grey : AppColors.secondary_color),
                    )
                  : Icon(
                      Icons.home,
                      size: 24,
                      color: isSelected
                          ? Colors.white
                          : (isDisabled ? Colors.grey : AppColors.secondary_color),
                    ),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : (isDisabled ? Colors.grey : AppColors.secondary_color),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class TabBarUtils1 extends StatefulWidget {
  final Function(int) onTabSelected;
  final String title_01;
  final String title_02;
  final String? icon_01;
  final String? icon_02;
  final String? title_03;

  int currentIndex;
  final Function(int)? updateProfileData;

  TabBarUtils1({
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
  State<TabBarUtils1> createState() => _TabBarUtilsState1();
}


class _TabBarUtilsState1 extends State<TabBarUtils1> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: CustomSlidingSegmentedControl<int>(
        initialValue: widget.currentIndex,
        padding: 4,
        innerPadding: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        fromMax: false,
        children: {
          1: _buildTabItem(
            title: widget.title_01,
            iconPath: 'assets/hovee_rent_profile_info (1).svg',
            isSelected: widget.currentIndex == 1,
          ),
          2: _buildTabItem(
            title: widget.title_02,
            iconPath: 'assets/hovee_rent_address.svg',
            isSelected: widget.currentIndex == 2,
          ),
          if (widget.title_03 != null)
            3: _buildTabItem(
              title: widget.title_03!,
              iconPath: 'assets/PG_Icon_before_selection.svg', // or you can add icon_03 separately if needed
              isSelected: widget.currentIndex == 3,
            ),
        },
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        thumbDecoration: BoxDecoration(
          color: Colors.transparent,
        ),
        onValueChanged: (int value) {
          if (mounted) {
            setState(() {
              widget.currentIndex = value;
            });
          }
          widget.onTabSelected(value);
          if (widget.updateProfileData != null) {
            widget.updateProfileData!(value);
          }
        },
      ),
    );
  }

  Widget _buildTabItem({required String title, String? iconPath, required bool isSelected}) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
       color: isSelected ? AppColors.secondary_color : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
             border: Border.all(
        color: AppColors.secondary_color,
        width: 1.5,
      ),
      ),
      child: Row(
        children: [
               iconPath != null
            ? SvgPicture.asset(
                iconPath,
                height: 24,
                color: isSelected ? Colors.white : AppColors.secondary_color,
              )
            : Icon(Icons.home, size: 24, color: isSelected ? Colors.white : AppColors.secondary_color),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.secondary_color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
