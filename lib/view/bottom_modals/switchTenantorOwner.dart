import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/constants/imageconstants.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/view/accountsetup.dart';

import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';

class SwitchTo extends StatefulWidget {
  final bool isRegister;
  final bool? isOwner;
  final bool? isGoogleSignin;
  final Map<String, dynamic>? userData;
  SwitchTo({
    super.key,
    required this.isRegister,
    this.isOwner, this.isGoogleSignin, this.userData,
  });

  @override
  State<SwitchTo> createState() => _SwitchToState();
}

class _SwitchToState extends State<SwitchTo> {
  bool owner = false;
  bool tenant = false;
  @override
  void initState() {
    super.initState();
    print("gettigv isregister==?${widget.isRegister}");
  }

  Future<void> saveUserRole(bool isTenant) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  int roleValue = isTenant ? 2 : 1; // 2 for Tenant, 1 for Owner
  await prefs.setInt('user_role', roleValue);
  print("Saved role: $roleValue");
}

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      content: Container(
        height: 235,
        // width: 324,
        child: Column(
          children: [
            Image.asset(
              widget.isOwner != null && widget.isOwner!
                  ? 'assets/icons/switchrole_owner_4x.png'
                  : 'assets/icons/switchrole_tenant_4x.png',
              height: 130,
              width: 250,
            ),
            SizedBox(
              height: 10,
            ),
            Text('Who are you?',
                style: AppTextStyles.selectRole,),
            SizedBox(
              height: 10,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () async {
                    print("gegtteygsabsajh isregister==>?${widget.isRegister}");
                    await saveUserRole(true);
                    if (widget.isRegister) {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => AccountSetUp(
                                    otpViewModal: Provider.of<OtpViewModal>(
                                        context,
                                        listen: false),
                                    type: 1,
                                    isGoogleLogin: widget.isGoogleSignin ?? false,
                                    userData: widget.userData ?? {},

                                  )));
                    } else {
                      print("getting tenat role==>");
                      await WebService.changeRole(2).then((value) {
                        if (value == 200) {
                          // Get.offUntil(NewDashBoard(
                          //               isRegistered: true,
                          //               isTenant: true,
                          //               isOwner: false,
                          //               bottomTab: 0,
                          //             ), (route) => false,);
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (context) => NewDashBoard(
                                      isRegistered: true,
                                      isTenant: true,
                                      isOwner: false,
                                      bottomTab: 0,
                                    )),
                            (route) => false,
                          );
                        }
                      });
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    height: 52,
                    // width: 130,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.secondary_color),
                      // color: AppColors.primary_color,
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Center(
                      child: Row(
                        children: [
                          Image.asset(
                            AppImages().owner,
                            height: 25,
                            width: 25,
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          Text(
                            'Tenant',
                            style: AppTextStyles.tenant),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 10,
                ),
                InkWell(
                  onTap: () async {
                    await saveUserRole(false);
                    if (widget.isRegister) {
                      Get.off(
                        AccountSetUp(
                          otpViewModal:
                              Provider.of<OtpViewModal>(context, listen: false),
                          type: 2,
                                isGoogleLogin: widget.isGoogleSignin ?? false,
                                    userData: widget.userData ?? {},
                        ),
                        transition: Transition
                            .rightToLeft, // Choose from various transition options
                        duration: Duration(milliseconds: 500),
                      );
                      // Navigator.pushReplacement(
                      //     context,
                      //     MaterialPageRoute(
                      //         builder: (context) => AccountSetUp(
                      //               otpViewModal: Provider.of<OtpViewModal>(
                      //                   context,
                      //                   listen: false),
                      //               type: 2,
                      //             )));
                    } else {
                      await WebService.changeRole(1).then((value) {
                        if (value == 200) {
                          Get.off(
                            NewDashBoard(
                              isRegistered: true,
                              isTenant: false,
                              isOwner: true,
                              bottomTab: 1,
                            ),
                            transition: Transition
                                .rightToLeft, // Choose from various transition options
                            duration: Duration(milliseconds: 500),
                          );
                          // Navigator.pushReplacement(
                          //     context,
                          //     MaterialPageRoute(
                          //         builder: (context) => NewDashBoard(
                          //               isRegistered: true,
                          //               isTenant: false,
                          //               isOwner: true,
                          //               bottomTab: 1,
                          //             )));
                        }
                      });
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    height: 52,
                    // width: 130,
                    decoration: BoxDecoration(
                        border: Border.all(color: AppColors.primary_color),
                        // color: AppColors.secondary_color,
                        borderRadius: BorderRadius.circular(12.0)),
                    child: Center(
                      child: Row(
                        children: [
                          Image.asset(
                            AppImages().tenant,
                            height: 25,
                            width: 25,
                          ),
                          SizedBox(
                            width: 5,
                          ),
                          Text(
                            'Owner',
                           style: AppTextStyles.owner
                          ),
                        ],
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
  }
}
