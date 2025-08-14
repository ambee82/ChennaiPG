
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:who_we/utils/appbarUtils.dart';

class HoveeRentWorksVideo extends StatefulWidget {
  final String videoUrl;
  const HoveeRentWorksVideo({super.key, required this.videoUrl});

  @override
  State<HoveeRentWorksVideo> createState() => _HoveeRentWorksVideoState();
}

class _HoveeRentWorksVideoState extends State<HoveeRentWorksVideo> {

   VideoPlayerController? _controller;

   @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initializeVideoPlayer();
  }


   void initializeVideoPlayer() {
    //if (splashList.isNotEmpty) {
      _controller?.dispose();

      _controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.videoUrl),
          videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true))
        ..initialize().then((_) {
          setState(() {
            _controller?.play();
            _controller?.setLooping(true);
            _controller?.setVolume(0);
            _controller?.setPlaybackSpeed(0.5);
          });
        }).catchError((error) {
          print('Error initializing video: $error');
        });
   // }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: CustomAppBarHeader(),
        body: 
            Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.of(context).size.width * .060,
                  vertical: MediaQuery.of(context).size.width * .08,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      ClipRRect(
                        child: Container(
                         height: MediaQuery.of(context).size.height * 0.8,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.grey.withOpacity(0.5),
                            ),
                          ),
                          child: ClipRRect(
                            child: _controller != null &&
                                    _controller!.value.isInitialized
                                ? VideoPlayer(_controller!)
                                : Center(
                                    child: CircularProgressIndicator(),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}