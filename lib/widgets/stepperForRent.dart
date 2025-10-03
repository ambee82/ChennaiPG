import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:timelines_plus/timelines_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/stepModal.dart';
import 'package:who_we/widgets/hovee_rent_works_video.dart';

class HorizontalTimeline extends StatefulWidget {
  final int user;

  HorizontalTimeline({super.key, required this.user});

  @override
  _HorizontalTimelineState createState() => _HorizontalTimelineState();
}

class _HorizontalTimelineState extends State<HorizontalTimeline> {
  late List<StepModal> stepsRent;

  int expandedIndex = 0;
  ScrollController _scrollController = ScrollController();
  GlobalKey _listKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToIndex(expandedIndex);
    });
    stepsRent = [
      StepModal(
          title: 'Login',
          description: 'Register to access all features and listings.',
          icon: 'assets/Verification_Icon_after_Hover (Stroke).svg',
          stepvalue: 'Step 1',
          videoUrl:
              'https://hoveerent.com/api/public/youtube/hovee_rent_step1.mp4'),
      StepModal(
          title: widget.user == 0
              ? 'Post PG'
              : widget.user == 1
                  ? 'Find PG'
                  : 'Find/Post PG',
          description: 'List your property or find your ideal rental.',
          icon: 'assets/My property icon.svg',
          stepvalue: 'Step 2',
          videoUrl: widget.user == 0
              ? 'https://hoveerent.com/api/public/youtube/step-2_Owner_postproperty.mp4'
              : 'https://hoveerent.com/api/public/youtube/step-2&3Tenant_Findproperty&Verification.mp4'),
      StepModal(
          title: 'Enquiry',
          description: 'Tenants submit it and owners review it.',
          icon: "assets/Verification_icon_before_hover_V2 (1).svg",
          stepvalue: 'Step 3',
          videoUrl: widget.user == 0
              ? 'https://hoveerent.com/api/public/youtube/step-3&4_Owner_Verification&Enrollment.mp4'
              : 'https://hoveerent.com/api/public/youtube/step-2&3Tenant_Findproperty&Verification.mp4'),
      // StepModal(
      //     title: 'Enrollment',
      //     description: 'Address queries, finalize terms, and finish enrolling.',
      //     icon: 'assets/Enrollment_Icon_after_Hover.svg',
      //     stepvalue: 'Step 4',
      //     videoUrl: widget.user == 0
      //         ? 'https://hoveerent.com/api/public/youtube/step-3&4_Owner_Verification&Enrollment.mp4'
      //         : 'https://hoveerent.com/api/public/youtube/step-4_Tenant_Enrollment.mp4'),
      StepModal(
          title: 'Rating',
          description: 'Every quarter, tenants and owners rate each other.',
          icon: 'assets/Star_Icon_before_Hover (Stroke).svg',
          stepvalue: 'Step 5',
          videoUrl: widget.user == 0
              ? 'https://hoveerent.com/api/public/youtube/step-5Owner_Ratingandreview.mp4'
              : 'https://hoveerent.com/api/public/youtube/step-5_Tenant_Rating.mp4'),
    ];
  }

  void _scrollToIndex(int index) {
    double totalWidth = 0.0;
    for (int i = 0; i < index; i++) {
      totalWidth += MediaQuery.of(context).size.width * 0.25 + 00.0;
    }
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        totalWidth,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        height: MediaQuery.of(context).size.height * 0.19,
        padding: const EdgeInsets.only(top: 20),
        child: SingleChildScrollView(
          controller: _scrollController,
          scrollDirection: Axis.horizontal,
          child: FixedTimeline.tileBuilder(
            direction: Axis.horizontal,
            builder: TimelineTileBuilder.connected(
              connectionDirection: ConnectionDirection.before,
              itemExtentBuilder: (_, __) => 108,
              contentsAlign: ContentsAlign.basic,
              oppositeContentsBuilder: (context, index) => GestureDetector(
                onTap: () {
                  // String videoUrl = stepsRent[index].videoUrl;
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (context) => HoveeRentWorksVideo(
                  //       videoUrl: videoUrl,
                  //     ),
                  //   ),
                  // );
                },
                child: CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.app_primary_color,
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
              contentsBuilder: (context, index) => Padding(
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
              connectorBuilder: (_, __, ___) => const SolidLineConnector(
                color: Color(0xffbB1B9D2),
              ),
              indicatorBuilder: (_, __) => const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: DotIndicator(
                  color: Color(0xffbB1B9D2),
                ),
              ),
              itemCount: stepsRent.length,
            ),
          ),
        ));
  }

  void openYoutubeVideo(String videoUrl) async {
    String url = videoUrl;
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  String? extractYoutubeVideoId(String url) {
    final uri = Uri.parse(url);

    // For normal YouTube links (watch?v=)
    if (uri.host.contains('youtube.com') &&
        uri.queryParameters.containsKey('v')) {
      return uri.queryParameters['v'];
    }

    // For youtu.be short links
    if (uri.host.contains('youtu.be') && uri.pathSegments.isNotEmpty) {
      return uri.pathSegments[0];
    }

    // For YouTube Shorts
    if (uri.path.contains('/shorts/')) {
      return uri.pathSegments.last;
    }

    return null;
  }
}
