import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:who_we/utils/keyboardActionUtils.dart';
import 'package:who_we/utils/no_leading_space_formatter.dart';

class InputTextField extends StatefulWidget {
  final String hintText;
  final TextInputType keyboardType;
  final Widget? prefixIcon;
  final TextEditingController controller;
  final String? prefixtext;
  final int? maxlines;
  final int? maxLength;
  final String? surfixText;
  final bool? readOnly;
  final VoidCallback? onTap;
  final bool prefix;
  final List<String>? units;
  final ValueChanged<String?>? onUnitChanged;
  final String? selectedUnit;
  final String? placeholder;
  final bool? doNotAllowSpecialChars;
  final bool? onlyNumbers;
  final bool? numberWithFullStop;
  final bool? currentLocation;

  const InputTextField({
    super.key,
    required this.hintText,
    required this.keyboardType,
    required this.controller,
    this.prefixtext,
    required this.prefix,
    this.prefixIcon,
    this.maxlines,
    this.maxLength,
    this.surfixText,
    this.readOnly,
    this.onTap,
    this.units,
    this.onUnitChanged,
    this.selectedUnit,
    this.placeholder,
    this.doNotAllowSpecialChars,
    this.onlyNumbers,
    this.numberWithFullStop,
    this.currentLocation,
  });

  @override
  State<InputTextField> createState() => _InputTextFieldState();
}

class _InputTextFieldState extends State<InputTextField> {
  FocusNode _focusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: MediaQuery.sizeOf(context).height * 0.01),
      child: KeyboardActions(
        disableScroll: true,
        config: KeyboardActionsUtils.getKeyboardActionsConfig(
            _focusNode, widget.keyboardType),
        child: TextFormField(
            focusNode: _focusNode,
            textInputAction: TextInputAction.done,
            onTap: widget.onTap ?? null,
            maxLength: widget.maxLength ?? null,
            maxLines: widget.maxlines,
            readOnly: widget.readOnly ?? false,
            inputFormatters: [
              if (widget.doNotAllowSpecialChars ?? false)
                FilteringTextInputFormatter.allow(
                    RegExp(r"[a-zA-Z0-9\s@&_,-\.']")),
              if (widget.onlyNumbers ?? false)
                FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
              if (widget.numberWithFullStop ?? false)
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              NoLeadingSpaceFormatter()
            ],
            style: GoogleFonts.nunito(
                color: Colors.black, fontSize: 16, fontWeight: FontWeight.w500),
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            decoration: InputDecoration(
              prefixStyle: GoogleFonts.nunito(
                  fontSize: 15,
                  color: Colors.black,
                  fontWeight: FontWeight.w600),
              suffixStyle: GoogleFonts.nunito(
                  fontSize: 15,
                  color: Colors.black,
                  fontWeight: FontWeight.w600),
              counterText: "",
              contentPadding: EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: MediaQuery.sizeOf(context).width * 0.03),
              prefixIcon: widget.prefixIcon ?? null,
              prefixText: widget.prefix ? widget.prefixtext : null,
              suffixText: widget.surfixText ?? null,
              suffixIcon: (widget.units != null && widget.units!.length > 1)
                  ? DropdownButton<String>(
                      value: widget.selectedUnit,
                      onChanged: widget.onUnitChanged,
                      items: widget.units!
                          .map<DropdownMenuItem<String>>(
                            (String value) => DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                      underline: Container(), // Remove underline
                    )
                  : (widget.units != null && widget.units!.isNotEmpty)
                      ? Padding(
                          padding: const EdgeInsets.only(right: 8.0, top: 8),
                          child: Text(
                            widget.selectedUnit ?? '',
                            style: GoogleFonts.nunito(
                              fontSize: 15,
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : null,

              // hintStyle: GoogleFonts.nunito(
              //     color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w500),
              hintText: widget.placeholder ?? "Enter here...",
              hintStyle: GoogleFonts.nunito(
                color: Colors.grey.shade500,
                fontSize: 16,
                fontWeight: FontWeight.w300,
              ),
              filled: true,
              fillColor: Colors.white,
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
                borderSide:
                    const BorderSide(color: Color(0XFFC7D5FF), width: 2),
              ),
            )),
      ),
    );
  }
}
