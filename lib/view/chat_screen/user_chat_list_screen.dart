// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:google_fonts/google_fonts.dart' show GoogleFonts;
// import 'package:intl/intl.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:who_we/constants/colorconstants.dart';
// import 'package:who_we/modal/otpModal.dart';
// import 'package:who_we/utils/appbarUtils.dart' show CustomAppBarHeader;
// import 'package:who_we/view/chat_screen/user_chat_conversation.dart'
//     show ChatConversationScreen;
// import 'package:who_we/widgets/customLoader.dart';

// class ChatListScreen extends StatefulWidget {
//   final String myWowId;

//   ChatListScreen({required this.myWowId});

//   @override
//   State<ChatListScreen> createState() => _ChatListScreenState();
// }

// class _ChatListScreenState extends State<ChatListScreen> {
//   UserData? userDetails;
//   Future<List<Map<String, dynamic>>> _getChats() async {
//     QuerySnapshot? chatss;
//     int? role = await getUserRole();
//     if (role == 1) {
//       chatss = await FirebaseFirestore.instance
//           .collection('userchats')
//           .where('ownerWowId', isEqualTo: widget.myWowId)
//           //  .where('initiateRole',isEqualTo: 'tenant')
//           .get();
//     } else {
//       chatss = await FirebaseFirestore.instance
//           .collection('userchats')
//           .where('tenantWowId', isEqualTo: widget.myWowId)
//           // .where('initiateRole',isEqualTo: 'owner')
//           .get();
//     }

//     // Use a Set to store unique chat IDs
//     Set<String> uniqueChatIds = {};

//     // Add tenant chats
//     for (var doc in chatss.docs) {
//       uniqueChatIds.add(doc.id);
//     }

//     // Add owner chats
//     for (var doc in chatss.docs) {
//       uniqueChatIds.add(doc.id);
//     }

//     // Fetch unique chats
//     List<Map<String, dynamic>> chats = [];
//     for (var chatId in uniqueChatIds) {
//       DocumentSnapshot chatDoc = await FirebaseFirestore.instance
//           .collection('userchats')
//           .doc(chatId)
//           .get();
//       if (chatDoc.exists) {
//         // chats.add(chatDoc.data() as Map<String, dynamic>);
//           Map<String, dynamic> chatData = chatDoc.data() as Map<String, dynamic>;
//         // CHANGE: Added query to fetch unread message count
//         QuerySnapshot unreadMessages = await FirebaseFirestore.instance
//             .collection('messages')
//             .where('chatId', isEqualTo: chatId)
//             .where('receiverWowId', isEqualTo: widget.myWowId)
//             .where('read', isEqualTo: false)
//             .get();
//         chatData['unreadCount'] = unreadMessages.docs.length;
//         chats.add(chatData);
//       }
//     }

//     return chats;
//   }

//   Future<Map<String, dynamic>> _getLastMessage(String chatId) async {
//     QuerySnapshot messages = await FirebaseFirestore.instance
//         .collection('messages')
//         .where('chatId', isEqualTo: chatId)
//         .orderBy('timestamp', descending: true)
//         .limit(1)
//         .get();

//     if (messages.docs.isNotEmpty) {
//       return messages.docs.first.data() as Map<String, dynamic>;
//     }
//     return {};
//   }

//   Future<Map<String, dynamic>> _getUser(String wowId) async {
//     DocumentSnapshot userDoc =
//         await FirebaseFirestore.instance.collection('appuser').doc(wowId).get();
//     return userDoc.data() as Map<String, dynamic>;
//   }

//   Future<int?> getUserRole() async {
//     final SharedPreferences prefs = await SharedPreferences.getInstance();
//     return prefs.getInt('user_role'); // Returns 1 for Owner, 2 for Tenant
//   }

//     // CHANGE: Added method to mark messages as read
//   Future<void> _markMessagesAsRead(String chatId) async {
//     try {
//       QuerySnapshot unreadMessages = await FirebaseFirestore.instance
//           .collection('messages')
//           .where('chatId', isEqualTo: chatId)
//           .where('receiverWowId', isEqualTo: widget.myWowId)
//           .where('read', isEqualTo: false)
//           .get();

