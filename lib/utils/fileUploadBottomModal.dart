import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:file_picker/file_picker.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/view/bottom_modals/register_modal.dart';

class FileUpload extends StatefulWidget {
  final void Function(File?) onFilePicked;
  final String title;
  final bool? isProfile;
  final void Function(int)? onIdSelected;
  FileUpload(
      {super.key,
      required this.onFilePicked,
      required this.title,
      this.isProfile,
      this.onIdSelected});

  @override
  State<FileUpload> createState() => _FileUploadState();
}

class _FileUploadState extends State<FileUpload> {
  File? _pickedFile;
  final ImagePicker _imagePicker = ImagePicker();
  int _selectedID = 0;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setState(() {
      _pickedFile = null;
    });
  }

  void _onIdChanged(int id) {
    setState(() {
      _selectedID = id;
    });
    if (widget.onIdSelected != null) {
      widget.onIdSelected!(id); // Call the callback
    }
  }

  void _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'jpg',
        'jpeg',
        'png',
        'pdf',
      ],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _pickedFile = File(result.files.single.path!);
      });
    }
  }

  void _pickImageFromCamera() async {
    final XFile? image =
        await _imagePicker.pickImage(source: ImageSource.camera);

    if (image != null) {
      setState(() {
        _pickedFile = File(image.path);
      });
    }
  }

  void _removeFile() {
    setState(() {
      _pickedFile = null;
      // widget.onFilePicked(null);
    });
  }

  //   _showFileUploadOptions(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(15.0)),
  //     ),
  //     builder: (BuildContext context) {
  //       return Wrap(
  //         children: <Widget>[
  //           ListTile(
  //             leading: const Icon(Icons.attach_file_outlined),
  //             title: const Text('Upload from File'),
  //             onTap: () {
  //               Navigator.pop(context);
  //               _pickFile();
  //             },
  //           ),
  //           ListTile(
  //             leading: const Icon(Icons.camera_alt_outlined),
  //             title: const Text('Upload from Camera'),
  //             onTap: () {
  //               Navigator.pop(context);
  //               _pickImageFromCamera();
  //             },
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        // height: 500,
        color: Colors.white,
        width: MediaQuery.of(context).size.width,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              const SizedBox(
                height: 4.59,
              ),
              Container(
                width: 54,
                height: 10,
                decoration: BoxDecoration(
                    color: AppColors.textfield_color,
                    border: const Border(),
                    borderRadius: BorderRadius.circular(25)),
              ),
              const SizedBox(
                height: 10,
              ),
              Text(
                '${widget.title}',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                    fontSize: 18, fontWeight: FontWeight.w400),
              ),
              const SizedBox(
                height: 10,
              ),
              //if (widget.isProfile != null && widget.isProfile!)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  "Note: Please upload valid documents like an Aadhar card, property tax receipt, or utility bill for verification.",
                  style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.black),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              //  customSetUpField1(
              //           'ID proof',
              //           Container(
              //             // height: 60,
              //             padding: EdgeInsets.only(top: 10),
              //             child: GovernmentIdDropdown(
              //                        onSelectionChanged: _onIdChanged,
              //                     ),
              //           ),
              //         ),
              //                     SizedBox(height: 10,),
              InkWell(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(15.0)),
                    ),
                    builder: (BuildContext context) {
                      return Wrap(
                        children: <Widget>[
                          ListTile(
                            leading: const Icon(Icons.attach_file_outlined),
                            title: const Text('Upload from File'),
                            onTap: () {
                              Navigator.pop(context);
                              _pickFile();
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.camera_alt_outlined),
                            title: const Text('Upload from Camera'),
                            onTap: () {
                              Navigator.pop(context);
                              _pickImageFromCamera();
                            },
                          ),
                        ],
                      );
                    },
                  );
                },
                child: Card(
                  color: AppColors.secondary_color.withOpacity(0.1),
                  surfaceTintColor: Colors.white,
                  child: Container(
                    height: 120,
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 50,
                            width: 44,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.white,
                            ),
                            child: const Center(
                              child: Icon(Icons.attach_file_outlined),
                            ),
                          ),
                          Text(
                            'Upload Document',
                            style: GoogleFonts.nunito(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.black.withOpacity(0.5)),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (_pickedFile != null)
                Container(
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.black),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            _pickedFile!.path.split('/').last,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.nunito(fontSize: 16),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: _removeFile,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 30),
              if (_pickedFile != null)
                CustomButtons(
                    title: "Upload",
                    buttonTypeOutline: false,
                    borderPriColor: false,
                    secondaryColor: true,
                    onPress: () {
                      widget.onFilePicked(_pickedFile);
                      Navigator.pop(context);
                    },
                    buttonfullwidth: true),
              // SizedBox(
              //   height: 20,
              // )
            ],
          ),
        ),
      ),
    );
  }

  Widget customSetUpField1(
    String title,
    Widget widget1,
  ) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title == ""
              ? const SizedBox()
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.inputForm,
                    ),
                    Text(
                      "*",
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w400,
                          fontSize: 15.px,
                          color: Colors.red),
                    ),
                  ],
                ),
          widget1,
        ],
      ),
    );
  }
}

class FileUpload1 extends StatefulWidget {
  final void Function(File?) onFilePicked;
  final String title;
  final String title1;
  final bool? isProfile;
  final void Function(int)? onIdSelected;
  FileUpload1(
      {super.key,
      required this.onFilePicked,
      required this.title,
      required this.title1,
      this.isProfile,
      this.onIdSelected});

