import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/view/UserRatings/historyContainer.dart';
import 'package:who_we/widgets/customLoader.dart';
import '../service/webservice.dart';
import '../utils/new_preview_field.dart';

class TenantRatingsScreen extends StatefulWidget {
  const TenantRatingsScreen({
    super.key,
    required this.isHome,
    required this.tenant_id,
    required this.property_id,
  });

  final bool isHome;
  final int tenant_id;
  final int property_id;

  @override
  State<TenantRatingsScreen> createState() => _TenantRatingsScreenState();
}

class _TenantRatingsScreenState extends State<TenantRatingsScreen> {
  bool isLoading = false;
  var ratingDetailsResponse = null;

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future<void> getData() async {
    setState(() {
      isLoading = true;
    });

    await WebService.getRatingsList(widget.tenant_id, widget.property_id)
        .then((value) {
      setState(() {
        if (value is List)
          ratingDetailsResponse = null;
        else
          ratingDetailsResponse = value;
        print("rrrrrrrrrrrrrrrrr1");
        if (ratingDetailsResponse != null)
          print("rrrrrrrrrrrrrrrrr ${ratingDetailsResponse['rating_details']}");
        print("rrrrrrrrrrrrrrrrr2");

        //ratingsList = ratingDetailsResponse['rating_details'];

        isLoading = false;
        // if (widget.verificationId != null && widget.verificationId != 0) {
        //   gettenantVerificationList();
        // } else {
        //   isLoading = false;
        // }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          "Tenant details",
          style: GoogleFonts.nunito(
            fontSize: 18.px,
            fontWeight: FontWeight.w500,
            color: Colors.black.withOpacity(0.75),
          ),
        ),
      ),
      body: isLoading
          ? CustomLoader()
          : Container(
              // height: MediaQuery.sizeOf(context).height * 0.8,
              // width: MediaQuery.sizeOf(context).width * 0.90,
              // margin: EdgeInsets.only(
              //   top: MediaQuery.sizeOf(context).height * 0.05,
              // ),
              //padding: EdgeInsets.all(16),
              // decoration: BoxDecoration(
              //   color: Colors.white,
              //   borderRadius: BorderRadius.all(
              //     Radius.circular(8),
              //   ),
              // ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 10,
                      ),
                      Container(
                        width: double.infinity,
                        child: Center(
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.grey.withOpacity(0.6),
                            child: CircleAvatar(
                              radius: 35,
                              backgroundColor:
                                  AppColors.secondary_color.withOpacity(0.3),
                              // backgroundImage: CachedNetworkImageProvider(url),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(50),
                                child: Builder(
                                  builder: (context) {
                                    final imageUrl = ratingDetailsResponse !=
                                                null &&
                                            ratingDetailsResponse[
                                                            'user_details'][0]
                                                        ['tenant']
                                                    ['profile_images'] !=
                                                null &&
                                            ratingDetailsResponse[
                                                            'user_details'][0]
                                                        ['tenant']
                                                    ['profile_images'] !=
                                                ""
                                        ? "${ratingDetailsResponse['user_details'][0]['tenant']['profile_images']}"
                                        : null;

                                    if (imageUrl == null || imageUrl.isEmpty) {
                                      return Icon(
                                          Icons.person_4); // Default widget
                                    } else {
                                      return CachedNetworkImage(
                                        imageUrl: imageUrl,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) =>
                                            CircularProgressIndicator(),
                                        errorWidget: (context, url, error) =>
                                            Icon(Icons.person_4),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width,
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (ratingDetailsResponse != null)
                              NewPreviewField(
                                title: "Name",
                                value:
                                    "${ratingDetailsResponse['user_details'][0]['tenant']['first_name']} ${ratingDetailsResponse['user_details'][0]['tenant']['last_name']}",
                              ),
                            // buildDetailRow(
                            //     "Name",
                            //     "${ratingDetailsResponse['user_details'][0]['tenant']['first_name']} ${ratingDetailsResponse['user_details'][0]['tenant']['last_name']}",
                            //     Color(0xffF2F2F2)),
                            if (ratingDetailsResponse != null)
                              NewPreviewField(
                                title: "Email ID",
                                value:
                                    "${ratingDetailsResponse['user_details'][0]['tenant']['email']}",
                              ),
                            // buildDetailRow(
                            //     "Email ID",
                            //     "${ratingDetailsResponse['user_details'][0]['tenant']['email']}",
                            //     Colors.white),
                            if (ratingDetailsResponse != null)
                              NewPreviewField(
                                title: "Phone number",
                                value:
                                    "${ratingDetailsResponse['user_details'][0]['tenant']['mobile_no']}",
                              ),
                            // buildDetailRow(
                            //     "Phone number",
                            //     "${ratingDetailsResponse['user_details'][0]['tenant']['mobile_no']}",
                            //     Color(0xffF2F2F2)),
                            ////home
                            //if (widget.isHome!)

                            if (ratingDetailsResponse != null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['companyName'] !=
                                    null)
                              NewPreviewField(
                                title: "Business name",
                                value:
                                    "${ratingDetailsResponse['verification_details']['data'][0]['companyName']}",
                              ),

                            if (ratingDetailsResponse != null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['companyType'] !=
                                    null)
                              NewPreviewField(
                                title: "Business type",
                                value:
                                    "${ratingDetailsResponse['verification_details']['data'][0]['companyType']}",
                              ),

                            if (ratingDetailsResponse != null &&
                                ratingDetailsResponse['verification_details']
                                            ['data'][0]
                                        ['OfficeRegistrationNumber'] !=
                                    null)
                              NewPreviewField(
                                title: "Business registration number",
                                value:
                                    "${ratingDetailsResponse['verification_details']['data'][0]['OfficeRegistrationNumber']}",
                              ),

                            if (ratingDetailsResponse != null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['additional_information'] !=
                                    null &&
                                ratingDetailsResponse['verification_details']
                                                ['data'][0]
                                            ['additional_information']
                                        .toString()
                                        .trim()
                                        .length >
                                    0)
                              NewPreviewField(
                                title: "Additional information",
                                value:
                                    "${ratingDetailsResponse['verification_details']['data'][0]['additional_information']}",
                              ),

                            if (ratingDetailsResponse != null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['job_status'] !=
                                    null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['job_status'] !=
                                    "")
                              NewPreviewField(
                                title: "Employment status",
                                value:
                                    "${ratingDetailsResponse['verification_details']['data'][0]['job_status']}",
                              ),
                            // buildDetailRow(
                            //     "Job status",
                            //     "${ratingDetailsResponse['verification_details']['data'][0]['job_status']}",
                            //     Colors.white),
                            //if (widget.isHome!)
                            if (ratingDetailsResponse != null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['occupant_type'] !=
                                    null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['occupant_type'] !=
                                    "")
                              NewPreviewField(
                                title: "Occupant type",
                                value:
                                    "${ratingDetailsResponse['verification_details']['data'][0]['occupant_type']}",
                              ),
                            // buildDetailRow(
                            //     "Occupant type",
                            //     "${ratingDetailsResponse['verification_details']['data'][0]['occupant_type']}",
                            //     Color(0xffF2F2F2)),
                            //if (widget.isHome!)
                            if (ratingDetailsResponse != null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['no_of_occupants_adults'] !=
                                    null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['no_of_occupants_adults'] !=
                                    0)
                              NewPreviewField(
                                title: "No of adults",
                                value:
                                    "${ratingDetailsResponse['verification_details']['data'][0]['no_of_occupants_adults']}",
                              ),
                            // buildDetailRow(
                            //     "No of adults",
                            //     "${ratingDetailsResponse['verification_details']['data'][0]['no_of_occupants_adults']}",
                            //     Colors.white),
                            //if (widget.isHome!)
                            if (ratingDetailsResponse != null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['no_of_occupants_kids'] !=
                                    null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['no_of_occupants_kids'] !=
                                    0)
                              NewPreviewField(
                                title: "No of kids",
                                value:
                                    "${ratingDetailsResponse['verification_details']['data'][0]['no_of_occupants_kids']}",
                              ),
                            // buildDetailRow(
                            //     "No of kids",
                            //     "${ratingDetailsResponse['verification_details']['data'][0]['no_of_occupants_kids']}",
                            //     Color(0xffF2F2F2)),
                            //if (widget.isHome!)
                            // if (widget.isHome &&
                            //     ratingDetailsResponse != null &&
                            //     ratingDetailsResponse['verification_details']
                            //             ['data'][0]['has_disabled_person'] !=
                            //         null)
                            //   NewPreviewField(
                            //     title:
                            //         "Are there any individuals with disabilities?",
                            //     value:
                            //         "${ratingDetailsResponse['verification_details']['data'][0]['has_disabled_person'] == 0 ? "No" : "Yes"}",
                            //   ),
                            // buildDetailRow(
                            //     "Is any disabled person",
                            //     "${ratingDetailsResponse['verification_details']['data'][0]['has_disabled_person']}",
                            //     Colors.white),
                            //if (widget.isHome!)
                            if (ratingDetailsResponse != null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['dietary_preference'] !=
                                    null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['dietary_preference'] !=
                                    "")
                              NewPreviewField(
                                title: "Food preference",
                                value:
                                    "${ratingDetailsResponse['verification_details']['data'][0]['dietary_preference']}",
                              ),
                            // buildDetailRow(
                            //     "Food preference",
                            //     "${ratingDetailsResponse['verification_details']['data'][0]['dietary_preference']}",
                            //     Color(0xffF2F2F2)),
                            //if (widget.isHome!)
                            if (ratingDetailsResponse != null &&
                                ratingDetailsResponse['verification_details']
                                        ['data'][0]['types_of_vehicle'] !=
                                    null &&
                                ratingDetailsResponse['verification_details']
                                            ['data'][0]['types_of_vehicle']
                                        .length >
                                    0)
                              NewPreviewField(
                                title: "Vehicles Owned",
                                value:
                                    "${ratingDetailsResponse['verification_details']['data'][0]['types_of_vehicle'].join(', ')}",
                              ),
                            // buildDetailRow(
                            //     "Vechicle type ",
                            //     "${ratingDetailsResponse['verification_details']['data'][0]['types_of_vehicle'].join(', ')}",
                            //     Colors.white),

                            if (ratingDetailsResponse != null)
                              NewPreviewField(
                                title: "Address",
                                value:
                                    "${ratingDetailsResponse['user_details'][0]['tenant']['address1']},\n${ratingDetailsResponse['user_details'][0]['tenant']['address2']}, ${ratingDetailsResponse['user_details'][0]['tenant']['city']},\n${ratingDetailsResponse['user_details'][0]['tenant']['state']} - ${ratingDetailsResponse['user_details'][0]['tenant']['country']}",
                              ),
                            // buildDetailRow(
                            //   "Address",
                            //   "${ratingDetailsResponse['user_details'][0]['tenant']['address1']},\n${ratingDetailsResponse['user_details'][0]['tenant']['address2']}, ${ratingDetailsResponse['user_details'][0]['tenant']['city']},\n${ratingDetailsResponse['user_details'][0]['tenant']['state']} - ${ratingDetailsResponse['user_details'][0]['tenant']['country']}",
                            //   Color(0xffF2F2F2),
                            // ),
                            if (ratingDetailsResponse != null)
                              NewPreviewField(
                                title: "Enrollment start date",
                                value:
                                    "${DateFormat('dd-MM-yyyy').format(DateFormat('yyyy-MM-dd').parse(ratingDetailsResponse['user_details'][0]['enrollment']['start_date'].toString()))}",
                              ),
                            // buildDetailRow(
                            //     "Enrollment\nStart Date",
                            //     "${ratingDetailsResponse['user_details'][0]['enrollment']['start_date']}",
                            //     Colors.white),
                            if (ratingDetailsResponse != null)
                              NewPreviewField(
                                title: "Enrollment end date",
                                value:
                                    "${DateFormat('dd-MM-yyyy').format(DateFormat('yyyy-MM-dd').parse(ratingDetailsResponse['user_details'][0]['enrollment']['end_date']))}",
                              ),
                            // buildDetailRow(
                            //   "Enrollment\nEnd Date",
                            //   "${ratingDetailsResponse['user_details'][0]['enrollment']['end_date']}",
                            //   Color(0xffF2F2F2),
                            // ),

                            if (ratingDetailsResponse['rating_details'] != null)
                              Padding(
                                padding:
                                    const EdgeInsets.only(top: 20, bottom: 10),
                                child: Text(
                                  "Ratings & Reviews",
                                  style: GoogleFonts.nunito(
                                      fontSize: 17.px,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black.withOpacity(0.75)),
                                ),
                              ),

                            if (ratingDetailsResponse['rating_details'] != null)
                              _historyReviewsLists(),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _historyReviewsLists() {
    if (ratingDetailsResponse['rating_details']['reviews'].isEmpty) {
      return Center(
        child: Text("No history found"),
      );
    } else
      return HistoryContainer(
        tenantFullName:
            "${ratingDetailsResponse['user_details'][0]['tenant']['first_name']} ${ratingDetailsResponse['user_details'][0]['tenant']['last_name']}",
        profileImage:
            '${ratingDetailsResponse['user_details'][0]['tenant']['profile_images']}',
        recentDate:
            '${DateFormat('dd MMM yyyy').format(DateTime.parse(ratingDetailsResponse['user_details'][0]['tenant']['created_at']))}',
        reviews2: ratingDetailsResponse['rating_details']['reviews'],
        reviews2Added: true,
      );
  }

  Widget buildDetailRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 16),
        // height: 75,
        color: color,
        child: Row(
          children: [
            Container(
              // color: Colors.amber,
              // width: 140,
              child: Text(
                label,
                overflow: TextOverflow.clip,
                style: GoogleFonts.nunito(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black),
              ),
            ),
            SizedBox(
              width: 18,
            ),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                overflow: TextOverflow.clip,
                style: GoogleFonts.nunito(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: Colors.black.withOpacity(0.4)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