//       WriteBatch batch = FirebaseFirestore.instance.batch();
//       for (var doc in unreadMessages.docs) {
//         batch.update(doc.reference, {'read': true});
//       }
//       await batch.commit();
//     } catch (e) {
//       print('Error marking messages as read: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to mark messages as read')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CustomAppBarHeader(),
//       body: FutureBuilder<List<Map<String, dynamic>>>(
//         future: _getChats(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return Center(child: CustomLoader());
//           }
//           if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           }
//           if (!snapshot.hasData || snapshot.data!.isEmpty) {
//             return Center(child: Text('No chats found.'));
//           }

//           return Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.symmetric(
//                   vertical: 10,
//                   horizontal: 20,
//                 ),
//                 child: Text(
//                   'My chats',
//                   textScaler: TextScaler.linear(1.4),
//                   style: GoogleFonts.nunito(
//                       color: Colors.black, fontWeight: FontWeight.w700),
//                 ),
//               ),
//               Expanded(
//                 child: ListView.builder(
//                   itemCount: snapshot.data!.length,
//                   itemBuilder: (context, index) {
//                     var chat = snapshot.data![index];
//                     String otherWowId = chat['tenantWowId'] == widget.myWowId
//                         ? chat['ownerWowId']
//                         : chat['tenantWowId'];
//                           int unreadCount = chat['unreadCount'] ?? 0;

//                     return FutureBuilder<Map<String, dynamic>>(
//                       future: _getUser(otherWowId),
//                       builder: (context, userSnapshot) {
//                         if (userSnapshot.connectionState ==
//                             ConnectionState.waiting) {
//                           return ListTile(
//                             leading: CircleAvatar(
//                               backgroundColor: Colors.grey.shade300,
//                               radius: 22,
//                             ),
//                             title: Container(
//                               height: 10,
//                               width: 100,
//                               color: Colors.grey.shade300,
//                             ),
//                             subtitle: Container(
//                               height: 10,
//                               width: 50,
//                               color: Colors.grey.shade200,
//                             ),
//                           );
//                         }
//                         if (userSnapshot.hasError || !userSnapshot.hasData) {
//                           return ListTile(
//                             leading: CircleAvatar(
//                               backgroundColor: Colors.grey.shade300,
//                               radius: 22,
//                             ),
//                             title: Text('User not available'),
//                           );
//                         }

//                         var user = userSnapshot.data!;
//                         return FutureBuilder<Map<String, dynamic>>(
//                           future: _getLastMessage(chat['chatId']),
//                           builder: (context, messageSnapshot) {
//                             if (messageSnapshot.connectionState ==
//                                 ConnectionState.waiting) {
//                               return ListTile(
//                                 leading: CircleAvatar(
//                                   backgroundColor: Colors.grey.shade300,
//                                   radius: 22,
//                                 ),
//                                 title: Container(
//                                   height: 10,
//                                   width: 100,
//                                   color: Colors.grey.shade300,
//                                 ),
//                                 subtitle: Container(
//                                   height: 10,
//                                   width: 50,
//                                   color: Colors.grey.shade200,
//                                 ),
//                               );
//                             }
//                             if (messageSnapshot.hasError ||
//                                 !messageSnapshot.hasData) {
//                               return ListTile(
//                                 title: Text('Error loading message'),
//                               );
//                             }
//                           var lastmessageType = "No messages yet";

