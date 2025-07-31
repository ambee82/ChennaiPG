import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/modal/propertyModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/keyboardUtils.dart';
import 'package:who_we/utils/updatedToastUtils.dart';
import 'package:who_we/view/newAddProp/addPropHome.dart';
import 'package:who_we/viewmodal/property_view_modal.dart';

import '../../constants/colorconstants.dart';

class NewAddImageDetails extends StatefulWidget {
  final bool? isresubmit;
  final int? propertyId;
  const NewAddImageDetails({super.key, this.isresubmit, this.propertyId});

  @override
  State<NewAddImageDetails> createState() => NewAddImageDetailsState();
}

class NewAddImageDetailsState extends State<NewAddImageDetails> {
  int? propertyId;
  List<File> images = [];
  List<File> panorama_images = [];
  final ImagePicker _picker = ImagePicker();
  PropertyResponse? propertResponse;
  late FocusNode _resubmitFocusNode;
  TextEditingController reSubmityCommands = TextEditingController();
  String? selectedCategory;

  bool isChecked = false;

   List<String> allowedImageTypes = ['jpg', 'jpeg', 'png'];
 int maxFileSizeBytes = 1 * 1024 * 1024; // 5MB
  @override
  void initState() {
    super.initState();
    getSource();
    _resubmitFocusNode = FocusNode();
    if (widget.isresubmit!) _getResubmitProperty();
  }

