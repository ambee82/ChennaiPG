import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/no_leading_space_formatter.dart';

class NewPreviewField extends StatefulWidget {
  const NewPreviewField({super.key, required this.title, required this.value});

  final String title;
  final String value;

  @override
  State<NewPreviewField> createState() => _NewPreviewFieldState();
}

class _NewPreviewFieldState extends State<NewPreviewField> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 10.0),
          child: Text(
            widget.title,
            maxLines: 2,
            style: AppTextStyles.wowId(),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          width: MediaQuery.sizeOf(context).width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            color: Colors.white,
            border: Border.all(
                color: AppColors.app_primary_color.withOpacity(0.5),
                width: 1.5),
          ),
          child: Text(
            widget.value,
            style: AppTextStyles.inputFormValue,
          ),
        )
      ],
    );
  }
}

class TenancyCustomTextField extends StatelessWidget {
  final String label;
  final bool isMandatory;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;

  const TenancyCustomTextField({
    Key? key,
    required this.label,
    required this.controller,
    this.isMandatory = false,
    this.keyboardType = TextInputType.text,
    this.readOnly = false,
    this.onTap,
    this.inputFormatters,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(
          height: 6,
        ),
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black),
            ),
            if (isMandatory)
              const Text(
                " *",
                style: TextStyle(color: Colors.red, fontSize: 14),
              ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          onTap: onTap,
          inputFormatters: [...?inputFormatters, NoLeadingSpaceFormatter()],
          decoration: InputDecoration(
            hintText: 'Enter your $label',
            contentPadding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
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
            fillColor: Colors.white,
            filled: true,
          ),
        ),
      ],
    );
  }
}
