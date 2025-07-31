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
import 'package:who_we/view/UserRatings/myRatingsOwner.dart';
import 'package:who_we/view/UserRatings/myRatingsTenant.dart';
import 'package:who_we/view/accountsetup.dart';
import 'package:who_we/view/bottom_modals/switchTenantorOwner.dart';
import 'package:who_we/view/chat_screen/user_chat_list_screen.dart'
    show ChatListScreen;
import 'package:who_we/view/enrollment/owner_myEnrollment.dart';
import 'package:who_we/view/enrollment/tenant_myEnrollment.dart';
import 'package:who_we/view/my_properties.dart';
import 'package:who_we/view/newAddProp/addPropHome.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/notification_screen.dart';
import 'package:who_we/view/owner_verification_list.dart';

import 'package:who_we/view/profile.dart';
import 'package:who_we/view/property_listing.dart';
import 'package:who_we/view/subscription/mypaymentsList.dart';
import 'package:who_we/view/subscription/paymentList.dart';
import 'package:who_we/view/tenantVerificationList.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';

class SideMenu extends StatefulWidget {
  final VoidCallback openLoginModal;

  bool isTenant;
  bool isOwner;
  final String profileName;
  final String profileImage;
  final String currentLocation;
 final String? email;
  SideMenu(
      {super.key,
      required this.openLoginModal,
      required this.isOwner,
      required this.isTenant,
      required this.profileName,
      required this.profileImage,
      required this.currentLocation, this.email});

  @override
  State<SideMenu> createState() => _SideMenuState();
}

class _SideMenuState extends State<SideMenu> {
  String _aboutUsURL = "";
  String _termsURL = "";
  String _privacyURL = "";
  String profileImage = "";
  String profileName = "";
  String howitworks = "";
  String helpsupport = "";
  String wowId = "";
  bool notification = true;
  String userId = "";
  String _feedbackURL = "https://docs.google.com/forms/d/e/1FAIpQLSeGj2wxUP1sKQgj0f4seOwZofge5ruJjoleTuSqpM7zIXxoKA/viewform";
  @override
  void initState() {
    super.initState();
    print("profileImge=====>${widget.profileImage}");
    _fetchAppconfig();
  }

