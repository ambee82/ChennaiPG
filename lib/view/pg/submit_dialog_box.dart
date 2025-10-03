import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/app_theme.dart';

class SubmitDialogBox extends StatefulWidget {
  const SubmitDialogBox(
      {super.key,
      required this.title1,
      required this.title2,
      required this.subtitle,
      required this.btnName,
      required this.onTap,
      this.isprimaryColor,
      required this.icon,
      required this.color});

  final String title1;
  final String title2;
  final String subtitle;
  final Widget icon;
  final Color color;
  final String btnName;
  final Function() onTap;
  final bool? isprimaryColor;

  @override
  State<SubmitDialogBox> createState() => _CustomDialogBoxState();
}

class _CustomDialogBoxState extends State<SubmitDialogBox> {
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
                height: MediaQuery.sizeOf(context).height * 0.24,
                width: MediaQuery.sizeOf(context).width * 0.9,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    RichText(
                      textAlign: TextAlign.start,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "${widget.title1}",
                            style: AppTextStyles.dialogTitle
                                .copyWith(fontSize: 18),
                          ),
                          TextSpan(
                            text: " ${widget.title2}",
                            style: GoogleFonts.nunito(
                                color: widget.isprimaryColor != null &&
                                        widget.isprimaryColor!
                                    ? Colors.black
                                    : Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w400),
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: widget.onTap,
                          child: Container(
                            width: MediaQuery.sizeOf(context).width * 0.30,
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(
                                color: AppColors.app_primary_color,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: AppColors.app_primary_color,
                                    width: 1.5)),
                            child: Center(
                              child: Text(widget.btnName,
                                  style: GoogleFonts.nunito(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 20,
                                    color: Colors.white,
                                  )),
                            ),
                          ),
                        ),
                      ],
                    ),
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
                    shape: const StadiumBorder(),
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