//                             var lastMessage = messageSnapshot.data!;
//                             if(lastMessage['messageType'] != null){
//                               if(lastMessage['messageType'] == "attachment"){
//                                 lastmessageType = "attachment";
//                               }else if(lastMessage['messageType'] == "voice"){
//                                 lastmessageType = "audio";
//                               }else if(lastMessage['messageType'] == "text"){
//                                 lastmessageType = lastMessage['message'] ??  'No messages yet';
//                               }
//                             }else{
//                                lastmessageType = lastMessage['message'] ??  'No messages yet';
//                             }
//                             return ListTile(
//                               leading: CircleAvatar(
//                                 radius: 22,
//                                 backgroundColor: AppColors.secondary_color,
//                                 child: CircleAvatar(
//                                   radius: 20,
//                                   backgroundColor: Colors.white,
//                                   child: ClipOval(
//                                     child: CachedNetworkImage(
//                                       imageUrl: user['profilePhotoUrl'],
//                                       errorWidget: (context, url, error) =>
//                                           Icon(Icons.person),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               title: Text(
//                                   '${user['firstName']} ${user['lastName']}'),
//                               subtitle: Text(
//                                   lastmessageType),
//                                    // CHANGE: Modified trailing to include unread count badge
//                               trailing: Row(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   if (unreadCount > 0)
//                                     Container(
//                                       padding: EdgeInsets.all(6),
//                                       decoration: BoxDecoration(
//                                         color: AppColors.primary_color,
//                                         shape: BoxShape.circle,
//                                       ),
//                                       child: Text(
//                                         '$unreadCount',
//                                         style: GoogleFonts.nunito(
//                                           color: Colors.white,
//                                           fontSize: 12,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                   SizedBox(width: 8),
//                                   Text(
//                                     lastMessage['timestamp'] != null
//                                         ? DateFormat('hh:mm a').format(
//                                             (lastMessage['timestamp']
//                                                     as Timestamp)
//                                                 .toDate())
//                                         : '',
//                                   ),
//                                 ],
//                               ),
//                               // trailing: Text(
//                               //   lastMessage['timestamp'] != null
//                               //       ? DateFormat('hh:mm a').format(
//                               //           (lastMessage['timestamp'] as Timestamp)
//                               //               .toDate())
//                               //       : '',
//                               // ),
//                               onTap: () {
//                                  // CHANGE: Added call to mark messages as read
//                                 _markMessagesAsRead(chat['chatId']);
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (context) =>
//                                         ChatConversationScreen(
//                                             chatId: chat['chatId'],
//                                             myWowId: widget.myWowId),
//                                   ),
//                                 );
//                               },
//                             );
//                           },
//                         );
//                       },
//                     );
//                   },
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart' show GoogleFonts;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/otpModal.dart';
import 'package:who_we/utils/appbarUtils.dart' show CustomAppBarHeader;
import 'package:who_we/view/chat_screen/user_chat_conversation.dart'
    show ChatConversationScreen;
import 'package:who_we/widgets/customLoader.dart';

class ChatListScreen extends StatefulWidget {
  final String myWowId;

  ChatListScreen({required this.myWowId});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  UserData? userDetails;

  // CHANGE: Added Stream for real-time chat updates
  // Stream<List<Map<String, dynamic>>> _getChatsStream() {
  //   return FirebaseFirestore.instance
  //       .collection('userchats')
  //       .where('ownerWowId', isEqualTo: widget.myWowId)
  //       .snapshots()
  //       .asyncMap((ownerSnapshot) async {
  //     List<Map<String, dynamic>> chats = [];

  //     // Fetch tenant chats
  //     QuerySnapshot tenantSnapshot = await FirebaseFirestore.instance
  //         .collection('userchats')
  //         .where('tenantWowId', isEqualTo: widget.myWowId)
  //         .get();

  //     // Combine owner and tenant chats
  //     Set<String> uniqueChatIds = {};
  //     for (var doc in ownerSnapshot.docs) {
  //       uniqueChatIds.add(doc.id);
  //     }
  //     for (var doc in tenantSnapshot.docs) {
  //       uniqueChatIds.add(doc.id);
  //     }

  //     // Fetch chat data and unread counts
  //     for (var chatId in uniqueChatIds) {
  //       DocumentSnapshot chatDoc = await FirebaseFirestore.instance
  //           .collection('userchats')
  //           .doc(chatId)
  //           .get();
  //       if (chatDoc.exists) {
  //         Map<String, dynamic> chatData = chatDoc.data() as Map<String, dynamic>;
  //         // CHANGE: Added logging for unread count query
  //         QuerySnapshot unreadMessages = await FirebaseFirestore.instance
  //             .collection('messages')
  //             .where('chatId', isEqualTo: chatId)
  //             .where('receiverWowId', isEqualTo: widget.myWowId)
  //             .where('read', isEqualTo: false)
  //             .get();
  //         print('Unread count for chat $chatId: ${unreadMessages.docs.length}'); // Debug log
  //         chatData['unreadCount'] = unreadMessages.docs.length;
  //         chats.add(chatData);
  //       }
  //     }

