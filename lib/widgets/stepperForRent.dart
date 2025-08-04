import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:timelines_plus/timelines_plus.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/stepModal.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/widgets/hovee_rent_works_video.dart';

class HorizontalTimeline extends StatefulWidget {
 final int user;

   HorizontalTimeline({super.key, required this.user});
  @override
  _HorizontalTimelineState createState() => _HorizontalTimelineState();
}

class _HorizontalTimelineState extends State<HorizontalTimeline> {

  late List<StepModal> stepsRent;
  
  int expandedIndex = 0; // Initialize to 0 to expand the first item by default
  ScrollController _scrollController = ScrollController();
  GlobalKey _listKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Scroll to the initial expandedIndex
    _scrollToIndex(expandedIndex);
        stepsRent = [
      StepModal(
        title: 'Registration',
        description: 'Register to access all features and listings.',
        icon: 'assets/Verification_Icon_after_Hover (Stroke).svg',
        stepvalue: 'Step 1',
        videoUrl: 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/720/Big_Buck_Bunny_720_10s_1MB.mp4'
      ),
      StepModal(
        title: widget.user == 0 ? 'Post Property' : widget.user == 1 ? 'Find Property' : 'Find/Post Property',
        description: 'List your property or find your ideal rental.',
        icon: 'assets/My property icon.svg',
        stepvalue: 'Step 2',
        videoUrl: 'https://sample-videos.com/video123/mp4/720/big_buck_bunny_720p_10mb.mp4'
      ),
      StepModal(
        title: 'Verification',
        description: 'Tenants submit it and owners review it.',
        icon: "assets/Verification_icon_before_hover_V2 (1).svg",
        stepvalue: 'Step 3',
        videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/TearsOfSteel.mp4'
      ),
      StepModal(
        title: 'Enrollment',
        description: 'Address queries, finalize terms, and finish enrolling.',
        icon: 'assets/Enrollment_Icon_after_Hover.svg',
        stepvalue: 'Step 4',
        videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4'
      ),
      StepModal(
        title: 'Rating',
        description: 'Every quarter, tenants and owners rate each other.',
        icon: 'assets/Star_Icon_before_Hover (Stroke).svg',
        stepvalue: 'Step 5',
        videoUrl: 'https://download.blender.org/durian/trailer/sintel_trailer-1080p.mp4'
      ),
    ];
  }

  void _scrollToIndex(int index) {
    // Calculate the position to scroll to
    double totalWidth = 0.0;
    for (int i = 0; i < index; i++) {
      totalWidth += MediaQuery.of(context).size.width * 0.25 + 00.0;
    }
    _scrollController.animateTo(
      totalWidth,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
Widget build(BuildContext context) {
  return
  Container(
    height: MediaQuery.of(context).size.height * 0.19,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: FixedTimeline.tileBuilder(
                  direction: Axis.horizontal,
                  builder: TimelineTileBuilder.connected(
                    connectionDirection: ConnectionDirection.before,
                    itemExtentBuilder: (_, __) => 108,
                    contentsAlign: ContentsAlign.basic,
                    oppositeContentsBuilder: (context, index) => GestureDetector(
                      onTap: () {
                         Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HoveeRentWorksVideo(videoUrl: stepsRent[index].videoUrl),
      ),
    );
                      },
                      child: CircleAvatar(
                          radius: 30,
                          backgroundColor: AppColors.secondary_color,
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: SvgPicture.asset(
                              stepsRent[index].icon,
                              height: 25,
                              width: 25,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ),
                    contentsBuilder: (context, index) =>   Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        stepsRent[index].title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                    
                          color: Colors.black,
                        ),
                      ),
                    ),                    
                    connectorBuilder: (_, __, ___) =>
                        const SolidLineConnector(color: Color(0xffbB1B9D2),),
                    indicatorBuilder: (_, __) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: const DotIndicator(
                        color: Color(0xffbB1B9D2),
                      ),
                    ),
                    itemCount: stepsRent.length,
                  ),
                ),
              )
            );
            
}

}
