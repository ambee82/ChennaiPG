import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/savedVerificationDetailsModal.dart';
import 'package:who_we/modal/verification_autoFillList_model.dart';
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/bottom_modals/agreeBottomModel.dart';
import 'package:who_we/view/bottom_modals/submittedModel.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/widgets/customLoader.dart';

class CommercialVerifyForm extends StatefulWidget {
  final int propertyId;
  final int userId;
  final VerificationlistS? savedVerification;
  final bool? isResubmit;
  final int resubmitCount;
  final VoidCallback? onReSubmitCalculation;
  final Home? commercial;
  const CommercialVerifyForm(
      {super.key,
      required this.propertyId,
      required this.userId,
      this.savedVerification,
      this.isResubmit,
      this.onReSubmitCalculation,
      required this.resubmitCount,
      this.commercial});

  @override
  State<CommercialVerifyForm> createState() => _CommercialVerifyFormState();
}

class _CommercialVerifyFormState extends State<CommercialVerifyForm> {
  TextEditingController bnameController = TextEditingController();
  TextEditingController btypeController = TextEditingController();
  TextEditingController bnumberController = TextEditingController();
  TextEditingController binfoController = TextEditingController();
  String rejectReason = "";
  bool saveLater = false;
  bool isLoading = false;

  ViewProfileResponse? viewProf;
  @override
  void initState() {
    super.initState();
    getViewProfileData();
    if (widget.commercial != null) setData();
  }

  Future<void> setData() async {
    setState(() {
      widget.commercial!.companyName != null
          ? bnameController.text = widget.commercial!.companyName!
          : bnameController.text = widget.commercial!.companyName ?? "";
      widget.commercial!.companyType != null
          ? btypeController.text = widget.commercial!.companyType!
          : btypeController.text = widget.commercial!.companyType ?? "";
      widget.commercial!.officeRegistrationNumber != null
          ? bnumberController.text =
              widget.commercial!.officeRegistrationNumber!
          : bnumberController.text =
              widget.commercial!.officeRegistrationNumber ?? "";
      widget.commercial!.additionalInformation != null
          ? binfoController.text = widget.commercial!.additionalInformation!
          : binfoController.text =
              widget.commercial!.additionalInformation ?? "";
    });
  }

