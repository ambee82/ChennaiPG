import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:who_we/constants/colorconstants.dart';

import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/view/bottom_modals/login_modal.dart';
import 'package:who_we/view/bottom_modals/otp_modal.dart';
import 'package:who_we/view/bottom_modals/success_modal.dart';
import 'package:who_we/viewmodal/login_view_modal.dart';
import 'package:who_we/viewmodal/otp_view_modal.dart';
import 'package:who_we/viewmodal/register_view_modal.dart';

class PropertyContainer extends StatefulWidget {
  final bool isEnroll;
  final String rent;
  final String shortNmae;
  final String fullAddress;
  final String propertyType;
  final String bhkType;
  final String propertyImage;
  final String propertySize;
  bool? isFavourite;
  Function()? tapToFav;
  Function()? verification;
  PropertyContainer(
      {super.key,
      required this.isEnroll,
      required this.rent,
      this.isFavourite,
      this.tapToFav,
      required this.shortNmae,
      required this.fullAddress,
      required this.propertyType,
      required this.bhkType,
      required this.propertyImage,
      this.verification,
      required this.propertySize});

  @override
  State<PropertyContainer> createState() => _PropertyContainerState();
}

class _PropertyContainerState extends State<PropertyContainer> {
  bool? isLogggedin;
  void getLoggedin(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    isLogggedin = await prefs.getBool('isLoggedIn');

    if (isLogggedin == false || isLogggedin == null) {
      _loginBottomModal(context);
    } else {
      if (widget.verification != null) {
        widget.verification!();
      }
    }
  }

  void _loginBottomModal(BuildContext context) {
    showModalBottomSheet(
        // useRootNavigator: true,
        barrierColor: Colors.black.withOpacity(0.8),
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(0.0)), // Set border radius
        ),
        builder: (BuildContext context) {
          return LoginModal(
            onSubmitPressed: () {
              Navigator.pop(context);
              _otpBottomModal(context, true);
            },
            viewModel: Provider.of<LoginViewModel>(context, listen: false),
          );
        });
  }

  void _otpBottomModal(BuildContext context, bool login) {
    showModalBottomSheet(
        // useRootNavigator: true,
        barrierColor: Colors.black.withOpacity(0.8),
        context: context,
        enableDrag: false,
        isScrollControlled: true,
        isDismissible: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(0.0)), // Set border radius
        ),
        builder: (BuildContext context) {
          return OtpBottomModal(
            onSubmitPressed: () {
              // Provider.of<LoginViewModel>(context, listen: false)
              Navigator.pop(context);
              _successBottomModal(
                  context, login ? 'Login' : "Register", login ? false : true);
            },
            otpViewModal: Provider.of<OtpViewModal>(context, listen: false),
            islogin: login,
            userId: login
                ? Provider.of<LoginViewModel>(context, listen: false)
                    .loginResponse!
                    .data
                    .userId
                : Provider.of<RegisterViewModel>(context, listen: false)
                    .registerResponse!
                    .data!
                    .userId!,
            otp: login
                ? Provider.of<LoginViewModel>(context, listen: false)
                    .loginResponse!
                    .data
                    .otp
                    .toString()
                : Provider.of<RegisterViewModel>(context, listen: false)
                    .registerResponse!
                    .data!
                    .otp!,
          );
        });
  }

  void _successBottomModal(
      BuildContext context, String title, bool isRegister) {
    showModalBottomSheet(
        barrierColor: Colors.black.withOpacity(0.8),
        // useRootNavigator: true,
        isDismissible: false,
        enableDrag: false,
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(0.0)), // Set border radius
        ),
        builder: (BuildContext context) {
          return SuccessBottomModal(
            title: title,
            isRegister: isRegister,
          );
        });
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: Card(
        elevation: 3.0,
        color: Colors.white,
        surfaceTintColor: Colors.white,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(
                bottom: 10.px,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      width: MediaQuery.of(context).size.width,
                      height: 150.px,
                      // child: Image.asset(
                      //   AppImages().p_image,
                      //   fit: BoxFit.fitWidth,
                      // ),
                      child: CachedNetworkImage(
                        imageUrl: "${widget.propertyImage}",
                        fit: BoxFit.fitWidth,
                        placeholder: (context, url) =>
                            const CircularProgressIndicator(),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      ),
                      decoration: const BoxDecoration(
                          borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(8),
                              bottomRight: Radius.circular(8))),
                    ),
                  ),
                  SizedBox(
                    height: 6.px,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.px),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.shortNmae,
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.px,
                              color: Colors.black),
                        ),
                        // Text('${''}',
                        //     style: GoogleFonts.nunito(
                        //         fontWeight: FontWeight.w500,
                        //         fontSize: 12.px,
                        //         color: Colors.black))
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12.px),
                      child: Text(widget.fullAddress,
                          textAlign: TextAlign.left,
                          style: GoogleFonts.nunito(
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                              color: Colors.black)),
                    ),
                  ),
                  Visibility(
                    visible: !widget.isEnroll,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CustomButtons(
                          title: 'Show contacts',
                          buttonTypeOutline: false,
                          borderPriColor: false,
                          onPress: () async {
                            getLoggedin(context);
                            // if (widget.verification != null) {
                            //   widget.verification!();
                            // }

                            // _loginBottomModal(context);

                            // ;
                          },
                          buttonfullwidth: true),
                    ),
                  )
                ],
              ),
            ),
            Positioned(
              top: 21.px,
              left: 16.px,
              child: Container(
                  height: 37.px,
                  width: 111.px,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white),
                  child: Center(
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.nunito(
                          fontSize: 16.0.px,
                          color: Colors.black,
                        ),
                        children: <TextSpan>[
                          TextSpan(
                            text: '${widget.rent}/',
                            style: GoogleFonts.nunito(
                                fontWeight: FontWeight.w600,
                                fontSize: 12.px,
                                color: Colors.black),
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
                  )),
            ),
            Positioned(
                top: 21.px,
                right: 16.px,
                child: widget.isEnroll
                    ? Container(
                        height: 37.px,
                        width: 111.px,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white),
                        child: Center(
                            child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.sports_baseball,
                              color: Colors.green,
                            ),
                            const SizedBox(
                              width: 8,
                            ),
                            Text('Active',
                                style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16.px,
                                    color: Colors.black))
                          ],
                        )))
                    : Container(
                        height: 37,
                        width: 60,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white),
                        child: widget.isFavourite!
                            ? IconButton(
                                onPressed: () {
                                  widget.tapToFav!();
                                },
                                icon: const Icon(
                                  Icons.favorite,
                                  color: AppColors.primary_color,
                                ))
                            : IconButton(
                                onPressed: () {
                                  widget.tapToFav!();
                                },
                                icon: const Icon(Icons.favorite_border)),
                      ))
          ],
        ),
      ),
    );
  }
}
