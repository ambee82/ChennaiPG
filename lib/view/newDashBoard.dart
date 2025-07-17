import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/buttonUtils.dart';

import 'package:who_we/view/UserRatings/myRatingsOwner.dart';
import 'package:who_we/view/UserRatings/myRatingsTenant.dart';
import 'package:who_we/view/enrollment/owner_myEnrollment.dart';
import 'package:who_we/view/enrollment/tenant_myEnrollment.dart';
import 'package:who_we/view/homeScreen/NewGuestHomeScreen.dart';
import 'package:who_we/view/homeScreen/new_owner_home.dart';
import 'package:who_we/view/homeScreen/new_tenant_home.dart';

import 'package:who_we/view/owner_verification_list.dart';
import 'package:who_we/view/subscription/paymentList.dart';
import 'package:who_we/view/tenantVerificationList.dart';

class NewDashBoard extends StatefulWidget {
  final bool isRegistered;
  final bool isTenant;
  final bool isOwner;
  final int? bottomTab;
  final int? bottomSelectedIndex;
  const NewDashBoard(
      {super.key,
      required this.isRegistered,
      required this.isTenant,
      required this.isOwner,
      this.bottomTab,
      this.bottomSelectedIndex});

  @override
  State<NewDashBoard> createState() => _NewDashBoardState();
}

class _NewDashBoardState extends State<NewDashBoard> {
  late PageController _pageController;
  int _selectedIndex = 0;
  bool isRegistered = false;
  bool isTenant = false;
  bool isOwner = false;
  List<int> _navigationStack = [];