  //     return chats;
  //   });
  // }

  Stream<List<Map<String, dynamic>>> _getChatsStream() {
    return FirebaseFirestore.instance
        .collection('userchats')
        .where('ownerWowId', isEqualTo: widget.myWowId)
        .snapshots()
        .asyncMap((ownerSnapshot) async {
      List<Map<String, dynamic>> chats = [];

      // Fetch tenant chats
      QuerySnapshot tenantSnapshot = await FirebaseFirestore.instance
          .collection('userchats')
          .where('tenantWowId', isEqualTo: widget.myWowId)
          .get();

      // Combine owner and tenant chats
      Set<String> uniqueChatIds = {};
      for (var doc in ownerSnapshot.docs) {
        uniqueChatIds.add(doc.id);
      }
      for (var doc in tenantSnapshot.docs) {
        uniqueChatIds.add(doc.id);
      }

      // Fetch chat data and unread counts
      for (var chatId in uniqueChatIds) {
        DocumentSnapshot chatDoc = await FirebaseFirestore.instance
            .collection('userchats')
            .doc(chatId)
            .get();
        if (chatDoc.exists) {
          Map<String, dynamic> chatData =
              chatDoc.data() as Map<String, dynamic>;

          // Fetch unread count with a stream to react to changes
          QuerySnapshot unreadMessages = await FirebaseFirestore.instance
              .collection('messages')
              .where('chatId', isEqualTo: chatId)
              .where('receiverWowId', isEqualTo: widget.myWowId)
              .where('read', isEqualTo: false)
              .get();
          print('Unread count for chat $chatId: ${unreadMessages.docs.length}');
          chatData['unreadCount'] = unreadMessages.docs.length;

          // Fetch last message timestamp for sorting
          QuerySnapshot lastMessage = await FirebaseFirestore.instance
              .collection('messages')
              .where('chatId', isEqualTo: chatId)
              .orderBy('timestamp', descending: true)
              .limit(1)
              .get();
          if (lastMessage.docs.isNotEmpty) {
            chatData['lastMessageTimestamp'] =
                lastMessage.docs.first['timestamp'];
          }
          chats.add(chatData);
        }
      }

      // Sort chats by last message timestamp (most recent first)
      chats.sort((a, b) {
        Timestamp? aTime = a['lastMessageTimestamp'];
        Timestamp? bTime = b['lastMessageTimestamp'];
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });

      return chats;
    });
  }

  Future<Map<String, dynamic>> _getLastMessage(String chatId) async {
    QuerySnapshot messages = await FirebaseFirestore.instance
        .collection('messages')
        .where('chatId', isEqualTo: chatId)
        .orderBy('timestamp', descending: true)
        .limit(1)
        .get();

    if (messages.docs.isNotEmpty) {
      return messages.docs.first.data() as Map<String, dynamic>;
    }
    return {};
  }

  Future<Map<String, dynamic>> _getUser(String wowId) async {
    DocumentSnapshot userDoc =
        await FirebaseFirestore.instance.collection('appuser').doc(wowId).get();
    return userDoc.data() as Map<String, dynamic>;
  }

