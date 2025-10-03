import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';

// ignore: must_be_immutable
class CustomButtons extends StatefulWidget {
  String title;
  bool buttonTypeOutline;
  bool borderPriColor;
  bool? secondaryColor;
  Function() onPress;
  bool buttonfullwidth;

  CustomButtons({
    super.key,
    required this.title,
    required this.buttonTypeOutline,
    required this.borderPriColor,
    required this.onPress,
    required this.buttonfullwidth,
    this.secondaryColor,
  });

  @override
  State<CustomButtons> createState() => _CustomButtonsState();
}

class _CustomButtonsState extends State<CustomButtons> {
  bool _isButtonDisabled = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (_isButtonDisabled) return;
        if (mounted)
          setState(() {
            _isButtonDisabled = true;
          });
        widget.onPress();
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted)
            setState(() {
              _isButtonDisabled = false;
            });
        });
      },
      child: Container(
        width: widget.buttonfullwidth ? MediaQuery.of(context).size.width : 294,
        height: 55,
        decoration: BoxDecoration(
            color: _isButtonDisabled
                ? Colors.grey
                : widget.buttonTypeOutline
                    ? Colors.white
                    : widget.secondaryColor != null
                        ? AppColors.app_primary_color
                        : AppColors.primary_color,
            border: Border.all(
              color: widget.buttonTypeOutline && !widget.borderPriColor
                  ? AppColors.primary_color
                  : widget.buttonTypeOutline && widget.borderPriColor
                      ? AppColors.primary_color
                      : widget.secondaryColor != null
                          ? AppColors.app_primary_color
                          : Colors.white, // Border color
              // width: 2.0, // Border width
            ),
            borderRadius: BorderRadius.circular(8)),
        child: Center(
          child: Text(
            widget.title,
            style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: widget.buttonTypeOutline && !widget.borderPriColor
                    ? AppColors.primary_color
                    : widget.buttonTypeOutline && widget.borderPriColor
                        ? AppColors.primary_color
                        : Colors.white),
          ),
        ),
      ),
    );
  }
}

// class SingleButton extends StatefulWidget {
//   String title;

//   Function() onPress;

//   SingleButton({
//     super.key,
//     required this.title,
//     required this.onPress,
//   });

//   @override
//   State<SingleButton> createState() => _SingleButtonState();
// }

// class _SingleButtonState extends State<SingleButton> {
//    bool _isButtonDisabled = false;
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10.0),
//       child: InkWell(
//         onTap: (){
//             if (_isButtonDisabled) return;
//                setState(() {
//       _isButtonDisabled = true;
//     });
//     widget.onPress();
//         Future.delayed(Duration(seconds: 1), () {
//       setState(() {
//         _isButtonDisabled = false;
//       });
//     });

//         },
//         child: Container(
//           height: 60,
//           padding: EdgeInsets.symmetric(vertical: 12),
//           width: MediaQuery.of(context).size.width,
//           decoration: BoxDecoration(
//               color: AppColors.primary_color,
//               borderRadius: BorderRadius.circular(14)),
//           child: Center(
//             child: Text(
//               widget.title,
//               style: GoogleFonts.nunito(
//                   fontSize: 20,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.white),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

class SingleButton extends StatefulWidget {
  final String title;
  final Function() onPress;

  SingleButton({
    super.key,
    required this.title,
    required this.onPress,
  });

  @override
  State<SingleButton> createState() => _SingleButtonState();
}

class _SingleButtonState extends State<SingleButton> {
  bool _isButtonDisabled = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: InkWell(
        onTap: () {
          if (_isButtonDisabled) return;
          if (mounted)
            setState(() {
              _isButtonDisabled = true;
            });

          // Trigger the actual button action
          widget.onPress();

          // Re-enable the button after a delay
          Future.delayed(const Duration(seconds: 1), () {
            if (mounted)
              setState(() {
                _isButtonDisabled = false;
              });
          });
        },
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(vertical: 12),
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
            color: _isButtonDisabled ? Colors.grey : AppColors.primary_color,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(
              widget.title,
              style: GoogleFonts.nunito(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomButtons1 extends StatefulWidget {
  String title;
  bool buttonTypeOutline;
  bool borderPriColor;
  Function() onPress;
  bool buttonfullwidth;

  CustomButtons1({
    super.key,
    required this.title,
    required this.buttonTypeOutline,
    required this.borderPriColor,
    required this.onPress,
    required this.buttonfullwidth,
  });

  @override
  State<CustomButtons1> createState() => _CustomButtons1State();
}

class _CustomButtons1State extends State<CustomButtons1> {
  bool _isButtonDisabled = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (_isButtonDisabled) return;
        if (mounted)
          setState(() {
            _isButtonDisabled = true;
          });
        widget.onPress();
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted)
            setState(() {
              _isButtonDisabled = false;
            });
        });
      },
      child: Container(
        width: 100,
        height: 55,
        decoration: BoxDecoration(
            color: _isButtonDisabled
                ? Colors.grey
                : widget.buttonTypeOutline
                    ? Colors.white
                    : AppColors.app_primary_color,
            border: Border.all(
              color: widget.buttonTypeOutline && !widget.borderPriColor
                  ? AppColors.app_primary_color
                  : widget.buttonTypeOutline && widget.borderPriColor
                      ? AppColors.app_primary_color
                      : Colors.white, // Border color
              // width: 2.0, // Border width
            ),
            borderRadius: BorderRadius.circular(8)),
        child: Center(
          child: Text(
            widget.title,
            style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: widget.buttonTypeOutline && !widget.borderPriColor
                    ? AppColors.primary_color
                    : widget.buttonTypeOutline && widget.borderPriColor
                        ? AppColors.app_primary_color
                        : Colors.white),
          ),
        ),
      ),
    );
  }
}

class CustomButton extends StatefulWidget {
  String title;
  bool buttonTypeOutline;
  bool borderPriColor;
  Function() onPress;
  bool buttonfullwidth;

  CustomButton({
    super.key,
    required this.title,
    required this.buttonTypeOutline,
    required this.borderPriColor,
    required this.onPress,
    required this.buttonfullwidth,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _isButtonDisabled = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (_isButtonDisabled) return;
        if (mounted)
          setState(() {
            _isButtonDisabled = true;
          });
        widget.onPress();
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted)
            setState(() {
              _isButtonDisabled = false;
            });
        });
      },
      child: Container(
        width: widget.buttonfullwidth ? MediaQuery.of(context).size.width : 100,
        height: 55,
        decoration: BoxDecoration(
            color: _isButtonDisabled
                ? Colors.grey
                : widget.buttonTypeOutline
                    ? Colors.white
                    : AppColors.primary_color,
            border: Border.all(
              color: widget.buttonTypeOutline && !widget.borderPriColor
                  ? AppColors.primary_color
                  : widget.buttonTypeOutline && widget.borderPriColor
                      ? AppColors.primary_color
                      : Colors.white, // Border color
              // width: 2.0, // Border width
            ),
            borderRadius: BorderRadius.circular(8)),
        child: Center(
          child: Text(
            widget.title,
            style: GoogleFonts.nunito(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: widget.buttonTypeOutline && !widget.borderPriColor
                    ? AppColors.primary_color
                    : widget.buttonTypeOutline && widget.borderPriColor
                        ? AppColors.primary_color
                        : Colors.white),
          ),
        ),
      ),
    );
  }
}
