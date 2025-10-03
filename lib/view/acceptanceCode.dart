import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:pinput/pinput.dart';
import 'package:who_we/utils/textFieldUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';

class AcceptanceCode extends StatefulWidget {
  final Function(String) onSubmitCode;
  const AcceptanceCode({super.key, required this.onSubmitCode});

  @override
  State<AcceptanceCode> createState() => _AcceptanceCodeState();
}

class _AcceptanceCodeState extends State<AcceptanceCode> {
  final pinController = TextEditingController();
  final focusNode = FocusNode();
  String? dummyCode;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getSource();
  }

  void getSource() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      dummyCode = prefs.getString("acceptance_code");
      pinController.text = dummyCode!.replaceAll('"', '') ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    Color focusedBorderColor = const Color(0xffD9D9D9).withOpacity(0.3);
    Color fillColor = const Color(0xffD9D9D9).withOpacity(0.3);
    Color borderColor = const Color(0xffD9D9D9);

    final defaultPinTheme = PinTheme(
      width: 60,
      height: 54,
      textStyle: GoogleFonts.nunito(
        fontSize: 22,
        color: const Color.fromRGBO(30, 60, 87, 1),
      ),
      decoration: BoxDecoration(
        color: AppColors.textfield_color,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: borderColor),
      ),
    );
    return SingleChildScrollView(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        color: Colors.white,
        // height: 200,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 12,
              width: 60,
              decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(12)),
            ),
            // SizedBox(
            //   height: 15,
            // ),
            // Text(
            //   'Verification Code',
            //   style: GoogleFonts.nunito(
            //       fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black),
            // ),
            const SizedBox(
              height: 10,
            ),
            Text(
              'Enter acceptance code',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Colors.black),
            ),
            const SizedBox(
              height: 15,
            ),
            // Text("sample data  : ${dummyCode ?? ""}"),
            // Directionality(
            //   // Specify direction if desired
            //   textDirection: TextDirection.ltr,
            //   child: Pinput(
            //     length: 4,
            //     controller: pinController,
            //     focusNode: focusNode,
            //     androidSmsAutofillMethod:
            //         AndroidSmsAutofillMethod.none, //smsUserConsentApi
            //     listenForMultipleSmsOnAndroid: true,
            //     defaultPinTheme: defaultPinTheme,
            //     separatorBuilder: (index) => const SizedBox(width: 17),
            //     validator: (value) {
            //       // return value == widget.otp ? null : 'Pin is incorrect';
            //     },

            //     hapticFeedbackType: HapticFeedbackType.lightImpact,
            //     onCompleted: (pin) {
            //       debugPrint('onCompleted: $pin');
            //     },
            //     onChanged: (value) {
            //       debugPrint('onChanged: $value');
            //     },
            //     cursor: Column(
            //       mainAxisAlignment: MainAxisAlignment.end,
            //       children: [
            //         Container(
            //           margin: const EdgeInsets.only(bottom: 9),
            //           width: 22,
            //           height: 1,
            //           color: focusedBorderColor,
            //         ),
            //       ],
            //     ),
            //     focusedPinTheme: defaultPinTheme.copyWith(
            //       decoration: defaultPinTheme.decoration!.copyWith(
            //         borderRadius: BorderRadius.circular(8),
            //         border: Border.all(color: focusedBorderColor),
            //       ),
            //     ),
            //     submittedPinTheme: defaultPinTheme.copyWith(
            //       decoration: defaultPinTheme.decoration!.copyWith(
            //         color: fillColor,
            //         borderRadius: BorderRadius.circular(19),
            //         border: Border.all(color: focusedBorderColor),
            //       ),
            //     ),
            //     errorPinTheme: defaultPinTheme.copyBorderWith(
            //       border: Border.all(color: Colors.redAccent),
            //     ),
            //   ),
            // ),
            CustomTextField(
                placeholder: "Enter acceptance code",
                title: "",
                showSurfix: false,
                texttype: TextInputType.streetAddress,
                isMobile: false,
                textEditingController: pinController),
            const SizedBox(
              height: 20,
            ),
            CustomButtons(
                title: 'Submit',
                buttonTypeOutline: false,
                borderPriColor: false,
                onPress: () {
                  if (pinController.text.isEmpty) {
                    SnackBarUtils.showErrorSnackBar(
                        context, "Please enter acceptance code");
                  } else
                    widget.onSubmitCode(pinController.text);
                },
                buttonfullwidth: true),
            const SizedBox(
              height: 20,
            ),
          ],
        ),
      ),
    );
  }
}
