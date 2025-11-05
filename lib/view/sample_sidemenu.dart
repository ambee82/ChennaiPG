import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/logoutModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/utils/webviewUtils.dart';
import 'package:who_we/view/UserRatings/pg_ratings_owner_list.dart';
import 'package:who_we/view/UserRatings/pg_ratings_tenant_list.dart';
import 'package:who_we/view/accountsetup.dart';
import 'package:who_we/view/my_properties.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/new_pg_list_screen.dart';
import 'package:who_we/view/notification_screen.dart';
import 'package:who_we/view/owner_verification_list.dart';
import 'package:who_we/view/profile.dart';
import 'package:who_we/view/subscription/paymentList.dart';
import 'package:who_we/view/tenantVerificationList.dart';
import 'package:who_we/view/verification/owner_enquiries_list.dart';
import 'package:who_we/view/verification/tenant_enquiries_list.dart';
import 'package:who_we/view/wishList.dart' show MyWishlists;
import 'package:who_we/viewmodal/otp_view_modal.dart';

import 'bottom_modals/switchTenantorOwner.dart';

class SideMenu extends StatefulWidget {
  final VoidCallback openLoginModal;
  final bool isTenant;
  final bool isOwner;
  final String profileName;
  final String profileImage;
  final String currentLocation;
  final String? email;

  const SideMenu({
    super.key,
    required this.openLoginModal,
    required this.isOwner,
    required this.isTenant,
    required this.profileName,
    required this.profileImage,
    required this.currentLocation,
    this.email,
  });

  @override
  State<SideMenu> createState() => _SideMenuState();
}

class _SideMenuState extends State<SideMenu>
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

  _logoutPopup(BuildContext context) async {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.logout,
                  color: AppColors.app_primary_color,
                  size: 70,
                ),
                const SizedBox(
                  height: 20,
                ),
                Text('Are you sure you want to logout?',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500,
                        fontSize: 20,
                        color: Colors.black)),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        height: 52,
                        width: 120,
                        decoration: BoxDecoration(
                            border:
                                Border.all(color: AppColors.app_primary_color),
                            // color: AppColors.primary_color,
                            borderRadius: BorderRadius.circular(12.0)),
                        child: Center(
                          child: Text(
                            'No',
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w500,
                                fontSize: 20,
                                color: AppColors.app_primary_color),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    InkWell(
                      onTap: () {
                        _logout(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        height: 52,
                        width: 120,
                        decoration: BoxDecoration(
                            border:
                                Border.all(color: AppColors.secondary_color),
                            color: AppColors.app_primary_color,
                            borderRadius: BorderRadius.circular(12.0)),
                        child: Center(
                          child: Text(
                            'Yes',
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w500,
                                fontSize: 20,
                                color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        });
  }

  _logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    try {
      await WebService.logout().then((value) async {
        LogoutResponse result = value;
        if (result.statusCode == 200) {
          prefs.setBool("isLoggedIn", false);
          prefs.remove("user_token");
          prefs.remove("user_role");
          prefs.remove("user_details");
          await GoogleSignIn().signOut();

          Navigator.pop(context);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const NewDashBoard(
                isRegistered: false,
                isTenant: false,
                isOwner: false,
              ),
            ),
          );
        } else {
          prefs.setBool("isLoggedIn", false);
          prefs.remove("user_token");
          prefs.remove("user_role");
          prefs.remove("user_details");
          await GoogleSignIn().signOut();

          Navigator.pop(context);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const NewDashBoard(
                isRegistered: false,
                isTenant: false,
                isOwner: false,
              ),
            ),
          );
        }
      });
    } catch (e) {
      prefs.setBool("isLoggedIn", false);
      prefs.remove("user_token");
      prefs.remove("user_role");
      prefs.remove("user_details");
      await GoogleSignIn().signOut();

      Navigator.pop(context);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const NewDashBoard(
            isRegistered: false,
            isTenant: false,
            isOwner: false,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      {
        'name': "Profile",
        'icon': 'assets/sidemenu/My Profile.svg',
        'onTap': () =>
            Get.to(Profile(role: widget.isTenant ? "Tenant" : "Owner")),
        'visible': widget.isOwner || widget.isTenant,
      },
      {
        'name': "Notifications",
        'icon': 'assets/sidemenu/icons8-notification.svg',
        'onTap': () => Get.to(NotificationScreeng(
              isTenant: widget.isTenant,
            )),
        'visible': widget.isOwner || widget.isTenant,
      },
      {
        'name': "My properties",
        'icon': 'assets/sidemenu/my property.svg',
        'onTap': () => Get.to(MyProperties(
              tabs: 0,
              email: widget.email != null ? widget.email! : "",
              isBottomMenu: false,
            )),
        'visible': widget.isOwner,
      },
      {
        'name': "Enquiries",
        'icon': 'assets/bottommenu/Verification_Icon_after_Hover.svg',
        'onTap': () => Get.to(widget.isOwner
            ? const OwnerEnquiriesList(isBottomMenu: false)
            : const TenantEnquiriesList(isBottomMenu: false)),
        'visible': widget.isOwner || widget.isTenant,
      },
      {
        'name': "Ratings",
        'icon': 'assets/bottommenu/Star_Icon_before_Hover.svg',
        'onTap': () => Get.to(widget.isOwner
            ? const PgRatingsOwnerList(isBottomMenu: false)
            : const PgRatingsTenantList(isBottomMenu: false)),
        'visible': widget.isOwner || widget.isTenant,
      },
      {
        'name': "Favourites",
        'icon': 'assets/sidemenu/wishlist.svg',
        'onTap': () => Get.to(const MyWishlists(isLoggedIn: true)),
        'visible': widget.isTenant,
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
              // Logout button at bottom
              if (widget.isOwner || widget.isTenant)
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text("Logout",
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () => _logoutPopup(context),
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
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: widget.profileImage.isNotEmpty &&
                        widget.profileImage != 'null'
                    ? widget.profileImage
                    : '',
                fit: BoxFit.cover,
                width: 76,
                height: 76,
                placeholder: (context, url) => Container(
                  color: Colors.grey.shade200,
                  width: 76,
                  height: 76,
                ),
                errorWidget: (context, url, error) => Image.asset(
                  'assets/no_profile.jpg',
                  fit: BoxFit.cover,
                  width: 76,
                  height: 76,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isOwner || widget.isTenant
                      ? "Hi👋 ${widget.profileName}"
                      : "Welcome to Chennai PG!",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      widget.isTenant ? 'Tenant' : 'Owner',
                      style: const TextStyle(
                          color: AppColors.app_primary_color, fontSize: 14),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    GestureDetector(
                      onTap: () {
                        showDialog(
                            context: context,
                            barrierDismissible: true,
                            builder: (BuildContext context) {
                              return SwitchTo(
                                isRegister: false,
                                isOpenApp: false,
                              );
                            });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                            color: AppColors.app_primary_color,
                            borderRadius: BorderRadius.circular(10)),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.autorenew_outlined,
                              color: Colors.white,
                              size: 18,
                            ),
                            SizedBox(
                              width: 5,
                            ),
                            Text(
                              'Switch',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
