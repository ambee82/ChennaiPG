// ignore_for_file: must_be_immutable

import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/modal/savedVerificationDetailsModal.dart';
import 'package:who_we/modal/verification_autoFillList_model.dart';
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/new_preview_field.dart';
import 'package:who_we/utils/webviewUtils.dart';
import 'package:who_we/view/commercial_verify_form.dart';
import 'package:who_we/view/verification/verifyPreview.dart';
import 'package:who_we/widgets/customLoader.dart';

class VerifyPersonalModal extends StatefulWidget {
  int propertyId;
  final String propertyCatyegory;
  final int? verificationId;
  final bool? isResubmit;
  List<String>? propertyRoomcategory;
  final int resubmitCount;
  final VoidCallback? onResubmitCalculation;
  VerifyPersonalModal(
      {super.key,
      required this.propertyId,
      required this.propertyCatyegory,
      this.verificationId,
      this.propertyRoomcategory,
      this.isResubmit,
      this.onResubmitCalculation,
      required this.resubmitCount});

  @override
  State<VerifyPersonalModal> createState() => _VerifyPersonalModalState();
}

class _VerifyPersonalModalState extends State<VerifyPersonalModal> {
  // TextEditingController nameController = TextEditingController();
  // TextEditingController emailController = TextEditingController();
  // TextEditingController phoneController = TextEditingController();
  // TextEditingController doorController = TextEditingController();
  // TextEditingController streetController = TextEditingController();
  // TextEditingController cityController = TextEditingController();
  // TextEditingController stateController = TextEditingController();
  // TextEditingController zipCodeController = TextEditingController();