  @override
  State<FileUpload1> createState() => _FileUpload1State();
}

class _FileUpload1State extends State<FileUpload1> {
  File? _pickedFile;
  final ImagePicker _imagePicker = ImagePicker();
  int _selectedID = 0;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setState(() {
      _pickedFile = null;
    });
  }

  void _onIdChanged(int id) {
    setState(() {
      _selectedID = id;
    });
    if (widget.onIdSelected != null) {
      widget.onIdSelected!(id); // Call the callback
    }
  }

  void _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'jpg',
        'jpeg',
        'png',
        'pdf',
      ],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _pickedFile = File(result.files.single.path!);
      });
    }
  }

  void _pickImageFromCamera() async {
    final XFile? image =
        await _imagePicker.pickImage(source: ImageSource.camera);

    if (image != null) {
      setState(() {
        _pickedFile = File(image.path);
      });
    }
  }

  void _removeFile() {
    setState(() {
      _pickedFile = null;
      // widget.onFilePicked(null);
    });
  }

  //   _showFileUploadOptions(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(15.0)),
  //     ),
  //     builder: (BuildContext context) {
  //       return Wrap(
  //         children: <Widget>[
  //           ListTile(
  //             leading: const Icon(Icons.attach_file_outlined),
  //             title: const Text('Upload from File'),
  //             onTap: () {
  //               Navigator.pop(context);
  //               _pickFile();
  //             },
  //           ),
  //           ListTile(
  //             leading: const Icon(Icons.camera_alt_outlined),
  //             title: const Text('Upload from Camera'),
  //             onTap: () {
  //               Navigator.pop(context);
  //               _pickImageFromCamera();
  //             },
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        // height: 500,
        color: Colors.white,
        width: MediaQuery.of(context).size.width,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              const SizedBox(
                height: 4.59,
              ),
              Container(
                width: 54,
                height: 10,
                decoration: BoxDecoration(
                    color: AppColors.textfield_color,
                    border: const Border(),
                    borderRadius: BorderRadius.circular(25)),
              ),
              const SizedBox(
                height: 10,
              ),
              Text(
                '${widget.title}',
                textAlign: TextAlign.center,
                style: GoogleFonts.nunito(
                    fontSize: 18, fontWeight: FontWeight.w400),
              ),
              const SizedBox(
                height: 10,
              ),
              // Text(
              //   '${widget.title1}',
              //   textAlign: TextAlign.center,
              //   style: GoogleFonts.nunito(
              //       fontSize: 18,fontWeight: FontWeight.w400),
              // ),
              // SizedBox(
              //   height: 10,
              // ),
              // if (widget.isProfile != null && widget.isProfile!)
              //   Text(
              //     "Note: First and last name are not editable when editing the profile.",
              //     style: GoogleFonts.nunito(
              //         fontSize: 14,
              //         fontWeight: FontWeight.w400,
              //         color: Colors.black),
              //   ),
              const SizedBox(
                height: 10,
              ),
              customSetUpField1(
                'ID Type',
                Container(
                  // height: 60,
                  padding: const EdgeInsets.only(top: 10),
                  child: GovernmentIdDropdown(
                    onSelectionChanged: _onIdChanged,
                    selectedId: 1,
                  ),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              InkWell(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(15.0)),
                    ),
                    builder: (BuildContext context) {
                      return Wrap(
                        children: <Widget>[
                          ListTile(
                            leading: const Icon(Icons.attach_file_outlined),
                            title: const Text('Upload from File'),
                            onTap: () {
                              Navigator.pop(context);
                              _pickFile();
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.camera_alt_outlined),
                            title: const Text('Upload from Camera'),
                            onTap: () {
                              Navigator.pop(context);
                              _pickImageFromCamera();
                            },
                          ),
                        ],
                      );
                    },
                  );
                },
                child: Card(
                  color: AppColors.secondary_color.withOpacity(0.1),
                  surfaceTintColor: Colors.white,
                  child: Container(
                    height: 120,
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 50,
                            width: 44,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.white,
                            ),
                            child: const Center(
                              child: Icon(Icons.attach_file_outlined),
                            ),
                          ),
                          Text(
                            'Upload ID',
                            style: GoogleFonts.nunito(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.black.withOpacity(0.5)),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (_pickedFile != null)
                Container(
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.black),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            _pickedFile!.path.split('/').last,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.nunito(fontSize: 16),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: _removeFile,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 30),
              if (_pickedFile != null)
                CustomButtons(
                    title: "Upload",
                    buttonTypeOutline: false,
                    borderPriColor: false,
                    onPress: () {
                      widget.onFilePicked(_pickedFile);
                      Navigator.pop(context);
                    },
                    buttonfullwidth: true),
              // SizedBox(
              //   height: 20,
              // )
            ],
          ),
        ),
      ),
    );
  }

  Widget customSetUpField1(
    String title,
    Widget widget1,
  ) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title == ""
              ? const SizedBox()
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.inputForm,
                    ),
                    Text(
                      "*",
                      style: GoogleFonts.nunito(
                          fontWeight: FontWeight.w400,
                          fontSize: 15.px,
                          color: Colors.red),
                    ),
                  ],
                ),
          widget1,
        ],
      ),
    );
  }
}
