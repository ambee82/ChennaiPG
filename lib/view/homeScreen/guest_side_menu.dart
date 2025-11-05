import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/webviewUtils.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/wishList.dart' show MyWishlists;

class GuestSideMenu extends StatefulWidget {
  const GuestSideMenu({
    super.key,
  });

  @override
  State<GuestSideMenu> createState() => _GuestSideMenuState();
}

class _GuestSideMenuState extends State<GuestSideMenu>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _slideAnimation = Tween<Offset>(
            begin: const Offset(-1.0, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      {
        'name': "Profile",
        'icon': 'assets/sidemenu/My Profile.svg',
        'onTap': () => Get.to(const LoginSignup()),
        'visible': true,
      },
      {
        'name': "Notifications",
        'icon': 'assets/sidemenu/icons8-notification.svg',
        'onTap': () => Get.to(const LoginSignup()),
        'visible': true,
      },
      {
        'name': "Enquiries",
        'icon': 'assets/bottommenu/Verification_Icon_after_Hover.svg',
        'onTap': () => Get.to(const LoginSignup()),
        'visible': true,
      },
      {
        'name': "Ratings",
        'icon': 'assets/bottommenu/Star_Icon_before_Hover.svg',
        'onTap': () => Get.to(const LoginSignup()),
        'visible': true,
      },
      {
        'name': "Favourites",
        'icon': 'assets/sidemenu/wishlist.svg',
        'onTap': () => Get.to(const MyWishlists(isLoggedIn: false)),
        'visible': true,
      },
      {
        'name': "Divider",
        'visible': true,
      },
      {
        'name': "Our services",
        'icon': 'assets/sidemenu/User manual.svg',
        'onTap': () => Get.to(
              const WebViewLoader(
                loadUrl: "https://insakal.com/chennaiPG/api/public/api/service",
                isBottomMenu: false,
              ),
              transition: Transition.rightToLeft,
              duration: const Duration(milliseconds: 500),
            ),
        'visible': true,
      },
      {
        'name': "Privacy policy",
        'icon': 'assets/sidemenu/Privacy.svg',
        'onTap': () => Get.to(
              const WebViewLoader(
                loadUrl: "https://insakal.com/chennaiPG/api/public/api/policy",
                isBottomMenu: false,
              ),
              transition: Transition.rightToLeft,
              duration: const Duration(milliseconds: 500),
            ),
        'visible': true,
      },
    ];

    return SlideTransition(
      position: _slideAnimation,
      child: Drawer(
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              topRight: Radius.circular(16), bottomRight: Radius.circular(16)),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Divider(
                color: Colors.grey.shade300,
                thickness: 1,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: menuItems
                      .where((item) => item['visible'] == true)
                      .map((item) => item['name'] == 'Divider'
                          ? Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 15),
                              child: Divider(
                                color: Colors.grey.shade400,
                                thickness: 1,
                              ),
                            )
                          : ListTile(
                              leading: SvgPicture.asset(item['icon'],
                                  width: 22, height: 22),
                              title: Text(
                                item['name'],
                                style: GoogleFonts.nunito(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              onTap: item['onTap'],
                            ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: Colors.grey.shade200,
            backgroundImage:
                const AssetImage('assets/no_profile.jpg') as ImageProvider,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Welcome to Chennai PG!",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () {
                    Get.to(const LoginSignup());
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.app_primary_color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Login',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
