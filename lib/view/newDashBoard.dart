import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:who_we/config/app_config_state.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/buttonUtils.dart';

import 'package:who_we/view/UserRatings/myRatingsOwner.dart';
import 'package:who_we/view/UserRatings/myRatingsTenant.dart';
import 'package:who_we/view/UserRatings/pg_ratings_owner_list.dart';
import 'package:who_we/view/UserRatings/pg_ratings_tenant_list.dart';
import 'package:who_we/view/enrollment/owner_myEnrollment.dart';
import 'package:who_we/view/enrollment/tenant_myEnrollment.dart';
import 'package:who_we/view/homeScreen/NewGuestHomeScreen.dart';
import 'package:who_we/view/homeScreen/new_owner_home.dart';
import 'package:who_we/view/homeScreen/new_tenant_home.dart';

import 'package:who_we/view/owner_verification_list.dart';
import 'package:who_we/view/subscription/paymentList.dart';
import 'package:who_we/view/tenantVerificationList.dart';
import 'package:who_we/view/verification/owner_enquiries_list.dart';
import 'package:who_we/view/verification/tenant_enquiries_list.dart';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:who_we/config/app_config_state.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/buttonUtils.dart';

import 'package:who_we/view/UserRatings/myRatingsOwner.dart';
import 'package:who_we/view/UserRatings/myRatingsTenant.dart';
import 'package:who_we/view/UserRatings/pg_ratings_owner_list.dart';
import 'package:who_we/view/UserRatings/pg_ratings_tenant_list.dart';
import 'package:who_we/view/enrollment/owner_myEnrollment.dart';
import 'package:who_we/view/enrollment/tenant_myEnrollment.dart';
import 'package:who_we/view/homeScreen/NewGuestHomeScreen.dart';
import 'package:who_we/view/homeScreen/new_owner_home.dart';
import 'package:who_we/view/homeScreen/new_tenant_home.dart';

import 'package:who_we/view/owner_verification_list.dart';
import 'package:who_we/view/subscription/paymentList.dart';
import 'package:who_we/view/tenantVerificationList.dart';
import 'package:who_we/view/verification/owner_enquiries_list.dart';
import 'package:who_we/view/verification/tenant_enquiries_list.dart';

class NewDashBoard extends ConsumerStatefulWidget {
  final bool isRegistered;
  final bool isTenant;
  final bool isOwner;
  final int? bottomTab;
  final int? bottomSelectedIndex;
  final bool isLoading;

  const NewDashBoard(
      {super.key,
      required this.isRegistered,
      required this.isTenant,
      required this.isOwner,
      this.bottomTab,
      this.isLoading = true,
      this.bottomSelectedIndex});

  @override
  ConsumerState<NewDashBoard> createState() => _NewDashBoardState();
}

class _NewDashBoardState extends ConsumerState<NewDashBoard> {
  late PageController _pageController;
  int _selectedIndex = 0;
  bool isRegistered = false;
  bool isTenant = false;
  bool isOwner = false;
  List<int> _navigationStack = [];
  int _backButtonPressedCount = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    loadData();
    setState(() {
      isRegistered = widget.isRegistered;
      isOwner = widget.isOwner;
      isTenant = widget.isTenant;
    });

    int initialIndex = 0;
    if (widget.bottomSelectedIndex != null && widget.bottomSelectedIndex == 2) {
      initialIndex = 2;
    } else if (widget.bottomSelectedIndex != null &&
        widget.bottomSelectedIndex == 1) {
      initialIndex = 1;
    } else {
      initialIndex = 0;
    }