  Future<void> getViewProfileData() async {
    setState(() {
      isLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await WebService.viewProfile(context).then((value) {
      setState(() {
        viewProf = value;
        isLoading = false;
      });
    });
  }

  String _getResubmitMessage(int resubmitCount) {
    switch (resubmitCount) {
      case 1:
        return "${resubmitCount} /3\nNote: This is your 1st attempt.Please review all details carefully before submitting.You have 2 attempts remaining.";
      case 2:
        return "${resubmitCount} /3\nNote: This is your 2nd attempt.Make sure everything is accurate before submitting.You have 1 final attempt left.";
      case 3:
        return "${resubmitCount} /3\nNote: This is your final attempt.Ensure all details are correct before submitting.If the Owner rejects this response, you will not be able to proceed with this property, and the verification will be automatically closed.";
      default:
        return ""; // Default message if resubmitCount is not 2, 3, or 4.
    }
  }

  @override
  Widget build(BuildContext context) {
    void someFunction(context) {
      if (bnameController.text.isEmpty) {
        SnackBarUtils.showErrorSnackBar(
            context, "Please enter the business name");
      } else if (btypeController.text.isEmpty) {
        SnackBarUtils.showErrorSnackBar(
            context, "Please enter the business type");
      } else if (widget.isResubmit! && rejectReason == "") {
        SnackBarUtils.showErrorSnackBar(context, "Enter the reason for Query");
      } else {
        _agreeBottomModel(context);
      }
    }

    return Stack(
      children: [
        Container(
          height: MediaQuery.sizeOf(context).height * 0.8,
          width: MediaQuery.sizeOf(context).width * 0.90,
          margin:
              EdgeInsets.only(top: MediaQuery.sizeOf(context).height * 0.05),
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: [Colors.white, Color(0XFFE9EEFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.all(
              Radius.circular(8),
            ),
          ),
          child: isLoading
              ? Center(
                  child: CustomLoader(),
                )
              : Padding(
                  padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: CloseButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                        ),
                        Center(
                          child: Text(
                            'Tenant Business Information',
                            style: AppTextStyles.heading16,
                          ),
                        ),
                        SizedBox(height: 12),
                        VerifyTextField(
                          isResubmit: widget.isResubmit,
                          title: 'Business Name',
                          hintText: 'Enter here...',
                          controller: bnameController,
                          keyPadType: TextInputType.name,
                          isMandatory: true,
                        ),
                        SizedBox(height: 12),
                        VerifyTextField(
                          isResubmit: widget.isResubmit,
                          title: 'Business Type',
                          hintText: 'Enter here...',
                          controller: btypeController,
                          keyPadType: TextInputType.name,
                          isMandatory: true,
                        ),
                        SizedBox(height: 12),
                        VerifyTextField(
                          isResubmit: widget.isResubmit,
                          title: 'Business Registration Number',
                          hintText: 'Enter here...',
                          controller: bnumberController,
                          keyPadType: TextInputType.streetAddress,
                          isMandatory: false,
                        ),
                        SizedBox(height: 12),
                        VerifyTextField(
                          isResubmit: widget.isResubmit,
                          title: 'Additional Information (if any)',
                          hintText: 'Enter here...',
                          controller: binfoController,
                          keyPadType: TextInputType.text,
                          maxlines: 2,
                          isMandatory: false,
                        ),
                        if (widget.isResubmit != null && widget.isResubmit!)
                          SizedBox(
                            height: 10,
                          ),
                        if (widget.isResubmit != null && widget.isResubmit!)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Text('Answer Query',
                                    style: AppTextStyles.stepTitle),
                                    Text('*', style: AppTextStyles.isMandatory),
                              ],
                            ),
                          ),
                        if (widget.isResubmit != null && widget.isResubmit!)
                          SizedBox(
                            height: 10,
                          ),
                        if (widget.isResubmit != null && widget.isResubmit!)
                          Column(
                            children: [
                              SizedBox(
                                // height: 50,
                                child: TextFormField(
                                  textInputAction: TextInputAction.done,
                                  // enabled: widget.isFreeze,
                                  maxLines: 3,
                                  onChanged: (value) {
                                    setState(() {
                                      rejectReason = value;
                                    });
                                  },
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
    RegExp(r"[a-zA-Z0-9\s@&_.,'!?():;\/\-+*=<>#%^$|\\[\]{}]"),
  ),
                                  ],
                                  decoration: InputDecoration(
                                    fillColor:
                                        Color.fromRGBO(217, 217, 217, 0.2),
                                    filled: true,
                                    hintText: "Enter here...",
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(5),
                                      borderSide: const BorderSide(
                                          color: Color(0XFFC7D5FF)),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(5),
                                      borderSide: const BorderSide(
                                          color: Color(0XFFC7D5FF)),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(5),
                                      borderSide: const BorderSide(
                                          color: Color(0XFFC7D5FF), width: 2),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        widget.isResubmit != null && widget.isResubmit!?
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    "${_getResubmitMessage(widget.resubmitCount)}",
                                    style: AppTextStyles.stepTitle,
                                  ),
                                ),
                                                                          GestureDetector(
                                            onTap: () {
                                                               showModalBottomSheet(
                                  context: context,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(20)),
                                  ),
                                  backgroundColor: Colors.white,
                                  builder: (BuildContext context) {
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Container(
                                        color: Colors.white,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                SizedBox(
                                                  height: 5.59,
                                                ),
                                                Container(
                                                  width: 54,
                                                  height: 10,
                                                  decoration: BoxDecoration(
                                                      color: AppColors
                                                          .textfield_color,
                                                      border: Border(),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              25)),
                                                ),
                                                SizedBox(
                                                  height: 20,
                                                ),
                                                Text('Please note',
                                                    textAlign: TextAlign.center,
                                                    style: GoogleFonts.nunito(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 20.px,
                                                        color: Colors.black)),
                                                SizedBox(
                                                  height: 8,
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          left: 7, right: 7),
                                                  child: Text(
                                                      "You can send up to 3 queries per request. After the third, the system will automatically reject the request.",
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: GoogleFonts.nunito(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          fontSize: 14.px,
                                                          color: Colors.black)),
                                                ),
                                                SizedBox(
                                                  height: 15,
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    Navigator.pop(context);
                                                  },
                                                  child: Container(
                                                    width: 110,
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 20,
                                                            vertical: 8),
                                                    decoration: BoxDecoration(
                                                        color: AppColors
                                                            .secondary_color,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                    12.0)),
                                                    child: Center(
                                                      child: Text(
                                                        'Got it',
                                                        style:
                                                            GoogleFonts.nunito(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                fontSize: 20.px,
                                                                color: Colors
                                                                    .white),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: 20,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                                            },
                                            child: Icon(Icons.info, color: AppColors.secondary_color,)),
                              ],
                            ),
                          )
                          : Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              "Note : Your business’s legal registration ID (e.g., GSTIN, CIN, or local registration number).",
                              style: AppTextStyles.stepTitle,
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          child: SingleButton(
                              title: 'Submit',
                              onPress: () {
                                someFunction(context);
                              }),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
        Positioned(
          top: 5,
          left: MediaQuery.sizeOf(context).width * 0.35,
          child: CircleAvatar(
            radius: 40,
            backgroundColor: Colors.grey.withOpacity(0.75),
            child: CircleAvatar(
              radius: 35,
              backgroundColor: AppColors.secondary_color.withOpacity(0.8),
              // backgroundImage: CachedNetworkImageProvider(url),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(45),
                child: isLoading
                    ? Center(
                        child: SizedBox.shrink(),
                      )
                    : 
                    // CachedNetworkImage(
                    //     imageUrl:
                    //         "${viewProf!.data!.userdetails!.profileImages!}",
                    //     fit: BoxFit.fitWidth,
                    //     errorWidget: (context, url, error) => Icon(
                    //       Icons.person,
                    //       color: Colors.white,
                    //     ),
                    //   ),
                    CachedNetworkImage(
          fit: BoxFit.cover,
          width: 73,
          height: 73,
          imageUrl:
              "${viewProf!.data!.userdetails!.profileImages!}?v=${DateTime.now().millisecondsSinceEpoch}",
          errorWidget: (context, url, error) =>     CircleAvatar(
                                radius: 58,
                                //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                                backgroundImage:  AssetImage('assets/guest_profile.png') as ImageProvider
                              ),
        ),
                    
              ),
            ),
          ),
        ),
        // Positioned(
        //   top: 5,
        //   left: MediaQuery.sizeOf(context).width * 0.35,
        //   child: CircleAvatar(
        //     radius: 40,
        //     backgroundColor: Colors.white.withOpacity(0.5),
        //     child: CircleAvatar(
        //       radius: 35,
        //       child: ClipRRect(
        //         borderRadius: BorderRadius.circular(45),
        //         child: CachedNetworkImage(
        //           imageUrl:
        //               "${viewProf!.data!.userdetails!.profileImages!}",
        //           fit: BoxFit.fitWidth,
        //           errorWidget: (context, url, error) =>
        //               Icon(Icons.person),
        //         ),
        //       ),
        //     ),
        //   ),
        // ),
      ],
    );
  }

  void _agreeBottomModel(BuildContext context) {
    showModalBottomSheet(
        barrierColor: Colors.black.withOpacity(.8),
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(0.0)),
        ),
        builder: (BuildContext context) {
          return AgreeBottomModel(
            isResubmit: widget.isResubmit!,
            postVerification: () {
              addVerification();
            },
          );
        });
  }

  void _submittedBottomModel(BuildContext context) {
    showModalBottomSheet(
        barrierColor: Colors.black.withOpacity(.8),
        context: context,
        isScrollControlled: false,
        isDismissible: false,
        enableDrag: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(0.0)),
        ),
        builder: (BuildContext context) {
          return SubmittedModel(
            isResubmit: widget.isResubmit!,
            userType: 1,
            isVerify: true,
          );
        });
  }

  Future<void> addVerification() async {
    await WebService.postCommercialVerification(
            widget.userId,
            widget.propertyId,
            bnameController.text,
            btypeController.text,
            bnumberController.text,
            binfoController.text,
            saveLater,
            context,
            widget.isResubmit! ? rejectReason : "",
            widget.isResubmit)
        .then((value) {
      if (value == 200) {
        _submittedBottomModel(context);
      } else if (value == 400) {
        widget.isResubmit == true && widget.resubmitCount >= 4
            ? widget.onReSubmitCalculation!()
            : null;
      } else {
        Navigator.pop(context);
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (context) => NewDashBoard(
                    isRegistered: true, isTenant: true, isOwner: false)));
      }
    });
  }
}

