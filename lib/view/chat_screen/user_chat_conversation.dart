import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart'
    show CancelToken, Dio, DioException, DioExceptionType;
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart' show GoogleFonts;
import 'package:intl/intl.dart';
import 'package:logger/logger.dart' show Logger;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:who_we/constants/colorconstants.dart' show AppColors;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
// void main() {
//   WidgetsFlutterBinding.ensureInitialized();

//   // Plugin must be initialized before using
//   await FlutterDownloader.initialize(
//     debug: true, // optional: set to false to disable printing logs to console (default: true)
//     ignoreSsl: true // option: set to false to disable working with http links (default: false)
//   );

//   runApp(/*...*/)
// }

class ChatConversationScreen extends StatefulWidget {
  final String chatId;
  final String myWowId;

  ChatConversationScreen({required this.chatId, required this.myWowId});

  @override
  _ChatConversationScreenState createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen>
    with WidgetsBindingObserver {
  final TextEditingController _messageController = TextEditingController();
  late final ScrollController _scrollController;
  Future<Map<String, dynamic>>? _otherUserFuture;

  // CHANGE: Added state variable to store other user's WowId
  String? _otherWowId;

  final _recorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _audioPath;
  bool _isRecording = false;

  // Audio playback state
  bool _isPlaying = false;
  Duration _audioDuration = Duration.zero;
  Duration _audioPosition = Duration.zero;
  String? _currentlyPlayingUrl;

  // Attachment handling
  File? _selectedFile;
  String? _selectedFileName;
  String? _selectedFileType;
  bool _isSendingFile = false;
  double _uploadProgress = 0.0;
  bool _showUploadProgress = false;

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>?
      _downloadProgressController;
  bool _isDownloading = false;

  late FocusNode _focusNode;

  String? firstName, lastName;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _focusNode = FocusNode();
    _updateOnlineStatus(true);
    WidgetsBinding.instance.addObserver(this);
    _scrollToBottom();
    _otherUserFuture = _getOtherUser();
    _initAudioPlayer();
    _markMessagesAsRead();
    _otherUserFuture!.then((user) {
      if (mounted) {
        setState(() {
          firstName = user['firstName'] ?? "";
          lastName = user['lastName'] ?? "";
        });
      }
    });
  }