    _selectedIndex = initialIndex;
    _navigationStack.clear();
    _navigationStack.add(_selectedIndex);
  }

  Future<void> loadData() async {
    await Future.delayed(Duration.zero);
    ref.read(appConfigProvider.notifier).fetchAmenities();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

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
              color: AppColors.app_primary_color,
              height: 20,
              width: 20,
            ),
          ],
        ),
      ),
      BottomNavigationBarItem(
        backgroundColor: Colors.white,
        icon: SvgPicture.asset(
          'assets/bottommenu/Verification_Icon_before_Hover.svg',
          height: 20,
          width: 20,
        ),
        label: ('Enquiries'),
        activeIcon: Column(
          children: [
            SvgPicture.asset(
              'assets/bottommenu/Verification_Icon_after_Hover.svg',
              color: AppColors.app_primary_color,
              height: 20,
              width: 20,
            ),
          ],
        ),
      ),
      BottomNavigationBarItem(
        backgroundColor: Colors.white,
        icon: SvgPicture.asset(
          'assets/bottommenu/Star_Icon_before_Hover.svg',
          height: 20,
          width: 20,
        ),
        label: ('Ratings'),
        activeIcon: Column(
          children: [
            SvgPicture.asset(
              'assets/bottommenu/Star_Icon_after_Hover.svg',
              color: AppColors.app_primary_color,
              height: 20,
              width: 20,
            ),
          ],
        ),
      ),
    ];
  }

  void navigateFunc() {
    if (_navigationStack.length > 1) {
      setState(() {
        _navigationStack.removeLast();
        _selectedIndex = _navigationStack.last;
      });
      _pageController.jumpToPage(_selectedIndex);
    }
  }

  List<Widget> _buildScreens() {
    return [
      if (widget.isRegistered && widget.isOwner && !widget.isTenant)
        const NewOwnerHomeScreen()
      else if (widget.isRegistered && widget.isTenant && !widget.isOwner)
        NewTenantHomeScreen(
          isLoading: widget.isLoading,
        )
      else
        const NewGuestHomeScreen(),
      if (widget.isRegistered && widget.isTenant && !widget.isOwner)
        TenantEnquiriesList(
          isBottomMenu: true,
          isLoggedIn: true,
          onBack: () {
            if (_navigationStack.length > 1) {
              setState(() {
                _navigationStack.removeLast();
                _selectedIndex = _navigationStack.last;
              });
              _pageController.jumpToPage(_selectedIndex);
              return;
            }

            if (_selectedIndex != 0) {
              setState(() {
                _navigationStack.clear();
                _navigationStack.add(0);
                _selectedIndex = 0;
              });
              _pageController.jumpToPage(0);
              return;
            }
          },
        )
      else if (widget.isRegistered && widget.isOwner && !widget.isTenant)
        OwnerEnquiriesList(
          isBottomMenu: true,
          onBack: () {
            if (_navigationStack.length > 1) {
              setState(() {
                _navigationStack.removeLast();
                _selectedIndex = _navigationStack.last;
              });
              _pageController.jumpToPage(_selectedIndex);
              return;
            }

            if (_selectedIndex != 0) {
              setState(() {
                _navigationStack.clear();
                _navigationStack.add(0);
                _selectedIndex = 0;
              });
              _pageController.jumpToPage(0);
              return;
            }
          },
        )
      else
        const TenantEnquiriesList(
          isBottomMenu: true,
          isLoggedIn: false,
        ),
      if (widget.isRegistered && widget.isTenant && !widget.isOwner)
        PgRatingsTenantList(
          isBottomMenu: true,
          onBack: () {
            if (_navigationStack.length > 1) {
              setState(() {
                _navigationStack.removeLast();
                _selectedIndex = _navigationStack.last;
              });
              _pageController.jumpToPage(_selectedIndex);
              return;
            }

            if (_selectedIndex != 0) {
              setState(() {
                _navigationStack.clear();
                _navigationStack.add(0);
                _selectedIndex = 0;
              });
              _pageController.jumpToPage(0);
              return;
            }
          },
        )
      else if (widget.isRegistered && widget.isOwner && !widget.isTenant)
        PgRatingsOwnerList(
          isBottomMenu: true,
          onBack: () {
            if (_navigationStack.length > 1) {
              setState(() {
                _navigationStack.removeLast();
                _selectedIndex = _navigationStack.last;
              });
              _pageController.jumpToPage(_selectedIndex);
              return;
            }

            if (_selectedIndex != 0) {
              setState(() {
                _navigationStack.clear();
                _navigationStack.add(0);
                _selectedIndex = 0;
              });
              _pageController.jumpToPage(0);
              return;
            }
          },
        )
      else
        MyRatingsTenant(
          isBottomMenu: true,
          onDashBoardBack: () => navigateFunc(),
        ),
    ];
  }

  void _onItemTapped(int index) {
    _navigationStack.removeWhere((element) => element == index);

    setState(() {
      _navigationStack.add(index);
      _selectedIndex = index;
    });
    _pageController.jumpToPage(_selectedIndex);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        if (_navigationStack.length > 1) {
          setState(() {
            _navigationStack.removeLast();
            _selectedIndex = _navigationStack.last;
          });
          _pageController.jumpToPage(_selectedIndex);
          return;
        }

        if (_selectedIndex != 0) {
          setState(() {
            _navigationStack.clear();
            _navigationStack.add(0);
            _selectedIndex = 0;
          });
          _pageController.jumpToPage(0);
          return;
        }

        if (_backButtonPressedCount == 1) {
          exit(0);
        } else {
          _backButtonPressedCount++;
          showCustomToast(context, 'Press back again to exit');

          Future.delayed(const Duration(seconds: 2), () {
            _backButtonPressedCount = 0;
          });
        }
      },
      child: Scaffold(
        body: PageView(
          controller: _pageController,
          children: _buildScreens(),
          onPageChanged: (index) {
            _navigationStack.removeWhere((element) => element == index);
            setState(() {
              _navigationStack.add(index);
              _selectedIndex = index;
            });
          },
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: Colors.white,
          selectedLabelStyle: const TextStyle(
            fontSize: 12,
            color: AppColors.app_primary_color,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
          items: _navBarsItems(),
          currentIndex: _selectedIndex,
          selectedItemColor: AppColors.app_primary_color,
          unselectedItemColor: Colors.grey,
          onTap: _onItemTapped,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
        ),
      ),
    );
  }

  void showCustomToast(BuildContext context, String message) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 40,
        left: 0,
        right: 0,
        child: Align(
          alignment: Alignment.center,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset('assets/chennai_pg.png',
                          height: 20, width: 20)),
                  const SizedBox(width: 8),
                  Text(
                    message,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);
    Future.delayed(const Duration(seconds: 2), () {
      overlayEntry.remove();
    });
  }
}

