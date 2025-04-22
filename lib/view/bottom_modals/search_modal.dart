// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:chips_choice/chips_choice.dart'; // Import the package
// import 'package:responsive_sizer/responsive_sizer.dart';
// import 'package:who_we/constants/colorconstants.dart';
// import 'package:who_we/constants/imageconstants.dart';
// import 'package:who_we/utils/buttonUtils.dart';
// import 'package:who_we/utils/chipsUtils.dart';
// import 'package:who_we/utils/responsiveUtils.dart';
// import 'package:who_we/utils/tabBarNewUtils.dart';
// import 'package:who_we/view/property_listing.dart';
// import 'package:who_we/widgets/placeSearchContainer.dart';

// class SearchModal extends StatefulWidget {
//   final int userType;
//   final String currentLocation;
//   const SearchModal(
//       {Key? key, required this.userType, required this.currentLocation})
//       : super(key: key);

//   @override
//   State<SearchModal> createState() => SearchModalState();
// }

// class SearchModalState extends State<SearchModal> {
//   List<Map<String, dynamic>> popularareas = [
//     {"id": 1, "title": "Chrompet"},
//     {"id": 2, "title": "Alandur"},
//     {"id": 3, "title": "Guindy"},
//     {"id": 4, "title": "Vadapalani"},
//     {"id": 5, "title": "Ashok Nagar"},
//   ];
//   TextEditingController _locationControler = TextEditingController();

//   List<String> selectedPopularAreas = [];

//   int? _selectedTab = 1;
//   Future<void> _updateSelectedPopularArea(double lat, double lng) async {
//     print("Getting values for location details lat=$lat long=-$lng");
//     try {
//       List<Placemark>? placemarks = await placemarkFromCoordinates(lat, lng);

//       if (placemarks != null && placemarks.isNotEmpty) {
//         Placemark place = placemarks[0];
//         setState(() {
//           selectedPopularAreas.add(place.subLocality ?? "");
//         });
//       }
//     } catch (e) {
//       print(e);
//     }
//   }

//   @override
//   void dispose() {
//     // TODO: implement dispose
//     super.dispose();
//     _locationControler.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       padding:
//           EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
//       child: Container(
//         width: MediaQuery.of(context).size.width,
//         color: Colors.white,
//         child: Padding(
//           padding: const EdgeInsets.only(
//             bottom: 46,
//             right: 18,
//             left: 18,
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               SizedBox(height: 4.59),
//               Align(
//                 alignment: Alignment.topCenter,
//                 child: Container(
//                   width: 54,
//                   height: 10,
//                   decoration: BoxDecoration(
//                       color: AppColors.textfield_color,
//                       borderRadius: BorderRadius.circular(25)),
//                 ),
//               ),
//               SizedBox(height: 16),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Container(
//                     height: 40,
//                     // width: 110,
//                     padding: EdgeInsets.symmetric(horizontal: 5),
//                     decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(8)),
//                     child: Row(
//                       children: [
//                         ClipRRect(
//                           borderRadius: BorderRadius.circular(12.0),
//                           child: Image.asset(
//                               'assets/updatedIcons/Whowe_curvededge.png'),
//                         ),
//                         SizedBox(
//                           width: 6,
//                         ),
//                         Image.asset(
//                           'assets/updatedIcons/hovee.png',
//                           height: 60,
//                           width: 97,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),

//               SizedBox(height: 20),
//               // Row(
//               //   mainAxisAlignment: MainAxisAlignment.start,
//               //   children: [
//               //     Icon(
//               //       Icons.location_on_rounded,
//               //       color: AppColors.primary_color,
//               //     ),
//               //     SizedBox(
//               //       width: 5,
//               //     ),
//               //     Text(
//               //       '${widget.currentLocation}',
//               //       style: GoogleFonts.nunito(
//               //         fontSize: 20,
//               //         fontWeight: FontWeight.w600,
//               //         color: AppColors.secondary_color,
//               //       ),
//               //     ),
//               //   ],
//               // ),
//               TabBarUtils(
//                 onTabSelected: (int index) {
//                   setState(() {
//                     _selectedTab = index;
//                   });
//                 },
//                 title_01: "Home",
//                 title_02: "Commercial",
//                 currentIndex: _selectedTab!,
//               ),
//               const SizedBox(height: 15),
//               SearchContainer(
//                 controller: _locationControler,
//                 width: MediaQuery.of(context).size.width,
//                 onLocationLatLng: (p0, p1) {
//                   print("tesettt===>${p0}-${p1}");
//                   _updateSelectedPopularArea(p0, p1);
//                 },
//               ),
//               SizedBox(height: 12),
//               Wrap(
//                 spacing: 8,
//                 children: selectedPopularAreas.map((area) {
//                   return CustomChips(
//                       title: area,
//                       onRemove: () {
//                         setState(() {
//                           selectedPopularAreas.remove(area);
//                         });
//                       });
//                 }).toList(),
//               ),
//               SizedBox(height: 15),
//               Align(
//                 alignment: Alignment.centerLeft,
//                 child: Text(
//                   'Near by areas:',
//                   style: GoogleFonts.nunito(
//                     fontWeight: FontWeight.w500,
//                     fontSize: 16,
//                     color: Colors.black,
//                   ),
//                 ),
//               ),
//               // SizedBox(height: 15),
//               ChipsChoice<String>.multiple(
//                 choiceCheckmark: true,
//                 direction: Axis.vertical,
//                 value: selectedPopularAreas,
//                 onChanged: (value) {
//                   print('values===>${value.toString()}');
//                   setState(() {
//                     selectedPopularAreas = value;
//                   });
//                 },
//                 choiceItems: C2Choice.listFrom<String, Map<String, dynamic>>(
//                   source: popularareas,
//                   value: (index, item) => item['title'] as String,
//                   label: (index, item) => item['title'] as String,
//                 ),
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 choiceBuilder: (item, i) {
//                   final isSelected = selectedPopularAreas.contains(item.value);
//                   return InkWell(
//                     onTap: () {
//                       setState(() {
//                         item.select!(!item.selected);
//                       });
//                     },
//                     child: Column(
//                       children: [
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.start,
//                           children: [
//                             Container(
//                                 color: isSelected
//                                     ? AppColors.primary_color
//                                     : AppColors.secondary_color,
//                                 child: SvgPicture.asset(AppImages().more_icon)),
//                             Padding(
//                               padding: const EdgeInsets.only(left: 12),
//                               child: Text(item.label,
//                                   style: GoogleFonts.nunito(
//                                       fontWeight: FontWeight.w500,
//                                       fontSize: 16.px,
//                                       color: Colors.black)),
//                             ),
//                             if (isSelected) Icon(Icons.check),
//                           ],
//                         ),
//                         SizedBox(
//                           height: 18,
//                         )
//                       ],
//                     ),
//                   );
//                 },
//               ),
//               SizedBox(height: 15),
//               CustomButtons(
//                   title: 'CONTINUE',
//                   buttonTypeOutline: false,
//                   borderPriColor: false,
//                   onPress: () {
//                     // Navigator.pop(context);

//                     Navigator.pushReplacement(
//                         context,
//                         MaterialPageRoute(
//                             builder: (context) => PropertyListing(
//                                   // selectedTab: _selectedTab!,

//                                   userType: widget.userType,
//                                   currentlocation: widget.currentLocation,
//                                 )));
//                   },
//                   buttonfullwidth: true),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
