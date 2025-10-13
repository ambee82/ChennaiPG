import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart' show GoogleFonts;
import 'package:who_we/constants/colorconstants.dart' show AppColors;
import 'package:who_we/utils/appbarUtils.dart' show CustomAppBarHeader;
import 'package:who_we/utils/no_leading_space_formatter.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String senderId;

  ChatScreen({required this.chatId, required this.senderId});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // void sendMessage() {
  //   if (_controller.text.isEmpty) return;

  //   FirebaseFirestore.instance
  //       .collection('chats')
  //       .doc(widget.chatId)
  //       .collection('messages')
  //       .add({
  //         'senderId': widget.senderId,
  //         'message': _controller.text,
  //         'timestamp': FieldValue.serverTimestamp(),
  //       });

  //   _controller.clear();
  // }

  void sendMessage() {
    if (_controller.text.isEmpty) return;

    FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.chatId)
        .collection('messages')
        .add({
      'senderId': widget.senderId,
      'message': _controller.text,
      'timestamp': FieldValue.serverTimestamp(),
      'localTimestamp': DateTime.now(), // Add fallback timestamp
    }).then((_) => _scrollToBottom());

    _controller.clear();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    // sendWelcomeMessage();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void sendWelcomeMessage() async {
    var messages = await FirebaseFirestore.instance
        .collection('chats')
        .doc(widget.chatId)
        .collection('messages')
        .get();

    if (messages.docs.isEmpty) {
      FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.chatId)
          .collection('messages')
          .add({
        'message': "Hello! How can I assist you?",
        'senderId': widget.senderId,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<bool> _onBackPressed() async {
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text(
                "Are you satisfied with the support? before closing the chat."),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context)
                      .pop(true); // Close dialog and exit screen
                },
                child: const Text("Yes"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(false); // Close dialog only
                },
                child: const Text("No"),
              ),
            ],
          ),
        ) ??
        false; // Default to false if dialog is dismissed
  }

  @override
  Widget build(BuildContext context) {
    var w = MediaQuery.of(context).size.width;
    return WillPopScope(
      onWillPop: _onBackPressed,
      child: Scaffold(
        appBar: const CustomAppBarHeader(
          isBottomMenu: true,
        ),
        body: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: StreamBuilder(
                    stream: FirebaseFirestore.instance
                        .collection('chats')
                        .doc(widget.chatId)
                        .collection('messages')
                        .orderBy('timestamp', descending: false)
                        .snapshots(),
                    builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (snapshot.hasError) {
                        return const Center(
                            child: Text("Error loading messages"));
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(child: Text("No messages yet"));
                      }
                      return ListView(
                        controller: _scrollController,
                        children: snapshot.data!.docs.map((msg) {
                          bool isMe = msg['senderId'] == widget.senderId;
                          return Padding(
                            padding: const EdgeInsets.only(
                                left: 8.0, right: 8.0, bottom: 10, top: 10),
                            child: Align(
                              alignment: isMe
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: isMe
                                        ? MainAxisAlignment.end
                                        : MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (!isMe) ...[
                                        _buildProfileIcon(
                                            'assets/updatedIcons/Whowe_curvededge.png',
                                            AppColors.secondary_color),
                                      ],
                                      _buildMessageBubble(
                                          isMe, msg['message'], w),
                                      // if (isMe) ...[
                                      //   _buildProfileIcon(
                                      //       Icons.person, AppColors.primary_color),
                                      // ],
                                    ],
                                  ),
                                  //  _buildMessageBubble(isMe, msg['message'], w),

                                  Align(
                                    alignment: isMe
                                        ? Alignment.centerRight
                                        : Alignment.centerLeft,
                                    child: Text(
                                      _formatTimestamp(msg['timestamp']),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
                Container(
                  color: Colors.grey[300],
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            decoration: InputDecoration(
                                hintText: "Type a message",
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(20))),
                            inputFormatters: [NoLeadingSpaceFormatter()],
                          ),
                        ),
                        IconButton(
                            icon: const Icon(Icons.send),
                            onPressed: sendMessage),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
                child: Container(
              width: double.infinity,
              height: 80,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [
                  AppColors.primary_color,
                  AppColors.secondary_color
                ], begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              padding: const EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Stack(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.person,
                          color: AppColors.secondary_color,
                          size: 18,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 8,
                          backgroundColor: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "hovee support!",
                        style: GoogleFonts.nunito(
                            color: Colors.white, fontSize: 20),
                      ),
                      Text(
                        "Online",
                        style: GoogleFonts.nunito(color: Colors.white),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10.0),
                      child: IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          Get.back();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ))
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null || timestamp is! Timestamp) return 'Just now';
    DateTime date = timestamp.toDate();
    return "${date.hour}:${date.minute < 10 ? '0${date.minute}' : date.minute} ${date.hour < 12 ? 'AM' : 'PM'}";
  }

  Widget _buildMessageBubble(
      bool isUserMessage, String messageText, double width) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomRight: Radius.circular(isUserMessage ? 0 : 20),
          topLeft: Radius.circular(isUserMessage ? 20 : 0),
        ),
        color:
            isUserMessage ? AppColors.primary_color : AppColors.secondary_color,
      ),
      constraints: BoxConstraints(maxWidth: width * 2 / 3),
      child: Text(
        messageText,
        style: GoogleFonts.nunito(color: Colors.white),
      ),
    );
  }

  Widget _buildProfileIcon(String icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, right: 8.0),
      child: CircleAvatar(
        radius: 10,
        backgroundColor: color,
        // child: Icon(
        //   icon,
        //   color: Colors.white,
        //   size: 8,
        // ),
        child: Image.asset(
          'assets/updatedIcons/Whowe_curvededge.png',
          // height: 70,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