  @override
  void initState() {
    super.initState();
    print("getting into dash board");
    _pageController = PageController(initialPage: 0);
    setState(() {
      isRegistered = widget.isRegistered;
      isOwner = widget.isOwner;
      isTenant = widget.isTenant;
    });

    int initialIndex = 0; // Default to Home tab
    // if (isRegistered) {
    //   if (isOwner && !isTenant) {
    //     initialIndex = 0; // OwnerHome tab
    //   } else if (isTenant && !isOwner) {
    //     initialIndex = 0; // TenantHome tab
    //   } else {
    //     initialIndex = 0; // GuestHome tab
    //   }
    // }
    if (widget.bottomSelectedIndex != null && widget.bottomSelectedIndex == 2) {
      initialIndex = 2;
    } else if (widget.bottomSelectedIndex != null &&
        widget.bottomSelectedIndex == 3) {
      initialIndex = 3;
    } else {
      initialIndex = 0;
    }

    _selectedIndex = initialIndex;
    _navigationStack.clear();
    _navigationStack.add(_selectedIndex);
    print("stack===>${_navigationStack.length}");
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int _backButtonPressedCount = 0;

  List<BottomNavigationBarItem> _navBarsItems() {
    return [
      BottomNavigationBarItem(
        backgroundColor: Colors.white,
        icon: SvgPicture.asset(
          'assets/bottommenu/Home_Icon_after_Hover.svg',
          height: 20,
          width: 20,
        ),
        label: "Home",
        activeIcon: Column(
          children: [
            SvgPicture.asset(
              'assets/bottommenu/Home_Icon_after_Hover.svg',
              color: AppColors.secondary_color,
              height: 20,
              width: 20,
            ),
            // DotIndicator(),
          ],
        ),
      ),
   
      BottomNavigationBarItem(
        backgroundColor: Colors.white,
        //
        icon: SvgPicture.asset(
          'assets/bottommenu/Verification_Icon_before_Hover.svg',
          height: 20,
          width: 20,
        ),
        label: ('Verifications'), //Ratings
        activeIcon: Column(
          children: [
            SvgPicture.asset(
              'assets/bottommenu/Verification_Icon_after_Hover.svg',
              color: AppColors.secondary_color,
              height: 20,
              width: 20,
            ),
            // DotIndicator(),
          ],
        ),
      ),
      BottomNavigationBarItem(
        backgroundColor: Colors.white,
        icon: SvgPicture.asset(
          'assets/bottommenu/Enrollment_Icon_after_Hover copy.svg',
          height: 20,
          width: 20,
        ), //assets/bottommenu/bottomIcon3.png
        label: "Enrollments",
        activeIcon: Column(
          children: [
            SvgPicture.asset(
              "assets/bottommenu/Enrollment_Icon_after_Hover.svg",
              color: AppColors.secondary_color,
              height: 20,
              width: 20,
            ),
            // DotIndicator(),
          ],
        ),
      ),
         BottomNavigationBarItem(
        backgroundColor: Colors.white,
        //
        icon: SvgPicture.asset(
          'assets/bottommenu/Star_Icon_before_Hover.svg',
          height: 20,
          width: 20,
        ),
        label: ('Ratings'), //Ra

        activeIcon: Column(
          children: [
            SvgPicture.asset(
              'assets/bottommenu/Star_Icon_after_Hover.svg',
              color: AppColors.secondary_color,
              height: 20,
              width: 20,
            ),
            // DotIndicator(),
          ],
        ),
      ),
      BottomNavigationBarItem(
        backgroundColor: Colors.white,
        icon: SvgPicture.asset(
          'assets/bottommenu/Subscription_Icon_before_Hover.svg',
          height: 25,
          width: 25,
        ),
        label: "Plans",
        activeIcon: Column(
          children: [
            SvgPicture.asset(
              "assets/bottommenu/Subscription_icon_after_hover.svg",
              color: AppColors.secondary_color,
              height: 20,
              width: 20,
            ),
            // DotIndicator(),
          ],
        ),
      ),
    ];
  }

  void navigateFunc() {
    if (_navigationStack.length > 0) {
      // Navigate to the previous bottom tab
      setState(() {
        _navigationStack.removeLast();
        _selectedIndex = _navigationStack.last;

        // _selectedIndex -= 1;
      });
      _pageController.jumpToPage(_selectedIndex);
      // Prevent default back behavior
    }
  }

  List<Widget> _buildScreens() {
    return [
      if (widget.isRegistered && widget.isOwner && !widget.isTenant)
        NewOwnerHomeScreen()
      else if (widget.isRegistered && widget.isTenant && !widget.isOwner)
        NewTenantHomeScreen()
      else
        NewGuestHomeScreen(),
      
      if (widget.isRegistered && widget.isTenant && !widget.isOwner)
        VerificationTenantListScreen(
          isBottomMenu: true,
          homeFilterIndex: 4,
          tabIndex: 1,
          onDashBoardBack: () => navigateFunc(),
        )
      else if (widget.isRegistered && widget.isOwner && !widget.isTenant)
        OwnerVerficationList(
          homeFilterIndex: 4,
          tabIndex: 1,
          isBottomMenu: true,
          onDashBoardBack: () => navigateFunc(),
        )
      else
        VerificationTenantListScreen(
          isBottomMenu: true,
          homeFilterIndex: 4,
          tabIndex: 1,
          onDashBoardBack: () => navigateFunc(),
        ),
      if (widget.isRegistered && widget.isTenant && !widget.isOwner)
        MyEnrollments(
          currentindex: 1,
          homeFilterIndex: 4,
          isBottomMenu: true,
          onDashBoardBack: () => navigateFunc(),
        )
      else if (widget.isRegistered && widget.isOwner && !widget.isTenant)
        OwnerMyEnrollments(
          isBottomMenu: true,
          homeFilterIndex: 4,
          onDashBoardBack: () => navigateFunc(),
        )
      else
        MyEnrollments(
          currentindex: 1,
          homeFilterIndex: 4,
          isBottomMenu: true,
          onDashBoardBack: () => navigateFunc(),
        ),
        if (widget.isRegistered && widget.isTenant && !widget.isOwner)
        MyRatingsTenant(
          isBottomMenu: true,
          onDashBoardBack: () {
            navigateFunc();
          },
        )
      else if (widget.isRegistered && widget.isOwner && !widget.isTenant)
        OwnerMyRatings(
          isBottomMenu: true,
          onDashBoardBack: () => navigateFunc(),
        )
      else
        MyRatingsTenant(
          isBottomMenu: true,
          onDashBoardBack: () => navigateFunc(),
        ),
      PaymentList(
        isBottomMenu: true,
        onDashBoardBack: () => navigateFunc(),
      )
    ];
  }

  // void _onItemTapped(int index) {
  //   if (_isDebouncing) return;
  //   _isDebouncing = true;
  //   setState(() {
  //     _selectedIndex = index;
  //     if (_navigationStack.isEmpty || _navigationStack.last != index) {
  //       _navigationStack.add(index);
  //     }
  //     // _navigationStack.add(index);
  //   });
  //   _pageController.jumpToPage(index);
  //   Future.delayed(Duration(milliseconds: 300), () {
  //     _isDebouncing = false;
  //   });
  // }

  void _onItemTapped(int index) {
    setState(() {
      _navigationStack.add(index);
      _selectedIndex = index;
    });
    _pageController.jumpToPage(_selectedIndex);
    print("stack1===>${_navigationStack.length}");
  }

  Future<bool> _onWillPop() async {
    if (_navigationStack.length > 1) {
      print("stack === inner===>${_navigationStack.length}");
      // Navigate to the previous tab in the stack
      setState(() {
        _navigationStack.removeLast(); // Remove the current tab
        _selectedIndex = _navigationStack.last; // Go to the previous tab
      });
      _pageController.jumpToPage(_selectedIndex);
      return false; // Prevent the app from closing
    } else {
      // If no more tabs in the stack, show confirmation dialog
      print("stack === outer===>${_navigationStack.length}");
      return await _showExitConfirmationDialog();
    }
  }

  Future<bool> _showExitConfirmationDialog() async {
    return await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Exit App'),
              content: const Text('Are you sure you want to exit?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Exit'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        if (_navigationStack.length > 0) {
          // Navigate to the previous bottom tab
          setState(() {
            _navigationStack.removeLast();
            _selectedIndex = _navigationStack.last;

            // _selectedIndex -= 1;
          });
          _pageController.jumpToPage(_selectedIndex);
          return false; // Prevent default back behavior
        } else {
          // Handle exit confirmation logic
          if (_backButtonPressedCount == 1) {
            // Exit confirmation dialog
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return 
                AlertDialog(
                  surfaceTintColor: Colors.white,
                  backgroundColor: Colors.white,
                  title: Center(child: Text('Confirm Exit')),
                  content: Text('Are you sure you want to exit the app?'),
                  actions: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        CustomButtons1(
                            title: "Exit",
                            buttonTypeOutline: true,
                            borderPriColor: true,
                            onPress: () {
                              exit(0);
                            },
                            buttonfullwidth: false),
                             SizedBox(height: 10),
                    CustomButtons1(
                        title: "Stay",
                        buttonTypeOutline: false,
                        borderPriColor: false,
                        onPress: () {
                         Navigator.of(context).pop(false);
                        },
                        buttonfullwidth: false)
                      ],
                    ),
                   
                  ],
                );
              },
            );
            return false;
          } else {
            // Show snack bar for back button press hint
            _backButtonPressedCount++;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Press back again to exit'),
                duration: Duration(seconds: 1),
              ),
            );
            Future.delayed(const Duration(seconds: 2), () {
              _backButtonPressedCount = 0;
            });
            return false; // Prevent default back behavior
          }
        }
      },
      // onWillPop: () async {
      //   // return true;
      //   if (_backButtonPressedCount == 1) {
      //     showDialog(
      //       context: context,
      //       builder: (BuildContext context) {
      //         return AlertDialog(
      //           surfaceTintColor: Colors.white,
      //           backgroundColor: Colors.white,
      //           title: Center(child: Text('Exit confirmation')),
      //           content: Text('Are you sure you want to exit?'),
      //           actions: <Widget>[
      //             CustomButtons(
      //                 title: "No",
      //                 buttonTypeOutline: true,
      //                 borderPriColor: true,
      //                 onPress: () {
      //                   Navigator.of(context).pop(false);
      //                 },
      //                 buttonfullwidth: false),
      //             SizedBox(
      //               height: 10,
      //             ),
      //             CustomButtons(
      //                 title: "Yes",
      //                 buttonTypeOutline: false,
      //                 borderPriColor: false,
      //                 onPress: () {
      //                   exit(0);
      //                 },
      //                 buttonfullwidth: false)
      //           ],
      //         );
      //       },
      //     );
      //     return false;
      //   } else {
      //     _backButtonPressedCount++;
      //     ScaffoldMessenger.of(context).showSnackBar(
      //       const SnackBar(
      //         content: Text('Press back again to exit'),
      //         duration: Duration(seconds: 1),
      //       ),
      //     );
      //     Future.delayed(const Duration(seconds: 2), () {
      //       _backButtonPressedCount = 0;
      //     });
      //     return false;
      //   }
      // },
      child: Scaffold(
        body: PageView(
          controller: _pageController,
          children: _buildScreens(),
          onPageChanged: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: Colors.white,
          selectedLabelStyle: TextStyle(
            fontSize: 12, // Change the font size for the selected item
            // fontWeight:
            //     FontWeight.bold, // Change the font weight for the selected item
            color: AppColors
                .secondary_color, // Change the color for the selected item
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 12, // Change the font size for the unselected item
            color: Colors.grey, // Change the color for the unselected item
          ),
          // fixedColor: Colors.white,
          items: _navBarsItems(),
          currentIndex: _selectedIndex,
          selectedItemColor: AppColors.secondary_color,
          unselectedItemColor: Colors.grey,
          onTap: _onItemTapped,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
        ),
      ),
    );
  }
}

class DotIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: AppColors.secondary_color,
        shape: BoxShape.circle,
      ),
      margin: const EdgeInsets.only(top: 2),
    );
  }
}