  void getSource() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? propertyid = await prefs.getInt('property_id');
    setState(() {
      propertyId = propertyid;
    });
  }

  Future<void> _getResubmitProperty() async {
    setState(() {
      images.clear();
      panorama_images.clear();
    });
    // var value = await WebService.propertyDetail(widget.propertyId!) ;
    await Provider.of<PropertyProvider>(context, listen: false)
        .fetchPropertyDetails(widget.propertyId!);
    var value = Provider.of<PropertyProvider>(context, listen: false).property;

    if (value!.media.isNotEmpty) {
      for (var mediaItem in value.media) {
        // Assuming 'mediaItem' is of type 'Media' and has a 'url' field
        String? imageUrl =
            mediaItem.filePath; // Adjust this according to your Media class
        File? imageFile = await WebService.downloadImageAsFile(imageUrl);

        if (imageFile != null) {
          setState(() {
            images.add(imageFile);
          });
        }
      }
    }

    // Convert physically_challenged_images (panorama images) to File
    if (value.image360.isNotEmpty) {
      for (var panoramaItem in value.image360) {
        // Assuming 'panoramaItem' is also of type 'Media' and has a 'url' field
        String? panoramaUrl = panoramaItem
            .filePath360; // Adjust this according to your Media class
        File? panoramaFile = await WebService.downloadImageAsFile(panoramaUrl);
        if (panoramaFile != null) {
          setState(() {
            panorama_images.add(panoramaFile);
          });
        }
      }
    }
    //  await WebService.propertyDetail(widget.propertyId!).then((value) async {

    // print("getting object from the images==${value.media.toString()}");
    // print("getting media details for panorama==>${value.image360.length}");

    //    if (value.media.isNotEmpty) {
    //   for (var mediaItem in value.media) {
    //     // Assuming 'mediaItem' is of type 'Media' and has a 'url' field
    //     String? imageUrl = mediaItem.filePath;  // Adjust this according to your Media class
    //     if (imageUrl != null) {
    //       File? imageFile = await WebService.downloadImageAsFile(imageUrl);

    //       if (imageFile != null) {
    //         setState(() {
    //          images.add(imageFile);
    //         });

    //       }
    //     }
    //   }
    // }

    // // Convert physically_challenged_images (panorama images) to File
    // if (value.image360.isNotEmpty) {
    //   for (var panoramaItem in value.image360) {
    //     // Assuming 'panoramaItem' is also of type 'Media' and has a 'url' field
    //     String? panoramaUrl = panoramaItem.filePath360;  // Adjust this according to your Media class
    //     if (panoramaUrl != null) {
    //       File? panoramaFile = await  WebService.downloadImageAsFile(panoramaUrl);
    //       if (panoramaFile != null) {
    //         setState(() {
    //         panorama_images.add(panoramaFile);
    //         });

    //       }
    //     }
    //   }
    // }
    //  });
  }

  Future<void> _getImage(ImageSource source) async {
    final List<XFile>? pickedFiles =
        await _picker.pickMultiImage(imageQuality: 50);

    if (pickedFiles != null) {
      for (var pickedFile in pickedFiles) {
        // File? image = File(pickedFile.path);
        // // image = await WebService().cropImage(image.path);
        // if (images.length < 10)
        //   setState(() {
        //     images.add(image);
        //   });
         await _validateAndAddImage(pickedFile);
      }
    }
  }

  Future<void> _validateAndAddImage(XFile pickedFile, {bool isPanorama = false}) async {
  try {
    // Check file type
    final extension = pickedFile.path.split('.').last.toLowerCase();
    if (!allowedImageTypes.contains(extension)) {
      SnackBarUtils.showErrorSnackBar(context, "Only JPG, JPEG, and PNG files are allowed");
      return;
    }

    // Check file size
    final file = File(pickedFile.path);
    final fileSize = await file.length();
    if (fileSize > maxFileSizeBytes) {
      SnackBarUtils.showErrorSnackBar(context, "Image size exceeds 5MB limit");
      return;
    }

    // If all checks pass, add the image
    if (isPanorama) {
      if (panorama_images.length < 10) {
        setState(() {
          panorama_images.add(file);
        });
      } else {
        SnackBarUtils.showErrorSnackBar(context, "Maximum 10 panorama images allowed");
      }
    } else {
      if (images.length < 10) {
        setState(() {
          images.add(file);
        });
      } else {
        SnackBarUtils.showErrorSnackBar(context, "Maximum 10 images allowed");
      }
    }
  } catch (e) {
    SnackBarUtils.showErrorSnackBar(context, "Error processing image: ${e.toString()}");
  }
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

  // _capture360Image() async {
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(builder: (context) => Capture360Image()),
  //   );
  // }

  // Future<void> _getImagesFromCamera() async {
  //   List<XFile>? pickedFiles = [];
  //   // while (pickedFiles.length < 3) {
  //   XFile? pickedFile =
  //       await _picker.pickImage(source: ImageSource.camera, imageQuality: 50);
  //   if (pickedFile != null) {
  //     pickedFiles.add(pickedFile);
  //   }
  //   //  else {
  //   //   break; // If user cancels, exit the loop
  //   // }
  //   // }

  //   if (pickedFiles.isNotEmpty) {
  //     for (var pickedFile in pickedFiles) {
  //       File? image = File(pickedFile.path);
  //       // image = await WebService().cropImage(image.path);
  //       if (images.length < 10)
  //         setState(() {
  //           images.add(image);
  //         });
  //     }
  //   }
  // }

  Future<void> _getImagesFromCamera() async {
  List<XFile>? pickedFiles = [];
  XFile? pickedFile = await _picker.pickImage(source: ImageSource.camera, imageQuality: 50);
  if (pickedFile != null) {
    await _validateAndAddImage(pickedFile);
  }
}

Future<void> _pick360Image() async {
  final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
  if (pickedFile != null) {
    await _validateAndAddImage(pickedFile, isPanorama: true);
  }
}

  // Future<void> _pick360Image() async {
  //   final pickedFile =
  //       await ImagePicker().pickImage(source: ImageSource.gallery);
  //   if (pickedFile != null) {
  //     final File file = File(pickedFile.path);

  //     setState(() {
  //       panorama_images.add(file);
  //     });
  //   }
  // }

  void _getImageSource(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('Choose from Gallery'),
                onTap: () {
                  _getImage(ImageSource.gallery);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text('Take a Photo'),
                onTap: () {
                  _getImagesFromCamera();
                  // _getImage(ImageSource.camera);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text('Upload 360° image'),

                ///360°
                onTap: () async {
                  _pick360Image();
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

  void _removeImage(int index) {
    setState(() {
      images.removeAt(index);
    });
  }

  void _removePanoramaImage(int index) {
    setState(() {
      panorama_images.removeAt(index);
    });
  }

  // Future<int> uploadImage() async {
  //   int returnValue = 0;
  //   print("getting the picture upload");

  //   if (images.isEmpty) {
  //     // ToastUtil.show("Please add some images", 0);
  //     SnackBarUtils.showErrorSnackBar(context, "Please upload property images");
  //     setState(() {
  //       returnValue = 0;
  //     });
  //   } else {
  //     print("getting the picture upload==>${propertyId}");
  //     SharedPreferences prefs = await SharedPreferences.getInstance();
  //     int? propertyid = await prefs.getInt('property_id');

  //     await WebService.addPropertyMedia(images, panorama_images, propertyid!,
  //             isChecked, widget.isresubmit ?? false, reSubmityCommands.text)
  //         .then((value) {
  //       setState(() {
  //         returnValue = value.statuscode;
  //         images.clear();
  //       });

  //       return returnValue;
  //     });
  //   }
  //   return returnValue;
  // }


Future<int> uploadImage() async {
  int returnValue = 0;
  
  if (images.isEmpty) {
    SnackBarUtils.showErrorSnackBar(context, "Please upload at least one property image");
    return 0;
  }

  // Check each image size again (in case something changed)
  for (var image in images) {
    final size = await image.length();
    if (size > maxFileSizeBytes) {
      SnackBarUtils.showErrorSnackBar(context, "One or more images exceed the 5MB limit");
      return 0;
    }
  }

  // Rest of your upload logic...
  SharedPreferences prefs = await SharedPreferences.getInstance();
  int? propertyid = await prefs.getInt('property_id');

  return await WebService.addPropertyMedia(
    images, 
    panorama_images, 
    propertyid!,
    isChecked, 
    widget.isresubmit ?? false, 
    reSubmityCommands.text
  ).then((value) {
    setState(() {
      returnValue = value.statuscode;
      images.clear();
    });
    return returnValue;
  });
}
  @override
  Widget build(BuildContext context) {
    selectedCategory = context.watch<CategoryProvider>().selectedCategory;
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 244, 246, 255),
      bottomNavigationBar: selectedCategory != "PG"
          ? SizedBox(
  height: 100,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Checkbox(
            value: isChecked,
            checkColor: Colors.white,
            activeColor: AppColors.secondary_color,
            visualDensity: VisualDensity.compact,
            onChanged: (bool? value) {
              setState(() {
                isChecked = value!;
                if (isChecked) {
                  //_saveForLaterUse();
                } else {
                  print("getting true");
                  //_removeLaterUse();
                }
              });
            },
          ),
          Flexible(
            child: Text(
              "Save as Draft",
              style: AppTextStyles.properptyType,
            ),
          ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0),
        child: Text(
          "Note: By selecting Save for Later, your property details will be saved and can be reused for future listings.",
          style: AppTextStyles.properptyType,
        ),
      ),
    ],
  ),
)

          : null,
      body: SingleChildScrollView(
        child: Container(
           decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.white, Color(0XFFE9EEFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "Add Photos of Your Property",
                      // overflow: TextOverflow.clip,
                       style: AppTextStyles.inputForm
                    ),
                    Text(
                      "*",
                      // overflow: TextOverflow.clip,
                      style: GoogleFonts.nunito(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 10,
                ),
                DottedBorder(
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
                      decoration: BoxDecoration(
                        color: Color(0XFFDCE5FF)
                      ),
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
                                    color: Color(0xff7F8487), // Customize color
                                    fontWeight:
                                        FontWeight.w700, // Customize fontWeight
                                  ),
                                ),
                                TextSpan(
                                  text: 'Photos',
                                  style: TextStyle(
                                    color: Color(0xff270082),
                                    fontSize: 20.0,
                                    fontWeight:
                                        FontWeight.w700, // Customize fontStyle
                                  ),
                                ),
                              ],
                            ),
                          ),
                           Text(
                                  '(Max 10 images: .JPEG, .JPG, .PNG - 1MB limit each)',style: TextStyle(fontSize: 12) ,
                                )
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20.0,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset(
                      'assets/sampleUse/info.png',
                      height: 20,
                      width: 20,
                    ),
                    const SizedBox(
                      width: 5,
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.78,
                      child: Text(
                          "360° photos help attract more tenant interest. High-quality images increase visibility and trust.",
                          // overflow: TextOverflow.clip,
                           style: AppTextStyles.properptyType),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 20.0,
                ),
                GridView.builder(
                  physics: NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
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
                              child: Icon(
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
                const SizedBox(
                  height: 20.0,
                ),
                GridView.builder(
                  physics: NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8.0,
                    mainAxisSpacing: 8.0,
                  ),
                  itemCount: panorama_images.length,
                  itemBuilder: (BuildContext context, int index) {
                    return Stack(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.0),
                                image: DecorationImage(
                                  image: FileImage(panorama_images[index]),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.5),
                                    borderRadius: BorderRadius.circular(30)),
                                child: Image.asset(
                                    'assets/icons/360_overlay_icon.png'),
                              ),
                            ),
                          ],
                        ),
                        Positioned(
                          top: 0,
                          right: 0,
                          child: InkWell(
                            onTap: () {
                              _removePanoramaImage(index);
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.75),
                              ),
                              child: Icon(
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
                SizedBox(
                  height: 10,
                ),
                if (widget.isresubmit!)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Resubmit comments",
                      style: AppTextStyles.inputForm
                    ),
                  ),
                if (widget.isresubmit!)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: TextFormField(
                      focusNode: _resubmitFocusNode,
                      // enabled: widget.isFreeze,
                      textInputAction: TextInputAction.done,
                      maxLines: 3,
                      onEditingComplete: () {
                        KeyboardUtil.hideKeyboard(context);
                      },
                      onFieldSubmitted: (value) {
                        KeyboardUtil.hideKeyboard(context);
                      },
                      onChanged: (value) {
                        setState(() {
                          reSubmityCommands.text = value;
                        });
                      },
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r"[a-zA-Z0-9\s@&_,-\.']")),
                      ],
                      decoration: InputDecoration(
                        fillColor: Color.fromRGBO(217, 217, 217, 0.2),
                        filled: true,
                        hintText: "Enter here...",
                                  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(5),
    borderSide: const BorderSide(color: Color(0XFFC7D5FF)),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(5),
    borderSide: const BorderSide(color: Color(0XFFC7D5FF)),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(5),
    borderSide: const BorderSide(color: Color(0XFFC7D5FF), width: 2),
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
