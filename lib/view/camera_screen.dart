// import 'dart:io';
// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:path/path.dart';
//
// class CameraCaptureScreen extends StatefulWidget {
//   final Function(File) onImageCaptured;
//
//   const CameraCaptureScreen({Key? key, required this.onImageCaptured})
//       : super(key: key);
//
//   @override
//   State<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
// }
//
// class _CameraCaptureScreenState extends State<CameraCaptureScreen> {
//   CameraController? _controller;
//   bool _isInitialized = false;
//   String? _errorMessage;
//
//   @override
//   void initState() {
//     super.initState();
//     _initCamera();
//   }
//
//   Future<void> _initCamera() async {
//     try {
//       print('Getting available cameras...');
//       final cameras = await availableCameras();
//
//       if (cameras.isEmpty) {
//         setState(() {
//           _errorMessage = 'No cameras found on this device';
//         });
//         return;
//       }
//
//       final camera = cameras.first;
//       final controller = CameraController(
//         camera,
//         ResolutionPreset.medium,
//         enableAudio: false,
//       );
//
//       await controller.initialize();
//
//       if (!mounted) return;
//
//       // Allow some time for preview to settle
//       await Future.delayed(const Duration(milliseconds: 300));
//
//       setState(() {
//         _controller = controller;
//         _isInitialized = true;
//       });
//     } catch (e) {
//       print('Camera initialization error: $e');
//       if (!mounted) return;
//       setState(() {
//         _errorMessage = 'Failed to initialize camera: $e';
//       });
//     }
//   }
//
//   Future<void> _takePicture(BuildContext context) async {
//     // Local reference to avoid _controller! crash
//     final controller = _controller;
//
//     if (controller == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Camera controller is not ready')),
//       );
//       return;
//     }
//
//     // Make sure camera is initialized
//     if (!controller.value.isInitialized) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Camera is not initialized yet')),
//       );
//       return;
//     }
//
//     // Prevent multiple captures
//     if (controller.value.isTakingPicture) return;
//
//     try {
//       // Take the picture safely
//       final XFile? picture = await controller.takePicture();
//
//       // Extra null safety
//       if (picture == null || picture.path.isEmpty) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Failed to capture image. Try again.')),
//         );
//         return;
//       }
//
//       // Save image to app documents
//       final directory = await getApplicationDocumentsDirectory();
//       final filePath = join(directory.path, '${DateTime.now().millisecondsSinceEpoch}.jpg');
//       final File imageFile = await File(picture.path).copy(filePath);
//
//       if (!mounted) return;
//       widget.onImageCaptured(imageFile);
//
//       Navigator.of(context).pop();
//     } catch (e) {
//       print('Error taking picture: $e');
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to capture image: $e')),
//       );
//     }
//   }
//
//
//   @override
//   void dispose() {
//     _controller?.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_errorMessage != null) {
//       return Scaffold(
//         backgroundColor: Colors.black,
//         appBar: AppBar(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           leading: IconButton(
//             icon: const Icon(Icons.close, color: Colors.white),
//             onPressed: () => Navigator.of(context).pop(),
//           ),
//         ),
//         body: Center(
//           child: Text(_errorMessage!, style: const TextStyle(color: Colors.white)),
//         ),
//       );
//     }
//
//     if (!_isInitialized || _controller == null) {
//       return Scaffold(
//         backgroundColor: Colors.black,
//         appBar: AppBar(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           leading: IconButton(
//             icon: const Icon(Icons.close, color: Colors.white),
//             onPressed: () => Navigator.of(context).pop(),
//           ),
//         ),
//         body: const Center(
//           child: CircularProgressIndicator(color: Colors.white),
//         ),
//       );
//     }
//
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Stack(
//         children: [
//           Positioned.fill(
//             child: CameraPreview(_controller!),
//           ),
//           SafeArea(
//             child: Align(
//               alignment: Alignment.topLeft,
//               child: IconButton(
//                 icon: const Icon(Icons.close, color: Colors.white, size: 30),
//                 onPressed: () => Navigator.of(context).pop(),
//               ),
//             ),
//           ),
//           Align(
//             alignment: Alignment.bottomCenter,
//             child: Padding(
//               padding: const EdgeInsets.only(bottom: 40),
//               child: GestureDetector(
//                 onTap: () => _takePicture(context),
//                 child: Container(
//                   height: 70,
//                   width: 70,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: Colors.white,
//                     border: Border.all(color: Colors.white, width: 4),
//                   ),
//                   child: const Icon(Icons.camera_alt, color: Colors.black, size: 35),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