  void _fetchAppconfig() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      _aboutUsURL = prefs.getString("AboutUs")! ?? "";
      _termsURL =
          prefs.getString("TermsAndConditions")! ?? ""; //TermsAndConditions
      _privacyURL = prefs.getString("PrivacyPolicy")! ?? "";
      howitworks = prefs.getString("how-it-works")! ?? "";
      helpsupport = prefs.getString("help-and-support")! ?? "";
      userId = prefs.getString("userId")! ?? "";
    });
    print('_a boiuts======>$_aboutUsURL');
  }

  String _getGreeting() {
    if (!widget.isOwner && !widget.isTenant) {
      return "Welcome to Hovee rent!";
    } else {
      return "Hi ${widget.profileName} !";
    }
  }

  void _switchTenantOrOwner(BuildContext context) {
    showDialog(
        // useRootNavigator: true,
        context: context,
        barrierColor: Colors.black.withOpacity(0.9),
        barrierDismissible: false,
        builder: (BuildContext context) {
          return SwitchTo(
            isRegister: false,
          );
        });
  }

  _logoutPopup(BuildContext context) async {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            content: Container(
              height: 250,
              // width: 324,
              child: Column(
                children: [
                  SvgPicture.asset(
                    'assets/decorationImage/Logout_app.svg',
                    height: 120,
                    width: 200,
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Text('Are you sure you want to log out?',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w500,
                          fontSize: 20,
                          color: Colors.black)),
                  SizedBox(
                    height: 10,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          height: 52,
                          width: 120,
                          decoration: BoxDecoration(
                              border:
                                  Border.all(color: AppColors.secondary_color),
                              // color: AppColors.primary_color,
                              borderRadius: BorderRadius.circular(12.0)),
                          child: Center(
                            child: Text(
                              'No',
                              style: GoogleFonts.nunito(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 20,
                                  color: AppColors.secondary_color),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      InkWell(
                        onTap: () {
                          _logout(context);
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          height: 52,
                          width: 120,
                          decoration: BoxDecoration(
                              border:
                                  Border.all(color: AppColors.secondary_color),
                              color: AppColors.secondary_color,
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
            ),
          );
        });
  }

  Widget _buildCheckmarkRow(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: AppColors.primary_color,
          radius: 5,
        ),
        SizedBox(width: 5),
        Container(
          //color: Colors.amber,
          width: MediaQuery.of(context).size.width * 0.34,
          child: Text(
            text,
            softWrap: true,
            overflow: TextOverflow.clip,
            maxLines: 4,
            style: GoogleFonts.nunito(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  _logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await WebService.logout().then((value) async {
      LogoutResponse result = value;
      if (result.statusCode == 200) {
        prefs.setBool("isLoggedIn", false);
        prefs.remove("user_token");
        prefs.remove("user_role");
        // try {
        await GoogleSignIn().signOut();
        // } catch (e) {
        //   print("1234567890====${e}");
        // }

        Navigator.pop(context);
        //  Navigator.of(context, rootNavigator: true).pushReplacement(MaterialPageRoute(builder: (context) => new         NewDashBoard(
        //                                                 isTenant: false,
        //                                                 isRegistered: true,
        //                                                 isOwner: false,
        //                                               )));

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => NewDashBoard(
              isRegistered: false,
              isTenant: false,
              isOwner: false,
            ),
          ),
        );
      } else {
        Navigator.pop(context);
        SnackBarUtils.showErrorSnackBar(context, "${result.message}");
        // ToastUtil.show(result.message, 0);
      }
    });
  }

  int _adjustedIndex(int index) {
    if (index > 13) return index - 3;
    if (index > 8) return index - 2;
    if (index > 3) return index - 1;
    return index;
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> guest = [
      {
        'name': "About us",
        'icon': 'assets/sidemenu/About us icon.svg',
        'onTap': () {
          Get.to(
            WebViewLoader(
              loadUrl: "$_aboutUsURL",
              isBottomMenu: false,
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: Duration(milliseconds: 500),
          );
        }
      },
      // {
      //   'name': "Our offers",
      //   'icon': 'assets/sidemenu/operations-icon.svg',
      //   'onTap': () {
      //     Get.to(
      //       WebViewLoader(
      //         loadUrl: "https://web.hoveerent.com/service",
      //         isBottomMenu: false,
      //       ),
      //       transition: Transition
      //           .rightToLeft, // Choose from various transition options
      //       duration: Duration(milliseconds: 500),
      //     );
      //     // Navigator.push(
      //     //   context,
      //     //   MaterialPageRoute(
      //     //     builder: (context) => WebViewLoader(
      //     //       loadUrl: "https://web.hoveerent.com/service",
      //     //       isBottomMenu: false,
      //     //     ),
      //     //   ),
      //     // );
      //     // Navigator.push(
      //     //   context,
      //     //   MaterialPageRoute(
      //     //       builder: (context) => ServicesHome(
      //     //             isBottomMenu: false,
      //     //           )),
      //     // );
      //   }
      // },
      {
        'name': "How hovee Rent works?",
        'icon': 'assets/sidemenu/How it works icon.svg',
        'onTap': () {
          Get.to(
            WebViewLoader(
              loadUrl: howitworks,
              isBottomMenu: false,
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: Duration(milliseconds: 500),
          );
        }
      },
      {
        'name': "RentCard",
        'icon': 'assets/sidemenu/User manual.svg',
        'onTap': () {
          Get.to(
            WebViewLoader(
              loadUrl: howitworks,
              isBottomMenu: false,
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: Duration(milliseconds: 500),
          );
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(
          //     builder: (context) => WebViewLoader(
          //       loadUrl: "https://web.hoveerent.com/how-works",
          //       isBottomMenu: false,
          //     ),
          //   ),
          // );
        }
      },
      {
        'name': "hovee Rent Plans",
        'icon': 'assets/sidemenu/Subscription_Icon_before_Hover.svg',
        'onTap': () {
          // Get.to(
          //   WebViewLoader(
          //     loadUrl: "$_privacyURL",
          //     isBottomMenu: false,
          //   ),
          //   transition: Transition
          //       .rightToLeft, // Choose from various transition options
          //   duration: Duration(milliseconds: 500),
          // );

          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => PaymentList(
                        isBottomMenu: false,
                      )));
        }
      },
      {
        'name': "Need Assistance?",
        'icon': 'assets/sidemenu/Help and support icon.svg',
        'onTap': () {
          Get.to(
            WebViewLoader(
              loadUrl: helpsupport,
              isBottomMenu: false,
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: Duration(milliseconds: 500),
          );
        }
      },
         {
        'name': "App Experience Feedback",
        'icon': 'assets/bottommenu/Enrollment_Icon_after_Hover.svg',
        'onTap': () {
          Get.to(
            WebViewLoader(
              loadUrl: "$_feedbackURL",
              isBottomMenu: false,
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: Duration(milliseconds: 500),
          );
        }
      },
    ];

    final List<Map<String, dynamic>> tenant = [
      {
        'name': "Profile",
        'icon': 'assets/sidemenu/My Profile.svg',
        'onTap': () => Get.to(
              Profile(role: 'Tenant'),
              transition: Transition
                  .rightToLeft, // Choose from various transition options
              duration: Duration(milliseconds: 500),
            )
        // Navigator.push(
        //       context,
        //       MaterialPageRoute(
        //         builder: (context) => Profile(role: 'Tenant'),
        //       ),
        //     ),
      },
      {
        'name': "Notifications",
        'icon': 'assets/sidemenu/icons8-notification.svg',
        'onTap': () => Get.to(
              NotificationScreeng(),
              transition: Transition
                  .rightToLeft, // Choose from various transition options
              duration: Duration(milliseconds: 500),
            )
      },
      {'name': "Divider"},
      {
        'name': "Enrollments",
        'icon': 'assets/bottommenu/Enrollment_Icon_after_Hover copy.svg',
        'onTap': () => Get.to(
              MyEnrollments(
                currentindex: 1,
                homeFilterIndex: 4,
                isBottomMenu: false,
              ),
              transition: Transition
                  .rightToLeft, // Choose from various transition options
              duration: Duration(milliseconds: 500),
            )
      },
      {
        'name': "Verifications",
        'icon': 'assets/bottommenu/Verification_Icon_before_Hover.svg',
        'onTap': () => Get.to(
              VerificationTenantListScreen(
                isBottomMenu: false,
                homeFilterIndex: 4,
                tabIndex: 1,
              ),
              transition: Transition
                  .rightToLeft, // Choose from various transition options
              duration: Duration(milliseconds: 500),
            )

        // Navigator.push(
        //       context,
        //       MaterialPageRoute(
        //         builder: (context) => VerificationTenantListScreen(
        //           isBottomMenu: false,
        //           homeFilterIndex: 4,
        //           tabIndex: 1,
        //         ),
        //       ),
        //     ),
      },
      {
        'name': "Ratings",
        'icon': 'assets/bottommenu/Star_Icon_before_Hover.svg',
        'onTap': () => Get.to(
              MyRatingsTenant(
                isBottomMenu: false,
              ),
              transition: Transition
                  .rightToLeft, // Choose from various transition options
              duration: Duration(milliseconds: 500),
            )

        // Navigator.push(
        //       context,
        //       MaterialPageRoute(
        //         builder: (context) => MyRatingsTenant(
        //           isBottomMenu: false,
        //         ),
        //       ),
        //     ),
      },
      // {
      //   'name': "Favourites",
      //   'icon': 'assets/sidemenu/wishlist.svg',
      //   'onTap': () => Navigator.push(
      //         context,
      //         MaterialPageRoute(builder: (context) => MyWishlists()),
      //       ),
      // },

      {
        'name': "My payments",
        'icon': 'assets/sidemenu/mobile-payment.svg',
        'onTap': () {
          Get.to(
            MyPayments(isBottomMenu: false),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: Duration(milliseconds: 500),
          );
        }
      },
      {
        'name': "My Chat",
        'icon': 'assets/sidemenu/my_chat.svg',
        'onTap': () {
          Get.to(
            ChatListScreen(
              myWowId: userId,
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: Duration(milliseconds: 500),
          );
        }
      },
      {'name': "Divider"},
      {
        'name': "How hovee Rent works?",
        'icon': 'assets/sidemenu/User manual.svg',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WebViewLoader(
                loadUrl: howitworks,
                isBottomMenu: false,
              ),
            ),
          );
        }
      },
      {
        'name': "About us",
        'icon': 'assets/sidemenu/About_us.svg',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WebViewLoader(
                loadUrl: "$_aboutUsURL",
                isBottomMenu: false,
              ),
            ),
          );
        }
      },
      // {
      //   'name': "Our offers",
      //   'icon': 'assets/sidemenu/operations-icon.svg',
      //   'onTap': () {
      //     Navigator.push(
      //       context,
      //       MaterialPageRoute(
      //         builder: (context) => WebViewLoader(
      //           loadUrl: "https://web.hoveerent.com/service",
      //           isBottomMenu: false,
      //         ),
      //       ),
      //     );
      //     // Navigator.push(
      //     //   context,
      //     //   MaterialPageRoute(
      //     //       builder: (context) => ServicesHome(
      //     //             isBottomMenu: false,
      //     //           )),
      //     // );
      //   }
      // },
      {
        'name': "Need Assistance?",
        'icon': 'assets/sidemenu/Help and support.svg',
        'onTap': () {
          //http://hovee.in/beta/public/help-and-support
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WebViewLoader(
                loadUrl: helpsupport,
                isBottomMenu: false,
              ),
            ),
          );
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(builder: (context) => HelpSupport()),
          // );
        }
      },
      {
        'name': "Privacy policy",
        'icon': 'assets/sidemenu/Privacy.svg',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WebViewLoader(
                loadUrl: "$_privacyURL",
                isBottomMenu: false,
              ),
            ),
          );
        }
      },
      {
        'name': "App Experience Feedback",
        'icon': 'assets/bottommenu/Enrollment_Icon_after_Hover.svg',
        'onTap': () {
          Get.to(
            WebViewLoader(
              loadUrl: "$_feedbackURL",
              isBottomMenu: false,
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: Duration(milliseconds: 500),
          );
        }
      },
    ];

    final List<Map<String, dynamic>> owner = [
      {
        'name': "Profile",
        'icon': 'assets/sidemenu/My Profile.svg',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => Profile(role: 'Owner'),
              ),
            ),
      },
      {
        'name': "Notifications",
        'icon': 'assets/sidemenu/icons8-notification.svg',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => NotificationScreeng()),
            ),
      },
      {
        'name': "Post property",
        'icon': 'assets/sidemenu/add-property.svg',
        'onTap': () {
          // Navigator.push(
          //     context,
          //     MaterialPageRoute(
          //         builder: (context) => AddPropHome(
          //               draftStep: 1,
          //             )));
          
                                 widget.email!=null?

                Get.to(
                  AddPropHome(
                    draftStep: 1,
                  ),
                  transition: Transition
                      .rightToLeft, // Choose from various transition options
                  duration: Duration(milliseconds: 500),
                )
                :  showAccountConfirmationDialog(
              context: context,
              title: 'Profile Setup Incomplete',
              content:
                  'Please complete your profile to continue',
              onAccountSetup: () async {
                 Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => AccountSetUp(
                                    otpViewModal: Provider.of<OtpViewModal>(
                                        context,
                                        listen: false),
                                    type: 0,
                                    isGoogleLogin:  false,
                                    userData: {},

                                  )));
              });
        }
      },
      {'name': "Divider"},
      {
        'name': "My properties",
        'icon': 'assets/sidemenu/my property.svg',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MyProperties(tabs: 0, email: widget.email!=null? widget.email! : "",),
              ),
            ),
      },
      {
        'name': "Verifications",
        'icon': 'assets/bottommenu/Verification_Icon_before_Hover.svg',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OwnerVerficationList(
                  homeFilterIndex: 4,
                  tabIndex: 1,
                  isBottomMenu: false,
                ),
              ),
            ),
      },
      {
        'name': "Enrollments",
        'icon': 'assets/bottommenu/Enrollment_Icon_after_Hover copy.svg',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OwnerMyEnrollments(
                  isBottomMenu: false,
                  homeFilterIndex: 4,
                ),
              ),
            ),
      },
      {
        'name': "Ratings",
        'icon': 'assets/bottommenu/Star_Icon_before_Hover.svg',
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OwnerMyRatings(isBottomMenu: false),
              ),
            ),
      },
      {
        'name': "My payments",
        'icon': 'assets/sidemenu/mobile-payment.svg',
        'onTap': () {
          Get.to(
            MyPayments(isBottomMenu: false,),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: Duration(milliseconds: 500),
          );
        }
      },
      {
        'name': "My Chat",
        'icon': 'assets/sidemenu/my_chat.svg',
        'onTap': () {
          Get.to(
            ChatListScreen(
              myWowId: userId,
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: Duration(milliseconds: 500),
          );
        }
      },
      {'name': "Divider"},
      {
        'name': "How hovee Rent works?",
        'icon': 'assets/sidemenu/User manual.svg',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WebViewLoader(
                loadUrl: howitworks,
                isBottomMenu: false,
              ),
            ),
          );

          //http://hovee.in/beta/public/how-works
        }
      },
      {
        'name': "About us",
        'icon': 'assets/sidemenu/About_us.svg',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WebViewLoader(
                loadUrl: "$_aboutUsURL",
                isBottomMenu: false,
              ),
            ),
          );
        }
      },
      // {
      //   'name': "Our offers",
      //   'icon': 'assets/sidemenu/operations-icon.svg',
      //   'onTap': () {
      //     //http://hovee.in/beta/public/service
      //     // Navigator.push(
      //     //   context,
      //     //   MaterialPageRoute(
      //     //       builder: (context) => ServicesHome(
      //     //             isBottomMenu: false,
      //     //           )),
      //     // );
      //     Navigator.push(
      //       context,
      //       MaterialPageRoute(
      //         builder: (context) => WebViewLoader(
      //           loadUrl: "https://web.hoveerent.com/service",
      //           isBottomMenu: false,
      //         ),
      //       ),
      //     );
      //   }
      // },
      {
        'name': "Need Assistance?",
        'icon': 'assets/sidemenu/Help and support.svg',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WebViewLoader(
                loadUrl: helpsupport,
                isBottomMenu: false,
              ),
            ),
          );

          // Navigator.push(
          //   context,
          //   MaterialPageRoute(builder: (context) => HelpSupport()),
          // );
        }
      },
      {
        'name': "Privacy policy",
        'icon': 'assets/sidemenu/Privacy.svg',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WebViewLoader(
                loadUrl: "$_privacyURL",
                isBottomMenu: false,
              ),
            ),
          );
        }
      },
      {
        'name': "App Experience Feedback",
        'icon': 'assets/bottommenu/Enrollment_Icon_after_Hover.svg',
        'onTap': () {
          Get.to(
            WebViewLoader(
              loadUrl: "$_feedbackURL",
              isBottomMenu: false,
            ),
            transition: Transition
                .rightToLeft, // Choose from various transition options
            duration: Duration(milliseconds: 500),
          );
        }
      },
    ];

    final List<Map<String, dynamic>> menuList = widget.isOwner
        ? owner
        : widget.isTenant
            ? tenant
            : guest;

    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.9,
      child: Scaffold(
          backgroundColor: Colors.white,
          body: SingleChildScrollView(
            child: Container(
              decoration: const BoxDecoration(
                 gradient: const LinearGradient(
                        colors: [ Color(0xFFFFFFFF),Color(0xFFDDE9FF),],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
              ),
              child: Column(
                children: [
                  SizedBox(height: 20),
                  Card(
                    color: Colors.white,
                    surfaceTintColor: Colors.white,
                    elevation: 10.0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(1),
                    ),
                    shadowColor: Colors.transparent,
                    child: Container(
                      height: !widget.isOwner && !widget.isTenant
                          ? MediaQuery.of(context).size.height * 0.21
                          : MediaQuery.of(context).size.height * 0.16,
                      width: MediaQuery.of(context).size.width * 0.9,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(1),
                        // gradient: const LinearGradient(
                        //   colors: [Color(0xFFDDE9FF), Color(0xFFFFFFFF)],
                        //   begin: Alignment.topCenter,
                        //   end: Alignment.bottomCenter,
                        // ),
                        border: const Border(
                          bottom: BorderSide(
                            color: Colors.orange,
                            width: 2,
                          ),
                        ),
                        image: DecorationImage(
                          alignment: Alignment.bottomRight,
                          colorFilter: ColorFilter.mode(
                            Colors.white.withOpacity(
                                0.7), // Adjust opacity to make it lighter
                            BlendMode.srcATop,
                          ),
                          image: AssetImage(
                            "assets/sideMenu_bg.png",
                          ),
                          // fit: BoxFit.contain,
                        ),
                      ),
                      padding: EdgeInsets.all(16),
                      child: Stack(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Circle Image
              
                              SizedBox(height: 20),
                               !widget.isOwner && !widget.isTenant?
                               CircleAvatar(
                                radius: 38,
                                backgroundColor: Colors.grey.shade200,
                                backgroundImage:  AssetImage('assets/guest_profile.png') as ImageProvider
                              )
                             : CircleAvatar(
                                radius: 38,
                                backgroundColor: Colors.grey.shade200,
                                backgroundImage: widget.profileImage != ""
                                    ? CachedNetworkImageProvider(
                                        widget.profileImage)
                                    : AssetImage('assets/guest_profile.png') as ImageProvider,
                               
                              ),
                              SizedBox(width: 16),
              
                              // Texts
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        !widget.isOwner && !widget.isTenant
                                            ? Text(
                                                "Welcome to hovee Rent!",
                                                style: GoogleFonts.nunito(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0XFF0C045A), // Title color
                                                ),
                                              )
                                            : Text(
                                                "Hi ${widget.profileName}!",
                                                style: GoogleFonts.nunito(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors
                                                      .indigo, // Title color
                                                ),
                                              ),
                                        InkWell(
                                          onTap: () {
                                            Navigator.of(context)
                                                .pop(); // or widget.closeModal();
                                          },
                                          child: Icon(
                                            Icons.close,
                                            size: 20,
                                            color: Color(0XFF070059),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      !widget.isOwner && !widget.isTenant
                                      ?'Your perfect home, PG, or commercial space is just a tap away.'
                                      :"Welcome! Find and manage your perfect rental space anytime.",
                                      style: GoogleFonts.nunito(
                                        fontSize: 12,
                                        color:
                                            Colors.black87, // Description color
                                      ),
                                    ),
                                    SizedBox(height: 12),
                                    if (!widget.isOwner && !widget.isTenant)
                                      InkWell(
                                        onTap: () {
                                          widget.openLoginModal();
                                        },
                                        child: Container(
                                          height: 36,
                                          width: 80,
                                          decoration: BoxDecoration(
                                            color: Color(0XFF0C045A)
                                                .withOpacity(0.85),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Center(
                                            child: Text(
                                              "Login",
                                              style: GoogleFonts.nunito(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          // Close button
                          // Positioned(
                          //   top: 12,
                          //   right: 0,
                          //   child: InkWell(
                          //     onTap: () {
                          //       Navigator.of(context).pop(); // or widget.closeModal();
                          //     },
                          //     child: Icon(Icons.close, size: 20,color: Color(0XFF070059),),
                          //   ),
                          // ),
              
                          // Positioned(
                          //   bottom: 0,
                          //   right: 0,
                          //   child: InkWell(
                          //     onTap: () {
                          //       Navigator.of(context).pop(); // or widget.closeModal();
                          //     },
                          //     child: Image.asset(
                          //       'assets/sideMenu_bg.png',
                          //       color: Colors.white.withOpacity(0.4),
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ),
                  // if (widget.isOwner || widget.isTenant)
                  //   Card(
                  //     color: Colors.white,
                  //     surfaceTintColor: Colors.white,
                  //     elevation: 10.0,
                  //     child: Container(
                  //       width: MediaQuery.of(context).size.width * 0.8,
                  //       child: Padding(
                  //         padding: const EdgeInsets.symmetric(vertical: 6.0),
                  //         child: Row(
                  //           mainAxisAlignment: MainAxisAlignment.spaceAround,
                  //           children: [
                  //             Text('Change Role',
                  //                 style: GoogleFonts.nunito(
                  //                     fontSize: 16,
                  //                     fontWeight: FontWeight.w400,
                  //                     color: Colors.black)),
                  //             InkWell(
                  //               // hoverColor: Col,
                  //               onTap: () => _switchTenantOrOwner(context),
                  //               child: Container(
                  //                 padding: EdgeInsets.all(8.0),
                  //                 decoration: BoxDecoration(
                  //                     gradient: widget.isTenant
                  //                         ? LinearGradient(
                  //                             colors: [
                  //                               Color.fromRGBO(68, 96, 197, 1),
                  //                               Color.fromRGBO(161, 216, 255, 1),
                  //                             ], // Define the colors for the gradient
                  //                             begin: Alignment
                  //                                 .topLeft, // Starting point of the gradient
                  //                             end: Alignment
                  //                                 .bottomRight, // Ending point of the gradient
                  //                           )
                  //                         : LinearGradient(
                  //                             colors: [
                  //                               AppColors.primary_color,
                  //                               AppColors.primary_color
                  //                                   .withOpacity(0.5),
                  //                             ], // Define the colors for the gradient
                  //                             begin: Alignment
                  //                                 .topLeft, // Starting point of the gradient
                  //                             end: Alignment
                  //                                 .bottomRight, // Ending point of the gradient
                  //                           ),
                  //                     // border: Border.all(color: AppColors.primary_color),
                  //                     borderRadius: BorderRadius.circular(8.0),
                  //                     boxShadow: [
                  //                       BoxShadow(
                  //                           offset: Offset(2, 1),
                  //                           color: Colors.white,
                  //                           blurRadius: 10,
                  //                           spreadRadius: 1),
                  //                       BoxShadow(
                  //                           offset: Offset(-2, -1),
                  //                           color: Colors.grey.shade300,
                  //                           blurRadius: 10,
                  //                           spreadRadius: 1)
                  //                     ]),
                  //                 child: Row(
                  //                   crossAxisAlignment: CrossAxisAlignment.center,
                  //                   children: [
                  //                     Image.asset(
                  //                       "assets/icons/lender.png",
                  //                       height: 18,
                  //                       width: 18,
                  //                     ),
                  //                     SizedBox(
                  //                       width: 5,
                  //                     ),
                  //                     if (widget.isTenant)
                  //                       Text(
                  //                         'Tenant',
                  //                         style: GoogleFonts.nunito(
                  //                             fontSize: 16,
                  //                             fontWeight: FontWeight.w700,
                  //                             color: Colors.white),
                  //                       )
                  //                     else
                  //                       Text(
                  //                         'Owner',
                  //                         style: GoogleFonts.nunito(
                  //                             fontSize: 16,
                  //                             fontWeight: FontWeight.w700,
                  //                             color: Colors.white),
                  //                       ),
                  //                     //
                  //                     SizedBox(
                  //                       width: 20,
                  //                     ),
                  //                     Image.asset(
                  //                       "assets/icons/droparrow.png",
                  //                       height: 25,
                  //                       width: 25,
                  //                     ),
                  //                   ],
                  //                 ),
                  //               ),
                  //             ),
                  //           ],
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.all(0),
                    itemCount: menuList.length,
                    itemBuilder: (context, index) {
                      if (menuList[index]['name'] == "RentCard") {
                        // Special card for "Looking to rent out your property"
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 15, vertical: 8),
                          child: Container(
                            decoration: BoxDecoration(
                                color:
                                    Color(0xFFFFE8C9), // Light peachy background
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Color(0xFFED9B25))),
                            child: Row(
                              children: [
                                // Text part
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 15, horizontal: 12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Want to rent out your property?",
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                            color: Color(0xff714403),
                                          ),
                                        ),
                                        SizedBox(height: 8),
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    LoginSignup(),
                                              ),
                                            );
                                          },
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 6, horizontal: 10),
                                            decoration: BoxDecoration(
                                              color: Color(
                                                  0xFFED9B25), // Orange button
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              "Add your listing today!",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                // Image part
                                Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: SvgPicture.asset(
                                    'assets/property_image.svg', // <-- your house image asset
                                    width: 50,
                                    height: 50,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      if (menuList[index]['name'] == "Divider") {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Divider(
                            thickness: 1,
                            color: Color(0xFF000000).withOpacity(0.3),
                          ),
                        );
                      } else {
                        return SizedBox(
                          height: 50,
                          child: ListTile(
                            minVerticalPadding: 0,
                            leading: SvgPicture.asset(
                              menuList[index]['icon'],
                              height: menuList[index]['name'] == "My ratings"
                                  ? 17
                                  : menuList[index]['name'] == "My favourites"
                                      ? 18
                                      : menuList[index]['name'] == "About us"
                                          ? 18
                                          : menuList[index]['name'] ==
                                                  "My payments"
                                              ? 18
                                              : 20,
                              width: menuList[index]['name'] == "My ratings"
                                  ? 17
                                  : menuList[index]['name'] == "My favourites"
                                      ? 18
                                      : menuList[index]['name'] == "About us"
                                          ? 18
                                          : menuList[index]['name'] ==
                                                  "My payments"
                                              ? 18
                                              : 20,
                              // color: AppColors.secondary_color
                            ),
                            title: Text(
                              menuList[index]['name'],
                              style: GoogleFonts.nunito(
                                  fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            onTap: menuList[index]['onTap'],
                            // trailing: Icon(
                            //   Icons.arrow_forward_ios,
                            //   size: 16,
                            //   weight: 80,
                            // ),
                          ),
                        );
                      }
                    },
                  ),
                  if (widget.isOwner || widget.isTenant)
                    Divider(
                      thickness: 1,
                    ),
                  if (widget.isOwner || widget.isTenant)
                    ListTile(
                      onTap: () {
                        _logoutPopup(context);
                      },
                      leading: SvgPicture.asset(
                        'assets/sidemenu/Logout icon.svg', // Replace with your SVG icon path
                        width: 20,
                        height: 20,
                        color: Colors.black, // Apply color if needed
                      ),
                      title: Text(
                        'Logout',
                        style: GoogleFonts.nunito(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  SizedBox(
                    height: 10,
                  ),
                  if (!widget.isOwner && !widget.isTenant)
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => PropertyListing(
                                      userType: 0,
                                      currentlocation: widget.currentLocation,
                                    )));
                      },
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0XFF0C045A), // Dark blue
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Opacity(
                              opacity: 0.1,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.asset(
                                  'assets/city_images.png', // Add your background image here
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: 45,
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 15),
                              child: Text(
                                'Search rentals now',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                ],
              ),
            ),
          )),
    );
  }

      static Future<void> showAccountConfirmationDialog({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onAccountSetup,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title,style: GoogleFonts.nunito(color: Colors.black,fontSize: 20,fontWeight: FontWeight.w600),),
          content: Text(
            content,
            style: GoogleFonts.nunito(color: Colors.black,fontSize: 15),
          ), // Text(content,),
          actions: <Widget>[
            InkWell(
              onTap: () {
                Navigator.of(context).pop(); // Close the dialog
                onAccountSetup(); // Call the onDelete callback
              },
              child: Container(
                height: 50,
                width: 150,
                decoration: BoxDecoration(
                    color: AppColors.secondary_color,
                    borderRadius: BorderRadius.circular(8)),
                child: Center(
                  child: Text(
                    'Complete Now',
                    style: GoogleFonts.nunito(
                        fontWeight: FontWeight.w500, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

}