  void _initAudioPlayer() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      setState(() {
        _isPlaying = state == PlayerState.playing;
      });
    });

    _audioPlayer.onDurationChanged.listen((duration) {
      setState(() {
        _audioDuration = duration;
      });
    });

    _audioPlayer.onPositionChanged.listen((position) {
      setState(() {
        _audioPosition = position;
      });
    });

    _audioPlayer.onPlayerComplete.listen((event) {
      setState(() {
        _isPlaying = false;
        _audioPosition = Duration.zero;
        _currentlyPlayingUrl = null;
      });
    });
  }

  Future<void> _sendMessage() async {
    String message = _messageController.text.trim();

    // Send text message if there's text
    if (message.isNotEmpty) {
      try {
        await FirebaseFirestore.instance.collection('messages').add({
          'chatId': widget.chatId,
          'senderWowId': widget.myWowId,
          'message': message,
          // CHANGE: Added receiverWowId and read fields
          'receiverWowId': _otherWowId,
          'messageType': 'text',
          'timestamp': FieldValue.serverTimestamp(),
          'status': 'delivered',
          // CHANGE: Added read field explicitly for text messages
          'read': false,
        });
        _messageController.clear();
          // ✅ Send push notification after sending message
      await _sendNotification(
        userId: _otherWowId!, // receiver ID
        title: "New Message Received",
        body: message,
      );
      } catch (e) {
        print('Error sending message: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message')),
        );
      }
    }

    // Send attachment if there's one selected
    if (_selectedFile != null) {
      await _uploadFile(_selectedFile!, _selectedFileName!);
      setState(() {
        _selectedFile = null;
        _selectedFileName = null;
        _selectedFileType = null;
      });
    }

    Future.delayed(Duration(milliseconds: 100), _scrollToBottom);
  }

  Future<void> _updateTypingStatus(bool isTyping) async {
    await FirebaseFirestore.instance
        .collection('userchats')
        .doc(widget.chatId)
        .update({
      'typing': {
        widget.myWowId: isTyping,
      },
    });
  }

  Future<void> _updateOnlineStatus(bool isOnline) async {
    DocumentReference userRef =
        FirebaseFirestore.instance.collection('appuser').doc(widget.myWowId);

    DocumentSnapshot userDoc = await userRef.get();
    if (!userDoc.exists) {
      await userRef.set({
        'isOnline': isOnline,
        'lastSeen': DateTime.now(),
      });
    } else {
      await userRef.update({
        'isOnline': isOnline,
        'lastSeen': DateTime.now(),
      });
    }
  }

  Future<Map<String, dynamic>> _getOtherUser() async {
    try {
      DocumentSnapshot chatDoc = await FirebaseFirestore.instance
          .collection('userchats')
          .doc(widget.chatId)
          .get();
      if (!chatDoc.exists) {
        throw Exception('Chat document does not exist');
      }

      var chat = chatDoc.data() as Map<String, dynamic>;
      // String otherWowId = chat['tenantWowId'] == widget.myWowId
      //     ? chat['ownerWowId']
      //     : chat['tenantWowId'];
      // CHANGE: Store otherWowId in state
      _otherWowId = chat['tenantWowId'] == widget.myWowId
          ? chat['ownerWowId']
          : chat['tenantWowId'];

      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('appuser')
          .doc(_otherWowId)
          .get();
      if (!userDoc.exists) {
        throw Exception('User document does not exist');
      }

      return userDoc.data() as Map<String, dynamic>;
    } catch (e) {
      print('Error fetching other user: $e');
      return {};
    }
  }

  // CHANGE: Added method to mark messages as read
  Future<void> _markMessagesAsRead() async {
    try {
      QuerySnapshot unreadMessages = await FirebaseFirestore.instance
          .collection('messages')
          .where('chatId', isEqualTo: widget.chatId)
          .where('receiverWowId', isEqualTo: widget.myWowId)
          .where('read', isEqualTo: false)
          .get();

      WriteBatch batch = FirebaseFirestore.instance.batch();
      for (var doc in unreadMessages.docs) {
        batch.update(doc.reference, {'read': true});
      }
      await batch.commit();
    } catch (e) {
      print('Error marking messages as read: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to mark messages as read')),
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          Platform.isAndroid
              ? _scrollController.position.maxScrollExtent + 1000
              : _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } else {
        Future.delayed(const Duration(milliseconds: 300), () {
          _scrollToBottom();
        });
      }
    });
  }

  Future<void> _sendNotification({
  required String userId,
  required String title,
  required String body,
}) async {
  final url = Uri.parse('https://hoveerent.com/api/public/api/send-notification');

  final payload = {
    'userId': userId,
    'title': title,
    'body': body,
  };
   SharedPreferences prefs = await SharedPreferences.getInstance();
   var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
  try {
    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(payload),
    );

    if (response.statusCode == 200) {
      print('Notification sent successfully');
    } else {
      print('Failed to send notification: ${response.statusCode} ${response.body}');
    }
  } catch (e) {
    print('Notification error: $e');
  }
}


  @override
  void dispose() {
    _audioPlayer.dispose();
    _downloadProgressController?.close();
    _recorder.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _focusNode.dispose();
    _updateOnlineStatus(false);
    super.dispose();
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'jpg',
        'jpeg',
        'png',
        'gif',
        'mp4',
        'pdf',
        'doc',
        'docx'
      ],
    );

    if (result != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _selectedFileName = result.files.single.name;
        _selectedFileType = result.files.single.extension;
      });

      // Show preview but don't upload yet
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('File selected. Tap send to share it.'),
          action: SnackBarAction(
            label: 'Cancel',
            onPressed: () {
              setState(() {
                _selectedFile = null;
                _selectedFileName = null;
                _selectedFileType = null;
              });
            },
          ),
        ),
      );
    }
  }

  Future<void> _uploadFile(File file, String fileName) async {
    setState(() {
      _isSendingFile = true;
    });

    try {
      String uniqueFileName =
          '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      String fileType = fileName.split('.').last.toLowerCase();
      String messageType = 'attachment';

      // Determine storage path based on file type
      String storagePath = 'chat_attachments/${widget.chatId}/$uniqueFileName';

      if (fileType == 'aac' || fileType == 'mp3' || fileType == 'wav') {
        storagePath = 'chat_voices/${widget.chatId}/$uniqueFileName';
        messageType = 'voice';
      }

      Reference ref = FirebaseStorage.instance.ref().child(storagePath);

      UploadTask uploadTask = ref.putFile(file);
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        setState(() {
          _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
          _showUploadProgress = true;
        });
      });
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      await _sendMessageWithAttachment(downloadUrl, messageType, fileName);
    } catch (e) {
      Logger().e("Error uploading file: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload file')),
      );
    } finally {
      setState(() {
        _isSendingFile = false;
      });
    }
  }

  Future<void> _sendMessageWithAttachment(
      String fileUrl, String messageType, String? fileName) async {
    try {
      await FirebaseFirestore.instance.collection('messages').add({
        'chatId': widget.chatId,
        'senderWowId': widget.myWowId,
        // CHANGE: Added receiverWowId and read fields
        'receiverWowId': _otherWowId,
        'fileUrl': fileUrl,
        'fileName': fileName,
        'messageType': messageType,
        'timestamp': FieldValue.serverTimestamp(),
        'status': 'delivered',
        'read': false,
      });
        await _sendNotification(
        userId: _otherWowId!, // receiver ID
        title: "New Message Received",
        body: messageType,
      );
      _scrollToBottom();
    } catch (e) {
      Logger().e("Error sending message with attachment: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send attachment')),
      );
    }
  }

  Future<void> _recordVoice() async {
    try {
      if (await _recorder.hasPermission()) {
        final tempDir = await getTemporaryDirectory();
        _audioPath =
            '${tempDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.aac';
        await _recorder.start(const RecordConfig(), path: _audioPath!);
        setState(() => _isRecording = true);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Recording started... Tap to stop')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Microphone permission denied')),
        );
      }
    } catch (e) {
      Logger().e("Error starting recording: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to start recording')),
      );
    }
  }

  Future<void> _stopRecording() async {
    try {
      String? recordedPath = await _recorder.stop();
      setState(() => _isRecording = false);

      if (recordedPath != null && File(recordedPath).existsSync()) {
        // Show processing indicator
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 16),
                Text('Processing voice message...'),
              ],
            ),
            duration: Duration(seconds: 2),
          ),
        );

        await _uploadVoice(File(recordedPath));
      }
    } catch (e) {
      Logger().e("Error stopping recording: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save recording')),
      );
    }
  }

  Future<void> _uploadVoice(File audioFile) async {
    setState(() {
      _isSendingFile = true;
    });
    try {
      String uniqueFileName =
          'voice_${DateTime.now().millisecondsSinceEpoch}.aac';
      Reference ref = FirebaseStorage.instance
          .ref()
          .child('chat_voices/${widget.chatId}/$uniqueFileName');

      UploadTask uploadTask = ref.putFile(audioFile);
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        setState(() {
          _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
          _showUploadProgress = true;
        });
      });
      TaskSnapshot snapshot = await uploadTask;
      String audioUrl = await snapshot.ref.getDownloadURL();

      await _sendMessageWithAttachment(audioUrl, 'voice', 'Voice message');
    } catch (e) {
      Logger().e("Error uploading voice message: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload voice message')),
      );
    } finally {
      setState(() {
        _isSendingFile = false;
      });
    }
  }

  Future<void> _playAudio(String audioUrl) async {
    try {
      if (_isPlaying && _currentlyPlayingUrl == audioUrl) {
        await _audioPlayer.pause();
      } else {
        if (_currentlyPlayingUrl != audioUrl) {
          await _audioPlayer.stop();
          await _audioPlayer.play(UrlSource(audioUrl));
          setState(() {
            _currentlyPlayingUrl = audioUrl;
          });
        } else {
          await _audioPlayer.resume();
        }
      }
    } catch (e) {
      Logger().e("Error playing audio: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to play audio')),
      );
    }
  }

  @override
  void didChangeMetrics() {
    _scrollToBottom();
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null || timestamp is! Timestamp) return 'Just now';
    DateTime date = timestamp.toDate();
    return DateFormat('h:mm a').format(date); // 12-hour format with AM/PM
  }

  Widget _buildFileAttachment(String fileUrl, String? fileName, bool isMe) {
    final fileExtension = fileName?.split('.').last.toLowerCase() ?? 'file';

    IconData fileIcon;
    Color iconColor;

    switch (fileExtension) {
      case 'pdf':
        fileIcon = Icons.picture_as_pdf;
        iconColor = Colors.red;
        break;
      case 'doc':
      case 'docx':
        fileIcon = Icons.description;
        iconColor = Colors.blue;
        break;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return _buildImageAttachment(fileUrl, isMe);
      default:
        fileIcon = Icons.insert_drive_file;
        iconColor = Colors.grey;
    }

    return GestureDetector(
      onTap: () => _showAttachmentOptions(fileUrl, fileName),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            bottomRight: isMe ? Radius.zero : const Radius.circular(20),
            topLeft: const Radius.circular(10),
            bottomLeft: isMe ? const Radius.circular(20) : Radius.zero,
            topRight: const Radius.circular(10),
          ),
          color: isMe ? Color(0XFFE8EDFF) : Color(0XFFD7DAE3),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(fileIcon, color: Colors.grey, size: 36),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 150,
                  child: Text(
                    fileName ?? 'Attachment',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.nunito(
                      color: Colors.black,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Tap to view options',
                  style: GoogleFonts.nunito(
                    color: Colors.black,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageAttachment(String fileUrl, bool isMe) {
    return GestureDetector(
      onTap: () => _showImageOptions(fileUrl),
      child: Container(
        constraints: BoxConstraints(maxWidth: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isMe ? AppColors.primary_color : AppColors.secondary_color,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: fileUrl,
            placeholder: (context, url) => Container(
              width: 200,
              height: 200,
              color: Colors.grey[300],
              child: Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Icon(Icons.error),
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceMessage(String voiceUrl, bool isMe) {
    final bool isCurrentPlaying = _currentlyPlayingUrl == voiceUrl;

    return Container(
      width: MediaQuery.of(context).size.width * 0.7,
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomRight: isMe ? Radius.zero : const Radius.circular(20),
          topLeft: const Radius.circular(10),
          bottomLeft: isMe ? const Radius.circular(20) : Radius.zero,
          topRight: const Radius.circular(10),
        ),
        color: isMe ? Color(0XFFE8EDFF) : Color(0XFFD7DAE3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(
                  isCurrentPlaying && _isPlaying
                      ? Icons.pause
                      : Icons.play_arrow,
                  color: AppColors.secondary_color,
                  size: 24,
                ),
                onPressed: () => _playAudio(voiceUrl),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.secondary_color,
                    inactiveTrackColor: AppColors.secondary_color,
                    trackHeight: 2,
                    thumbColor: AppColors.secondary_color,
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
                    overlayColor: AppColors.secondary_color.withAlpha(32),
                    overlayShape: RoundSliderOverlayShape(overlayRadius: 12),
                  ),
                  child: Slider(
                    min: 0,
                    max: _audioDuration.inSeconds.toDouble(),
                    value: isCurrentPlaying
                        ? _audioPosition.inSeconds.toDouble()
                        : 0,
                    onChanged: (value) async {
                      await _audioPlayer.seek(Duration(seconds: value.toInt()));
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  isCurrentPlaying
                      ? "${_audioPosition.inMinutes}:${(_audioPosition.inSeconds % 60).toString().padLeft(2, '0')}"
                      : "0:00",
                  style: GoogleFonts.nunito(
                    color: Colors.black,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextMessage(String text, bool isMe) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomRight: isMe ? Radius.zero : const Radius.circular(20),
          topLeft: const Radius.circular(10),
          bottomLeft: isMe ? const Radius.circular(20) : Radius.zero,
          topRight: const Radius.circular(10),
        ),
        color: isMe ? Color(0XFFE8EDFF) : Color(0XFFD7DAE3),
      ),
      constraints:
          BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
      child: Text(
        text,
        style: GoogleFonts.nunito(
            color: Colors.black, fontSize: 16, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildProfileIcon(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, right: 8.0),
      child: Text(
        text,
        style: GoogleFonts.nunito(
            color: Color(0XFF6E6E6E),
            fontSize: 10,
            fontWeight: FontWeight.w500),
      ),
    );
  }

  void _showAttachmentOptions(String fileUrl, String? fileName) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.download),
                title: Text('Download'),
                onTap: () {
                  Navigator.pop(context);
                  _downloadFile(fileUrl, fileName);
                },
              ),
              ListTile(
                leading: Icon(Icons.share),
                title: Text('Share'),
                onTap: () {
                  Navigator.pop(context);
                  _shareFile(fileUrl);
                },
              ),
              ListTile(
                leading: Icon(Icons.open_in_new),
                title: Text('Open'),
                onTap: () {
                  Navigator.pop(context);
                  _openFile(fileUrl);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showImageOptions(String imageUrl) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.zoom_in),
                title: Text('View Full Screen'),
                onTap: () {
                  Navigator.pop(context);
                  _showFullScreenImage(imageUrl);
                },
              ),
              ListTile(
                leading: Icon(Icons.download),
                title: Text('Download'),
                onTap: () {
                  Navigator.pop(context);
                  _downloadFile(imageUrl,
                      'image_${DateTime.now().millisecondsSinceEpoch}.jpg');
                },
              ),
              ListTile(
                leading: Icon(Icons.share),
                title: Text('Share'),
                onTap: () {
                  Navigator.pop(context);
                  _shareFile(imageUrl);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showFullScreenImage(String imageUrl) async {
    await showDialog(
      context: context,
      builder: (context) => Dialog(
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: InteractiveViewer(
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              placeholder: (context, url) =>
                  Center(child: CircularProgressIndicator()),
              errorWidget: (context, url, error) => Icon(Icons.error),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _downloadFile(String url, String? fileName) async {
    try {
      // Check storage permission
      //final status = await Permission.storage.request();
      final manageStatus = await Permission.manageExternalStorage.request();
      if (!manageStatus.isGranted) {
        if (manageStatus.isPermanentlyDenied) {
          await openAppSettings();
        }
        return;
      }

      // Get download directory
      final downloadsDir = Platform.isAndroid
          ? (await getExternalStorageDirectory()) ??
              Directory('/storage/emulated/0/Download')
          : await getApplicationDocumentsDirectory();

      if (!await downloadsDir.exists()) {
        throw 'Could not access downloads directory';
      }

      // Create file path
      final savePath =
          '${downloadsDir.path}/${fileName ?? 'download_${DateTime.now().millisecondsSinceEpoch}'}';

      // Download in background
      await Dio().download(url, savePath);

      // Show completion notification
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Download complete: $savePath'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'OPEN',
            onPressed: () => OpenFile.open(savePath),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Download failed: ${e.toString()}'),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  Future<void> _shareFile(String url) async {
    try {
      await Share.share('Check out this file: $url');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to share file')),
      );
    }
  }

  // Future<void> _openFile(String url) async {
  //     final hasPermission = await _checkStoragePermission();
  // if (!hasPermission) return;
  //   try {
  //     final result = await OpenFile.open(url);
  //     Logger().e("Error opening file: ${result.message}");
  //     if (result.type != ResultType.done) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text('Could not open file: ${result.message}')),
  //       );
  //     }
  //   } catch (e) {
  //     Logger().e("Error opening file: $e");
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Failed to open file')),
  //     );
  //   }
  // }
  Future<void> _openFile(String url) async {
    try {
      // First try to open in browser
      if (await canLaunch(url)) {
        bool launched = await launch(
          url,
          forceSafariVC: false,
          forceWebView: false,
        );

        if (!launched) {
          throw 'Browser failed to open URL';
        }
      } else {
        throw 'No browser available';
      }
    } catch (e) {
      // Fallback to download and open locally
      Logger().e("Browser open failed, trying download: $e");
      await _downloadAndOpenFile(url);
    }
  }

  Future<void> _downloadAndOpenFile(String url) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final fileName = url.split('/').last;
      final filePath = '${tempDir.path}/$fileName';
      final file = File(filePath);

      if (!await file.exists()) {
        await Dio().download(url, filePath);
      }

      final result = await OpenFile.open(filePath);

      if (result.type != ResultType.done) {
        throw 'Could not open downloaded file';
      }
    } catch (e) {
      Logger().e("Error opening file: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open file: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    var w = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: () => _focusNode.unfocus(),
      child: Scaffold(
        // appBar: AppBar(
        //   backgroundColor: AppColors.secondary_color,
        // surfaceTintColor: Colors.white,
        // leadingWidth: 50,
        // automaticallyImplyLeading: false,
        // leading: IconButton(
        //     onPressed: () async {
        //       await _markMessagesAsRead();
        //       Get.back();
        //     },
        //     icon: Icon(Icons.arrow_back, color: Colors.white)),
        // centerTitle: false,
        //   title: FutureBuilder<Map<String, dynamic>>(
        //     future: _otherUserFuture,
        //     builder: (context, snapshot) {
        //       if (snapshot.connectionState == ConnectionState.waiting) {
        //         return ListTile(
        //           leading: CircleAvatar(
        //             backgroundColor: Colors.grey.shade300,
        //             radius: 22,
        //           ),
        //           title: Container(
        //             height: 10,
        //             width: 100,
        //             color: Colors.grey.shade300,
        //           ),
        //           subtitle: Container(
        //             height: 10,
        //             width: 50,
        //             color: Colors.grey.shade200,
        //           ),
        //         );
        //       }
        //       if (snapshot.hasError || !snapshot.hasData) {
        //         return Text('Chat');
        //       }

        //       var user = snapshot.data!;
        //       bool isOnline = user['isOnline'] ?? false;
        //       String? lastSeen = _formatTimestamp(user['lastSeen'] ?? "");
        //       firstName = user['firstName'] ?? "";
        //       lastName = user['lastName'] ?? "";
        //       return Row(
        //         children: [
        //           GestureDetector(
        //             onTap: () => _showProfileOptions(user),
        //             child: CircleAvatar(
        //               radius: 22,
        //               backgroundColor: AppColors.secondary_color,
        //               child: CircleAvatar(
        //                 radius: 22,
        //                 backgroundColor: Colors.white,
        //                 child: ClipOval(
        //                   child: CachedNetworkImage(
        //                     imageUrl: user['profilePhotoUrl'] ?? "",
        //                     errorWidget: (context, url, error) =>
        //                         Icon(Icons.person),
        //                   ),
        //                 ),
        //               ),
        //             ),
        //           ),
        //           SizedBox(width: 8),
        //           Column(
        //             crossAxisAlignment: CrossAxisAlignment.start,
        //             children: [
        //               Text(
        //                 '${user['firstName'] ?? ""} ${user['lastName'] ?? "Waiting for user to connect"}',
        //                 style: GoogleFonts.nunito(
        //                     fontSize: 18, color: Colors.white),
        //               ),
        //               Text(
        //                 isOnline
        //                     ? 'Online'
        //                     : 'Last seen: ${lastSeen != null ? lastSeen : 'Unknown'}',
        //                 style: GoogleFonts.nunito(
        //                     fontSize: 14,
        //                     color: isOnline ? Colors.green : Colors.white),
        //               ),
        //             ],
        //           ),
        //         ],
        //       );
        //     },
        //   ),
        // ),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(135), // Custom height
          child: AppBar(
            automaticallyImplyLeading: true,
            backgroundColor: Colors.white,
            centerTitle: true,
            elevation: 0,
            surfaceTintColor: Colors.white,
            leadingWidth: 50,
            leading: IconButton(
                onPressed: () async {
                  await _markMessagesAsRead();
                  Get.back();
                },
                icon: Icon(Icons.arrow_back, color: Colors.black)),
            title: SvgPicture.asset(
              height: 35,
              'assets/hovee Rent complete logo.svg',
            ),
            flexibleSpace: Column(
              children: [
                // Top Section: Back + hovee + rent
                Spacer(),

                // Bottom Section: User Info
                FutureBuilder<Map<String, dynamic>>(
                  future: _otherUserFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.grey.shade300,
                              radius: 24,
                            ),
                            SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 100,
                                  height: 12,
                                  color: Colors.grey.shade300,
                                ),
                                SizedBox(height: 6),
                                Container(
                                  width: 60,
                                  height: 10,
                                  color: Colors.grey.shade200,
                                ),
                              ],
                            )
                          ],
                        ),
                      );
                    }

                    if (snapshot.hasError || !snapshot.hasData) {
                      return SizedBox(height: 60);
                    }

                    var user = snapshot.data!;
                    bool isOnline = user['isOnline'] ?? false;
                    String? lastSeen = _formatTimestamp(user['lastSeen'] ?? "");
                    //  firstName = user['firstName'] ?? "";
                    //   lastName = user['lastName'] ?? "";
                    return Container(
                      width: double.infinity,
                      color: Color(0XFFB4C4FF), // Light blue background
                      padding: EdgeInsets.all(12),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: Colors.white,
                            child: ClipOval(
                              child: CachedNetworkImage(
                                imageUrl: user['profilePhotoUrl'] ?? "",
                                errorWidget: (context, url, error) =>
                                    Icon(Icons.person),
                              ),
                            ),
                          ),
                          SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${user['firstName'] ?? ""} ${user['lastName'] ?? ""}',
                                    style: GoogleFonts.nunito(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.black,
                                    ),
                                  ),
                                  // SizedBox(width: 4),
                                  // Icon(Icons.home, color: Colors.blue, size: 16),
                                ],
                              ),
                              Text(
                                isOnline
                                    ? 'Online'
                                    : 'last seen ${lastSeen ?? "Unknown"}',
                                style: GoogleFonts.nunito(
                                  color: Color(0XFF686F8B),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('messages')
                    .where('chatId', isEqualTo: widget.chatId)
                    .orderBy('timestamp', descending: false)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error loading messages'));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(child: Text('No messages yet.'));
                  }
                  WidgetsBinding.instance
                      .addPostFrameCallback((_) => _scrollToBottom());

                  return ListView.builder(
                    controller: _scrollController,
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      var message = snapshot.data!.docs[index].data()
                          as Map<String, dynamic>;
                      bool isMe = message['senderWowId'] == widget.myWowId;
                      String? messageText = message['message'];
                      String? fileUrl = message['fileUrl'];
                      String? fileName = message['fileName'];
                      String? voiceUrl = message['voiceUrl'] ??
                          (message['messageType'] == 'voice'
                              ? message['fileUrl']
                              : null);
                      String messageType = message['messageType'] ?? 'text';

                      return GestureDetector(
                        onLongPress: () => _showMessageOptions(
                            snapshot.data!.docs[index].id, message),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Column(
                            crossAxisAlignment: isMe
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Row(
                                  mainAxisAlignment: isMe
                                      ? MainAxisAlignment.end
                                      : MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (!isMe)
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(right: 0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (messageType == 'attachment' &&
                                                fileUrl != null)
                                              _buildFileAttachment(
                                                  fileUrl, fileName, isMe)
                                            else if (messageType == 'voice' &&
                                                voiceUrl != null)
                                              _buildVoiceMessage(voiceUrl, isMe)
                                            else
                                              _buildTextMessage(
                                                  messageText ?? '', isMe),
                                            SizedBox(height: 4),
                                            Row(children: [
                                              // 👇 Profile icon below message
                                              firstName != null &&
                                                      lastName != null
                                                  ? _buildProfileIcon(
                                                      '${firstName}')
                                                  : Container(
                                                      width: 50,
                                                      height: 12,
                                                      color:
                                                          Colors.grey.shade300,
                                                    ),
                                              Text(
                                                _formatTimestamp(
                                                    message['timestamp']),
                                                style: GoogleFonts.nunito(
                                                  color: Colors.grey,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ])
                                          ],
                                        ),
                                      )
                                    else
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(left: 8.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            if (messageType == 'attachment' &&
                                                fileUrl != null)
                                              _buildFileAttachment(
                                                  fileUrl, fileName, isMe)
                                            else if (messageType == 'voice' &&
                                                voiceUrl != null)
                                              _buildVoiceMessage(voiceUrl, isMe)
                                            else
                                              _buildTextMessage(
                                                  messageText ?? '', isMe),

                                            SizedBox(height: 4),

                                            // 👇 Profile icon below message for sender (Me)
                                            Row(
                                              children: [
                                                _buildProfileIcon('Me'),
                                                Text(
                                                  _formatTimestamp(
                                                      message['timestamp']),
                                                  style: GoogleFonts.nunito(
                                                    color: Colors.grey,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              // Padding(
                              //   padding: EdgeInsets.only(
                              //     top: 0,
                              //     left: !isMe ? 10 : 0.0,
                              //     right: !isMe ? 0.0 : 10,
                              //   ),
                              //   child: Text(
                              //     _formatTimestamp(message['timestamp']),
                              //     style: GoogleFonts.nunito(
                              //       color: Colors.grey,
                              //       fontSize: 12,
                              //     ),
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            if (_selectedFile != null)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                margin: EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.attach_file, color: Colors.grey[600]),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _selectedFileName ?? 'Attachment',
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.nunito(),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.grey[600]),
                      onPressed: () {
                        setState(() {
                          _selectedFile = null;
                          _selectedFileName = null;
                          _selectedFileType = null;
                        });
                      },
                    ),
                  ],
                ),
              ),
            if (_isRecording) ...[
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: GestureDetector(
                  onTap: _stopRecording,
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.mic, color: Colors.red),
                        SizedBox(width: 8),
                        Text(
                          'Recording... Tap to stop',
                          style: GoogleFonts.nunito(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              //               if (_isSendingFile)
              // Container(
              //   color: Colors.black.withOpacity(0.5),
              //   child: Center(
              //     child: Column(
              //       mainAxisAlignment: MainAxisAlignment.center,
              //       children: [
              //         SizedBox(
              //           width: 200,
              //           child: LinearProgressIndicator(
              //             value: _showUploadProgress ? _uploadProgress : null,
              //             backgroundColor: Colors.white,
              //             valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
              //           ),
              //         ),
              //         SizedBox(height: 16),
              //         Text(
              //           _showUploadProgress
              //             ? 'Uploading: ${(_uploadProgress * 100).toStringAsFixed(0)}%'
              //             : 'Sending file...',
              //           style: TextStyle(color: Colors.white),
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
            ],
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    height: 60,
                    width: MediaQuery.of(context).size.width * 0.8,
                    padding: EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: Color(0XFFD6DCF2),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Container(
                          width: 36,
                          //color: Colors.amber,
                          child: IconButton(
                            icon: Icon(
                              Icons.attach_file,
                              color: AppColors.secondary_color,
                              size: 30,
                            ),
                            onPressed: _pickFile,
                          ),
                        ),
                        Container(
                          width: 36,
                          //color: Colors.amber,
                          child: IconButton(
                            icon: Icon(
                              _isRecording ? Icons.stop : Icons.mic,
                              color: _isRecording
                                  ? Colors.red
                                  : AppColors.secondary_color,
                              size: 30,
                            ),
                            onPressed:
                                _isRecording ? _stopRecording : _recordVoice,
                          ),
                        ),
                        SizedBox(width: 3),
                        Expanded(
                          child: SingleChildScrollView(
                            reverse: true,
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                color: Color(0XFFEBF0FF),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: TextField(
                                focusNode: _focusNode,
                                controller: _messageController,
                                onChanged: (text) {
                                  _updateTypingStatus(text.isNotEmpty);
                                },
                                decoration: InputDecoration(
                                  // filled: true,
                                  // fillColor: Color(0XFFEBF0FF),
                                  hintText: 'Type a message',
                                  hintStyle: GoogleFonts.nunito(
                                      color: Color(0XFF6D7284),
                                      fontWeight: FontWeight.w500),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding:
                                      EdgeInsets.symmetric(horizontal: 15),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 4),
                  Container(
                    height: 60,
                    width: 55,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(7),
                      color: AppColors.secondary_color,
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.send,
                        color: _isSendingFile ? Colors.grey : Colors.white,
                        size: 30,
                      ),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileOptions(Map<String, dynamic> user) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: CircleAvatar(
                  backgroundImage:
                      CachedNetworkImageProvider(user['profilePhotoUrl'] ?? ''),
                ),
                title: Text(
                    '${user['firstName'] ?? ''} ${user['lastName'] ?? ''}'),
                subtitle: Text(user['email'] ?? ''),
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.person),
                title: Text('View Profile'),
                onTap: () {
                  Navigator.pop(context);
                  // Add your profile view navigation here
                },
              ),
              ListTile(
                leading: Icon(Icons.message),
                title: Text('Message'),
                onTap: () {
                  Navigator.pop(context);
                  // Already in chat, no action needed
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMessageOptions(String messageId, Map<String, dynamic> message) {
    bool isMe = message['senderWowId'] == widget.myWowId;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message['messageType'] == 'attachment' ||
                  message['messageType'] == 'voice')
                ListTile(
                  leading: Icon(Icons.download),
                  title: Text('Download'),
                  onTap: () {
                    Navigator.pop(context);
                    _downloadFile(message['fileUrl'] ?? message['voiceUrl'],
                        message['fileName']);
                  },
                ),
              if (message['messageType'] == 'attachment' ||
                  message['messageType'] == 'voice')
                ListTile(
                  leading: Icon(Icons.share),
                  title: Text('Share'),
                  onTap: () {
                    Navigator.pop(context);
                    _shareFile(message['fileUrl'] ?? message['voiceUrl']);
                  },
                ),
              if (isMe)
                ListTile(
                  leading: Icon(Icons.delete, color: Colors.red),
                  title: Text('Delete', style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    _deleteMessage(messageId);
                  },
                ),
              ListTile(
                leading: Icon(Icons.copy),
                title: Text('Copy'),
                onTap: () {
                  Navigator.pop(context);
                  if (message['message'] != null) {
                    Clipboard.setData(ClipboardData(text: message['message']));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Message copied')),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _deleteMessage(String messageId) async {
    try {
      await FirebaseFirestore.instance
          .collection('messages')
          .doc(messageId)
          .delete();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete message')),
      );
    }
  }
}