  //  Data? userDetails;
  UserData? userDetails;
  ViewProfileResponse? viewprofile;
  bool isLoading = false;
  VerificationlistS? savedverification;
  String helpsupport = "";
  SavedVerificationData? savedVerificationData;
   bool isLoading1 = false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    
     getViewProfileData();
  }

  Future<void> getViewProfileData() async {
    setState(() {
      isLoading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String? user_details = await prefs.getString('user_details');
     helpsupport = prefs.getString("help-and-support")! ?? "";
    await WebService.viewProfile(context).then((value) {
      setState(() {
        viewprofile = value;
 getSavedVerificationList();
        if (widget.verificationId != null && widget.verificationId != 0) {
          gettenantVerificationList();
         
        } else {
          isLoading = false;
        }
      });
    });

    if (user_details != null) {
      setState(() {
        userDetails = UserData.fromJson(jsonDecode(user_details));

        // userDetails = Data.fromJson(jsonMap);
      });
    }
  }

  Future<void> gettenantVerificationList() async {
    try {
      await WebService.getSavedVerificationDetail(
              context, widget.verificationId!)
          .then((value) {
        setState(() {
          savedverification = value;
          isLoading = false;
        });
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print(e);
    }
  }

    Future<void> getSavedVerificationList() async {
    try {
      setState(() {
      isLoading1 = true;
    });
      await WebService.getSavedVerificationDetails(
              context)
          .then((value) {
        setState(() {
          savedVerificationData = value.data!;
          isLoading1 = false;
        });
      });
    } catch (e) {
      setState(() {
        isLoading1 = false;
      });
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: MediaQuery.of(context).size.height * 0.65,
          width: MediaQuery.of(context).size.width * 0.90,
          margin: EdgeInsets.only(
            top: MediaQuery.of(context).size.height * 0.05,
          ),
          padding: EdgeInsets.only(left: 16,right: 16,top: 16),
          decoration: BoxDecoration(
             gradient: LinearGradient(colors: [Colors.white, Color(0XFFE9EEFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.all(
              Radius.circular(8),
            ),
          ),
          child: isLoading 
              ? Center(
                  child: CustomLoader(),
                )
              : Column(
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
                        "Tenancy request form",
                        style: AppTextStyles.inputForm1
                      ),
                    ),
                    Center(
                      child: Text(
                        "Personal details",
                        style: AppTextStyles.inputForm
                      ),
                    ),
                    Flexible(
                      // flex: 1,
                      child: ListView(
                        // shrinkWrap: true,
                        children: [
                          NewPreviewField(
                            title: 'Name',
                            value:
                                '${viewprofile!.data!.userdetails!.firstName ?? ""} ${viewprofile!.data!.userdetails!.lastName}',
                          ),
                          // NewPreviewField(
                          //   title: 'Email ID',
                          //   value: '${userDetails!.userDetails.email}',
                          // ),
                          // NewPreviewField(
                          //   title: 'Phone Number',
                          //   value: '${userDetails!.userDetails.mobileNo}',
                          // ),
                          // NewPreviewField(
                          //   title: 'Door No',
                          //   value: '${userDetails!.address.address1}',
                          // ),
                          NewPreviewField(
                            title: 'Street/ Area',
                            value: '${viewprofile!.data!.locationdetails!.address2}',
                          ),
                          NewPreviewField(
                            title: 'City / Town',
                            value: '${viewprofile!.data!.locationdetails!.city}',
                          ),
                          NewPreviewField(
                            title: 'State',
                            value: '${viewprofile!.data!.locationdetails!.state}',
                          ),
                          // NewPreviewField(
                          //   title: 'Pincode',
                          //   value: '${userDetails!.userDetails.pincode}',
                          // ),
                          SizedBox(
                            height: 10,
                          ),

          //                 Align(
          //                   alignment: Alignment.centerRight,
          //                   child: GestureDetector(
          //                     onTap: () {
          //                        Navigator.push(
          //   context,
          //   MaterialPageRoute(
          //     builder: (context) => WebViewLoader(
          //       loadUrl: helpsupport,
          //       isBottomMenu: false,
          //     ),
          //   ),
          // );
          //                     },
          //                     child: Text("Need help? Contact Support",style: GoogleFonts.nunito(
          //                             fontWeight: FontWeight.w600,
          //                             fontSize: 12,
          //                             color: AppColors.secondary_color,
          //                             decoration: TextDecoration.underline
          //                           )),
          //                   ),
          //                 ),
                          
                
                        // SvgPicture.asset('assets/login_bg1.svg'),
                        ],
                      ),
                    ),
                    
                              InkWell(
                      onTap: () async {
                             if (widget.propertyCatyegory == "Commercial") {
                            showModalBottomSheet(
                              backgroundColor: Colors.transparent,
                              context: context,
                              isScrollControlled: true,
                              isDismissible: false,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(0.0)),
                              ),
                              builder: (BuildContext context) {
                                return CommercialVerifyForm(
                                  propertyId: widget.propertyId,
                                  isResubmit: widget.isResubmit,
                                  userId: viewprofile!.data!.userdetails!.id!,
                                  savedVerification: savedverification != null
                                      ? savedverification
                                      : null,
                                  resubmitCount: widget.resubmitCount,
                                  onReSubmitCalculation:()=> widget.isResubmit! ? widget.onResubmitCalculation!() : null,
                                  commercial: savedVerificationData!.commercial != null
                                      ? savedVerificationData!.commercial
                                      : null,
                                );
                              },
                            );
                            //CommercialVerifyForm()
                          } else {
                            showModalBottomSheet(
                              backgroundColor: Colors.transparent,
                              context: context,
                              isScrollControlled: true,
                              isDismissible: false,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(0.0)),
                              ),
                              builder: (BuildContext context) {
                                return VerifyPreview(
                                  category: widget.propertyCatyegory,
                                  isResubmit: widget.isResubmit,
                                  ishandleShow: false,
                                  isFreeze: false,
                                  isHighlight: true,
                                  propertyroomCategry:
                                      widget.propertyRoomcategory ?? null,
                                  // onPress: () {
                                  //   _agreeBottomModel(context);
                                  // },
                                  propertyId: widget.propertyId,
                                  userId: viewprofile!.data!.userdetails!.id!,
                                  savedVerification: savedverification != null
                                      ? savedverification
                                      : null,
                                  resubmitCount: widget.resubmitCount,
                                  onReSubmitCalculation:()=> widget.isResubmit! ? widget.onResubmitCalculation!() : null,
                                  savedVerificationData: savedVerificationData != null
                                      ? savedVerificationData
                                      : null,
                                );
                              },
                            );
                          }
                      },
                      child: Card(
                        elevation: 10.0,
                        child: Container(
                  height: 53,
                  width: 140,
                  padding: EdgeInsets.symmetric(horizontal: 25, vertical: 0),
                 decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            color:  const Color(0XFFFF9E14),
            border: Border.all(color:  
             Color(0XFFFF9E14), width: 2.0),
             boxShadow:  [
            BoxShadow(
                color: Colors.black.withOpacity(0.3), blurRadius: 1)
             ]
                  ),
                  
                  child: Center(
                    child: Text(
                      'Continue',
                      style:GoogleFonts.nunito(
                  fontSize: 18,
                  color: 
             Colors.white,
                  fontWeight: FontWeight.w700,
            )
                    ),
                  ),
                ),
                      ),
                    ),
                    // SingleButton(
                    //     title: "Next",
                    //     onPress: () {
                    //       if (widget.propertyCatyegory == "Commercial") {
                    //         showModalBottomSheet(
                    //           backgroundColor: Colors.transparent,
                    //           context: context,
                    //           isScrollControlled: true,
                    //           isDismissible: false,
                    //           shape: const RoundedRectangleBorder(
                    //             borderRadius: BorderRadius.vertical(
                    //                 top: Radius.circular(0.0)),
                    //           ),
                    //           builder: (BuildContext context) {
                    //             return CommercialVerifyForm(
                    //               propertyId: widget.propertyId,
                    //               isResubmit: widget.isResubmit,
                    //               userId: userDetails!.userDetails.id!,
                    //               savedVerification: savedverification != null
                    //                   ? savedverification
                    //                   : null,
                    //               resubmitCount: widget.resubmitCount,
                    //               onReSubmitCalculation:()=> widget.isResubmit! ? widget.onResubmitCalculation!() : null,
                    //             );
                    //           },
                    //         );
                    //         //CommercialVerifyForm()
                    //       } else {
                    //         showModalBottomSheet(
                    //           backgroundColor: Colors.transparent,
                    //           context: context,
                    //           isScrollControlled: true,
                    //           isDismissible: false,
                    //           shape: const RoundedRectangleBorder(
                    //             borderRadius: BorderRadius.vertical(
                    //                 top: Radius.circular(0.0)),
                    //           ),
                    //           builder: (BuildContext context) {
                    //             return VerifyPreview(
                    //               category: widget.propertyCatyegory,
                    //               isResubmit: widget.isResubmit,
                    //               ishandleShow: false,
                    //               isFreeze: false,
                    //               isHighlight: true,
                    //               propertyroomCategry:
                    //                   widget.propertyRoomcategory ?? null,
                    //               // onPress: () {
                    //               //   _agreeBottomModel(context);
                    //               // },
                    //               propertyId: widget.propertyId,
                    //               userId: userDetails!.userDetails.id!,
                    //               savedVerification: savedverification != null
                    //                   ? savedverification
                    //                   : null,
                    //               resubmitCount: widget.resubmitCount,
                    //               onReSubmitCalculation:()=> widget.isResubmit! ? widget.onResubmitCalculation!() : null,
                    //             );
                    //           },
                    //         );
                    //       }
                    //     })
                  ],
                ),
        ),

        // Positioned(
        //   bottom: 0,
        //   left: MediaQuery.of(context).size.width * 0.35,
        //   child: InkWell(
        //               onTap: () async {
        //                      if (widget.propertyCatyegory == "Commercial") {
        //                     showModalBottomSheet(
        //                       backgroundColor: Colors.transparent,
        //                       context: context,
        //                       isScrollControlled: true,
        //                       isDismissible: false,
        //                       shape: const RoundedRectangleBorder(
        //                         borderRadius: BorderRadius.vertical(
        //                             top: Radius.circular(0.0)),
        //                       ),
        //                       builder: (BuildContext context) {
        //                         return CommercialVerifyForm(
        //                           propertyId: widget.propertyId,
        //                           isResubmit: widget.isResubmit,
        //                           userId: userDetails!.userDetails.id!,
        //                           savedVerification: savedverification != null
        //                               ? savedverification
        //                               : null,
        //                           resubmitCount: widget.resubmitCount,
        //                           onReSubmitCalculation:()=> widget.isResubmit! ? widget.onResubmitCalculation!() : null,
        //                         );
        //                       },
        //                     );
        //                     //CommercialVerifyForm()
        //                   } else {
        //                     showModalBottomSheet(
        //                       backgroundColor: Colors.transparent,
        //                       context: context,
        //                       isScrollControlled: true,
        //                       isDismissible: false,
        //                       shape: const RoundedRectangleBorder(
        //                         borderRadius: BorderRadius.vertical(
        //                             top: Radius.circular(0.0)),
        //                       ),
        //                       builder: (BuildContext context) {
        //                         return VerifyPreview(
        //                           category: widget.propertyCatyegory,
        //                           isResubmit: widget.isResubmit,
        //                           ishandleShow: false,
        //                           isFreeze: false,
        //                           isHighlight: true,
        //                           propertyroomCategry:
        //                               widget.propertyRoomcategory ?? null,
        //                           // onPress: () {
        //                           //   _agreeBottomModel(context);
        //                           // },
        //                           propertyId: widget.propertyId,
        //                           userId: userDetails!.userDetails.id!,
        //                           savedVerification: savedverification != null
        //                               ? savedverification
        //                               : null,
        //                           resubmitCount: widget.resubmitCount,
        //                           onReSubmitCalculation:()=> widget.isResubmit! ? widget.onResubmitCalculation!() : null,
        //                         );
        //                       },
        //                     );
        //                   }
        //               },
        //               child: Card(
        //                 elevation: 10.0,
        //                 child: Container(
        //           height: 53,
        //           width: 130,
        //           padding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        //          decoration: BoxDecoration(
        //     borderRadius: const BorderRadius.all(Radius.circular(8)),
        //     color:  const Color(0XFFFF9E14),
        //     border: Border.all(color:  
        //      Color(0XFFFF9E14), width: 2.0),
        //      boxShadow:  [
        //     BoxShadow(
        //         color: Colors.black.withOpacity(0.3), blurRadius: 1)
        //      ]
        //           ),
                  
        //           child: Center(
        //             child: Text(
        //               'Continue',
        //               style:GoogleFonts.nunito(
        //           fontSize: 18,
        //           color: 
        //      Colors.white,
        //           fontWeight: FontWeight.w700,
        //     )
        //             ),
        //           ),
        //         ),
        //               ),
        //             ),
        // ),
       
        Positioned(
          top: 5,
          left: MediaQuery.of(context).size.width * 0.35,
          child: 
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.grey.withOpacity(0.75),
            child: CircleAvatar(
              radius: 35,
              backgroundColor: AppColors.secondary_color.withOpacity(0.8),
              // backgroundImage: CachedNetworkImageProvider(url),
              child: ClipOval(
        child:
             isLoading
                    ? Center(
                        child: SizedBox.shrink()
                      )
                    : CachedNetworkImage(
          fit: BoxFit.cover,
          width: 73,
          height: 73,
          imageUrl:
              "${viewprofile!.data!.userdetails!.profileImages}?v=${DateTime.now().millisecondsSinceEpoch}",
          errorWidget: (context, url, error) =>     CircleAvatar(
                                radius: 58,
                                //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                                backgroundImage:  AssetImage('assets/guest_profile.png') as ImageProvider
                              ),
        ),
      ),
              // ClipRRect(
              //   borderRadius: BorderRadius.circular(45),
                // child: isLoading
                //     ? Center(
                //         child: SizedBox.shrink()
                //       )
                //     : CachedNetworkImage(
              //           imageUrl:
              //               "${viewprofile!.data!.userdetails!.profileImages ?? ""}",
              //           fit: BoxFit.fitWidth,
              //           errorWidget: (context, url, error) => Icon(
              //             Icons.person,
              //             color: Colors.white,
              //           ),
              //         ),
              // ),
            ),
          ),
        ),
      ],
    );
  }
}

class CustomNewAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final double percentValue;
  final String loaderText;

  const CustomNewAppBar(
      {super.key,
      required this.title,
      required this.percentValue,
      required this.loaderText});
  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: InkWell(
        onTap: () {
          Navigator.pop(context);
        },
        child: Icon(
          Icons.arrow_back,
          color: Colors.white,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircularPercentIndicator(
            radius: 20.0,
            lineWidth: 4.0,
            percent: percentValue, // 1/2 screens completed
            center: Text(loaderText, style: TextStyle(color: Colors.white)),
            progressColor: Colors.white,

            backgroundColor: Colors.black.withOpacity(0.2),
            circularStrokeCap: CircularStrokeCap.round,
          ),
        ),
      ],
      backgroundColor: AppColors.secondary_color,
      title: Text(
        title,
        style: GoogleFonts.nunito(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Color.fromRGBO(255, 255, 255, 1)),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(70);
}
