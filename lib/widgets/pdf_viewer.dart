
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