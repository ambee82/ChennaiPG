// import 'dart:async';
// import 'dart:io';

// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:flutter_pdfview/flutter_pdfview.dart';
// import 'package:who_we/utils/appbarUtils.dart';

// class PDFScreen extends StatefulWidget {
//    String? path;

//   PDFScreen({Key? key, this.path}) : super(key: key);

//   _PDFScreenState createState() => _PDFScreenState();
// }

// class _PDFScreenState extends State<PDFScreen> with WidgetsBindingObserver {
//   final Completer<PDFViewController> _controller =
//       Completer<PDFViewController>();
//   int? pages = 0;
//   int? currentPage = 0;
//   bool isReady = false;
//   String errorMessage = '';
//     bool isDownloading = false;
//   String? downloadedFilePath;

//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//   //     if (widget.path != null && widget.path!.startsWith("http")) {
//   //   _downloadAndLoadPDF(widget.path!);
//   // }
//     // createFileOfPdfUrl(widget.path!);
//   }

//   Future<void> _downloadAndLoadPDF(String url) async {
//   setState(() {
//     isDownloading = true;
//   });

//   try {
//     Directory directory = await getApplicationDocumentsDirectory();
//     String filePath = "${directory.path}/downloaded_file.pdf";

//     Dio dio = Dio();
//     await dio.download(url, filePath);

//     setState(() {
//       isDownloading = false;
//       downloadedFilePath = filePath;
//     });

//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Download Complete $filePath")));

//     setState(() {
//       widget.path = filePath;  // Update path to local file
//     });
//   } catch (e) {
//     setState(() {
//       isDownloading = false;
//     });
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Download Failed")));
//   }
// }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CustomAppBarHeader(),
//       body: Stack(
//         children: <Widget>[
//           PDFView(
//             filePath: widget.path,
//             enableSwipe: true,
//             swipeHorizontal: true,
//             autoSpacing: false,
//             pageFling: true,
//             pageSnap: true,
//             defaultPage: currentPage!,
//             fitPolicy: FitPolicy.BOTH,
            
//             preventLinkNavigation:
//                 false, // if set to true the link is handled in flutter
//             backgroundColor: Colors.white,
//             onRender: (_pages) {
//               setState(() {
//                 pages = _pages;
//                 isReady = true;
//               });
//             },
//             onError: (error) {
//               setState(() {
//                 errorMessage = error.toString();
//               });
//               print(error.toString());
//             },
//             onPageError: (page, error) {
//               setState(() {
//                 errorMessage = '$page: ${error.toString()}';
//               });
//               print('$page: ${error.toString()}');
//             },
//             onViewCreated: (PDFViewController pdfViewController) {
//               _controller.complete(pdfViewController);
//             },
//             onLinkHandler: (String? uri) {
//               print('goto uri: $uri');
//             },
//             onPageChanged: (int? page, int? total) {
//               print('page change: ${page ?? 0 + 1}/$total');
//               setState(() {
//                 currentPage = page;
//               });
//             },
//           ),
//           errorMessage.isEmpty
//               ? !isReady
//                   ? Center(
//                       child: CircularProgressIndicator(),
//                     )
//                   : Container()
//               : Center(
//                   child: Text(errorMessage),
//                 )
//         ],
//       ),
//       // floatingActionButton: FloatingActionButton(
//       //   onPressed: () {
//       //    _downloadPDF();
//       //   },
//       //   child: Icon(Icons.download),
//       // ),
//       // floatingActionButton: FutureBuilder<PDFViewController>(
//       //   future: _controller.future,
//       //   builder: (context, AsyncSnapshot<PDFViewController> snapshot) {
//       //     if (snapshot.hasData) {
//       //       return FloatingActionButton.extended(
//       //         label: Text("Go to ${pages! ~/ 2}"),
//       //         onPressed: () async {
//       //           await snapshot.data!.setPage(pages! ~/ 2);
//       //         },
//       //       );
//       //     }

//       //     return Container();
//       //   },
//       // ),
//     );
//   }

//   Future<void> _downloadPDF() async {
//     setState(() {
//       isDownloading = true;
//     });

//     try {
//       String url = widget.path ?? "";
//       Directory directory = await getApplicationDocumentsDirectory();
//       String filePath = "${directory.path}/downloaded_file.pdf";

//       Dio dio = Dio();
//       await dio.download(url, filePath);

//       setState(() {
//         isDownloading = false;
//         downloadedFilePath = filePath;
//       });

//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Download Complete $filePath")));
//     } catch (e) {
//       setState(() {
//         isDownloading = false;
//       });
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Download Failed")));
//     }
//   }
// }


import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_cached_pdfview/flutter_cached_pdfview.dart';

import 'package:who_we/utils/appbarUtils.dart';
import 'package:flutter_media_downloader/flutter_media_downloader.dart';

class PDFScreen extends StatelessWidget {
  const PDFScreen({Key? key, required this.path}) : super(key: key);

  final String path;

  @override
  Widget build(BuildContext context) {
    final _flutterMediaDownloaderPlugin = MediaDownload();
    return Scaffold(
       appBar: CustomAppBarHeader(showDownload: true,onDownload: (){
         _flutterMediaDownloaderPlugin.downloadMedia(context,path);
       },),
      body:  PDF().cachedFromUrl(
        path,
        placeholder: (double progress) => Center(child: Text('$progress %')),
        errorWidget: (dynamic error) => Center(child: Text(error.toString())),
      ),
    );
  }
}