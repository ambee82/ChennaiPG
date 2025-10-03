import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newAddProp/addPropHome.dart';

class DisAbledPersonTab extends StatefulWidget {
  final bool? isresubmit;
  final int? propertyId;
  const DisAbledPersonTab({super.key, this.isresubmit, this.propertyId});

  @override
  State<DisAbledPersonTab> createState() => DisAbledPersonTabState();
}

class DisAbledPersonTabState extends State<DisAbledPersonTab> {
  bool isSwitched = false;
  ValueNotifier<bool> isSwitchedNotifier = ValueNotifier(false);
  List<File> images = [];
  int? propertyId;
  final ImagePicker _picker = ImagePicker();

  void _removeImage(int index) {
    setState(() {
      images.removeAt(index);
    });
  }

  @override
  void initState() {
    print(
        "getting resubmit for diabled person==>${widget.isresubmit}==>${widget.propertyId}");
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getSource();
    });
  }

  void getSource() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? propertyid = await prefs.getInt('property_id');
    setState(() {
      propertyId = propertyid;
      if (widget.isresubmit!) {
        _getResubmitProperty();
      }
    });
  }

  Future<int> uploadImage() async {
    int returnValue = 0;

    if (isSwitchedNotifier.value) {
      if (images.isEmpty) {
        // ToastUtil.show("Please add some images", 0);
        SnackBarUtils.showErrorSnackBar(context, "Please add some images");
        setState(() {
          returnValue = 0;
        });
      } else {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        int? propertyid = await prefs.getInt('property_id');
        print("2222222222 propertyId $propertyId");
        print("2222222222 images $images");

        await WebService.addDisabledMedia(
                images, propertyid!, widget.isresubmit ?? false)
            .then((value) {
          setState(() {
            returnValue = value;
            // images.clear();
          });

          return returnValue;
        });
      }
    } else {
      setState(() {
        returnValue = 1;
      });
    }

    return returnValue;
  }

  void _openImage(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).pop();
            },
            child: Hero(
              tag: 'image_$index',
              child: Image.file(images[index]),
            ),
          ),
        );
      },
    );
  }

  Future<void> _getResubmitProperty() async {
    var value = await WebService.propertyDetailUser(widget.propertyId!);
    //  await   Provider.of<PropertyProvider>(context, listen: false).fetchPropertyDetails(widget.propertyId!);
    // await Provider.of<PropertyProvider>(context, listen: false).fetchPropertyDetails(widget.propertyId!);
    // var value = Provider.of<PropertyProvider>(context, listen: false).property;
    setState(() {
      images.clear();
    });

    // if(value!.physically_challenged_images!.isEmpty){
    //         isSwitchedNotifier.value = false;

    // }
    print("getting iamge==>${value.physically_challenged_images.length}");

    //  await WebService.propertyDetail(widget.propertyId!).then((value)async{

    if (value.physically_challenged_images.isNotEmpty) {
      isSwitchedNotifier.value = true;
      // setState(() {
      //     isSwitchedNotifier.value = false;
      // });
      for (var mediaItem in value.physically_challenged_images) {
        // Assuming 'mediaItem' is of type 'Media' and has a 'url' field
        String? imageUrl =
            mediaItem.image; // Adjust this according to your Media class
        File? imageFile = await WebService.downloadImageAsFile(imageUrl);

        if (imageFile != null) {
          setState(() {
            images.add(imageFile);
          });
        }
      }
    }

    //  });
  }

  String? selectedCategory;

  @override
  Widget build(BuildContext context) {
    selectedCategory = context.watch<CategoryProvider>().selectedCategory;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            colors: [Colors.white, Color(0XFFE9EEFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "You're almost done !",
                  style: GoogleFonts.nunito(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                      fontSize: 26),
                ),
                const SizedBox(
                  height: 10,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                        width: MediaQuery.of(context).size.width * 0.7,
                        child: Text(
                            "Is your property accessible for tenants with mobility needs?",
                            overflow: TextOverflow.clip,
                            style: GoogleFonts.nunito(
                              fontSize: 16.0,
                              fontWeight: FontWeight.w600,
                              color: const Color(0XFF333333),
                            ))),
                    Transform.scale(
                      scale: 0.8,
                      child: ValueListenableBuilder(
                        valueListenable: isSwitchedNotifier,
                        builder: (context, value, child) {
                          return Switch(
                            activeColor: AppColors.secondary_color,
                            value: value,
                            onChanged: (newValue) {
                              isSwitchedNotifier.value = newValue;
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 10,
                ),
                ValueListenableBuilder(
                  valueListenable: isSwitchedNotifier,
                  builder: (context, value, child) {
                    return Visibility(
                      visible: value,
                      child: DottedBorder(
                        strokeWidth: 2.0,
                        borderType: BorderType.RRect,
                        radius: const Radius.circular(12),
                        child: InkWell(
                          onTap: () {
                            _getImageSource(context);
                          },
                          child: Container(
                            height: MediaQuery.sizeOf(context).height * 0.24,
                            width: MediaQuery.sizeOf(context).width,
                            decoration:
                                const BoxDecoration(color: Color(0XFFDCE5FF)),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset('assets/sampleUse/addImage.png'),
                                RichText(
                                  text: const TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Upload ',
                                        style: TextStyle(
                                          fontSize: 20.0,
                                          color: Color(0xff7F8487),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Photos',
                                        style: TextStyle(
                                          color: Color(0xff270082),
                                          fontSize: 20.0,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Text(
                                  '(Max 10 images: .JPEG, .JPG, .PNG - 5MB limit each)',
                                  style: TextStyle(fontSize: 12),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(
                  height: 20.0,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info,
                      color: AppColors.secondary_color,
                    ),
                    const SizedBox(
                      width: 5,
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.78,
                      child: Text(
                          "Note: If yes, please upload photos of ramps, elevators, or other accessible features to help tenants understand how easy it is to navigate the property.",
                          overflow: TextOverflow.clip,
                          style: AppTextStyles.properptyType),
                    ),
                  ],
                ),
                // const SizedBox(
                //   height: 10,
                // ),
                // Row(
                //   children: [
                //     Icon(
                //       Icons.info,
                //       color: AppColors.secondary_color,
                //     ),
                //     const SizedBox(
                //       width: 5,
                //     ),

                //     SizedBox(
                //       width: MediaQuery.of(context).size.width * 0.78,
                //       child: Text(
                //           "Max file size for property images: 5MB.\nAccepted formats: JPG or PNG.\nLimit: Maximum of 10 images.",
                //           // overflow: TextOverflow.clip,
                //           style: GoogleFonts.nunito(
                //               fontWeight: FontWeight.w500,
                //               fontSize: 12.px,
                //               color: Colors.black)),
                //     ),
                //   ],
                // ),

                // Visibility(
                //   visible: isSwitched,
                //   child: DottedBorder(
                //     strokeWidth: 2.0,
                //     borderType: BorderType.RRect,
                //     radius: const Radius.circular(12),
                //     child: InkWell(
                //       onTap: () {
                //         _getImageSource(context);
                //       },
                //       child: Container(
                //         height: 230.0,
                //         width: 353.0,
                //         decoration: BoxDecoration(
                //           color: const Color(0xff0024A5).withOpacity(0.1),
                //         ),
                //         child: Column(
                //           mainAxisAlignment: MainAxisAlignment.center,
                //           children: [
                //             Image.asset('assets/sampleUse/addImage.png'),
                //             RichText(
                //               text: const TextSpan(
                //                 children: [
                //                   TextSpan(
                //                     text: 'Choose ',
                //                     style: TextStyle(
                //                       fontSize: 20.0,
                //                       color: Color(0xff7F8487), // Customize color
                //                       fontWeight:
                //                           FontWeight.w700, // Customize fontWeight
                //                     ),
                //                   ),
                //                   TextSpan(
                //                     text: 'Photos',
                //                     style: TextStyle(
                //                       color: Color(0xff270082),
                //                       fontSize: 20.0,
                //                       fontWeight:
                //                           FontWeight.w700, // Customize fontStyle
                //                     ),
                //                   ),
                //                 ],
                //               ),
                //             ),
                //           ],
                //         ),
                //       ),
                //     ),
                //   ),
                // ),
                const SizedBox(
                  height: 20.0,
                ),
                ValueListenableBuilder(
                  valueListenable: isSwitchedNotifier,
                  builder: (context, value, child) {
                    return Visibility(
                      visible: value,
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8.0,
                          mainAxisSpacing: 8.0,
                        ),
                        itemCount: images.length,
                        itemBuilder: (BuildContext context, int index) {
                          return Stack(
                            children: [
                              InkWell(
                                onTap: () => _openImage(context, index),
                                child: Hero(
                                  tag: 'image_$index',
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8.0),
                                      image: DecorationImage(
                                        image: FileImage(images[index]),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // Positioned(
                              //   top: 0,
                              //   right: 0,
                              //   child: InkWell(
                              //     onTap: () {
                              //       _removeImage(index);
                              //     },
                              //     child: Icon(
                              //       Icons.close,
                              //       color: Colors.white,
                              //     ),
                              //   ),
                              // ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: InkWell(
                                  onTap: () {
                                    _removeImage(index);
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.75),
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    );
                  },
                )
                // Visibility(
                //   visible: isSwitched,
                //   child: GridView.builder(
                //     physics: NeverScrollableScrollPhysics(),
                //     shrinkWrap: true,
                //     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                //       crossAxisCount: 3,
                //       crossAxisSpacing: 8.0,
                //       mainAxisSpacing: 8.0,
                //     ),
                //     itemCount: images.length,
                //     itemBuilder: (BuildContext context, int index) {
                //       return Stack(
                //         children: [
                //           Container(
                //             decoration: BoxDecoration(
                //               borderRadius: BorderRadius.circular(8.0),
                //               image: DecorationImage(
                //                 image: FileImage(images[index]),
                //                 fit: BoxFit.cover,
                //               ),
                //             ),
                //           ),
                //           Positioned(
                //             top: 0,
                //             right: 0,
                //             child: InkWell(
                //               onTap: () {
                //                 _removeImage(index);
                //               },
                //               child: Icon(
                //                 Icons.close,
                //                 color: Colors.white,
                //               ),
                //             ),
                //           ),
                //         ],
                //       );
                //     },
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _getImageSource(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  _getImage(ImageSource.gallery);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: () {
                  _getImagesFromCamera();
                  // _getImage(ImageSource.camera);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _getImage(ImageSource source) async {
    final List<XFile>? pickedFiles =
        await _picker.pickMultiImage(imageQuality: 50);

    if (pickedFiles != null) {
      for (var pickedFile in pickedFiles) {
        File? image = File(pickedFile.path);
        // image = await WebService().cropImage(image.path);
        if (images.length < 10)
          setState(() {
            images.add(image);
          });
        print("${images}-=-=-=-==-===-=-=--");
      }
    }
  }

  Future<void> _getImagesFromCamera() async {
    List<XFile>? pickedFiles = [];
    // while (pickedFiles.length < 3) {
    XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.camera, imageQuality: 50);
    if (pickedFile != null) {
      pickedFiles.add(pickedFile);
    }
    //  else {
    //   break; // If user cancels, exit the loop
    // }
    // }

    if (pickedFiles.isNotEmpty) {
      for (var pickedFile in pickedFiles) {
        File? image = File(pickedFile.path);
        // image = await WebService().cropImage(image.path);
        if (images.length < 10)
          setState(() {
            images.add(image);
          });
        print("${images}-=-=-=-==-===-=-=--");
      }
    }
  }
}
