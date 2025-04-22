import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/utils/app_theme.dart';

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
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          width: MediaQuery.sizeOf(context).width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Color(0xffD9D9D9).withOpacity(0.3),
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
