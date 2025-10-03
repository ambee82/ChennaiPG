import 'package:flutter/material.dart';

class CustomImage extends StatelessWidget {
  final double width;
  final double height;
  final String assetPath;

  const CustomImage({
    Key? key,
    this.assetPath = 'assets/chennai_pg.png',
    this.width = 70,
    this.height = 70,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
    );
  }
}
