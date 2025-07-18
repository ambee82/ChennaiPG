import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/app_theme.dart';

class CustomDialogBox extends StatefulWidget {
  const CustomDialogBox(
      {super.key,
      required this.title1,
      required this.title2,
      required this.subtitle,
      required this.btnName,
      required this.onTap,
      required this.icon,
      required this.color,
      required this.singleBtn,
      this.btnName2,
      this.onTap2,
      this.isprimaryColor,
      this.isRegister,
      this.isLogin});
  final String title1;
  final String title2;
  final String subtitle;
  final Widget icon;
  final Color color;
  final bool singleBtn;
  final String btnName;
  final Function() onTap;
  final String? btnName2;
  final Function()? onTap2;
  final bool? isprimaryColor;
  final bool? isRegister;
  final bool? isLogin;
  @override
  State<CustomDialogBox> createState() => _CustomDialogBoxState();
}

class _CustomDialogBoxState extends State<CustomDialogBox> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 100,
      ),
      child: SizedBox(
        width: MediaQuery.sizeOf(context).width * 1,
        child: Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                height: MediaQuery.sizeOf(context).height * 0.26,
                width: MediaQuery.sizeOf(context).width * 0.9,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(
                      height: 30,
                    ),

                    RichText(
                      textAlign: TextAlign.start,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "${widget.title1}",
                            style: AppTextStyles.dialogTitle,
                          ),
                          TextSpan(
                            text: " ${widget.title2}",
                            style: GoogleFonts.nunito(
                                color: widget.isprimaryColor != null &&
                                        widget.isprimaryColor!
                                    ? Colors.black
                                    : Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight.w400),
                          )
                        ],
                      ),
                    ),
                    if(widget.isRegister!)
                    const SizedBox(height: 10),
                     if(widget.isRegister!)
                    Text(
                      widget.subtitle,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                          color: Colors.grey.shade600,
                          fontSize: 16,
                          fontWeight: FontWeight.w400),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: !widget.singleBtn
                          ? MainAxisAlignment.spaceBetween
                          : MainAxisAlignment.center,
                      children: [
  //                       widget.isLogin!?
  //                                               InkWell(
  //                         onTap: widget.onTap,
  //                         child: Container(
  //                           width: widget.singleBtn
  //                               ? MediaQuery.sizeOf(context).width * 0.35
  //                               : MediaQuery.sizeOf(context).width * 0.30,
  //                           padding: const EdgeInsets.symmetric(vertical: 7),
  //                           decoration: BoxDecoration(
  //                              color:  AppColors.secondary_color ,
  //                               borderRadius: BorderRadius.circular(8),
  //                              // border: Border.all(color:  AppColors.secondary_color,width: 1.5),
  //                           ),
  //                           child: Center(
  //                             child: Text(
  //                               widget.btnName,
  //                               style: 
  //                               GoogleFonts.nunito(
  //   fontWeight: FontWeight.w700,
  //   fontSize: 20,
  //   color: Colors.white,
  // )
  //                             ),
  //                           ),
  //                         ),
  //                       ):
                        InkWell(
                          onTap: widget.onTap,
                          child: Container(
                            width: widget.singleBtn
                                ? MediaQuery.sizeOf(context).width * 0.35
                                : MediaQuery.sizeOf(context).width * 0.30,
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(
                               // color:  AppColors.secondary_color ,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color:  AppColors.secondary_color,width: 1.5)),
                            child: Center(
                              child: Text(
                                widget.btnName,
                                style: 
                                GoogleFonts.nunito(
    fontWeight: FontWeight.w700,
    fontSize: 20,
    color: AppColors.secondary_color,
  )
                              ),
                            ),
                          ),
                        ),
                        !widget.singleBtn
                            ? InkWell(
                                onTap: widget.onTap2!,
                                child: Container(
                                  width: MediaQuery.sizeOf(context).width * 0.3,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 7),
                                  decoration: BoxDecoration(
                                      color: AppColors.secondary_color,
                                      borderRadius: BorderRadius.circular(8)),
                                  child: Center(
                                    child: Text(
                                      widget.btnName2!,
                                      style:  AppTextStyles.dialogBtnName,
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox(),
                      ],
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
              Positioned(
                top: -40,
                left: 35,
                child: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Card(
                    shape: StadiumBorder(),
                    elevation: 10.0,
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white,
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: widget.color,
                            child: InkWell(
                                onTap: () {
                                  Navigator.pop(context);
                                },
                                child: widget.icon),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class CustomDialogBoxExit extends StatefulWidget {
  const CustomDialogBoxExit(
      {super.key,
      required this.title1,
      required this.title2,
      required this.subtitle,
      required this.btnName,
      required this.onTap,
      required this.icon,
      required this.color,
      required this.singleBtn,
      this.btnName2,
      this.onTap2,
      this.isprimaryColor,
      this.isRegister,
      this.isLogin});
  final String title1;
  final String title2;
  final String subtitle;
  final Widget icon;
  final Color color;
  final bool singleBtn;
  final String btnName;
  final Function() onTap;
  final String? btnName2;
  final Function()? onTap2;
  final bool? isprimaryColor;
  final bool? isRegister;
  final bool? isLogin;
  @override
  State<CustomDialogBoxExit> createState() => _CustomDialogBoxExitState();
}

class _CustomDialogBoxExitState extends State<CustomDialogBoxExit> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 100,
      ),
      child: SizedBox(
        width: MediaQuery.sizeOf(context).width * 1,
        child: Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                height: MediaQuery.sizeOf(context).height * 0.26,
                width: MediaQuery.sizeOf(context).width * 0.9,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(
                      height: 30,
                    ),

                    RichText(
                      textAlign: TextAlign.start,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "${widget.title1}",
                            style: AppTextStyles.dialogTitle,
                          ),
                          TextSpan(
                            text: " ${widget.title2}",
                            style: GoogleFonts.nunito(
                                color: widget.isprimaryColor != null &&
                                        widget.isprimaryColor!
                                    ? Colors.black
                                    : Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight.w400),
                          )
                        ],
                      ),
                    ),
                    if(widget.isRegister!)
                    const SizedBox(height: 10),
                     if(widget.isRegister!)
                    Text(
                      widget.subtitle,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                          color: Colors.grey.shade600,
                          fontSize: 16,
                          fontWeight: FontWeight.w400),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: !widget.singleBtn
                          ? MainAxisAlignment.spaceBetween
                          : MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: widget.onTap,
                          child: Container(
                            width: widget.singleBtn
                                ? MediaQuery.sizeOf(context).width * 0.35
                                : MediaQuery.sizeOf(context).width * 0.30,
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(
                                color:  Colors.white ,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color:  AppColors.secondary_color)),
                            child: Center(
                              child: Text(
                                widget.btnName,
                                style: 
                                GoogleFonts.nunito(
    fontWeight: FontWeight.w700,
    fontSize: 20,
    color: AppColors.secondary_color,
  )
                              ),
                            ),
                          ),
                        ),
                        !widget.singleBtn
                            ? InkWell(
                                onTap: widget.onTap2!,
                                child: Container(
                                  width: MediaQuery.sizeOf(context).width * 0.3,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 7),
                                  decoration: BoxDecoration(
                                      color: AppColors.secondary_color,
                                      borderRadius: BorderRadius.circular(8)),
                                  child: Center(
                                    child: Text(
                                      widget.btnName2!,
                                      style:  AppTextStyles.dialogBtnName,
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox(),
                      ],
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
              Positioned(
                top: -40,
                left: 35,
                child: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Card(
                    shape: StadiumBorder(),
                    elevation: 10.0,
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white,
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: widget.color,
                            child: InkWell(
                                onTap: () {
                                  Navigator.pop(context);
                                },
                                child: widget.icon),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