/*
      onWillPop: () async {
        if (_selectedIndex != 0) {
          setState(() {
            _selectedIndex = 0;
          });
          _pageController.jumpToPage(0);
          return false;
        }

        if (_backButtonPressedCount == 1) {
          showDialog(
            context: context,
            barrierDismissible: true,
            builder: (BuildContext context) {
              return AlertDialog(
                surfaceTintColor: Colors.white,
                backgroundColor: Colors.white,
                title: const Center(child: Text('Confirm Exit')),
                content: const Text('Are you sure you want to exit the app?'),
                actions: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      CustomButtons1(
                        title: "Stay",
                        buttonTypeOutline: false,
                        borderPriColor: false,
                        onPress: () {
                          _backButtonPressedCount = 0;
                          Navigator.of(context).pop(false);
                        },
                        buttonfullwidth: false,
                      ),
                      CustomButtons1(
                        title: "Exit",
                        buttonTypeOutline: true,
                        borderPriColor: true,
                        onPress: () {
                          exit(0);
                        },
                        buttonfullwidth: false,
                      ),
                    ],
                  ),
                ],
              );
            },
          ).then((_) {
            _backButtonPressedCount = 0;
          });

          return false;
        } else {
          _backButtonPressedCount++;
          Fluttertoast.showToast(
              msg: "Press back again to exit",
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.BOTTOM,
              timeInSecForIosWeb: 1,
              backgroundColor: Colors.black,
              textColor: Colors.white,
              fontSize: 16.0);

          Future.delayed(const Duration(seconds: 2), () {
            _backButtonPressedCount = 0;
          });

          return false;
        }
      },
 */
