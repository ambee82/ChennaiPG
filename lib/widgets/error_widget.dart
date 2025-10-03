import 'package:flutter/material.dart';

class CustomFlutterErrorWidget extends StatelessWidget {
  const CustomFlutterErrorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image(
            image:
                AssetImage("assets/logo/No_Verification_Found_Image_app.png"),
            height: 100.0,
          ),
          SizedBox(height: 20.0),
          Text(
            "Network may be slow. Please try again.",
            style: TextStyle(fontSize: 16.0),
          ),
        ],
      ),
    );
  }
}