class VerifyTextField extends StatefulWidget {
  VerifyTextField({
    super.key,
    required this.title,
    required this.hintText,
    required this.controller,
    required this.keyPadType,
    this.maxlines,
    this.isMandatory,
    required this.isResubmit,
  });
  final String title;
  final String hintText;
  final int? maxlines;
  final bool? isMandatory;
  final TextEditingController controller;
  final TextInputType keyPadType;
  final bool? isResubmit;

  @override
  State<VerifyTextField> createState() => _VerifyTextFieldState();
}

class _VerifyTextFieldState extends State<VerifyTextField> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              widget.title,
              style: AppTextStyles.heading16,
            ),
            if (widget.isMandatory!)
              Text("*", style: AppTextStyles.isMandatory),
          ],
        ),
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.01,
        ),
        TextFormField(
          enabled: widget.isResubmit == false,
          textInputAction: TextInputAction.done,
          maxLines: widget.maxlines == null ? 1 : widget.maxlines!,
          controller: widget.controller,
          keyboardType: widget.keyPadType,
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              RegExp(r"[a-zA-Z0-9\s@&_,-\.']"),
            ),
          ],
          decoration: InputDecoration(
            contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            hintText: widget.hintText,
            hintStyle: GoogleFonts.nunito(
              fontWeight: FontWeight.w500,
              color: Colors.black.withOpacity(.5),
            ),
            fillColor: Colors.white,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: const BorderSide(color: Color(0XFFC7D5FF)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: const BorderSide(color: Color(0XFFC7D5FF)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5),
              borderSide: const BorderSide(color: Color(0XFFC7D5FF), width: 2),
            ),
          ),
        ),
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.01,
        ),
      ],
    );
  }
}
