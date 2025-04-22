// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:who_we/modal/appconfigModal.dart';

// class TestimonialsWideget extends StatefulWidget {
//   const TestimonialsWideget({super.key});

//   @override
//   State<TestimonialsWideget> createState() => _TestimonialsState();
// }

// class _TestimonialsState extends State<TestimonialsWideget> {
//     List<Testimonials> testimonials = [];
//   @override
//   void initState() {
//     super.initState();
//     getSource();
//   }

//   void getSource()async{
//         SharedPreferences prefs = await SharedPreferences.getInstance();
//     String? jsonSplash = prefs.getString('testimonials');
//     if (jsonSplash != null) {
//       List<dynamic> testimonialsData = jsonDecode(jsonSplash);
//       setState(() {
//         testimonials = testimonialsData.map((map) => Testimonials.fromJson(map)).toList();
//       });

//     }
//   }
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 12.0),
//       child: Card(
//         elevation: 0,
//         shadowColor: Colors.grey,
//         surfaceTintColor: Colors.white,
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
//           decoration: const BoxDecoration(
//             borderRadius: BorderRadius.all(Radius.circular(8)),
//             color: Colors.white,
//           ),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               const CircleAvatar(
//                 radius: 35,
//                 backgroundColor: Colors.blue,
//                 backgroundImage:
//                     AssetImage('assets/decorationImage/Ellipse 246.png'),
//               ),
//               const SizedBox(width: 15),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         const Expanded(
//                           child: Text(
//                             'John Hook',
//                             style: TextStyle(
//                                 fontSize: 16, fontWeight: FontWeight.w600),
//                           ),
//                         ),
//                         CircleAvatar(
//                           radius: 10,
//                           backgroundColor: Colors.amber,
//                           child: const Text(
//                             " '' ",
//                             style: TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.w700),
//                           ),
//                         )
//                       ],
//                     ),
//                     const SizedBox(height: 10),
//                     const Text(
//                       'It is a long established fact that a reader will be distracted by the readable content of a page when looking at its layout.',
//                       style:
//                           TextStyle(fontSize: 12, fontWeight: FontWeight.w300),
//                     ),
//                     const SizedBox(height: 10),
//                     const Text(
//                       'Chennai.',
//                       style:
//                           TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/utils/app_theme.dart';

class TestimonialsWideget extends StatefulWidget {
  final List<Testimonials> testimonialList;
  const TestimonialsWideget({super.key, required this.testimonialList});

  @override
  State<TestimonialsWideget> createState() => _TestimonialsState();
}

class _TestimonialsState extends State<TestimonialsWideget> {
  List<Testimonials> testimonials = [];

  @override
  void initState() {
    super.initState();
    getSource();
  }

  void getSource() async {
    setState(() {
      testimonials = widget.testimonialList;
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
  Widget build(BuildContext context) {
    return testimonials.isEmpty
        ? const Center(child: CircularProgressIndicator())
        : PageView.builder(
            itemCount: testimonials.length,
            itemBuilder: (context, index) {
              Testimonials testimonial = testimonials[index];

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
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
                                maxLines: 3,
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
          );
  }
}
