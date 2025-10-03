import 'package:flutter/material.dart';
import 'package:panorama_viewer/panorama_viewer.dart';

class Image360View extends StatefulWidget {
  const Image360View({super.key, required this.imageFile});

  final String imageFile;

  @override
  State<Image360View> createState() => _Image360ViewState();
}

class _Image360ViewState extends State<Image360View> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          '360 Image Preview',
          style: TextStyle(fontSize: 17),
        ),
        leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios)),
      ),
      //body: CameraPage(),
      body: Center(
        child: PanoramaViewer(
            child: Image.network(
          widget.imageFile,
        )),
      ),
    );
  }
}
