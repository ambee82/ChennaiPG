import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';

class CustomChips extends StatefulWidget {
  final String title;
  final VoidCallback onRemove;
  CustomChips({super.key, required this.title, required this.onRemove});

  @override
  State<CustomChips> createState() => _CustomChipsState();
}

class _CustomChipsState extends State<CustomChips> {
  @override
  Widget build(BuildContext context) {
    return Chip(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      surfaceTintColor: AppColors.secondary_color.withOpacity(0.1),
      backgroundColor: Colors.white,
      label: Text(
        widget.title,
        style: GoogleFonts.nunito(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
      deleteIcon: const Icon(
        Icons.add,
        size: 14,
      ),
      onDeleted: () {
        setState(() {
          // widget.checkLocation!.remove(area);
          widget.onRemove();
        });
      },
    );
  }
}
