import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/view/UserRatings/historyContainer.dart';
import 'package:who_we/widgets/customLoader.dart';
import '../service/webservice.dart';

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
          icon: const Icon(Icons.arrow_back),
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
          ? const CustomLoader()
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        height: 10,
                      ),
                      Container(
                        width: double.infinity,
                        child: Center(
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor:
                                AppColors.secondary_color.withOpacity(0.8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: Builder(
                                builder: (context) {
                                  final imageUrl = ratingDetailsResponse !=
                                              null &&
                                          ratingDetailsResponse['user_details']
                                                      [0]['tenant']
                                                  ['profile_images'] !=
                                              null &&
                                          ratingDetailsResponse['user_details']
                                                      [0]['tenant']
                                                  ['profile_images'] !=
                                              ""
                                      ? "${ratingDetailsResponse['user_details'][0]['tenant']['profile_images']}"
                                      : null;

                                  if (imageUrl == null || imageUrl.isEmpty) {
                                    return const Image(
                                      image: AssetImage(
                                          'assets/no_profile.jpg'),
                                      fit: BoxFit.cover,
                                    );
                                  } else {
                                    return CachedNetworkImage(
                                      imageUrl: imageUrl,
                                      fit: BoxFit.cover,
                                      width: 80,
                                      height: 80,
                                      placeholder: (context, url) =>
                                          const CircularProgressIndicator(),
                                      errorWidget: (context, url, error) =>
                                          const Image(
                                        image: AssetImage(
                                            'assets/no_profile.jpg'),
                                        fit: BoxFit.cover,
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (ratingDetailsResponse != null) ...[
                              _buildInfoRow("Name",
                                  "${ratingDetailsResponse['user_details'][0]['tenant']['first_name']} ${ratingDetailsResponse['user_details'][0]['tenant']['last_name']}"),

                              _buildInfoRow("Email ID",
                                  "${ratingDetailsResponse['user_details'][0]['tenant']['email']}"),

                              _buildInfoRow("Phone Number",
                                  "${ratingDetailsResponse['user_details'][0]['tenant']['mobile_no']}"),

                              if (ratingDetailsResponse['verification_details']
                                      ['data'][0]['companyName'] !=
                                  null)
                                _buildInfoRow("Business Name",
                                    "${ratingDetailsResponse['verification_details']['data'][0]['companyName']}"),

                              if (ratingDetailsResponse != null &&
                                  ratingDetailsResponse['verification_details']
                                          ['data'][0]['companyType'] !=
                                      null)
                                _buildInfoRow("Business Type",
                                    "${ratingDetailsResponse['verification_details']['data'][0]['companyType']}"),

                              if (ratingDetailsResponse != null &&
                                  ratingDetailsResponse['verification_details']
                                              ['data'][0]
                                          ['OfficeRegistrationNumber'] !=
                                      null)
                                _buildInfoRow("Business Registration Number",
                                    "${ratingDetailsResponse['verification_details']['data'][0]['OfficeRegistrationNumber']}}"),

                              if (ratingDetailsResponse != null &&
                                  ratingDetailsResponse['verification_details']
                                              ['data'][0]
                                          ['additional_information'] !=
                                      null &&
                                  ratingDetailsResponse['verification_details']
                                                  ['data'][0]
                                              ['additional_information']
                                          .toString()
                                          .trim()
                                          .length >
                                      0)
                                _buildInfoRow(
                                  "Additional Information",
                                  "${ratingDetailsResponse['verification_details']['data'][0]['additional_information']}",
                                ),
                              // Add all other fields similarly...
                              if (ratingDetailsResponse != null &&
                                  ratingDetailsResponse['verification_details']
                                          ['data'][0]['job_status'] !=
                                      null &&
                                  ratingDetailsResponse['verification_details']
                                          ['data'][0]['job_status'] !=
                                      "")
                                _buildInfoRow(
                                  "Employment Status",
                                  "${ratingDetailsResponse['verification_details']['data'][0]['job_status']}",
                                ),
                              if (ratingDetailsResponse != null &&
                                  ratingDetailsResponse['verification_details']
                                          ['data'][0]['occupant_type'] !=
                                      null &&
                                  ratingDetailsResponse['verification_details']
                                          ['data'][0]['occupant_type'] !=
                                      "")
                                _buildInfoRow(
                                  "Occupant Type",
                                  "${ratingDetailsResponse['verification_details']['data'][0]['occupant_type']}",
                                ),
                              if (ratingDetailsResponse != null &&
                                  ratingDetailsResponse['verification_details']
                                              ['data'][0]
                                          ['no_of_occupants_adults'] !=
                                      null &&
                                  ratingDetailsResponse['verification_details']
                                              ['data'][0]
                                          ['no_of_occupants_adults'] !=
                                      0)
                                _buildInfoRow(
                                  "No Of Adults",
                                  "${ratingDetailsResponse['verification_details']['data'][0]['no_of_occupants_adults']}",
                                ),
                              if (ratingDetailsResponse != null &&
                                  ratingDetailsResponse['verification_details']
                                          ['data'][0]['no_of_occupants_kids'] !=
                                      null &&
                                  ratingDetailsResponse['verification_details']
                                          ['data'][0]['no_of_occupants_kids'] !=
                                      0)
                                _buildInfoRow(
                                  "No.of Children",
                                  "${ratingDetailsResponse['verification_details']['data'][0]['no_of_occupants_kids']}",
                                ),
                              if (ratingDetailsResponse != null &&
                                  ratingDetailsResponse['verification_details']
                                          ['data'][0]['dietary_preference'] !=
                                      null &&
                                  ratingDetailsResponse['verification_details']
                                          ['data'][0]['dietary_preference'] !=
                                      "")
                                _buildInfoRow(
                                  "Food Preference",
                                  "${ratingDetailsResponse['verification_details']['data'][0]['dietary_preference']}",
                                ),
                              if (ratingDetailsResponse != null &&
                                  ratingDetailsResponse['verification_details']
                                          ['data'][0]['types_of_vehicle'] !=
                                      null &&
                                  ratingDetailsResponse['verification_details']
                                              ['data'][0]['types_of_vehicle']
                                          .length >
                                      0)
                                _buildInfoRow(
                                  "Vehicles Owned",
                                  "${ratingDetailsResponse['verification_details']['data'][0]['types_of_vehicle'].join(', ')}",
                                ),
                              if (ratingDetailsResponse != null)
                                _buildInfoRow(
                                    "Address",
                                    "${ratingDetailsResponse['user_details'][0]['tenant']['address1']}, "
                                        "${ratingDetailsResponse['user_details'][0]['tenant']['address2']}, "
                                        "${ratingDetailsResponse['user_details'][0]['tenant']['city']}, "
                                        "${ratingDetailsResponse['user_details'][0]['tenant']['state']} - "
                                        "${ratingDetailsResponse['user_details'][0]['tenant']['country']}"),
                              if (ratingDetailsResponse != null)
                                _buildInfoRow(
                                  "Tenancy Enrollment start date",
                                  "${DateFormat('dd-MM-yyyy').format(DateFormat('yyyy-MM-dd').parse(ratingDetailsResponse['user_details'][0]['enrollment']['start_date'].toString()))}",
                                ),
                              if (ratingDetailsResponse != null)
                                _buildInfoRow(
                                  "Tenancy Enrollment end date",
                                  "${DateFormat('dd-MM-yyyy').format(DateFormat('yyyy-MM-dd').parse(ratingDetailsResponse['user_details'][0]['enrollment']['end_date']))}",
                                ),
                              if (ratingDetailsResponse['rating_details'] !=
                                  null)
                                _historyReviewsLists(),
                            ],

                            // if (ratingDetailsResponse['rating_details'] != null)
                            //   _historyReviewsLists(),
                          ],
                        ),
                      ),

                      // Container(
                      //   width: MediaQuery.of(context).size.width,
                      //   padding: EdgeInsets.symmetric(horizontal: 8),
                      //   child: Column(
                      //     crossAxisAlignment: CrossAxisAlignment.start,
                      //     children: [
                      //       if (ratingDetailsResponse != null)
                      //         NewPreviewField(
                      //           title: "Name",
                      //           value:
                      //               "${ratingDetailsResponse['user_details'][0]['tenant']['first_name']} ${ratingDetailsResponse['user_details'][0]['tenant']['last_name']}",
                      //         ),
                      //       if (ratingDetailsResponse != null)
                      //         NewPreviewField(
                      //           title: "Email ID",
                      //           value:
                      //               "${ratingDetailsResponse['user_details'][0]['tenant']['email']}",
                      //         ),
                      //       if (ratingDetailsResponse != null)
                      //         NewPreviewField(
                      //           title: "Phone Number",
                      //           value:
                      //               "${ratingDetailsResponse['user_details'][0]['tenant']['mobile_no']}",
                      //         ),

                      //       if (ratingDetailsResponse != null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['companyName'] !=
                      //               null)
                      //         NewPreviewField(
                      //           title: "Business Name",
                      //           value:
                      //               "${ratingDetailsResponse['verification_details']['data'][0]['companyName']}",
                      //         ),

                      //       if (ratingDetailsResponse != null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['companyType'] !=
                      //               null)
                      //         NewPreviewField(
                      //           title: "Business Type",
                      //           value:
                      //               "${ratingDetailsResponse['verification_details']['data'][0]['companyType']}",
                      //         ),

                      //       if (ratingDetailsResponse != null &&
                      //           ratingDetailsResponse['verification_details']
                      //                       ['data'][0]
                      //                   ['OfficeRegistrationNumber'] !=
                      //               null)
                      //         NewPreviewField(
                      //           title: "Business Registration Number",
                      //           value:
                      //               "${ratingDetailsResponse['verification_details']['data'][0]['OfficeRegistrationNumber']}",
                      //         ),

                      //       if (ratingDetailsResponse != null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['additional_information'] !=
                      //               null &&
                      //           ratingDetailsResponse['verification_details']
                      //                           ['data'][0]
                      //                       ['additional_information']
                      //                   .toString()
                      //                   .trim()
                      //                   .length >
                      //               0)
                      //         NewPreviewField(
                      //           title: "Additional Information",
                      //           value:
                      //               "${ratingDetailsResponse['verification_details']['data'][0]['additional_information']}",
                      //         ),

                      //       if (ratingDetailsResponse != null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['job_status'] !=
                      //               null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['job_status'] !=
                      //               "")
                      //         NewPreviewField(
                      //           title: "Employment Status",
                      //           value:
                      //               "${ratingDetailsResponse['verification_details']['data'][0]['job_status']}",
                      //         ),
                      //       if (ratingDetailsResponse != null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['occupant_type'] !=
                      //               null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['occupant_type'] !=
                      //               "")
                      //         NewPreviewField(
                      //           title: "Occupant Type",
                      //           value:
                      //               "${ratingDetailsResponse['verification_details']['data'][0]['occupant_type']}",
                      //         ),
                      //       if (ratingDetailsResponse != null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['no_of_occupants_adults'] !=
                      //               null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['no_of_occupants_adults'] !=
                      //               0)
                      //         NewPreviewField(
                      //           title: "No Of Adults",
                      //           value:
                      //               "${ratingDetailsResponse['verification_details']['data'][0]['no_of_occupants_adults']}",
                      //         ),
                      //       if (ratingDetailsResponse != null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['no_of_occupants_kids'] !=
                      //               null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['no_of_occupants_kids'] !=
                      //               0)
                      //         NewPreviewField(
                      //           title: "Children",
                      //           value:
                      //               "${ratingDetailsResponse['verification_details']['data'][0]['no_of_occupants_kids']}",
                      //         ),
                      //       if (ratingDetailsResponse != null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['dietary_preference'] !=
                      //               null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['dietary_preference'] !=
                      //               "")
                      //         NewPreviewField(
                      //           title: "Food Preference",
                      //           value:
                      //               "${ratingDetailsResponse['verification_details']['data'][0]['dietary_preference']}",
                      //         ),
                      //       if (ratingDetailsResponse != null &&
                      //           ratingDetailsResponse['verification_details']
                      //                   ['data'][0]['types_of_vehicle'] !=
                      //               null &&
                      //           ratingDetailsResponse['verification_details']
                      //                       ['data'][0]['types_of_vehicle']
                      //                   .length >
                      //               0)
                      //         NewPreviewField(
                      //           title: "Vehicles Owned",
                      //           value:
                      //               "${ratingDetailsResponse['verification_details']['data'][0]['types_of_vehicle'].join(', ')}",
                      //         ),
                      //       if (ratingDetailsResponse != null)
                      //         NewPreviewField(
                      //           title: "Address",
                      //           value:
                      //               "${ratingDetailsResponse['user_details'][0]['tenant']['address1']},\n${ratingDetailsResponse['user_details'][0]['tenant']['address2']}, ${ratingDetailsResponse['user_details'][0]['tenant']['city']},\n${ratingDetailsResponse['user_details'][0]['tenant']['state']} - ${ratingDetailsResponse['user_details'][0]['tenant']['country']}",
                      //         ),
                      //       if (ratingDetailsResponse != null)
                      //         NewPreviewField(
                      //           title: "Tenancy Enrollment start date",
                      //           value:
                      //               "${DateFormat('dd-MM-yyyy').format(DateFormat('yyyy-MM-dd').parse(ratingDetailsResponse['user_details'][0]['enrollment']['start_date'].toString()))}",
                      //         ),
                      //       if (ratingDetailsResponse != null)
                      //         NewPreviewField(
                      //           title: "Tenancy Enrollment end date",
                      //           value:
                      //               "${DateFormat('dd-MM-yyyy').format(DateFormat('yyyy-MM-dd').parse(ratingDetailsResponse['user_details'][0]['enrollment']['end_date']))}",
                      //         ),
                      //      if (ratingDetailsResponse['rating_details'] != null)
                      //         _historyReviewsLists(),
                      //     ],
                      //   ),
                      // ),

                      const SizedBox(
                        height: 10,
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 16, color: Colors.black),
          children: [
            TextSpan(
              text: "$label: ",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  Widget _historyReviewsLists() {
    if (ratingDetailsResponse['rating_details']['reviews'].isEmpty) {
      return const Center(
        child: Text("No history found"),
      );
    } else
      return HistoryContainer(
        ratingDetailsResponse: ratingDetailsResponse,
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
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
            const SizedBox(
              width: 18,
            ),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                overflow: TextOverflow.clip,
                style: GoogleFonts.nunito(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black.withOpacity(0.4)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
