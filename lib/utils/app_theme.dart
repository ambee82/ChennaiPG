import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';

class AppTextStyles {
  static TextStyle heading18 = GoogleFonts.nunito(
    fontWeight: FontWeight.w600,
    fontSize: 18.px,
    color: Colors.black,
  );

  static TextStyle heading16 = GoogleFonts.nunito(
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: Colors.black,
  );

   static TextStyle customerName = GoogleFonts.nunito(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.black,
  );

  static TextStyle quoteMark = GoogleFonts.nunito(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static TextStyle testimonialContent = GoogleFonts.nunito(
    fontSize: 12,
    fontWeight: FontWeight.w300,
    color: Colors.black,
  );

   static TextStyle stepTitle = GoogleFonts.nunito(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: Colors.black,
  );

  static TextStyle stepValue = GoogleFonts.nunito(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Colors.black,
  );

  static TextStyle properptyName = GoogleFonts.nunito(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: Colors.black,
  );

  static TextStyle properptyType = GoogleFonts.nunito(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Colors.black,
  );

  static TextStyle rentAmount = GoogleFonts.nunito(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.secondary_color,
  );

  static TextStyle perMonth = GoogleFonts.nunito(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: Colors.black,
  );

  static TextStyle propertySize = GoogleFonts.nunito(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: Colors.black,
  );

  static TextStyle propertyAddress = GoogleFonts.nunito(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Colors.black,
  );

  static TextStyle buttonText = GoogleFonts.nunito(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Colors.white,
  );

  static TextStyle propertyCategory= GoogleFonts.nunito(
    color: Colors.white,
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  static TextStyle optionLabel = GoogleFonts.nunito(
  fontSize: 12,
  fontWeight: FontWeight.w700,
  color: Colors.black,
);

  static TextStyle userName({Color color = Colors.black, double size = 18}) =>
      GoogleFonts.nunito(
        fontWeight: FontWeight.w800,
        fontSize: size,
        color: color,
      );

  static TextStyle wowId({
    Color color = Colors.black,
    double size = 12,
    FontWeight weight = FontWeight.w600,
  }) =>
      GoogleFonts.nunito(
        fontWeight: weight,
        fontSize: size,
        color: color,
      );

  static TextStyle subPlanName({
    Color color = const Color(0xFFCD7F32),
    double size = 14,
  }) =>
      GoogleFonts.nunito(
        fontWeight: FontWeight.w700,
        fontSize: size,
        color: color,
      );

       static TextStyle heading18BlackBold = GoogleFonts.nunito(
    fontSize: 18,
    color: Colors.black,
    fontWeight: FontWeight.w700,
  );

  static TextStyle heading16BlackMedium = GoogleFonts.nunito(
    fontSize: 16,
    color: Colors.black,
    fontWeight: FontWeight.w500,
  );

  static TextStyle heading14BlackMedium = GoogleFonts.nunito(
    fontSize: 14,
    color: Colors.black,
    fontWeight: FontWeight.w500,
  );

  static TextStyle paragraph14Black = GoogleFonts.nunito(
    fontSize: 14,
    color: Colors.black,
    fontWeight: FontWeight.w400,
  );

  static TextStyle rentText = GoogleFonts.nunito(
    fontSize: 14,
    color:AppColors.secondary_color, // replace with AppColors.secondary_color
    fontWeight: FontWeight.w700,
  );

  static TextStyle buttonWhite16Bold = GoogleFonts.nunito(
    fontSize: 16,
    color: Colors.white,
    fontWeight: FontWeight.w700,
  );

  static TextStyle iconTextStyle = GoogleFonts.nunito(
    fontSize: 16,
    color: Colors.black,
    fontWeight: FontWeight.w400,
  );

 static TextStyle rentLabel = GoogleFonts.nunito(
  fontSize: 15.0,
  fontWeight: FontWeight.w600,
  color: Colors.black,
);

static TextStyle rentWhite = GoogleFonts.nunito(
  fontSize: 12.0,
  fontWeight: FontWeight.w600,
  color: Colors.white,
);
 
 static TextStyle depositText = GoogleFonts.nunito(
  fontSize: 14.0,
  fontWeight: FontWeight.w600,
  color: Colors.black,
);

static TextStyle submissionMessage = GoogleFonts.nunito(
  fontWeight: FontWeight.w500,
  fontSize: 20.px, // use 20.px if you're using a custom extension
  color: Colors.black,
);

static TextStyle headingLarge = GoogleFonts.nunito(
    fontWeight: FontWeight.w500,
    fontSize: 24.0, // or 24.px if using extension
    color: Colors.black,
  );

  static TextStyle headingMedium = GoogleFonts.nunito(
    fontWeight: FontWeight.w500,
    fontSize: 20.0,
    color: Colors.black,
  );

  static TextStyle noteGrey16 = GoogleFonts.nunito(
    fontWeight: FontWeight.w400,
    fontSize: 13.0,
    color: Colors.grey,
  );

  static TextStyle noteGrey14 = GoogleFonts.nunito(
    fontWeight: FontWeight.w400,
    fontSize: 14.0,
    color: Colors.grey,
  );

  static TextStyle white16Regular = GoogleFonts.nunito(
  fontSize: 16.0,
  color: Colors.white,
  fontWeight: FontWeight.w400,
);

static TextStyle white16Bold = GoogleFonts.nunito(
  fontSize: 16.0,
  color: Colors.white,
  fontWeight: FontWeight.w700,
);

static TextStyle noteWhite14 = GoogleFonts.nunito(
    fontWeight: FontWeight.w400,
    fontSize: 14.0,
    color: Colors.white,
  );


 static TextStyle loginTitle = GoogleFonts.nunito(
    fontSize: 20,
    fontWeight: FontWeight.w400,
    color: Colors.white,
  );

  static TextStyle signTitle = GoogleFonts.nunito(
    fontSize: 20,
    fontWeight: FontWeight.w400,
    color: Color(0xFF000000).withOpacity(0.3),
  );

   static TextStyle inputForm = GoogleFonts.nunito(
    fontSize: 16.0,
    fontWeight: FontWeight.w600,
    color: Color(0XFF333333),
  );
   static TextStyle inputForm1 = GoogleFonts.nunito(
    fontSize: 18.0,
    fontWeight: FontWeight.w600,
    color: Color(0XFF333333),
  );

  static TextStyle remberMeText = GoogleFonts.nunito(
    fontSize: 13.0,
    color: Color(0XFF3659D7),
    decoration: TextDecoration.none,
  );

  static TextStyle regWith = GoogleFonts.nunito(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: Colors.black.withOpacity(0.5),
  );

   static TextStyle loginWith = GoogleFonts.nunito(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.secondary_color,
  );

  static TextStyle greyText = GoogleFonts.nunito(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: Colors.grey,
    decoration: TextDecoration.underline,
   // height: 1.7,
  );

  static TextStyle selectRole = GoogleFonts.nunito(
    fontWeight: FontWeight.w500,
    fontSize: 20,
    color: Colors.black,
  );

  static TextStyle tenant = GoogleFonts.nunito(
    fontWeight: FontWeight.w500,
    fontSize: 20.sp,
    color: AppColors.secondary_color,
  );

    static TextStyle owner = GoogleFonts.nunito(
    fontWeight: FontWeight.w500,
    fontSize: 20.sp,
    color: AppColors.primary_color,
  );

   static TextStyle notes = GoogleFonts.nunito(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Colors.black.withOpacity(0.5),
  );

    static TextStyle locationHome = GoogleFonts.nunito(
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: AppColors.secondary_color,
  );

  static TextStyle homeHeading = GoogleFonts.nunito(
    fontWeight: FontWeight.w600,
    fontSize: 18.px,
    color: Colors.black,
  );

  static TextStyle inputFormValue = GoogleFonts.nunito(
  fontSize: 14.sp,
  fontWeight: FontWeight.w500,
  color: Color.fromRGBO(149, 152, 154, 1),
);

static TextStyle dropDownValue() {
  return GoogleFonts.nunito(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: Colors.black,
  );
}


  static TextStyle propertyIndex= GoogleFonts.nunito(
    color: Colors.white,
    fontSize: 15,
    fontWeight: FontWeight.w500,
  );

  static TextStyle subscriptionTitle = GoogleFonts.nunito(
    fontWeight: FontWeight.w600,
    fontSize: 20.px,
    color: AppColors.secondary_color,
  );

  static TextStyle subscriptionTitle1 = GoogleFonts.nunito(
    fontWeight: FontWeight.w600,
    fontSize: 20.px,
    color: Colors.black,
  );


static TextStyle subscriptionHeading = GoogleFonts.nunito(
    fontSize: 14.px,
    fontWeight: FontWeight.w500,
    color: Colors.black.withOpacity(.50),
  );

  static TextStyle planName =GoogleFonts.nunito(
    fontSize: 20.px,
    fontWeight: FontWeight.w500,
    color: Colors.black
                                                      .withOpacity(0.5),
  );

  static TextStyle planPrice =GoogleFonts.nunito(
    fontSize: 20.px,
    fontWeight: FontWeight.w500,
    color: Colors.black
                                                    .withOpacity(0.8),
  );

    static TextStyle features = GoogleFonts.nunito(
    fontWeight: FontWeight.w600,
    fontSize: 15.px,
    color: Colors.black
                                                            .withOpacity(0.6)
  );

  static TextStyle btnColor =GoogleFonts.nunito(
    fontSize: 20.px,
    fontWeight: FontWeight.w500,
    color: Colors.white
                        ,
  );

  static TextStyle resubmitText = GoogleFonts.nunito(
  fontSize: 14.0,
  fontWeight: FontWeight.w600,
  color: Colors.grey,
);


 static TextStyle queryText({Color color = Colors.black, double size = 20}) =>
      GoogleFonts.nunito(
        fontWeight: FontWeight.w800,
        fontSize: size,
        color: color,
      );

      static TextStyle rejectReasonText = GoogleFonts.nunito(
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: Colors.black
                                                              .withOpacity(
                                                                  0.5),
  );

    static TextStyle senderdateText = GoogleFonts.nunito(
    fontSize: 12,
    color: Colors.grey,
  );

   static TextStyle userDetails = GoogleFonts.nunito(
    fontWeight: FontWeight.w800,
    color: Colors.black
                                                              .withOpacity(
                                                                  0.5),
  );

  static TextStyle tenate = GoogleFonts.nunito(
    fontWeight: FontWeight.w700,
    fontSize: 13.0,
    color: Colors.white,
  );

   static TextStyle dialogTitle = GoogleFonts.nunito(
    fontSize: 20,
    fontWeight: FontWeight.w400,
    color: Color(0xFF000000)
  );

   static TextStyle dialogBtnName = GoogleFonts.nunito(
    fontWeight: FontWeight.w700,
    fontSize: 20,
    color: Colors.white,
  );

  static TextStyle status = GoogleFonts.nunito(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.secondary_color,
  );

    static TextStyle isMandatory= GoogleFonts.nunito(
    color: Colors.red,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );
}