  Future<int?> getUserRole() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_role');
  }

  Future<void> _markMessagesAsRead(String chatId) async {
    try {
      QuerySnapshot unreadMessages = await FirebaseFirestore.instance
          .collection('messages')
          .where('chatId', isEqualTo: chatId)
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
        const SnackBar(content: Text('Failed to mark messages as read')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarHeader(),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        // CHANGE: Replaced FutureBuilder with StreamBuilder
        stream: _getChatsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CustomLoader());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No chats found.'));
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 20,
                ),
                child: Text(
                  'My chats',
                  textScaler: const TextScaler.linear(1.4),
                  style: GoogleFonts.nunito(
                      color: Colors.black, fontWeight: FontWeight.w700),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    var chat = snapshot.data![index];
                    String otherWowId = chat['tenantWowId'] == widget.myWowId
                        ? chat['ownerWowId']
                        : chat['tenantWowId'];
                    int unreadCount = chat['unreadCount'] ?? 0;

                    return FutureBuilder<Map<String, dynamic>>(
                      future: _getUser(otherWowId),
                      builder: (context, userSnapshot) {
                        if (userSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.grey.shade300,
                              radius: 22,
                            ),
                            title: Container(
                              height: 10,
                              width: 100,
                              color: Colors.grey.shade300,
                            ),
                            subtitle: Container(
                              height: 10,
                              width: 50,
                              color: Colors.grey.shade200,
                            ),
                          );
                        }
                        if (userSnapshot.hasError || !userSnapshot.hasData) {
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.grey.shade300,
                              radius: 22,
                            ),
                            title: const Text('User not available'),
                          );
                        }

                        var user = userSnapshot.data!;
                        return FutureBuilder<Map<String, dynamic>>(
                          future: _getLastMessage(chat['chatId']),
                          builder: (context, messageSnapshot) {
                            if (messageSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.grey.shade300,
                                  radius: 22,
                                ),
                                title: Container(
                                  height: 10,
                                  width: 100,
                                  color: Colors.grey.shade300,
                                ),
                                subtitle: Container(
                                  height: 10,
                                  width: 50,
                                  color: Colors.grey.shade200,
                                ),
                              );
                            }
                            if (messageSnapshot.hasError ||
                                !messageSnapshot.hasData) {
                              return const ListTile(
                                title: Text('Error loading message'),
                              );
                            }

                            var lastMessage = messageSnapshot.data!;
                            var lastMessageType = "No messages yet";
                            if (lastMessage['messageType'] != null) {
                              if (lastMessage['messageType'] == "attachment") {
                                lastMessageType = "attachment";
                              } else if (lastMessage['messageType'] ==
                                  "voice") {
                                lastMessageType = "audio";
                              } else if (lastMessage['messageType'] == "text") {
                                lastMessageType =
                                    lastMessage['message'] ?? 'No messages yet';
                              }
                            } else {
                              lastMessageType =
                                  lastMessage['message'] ?? 'No messages yet';
                            }

                            return Column(
                              children: [
                                ListTile(
                                  leading: CircleAvatar(
                                    radius: 21,
                                    backgroundColor: AppColors.secondary_color,
                                    child: CircleAvatar(
                                      radius: 20,
                                      backgroundColor: Colors.white,
                                      child: ClipOval(
                                        child: CachedNetworkImage(
                                          fit: BoxFit.cover,
                                          // width: 73,
                                          // height: 73,
                                          imageUrl:
                                              user['profilePhotoUrl'] ?? "",
                                          errorWidget: (context, url, error) =>
                                              const CircleAvatar(
                                                  radius: 58,
                                                  //backgroundColor: AppColors.secondary_color.withOpacity(0.8),
                                                  backgroundImage: AssetImage(
                                                          'assets/no_profile.jpg')
                                                      as ImageProvider),
                                        ),
                                        // CachedNetworkImage(
                                        //   imageUrl: user['profilePhotoUrl'],
                                        //   errorWidget: (context, url, error) =>
                                        //       Icon(Icons.person),
                                        // ),
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                      '${user['firstName']} ${user['lastName']}'),
                                  subtitle: Text(lastMessageType),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (unreadCount > 0)
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: const BoxDecoration(
                                            color: AppColors.secondary_color,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            '$unreadCount',
                                            style: GoogleFonts.nunito(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      const SizedBox(width: 8),
                                      Text(
                                        lastMessage['timestamp'] != null
                                            ? DateFormat('hh:mm a').format(
                                                (lastMessage['timestamp']
                                                        as Timestamp)
                                                    .toDate())
                                            : '',
                                      ),
                                    ],
                                  ),
                                  onTap: () {
                                    _markMessagesAsRead(chat['chatId']);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ChatConversationScreen(
                                                chatId: chat['chatId'],
                                                myWowId: widget.myWowId),
                                      ),
                                    );
                                    setState(() {});
                                  },
                                ),
                                const Divider(),
                              ],
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
