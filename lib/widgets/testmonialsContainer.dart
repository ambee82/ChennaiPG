
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/widgets/number_indicator.dart';

class TestimonialsWideget extends StatefulWidget {
  final List<Testimonials> testimonialList;
  const TestimonialsWideget({super.key, required this.testimonialList});

  @override
  State<TestimonialsWideget> createState() => _TestimonialsState();
}

class _TestimonialsState extends State<TestimonialsWideget> {
  List<Testimonials> testimonials = [];
  final PageController _pageController = PageController();
  int _currentPage = 1;
   int? _totalPages;

  @override
  void initState() {
    super.initState();
    getSource();
  }

  void getSource() async {
    setState(() {
      testimonials = widget.testimonialList;
      _totalPages = testimonials.length;
    });
    // SharedPreferences prefs = await SharedPreferences.getInstance();
    // String? jsonSplash = prefs.getString('testimonials');

    // if (jsonSplash != null) {
    //   List<dynamic> testimonialsData = jsonDecode(jsonSplash);
    //   print("getting values from local==>${testimonialsData[0]}");
    //   setState(() {
    //     testimonials = testimonialsData.map((map) => Testimonials.fromJson(map)).toList();
    //   });
    // }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return testimonials.isEmpty
        ? const Center(child: CircularProgressIndicator())
        : Column(
          children: [
              Flexible(
                child: PageView.builder(
                  itemCount: testimonials.length,
                  controller: _pageController,
                  onPageChanged: (index) {
                      setState(() {
                        _currentPage = index + 1;
                      });
                    },
                  itemBuilder: (context, index) {
                    Testimonials testimonial = testimonials[index];
                          
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 7.0),
                      child: Card(
                        elevation: 0,
                        shadowColor: Colors.white,
                        surfaceTintColor: Color(0xFFeef2ff),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(60),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 12),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.all(Radius.circular(60)),
                              color: Color(0xFFeef2ff),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.3),
                                  spreadRadius: 1,
                                  blurRadius: 5,
                                  offset:
                                      Offset(0, 1.5), // changes position of shadow
                                ),
                              ]),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 35,
                                backgroundColor:
                                    AppColors.secondary_color.withOpacity(0.3),
                                backgroundImage: testimonial.profileImages != null &&
                                        testimonial.profileImages!.isNotEmpty
                                    ? CachedNetworkImageProvider(
                                        testimonial.profileImages!)
                                    : const AssetImage(
                                            'assets/decorationImage/Ellipse 246.png')
                                        as ImageProvider,
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  // mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${testimonial.firstName} ${testimonial.lastName}',
                                        style: AppTextStyles.customerName,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(width: MediaQuery.of(context).size.width * 0.2,),
                                        CircleAvatar(
                                          radius: 10,
                                          backgroundColor: Colors.amber,
                                          child:  Text(
                                            " '' ",
                                           style: AppTextStyles.quoteMark,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      testimonial.content ?? '',
                                    style: AppTextStyles.testimonialContent,
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 4),
              SwipeIndicator(
            currentPage: _currentPage,
            totalPages: _totalPages!,
            onPrevious: () {
              if (_currentPage > 1) {
                _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
            onNext: () {
              if (_currentPage < _totalPages!) {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              }
            },
          ),
            ],
        );
  }
}
