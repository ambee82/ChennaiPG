import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:dialog_flowtter/dialog_flowtter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/route_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/viewProfileModal.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/appbarUtils.dart';
import 'package:who_we/utils/webviewUtils.dart';
import 'package:who_we/view/chat_screen/customer_chat_screen.dart';
import 'package:who_we/view/chat_screen/message_module.dart';

class CustomerChat extends StatefulWidget {
  const CustomerChat({Key? key}) : super(key: key);

  @override
  ChatScreenState createState() => ChatScreenState();
}

class ChatScreenState extends State<CustomerChat> {
  late DialogFlowtter dialogFlowtter;
  late final ScrollController _scrollController;
  bool isLoading = false;
  bool showPredefinedTexts = true;

  List<Map<String, dynamic>> messages = [];
  List<String> predefinedTexts = [
    "General & Account Related",
    "Owners Related",
    "Tenant Related",
    "Chat with us"
  ];
  String profileImage = "";
  String? wowId = "";
  String? firstName = "";
  String? lastname = "";
  ViewProfileResponse? viewprofile;
  double latitudeL = 0.0;
  double longitudeL = 0.0;
  bool _isLoading = false;
  String? cityName = "";
  String? mobileNo = "";
  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    initializeDialogFlowtter();
    _initializeData();
    // Add initial chatbot message
    addMessage(
        Message(text: DialogText(text: const ["Hello, how can I help you?"])));
  }

  Future<void> initializeDialogFlowtter() async {
    try {
      setState(() {
        isLoading = true;
      });
      dialogFlowtter = DialogFlowtter(
          jsonPath: "assets/dialogFlowJson/dialog_flow_auth.json");
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing DialogFlowtter: $e');
      }
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Initialization Error'),
            content: const Text('Failed to initialize DialogFlowtter.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _initializeData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // await _getLocation();
      await _getProfileData();
      await _getCityName(latitudeL, longitudeL);
    } catch (e) {
      print('Error initializing data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _getCityName(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        setState(() {
          cityName = place.locality;
        });
        print('City: $cityName');
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _getProfileData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? latitute = prefs.getString("Lat");
    String? longitute = prefs.getString("Long");
    setState(() {
      latitudeL = double.parse(latitute!);
      longitudeL = double.parse(longitute!);
    });

    await WebService.viewProfile(context).then((value) {
      setState(() {
        viewprofile = value;
        profileImage = value.data!.userdetails!.profileImages! ?? "";
        firstName = value.data!.userdetails!.firstName!;
        lastname = value.data!.userdetails!.lastName!;
        wowId = value.data!.userdetails!.whoweId!;
        mobileNo = value.data!.userdetails!.mobileNo ?? "";
        prefs.setInt(
            "subcription_id", value.data!.userdetails!.subscriptionPlanId ?? 0);
      });
      print('profileimage=====>$profileImage');
    });
  }

  Future<void> startChat(BuildContext context) async {
    var agents = await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'agent')
        .where('isAvailable', isEqualTo: true)
        .limit(1)
        .get();

    if (agents.docs.isNotEmpty) {
      var agent = agents.docs.first;
      // Check if chat already exists
      var existingChat = await FirebaseFirestore.instance
          .collection('chats')
          .where('customerId', isEqualTo: wowId)
          .where('agentId', isEqualTo: agent.id)
          .limit(1)
          .get();

      if (existingChat.docs.isNotEmpty) {
        String existingChatId = existingChat.docs.first.id;
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ChatScreen(
                    chatId: existingChatId,
                    senderId: wowId ?? "",
                  )),
        );
        return;
      }

      // Ensure profile image exists
      String newImageUrl = profileImage ?? "";
      String chatId = FirebaseFirestore.instance.collection('chats').doc().id;
      // String newImageUrl = await uploadProfileImage(user.photoURL!, user.uid);

      await FirebaseFirestore.instance.collection('chats').doc(chatId).set({
        'customerId': wowId,
        'agentId': agent.id,
        'customerName': '${firstName} ${lastname}',
        'customerImage': newImageUrl,
        'isActive': true,
      });

      await FirebaseFirestore.instance.collection('users').doc(agent.id).update(
        {'isAvailable': false, 'assignedChatId': chatId},
      );
      // await _chatService.sendNotificationToAgent(
      //   chatId,
      //   user.displayName ?? "Customer",
      // );

      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ChatScreen(
                  chatId: chatId,
                  senderId: wowId ?? "",
                )),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No agents available")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBarHeader(),
      body: Container(
        child: Column(
          children: [
            Expanded(
              child: MessagesScreen(
                messages: messages,
                scrollController: _scrollController,
                onSendMessage: sendMessage,
              ),
            ),
            if (isLoading) const CircularProgressIndicator(),
            if (showPredefinedTexts)
              Container(
                width: MediaQuery.sizeOf(context).width,
                padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: const Color(0XFFE9EEFF)
                    // gradient: LinearGradient(colors: [Colors.white, Color(0XFFE9EEFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    ),
                child: Wrap(
                  spacing: 8.0,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: predefinedTexts.map((text) {
                    return ActionChip(
                      side: const BorderSide(color: AppColors.secondary_color),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      label: Text(
                        text,
                        style:
                            //GoogleFonts.nunito(color: Colors.white),
                            AppTextStyles.propertyCategory,
                      ),
                      onPressed: () {
                        if (text == "Chat with us") {
                          //  startChat(context);
                          String helpsupport =
                              'https://hoveerent.com/redirect-to-web?is_login=true&mobile_no=${mobileNo}';
                          Get.to(
                            WebViewLoader(
                              loadUrl: helpsupport,
                              isBottomMenu: false,
                            ),
                            transition: Transition
                                .rightToLeft, // Choose from various transition options
                            duration: const Duration(milliseconds: 500),
                          );
                        } else {
                          sendMessage(text);
                        }
                      },
                      backgroundColor: AppColors.secondary_color,
                      labelStyle: const TextStyle(color: Colors.white),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void sendMessage(String text) async {
    if (text.isEmpty) {
      if (kDebugMode) {
        print('Message is empty');
      }
    } else {
      if (text == "Return to main menu") {
        setState(() {
          showPredefinedTexts = true;
        });
        return;
      }
      setState(() {
        addMessage(Message(text: DialogText(text: [text])), true);
        showPredefinedTexts = false;
      });

      try {
        final response = await dialogFlowtter.detectIntent(
          queryInput: QueryInput(text: TextInput(text: text)),
        );
        print("getting response from dialo==>${response.message!}");
        print(
            "getting response from dialo==>${response.queryResult!.parameters}");
        if (response.message != null) {
          final parameters = response.queryResult?.parameters;
          setState(() {
            addMessage(response.message!, false, parameters);
            showPredefinedTexts = parameters!.isEmpty;

            // Update predefined texts based on response (you can customize this)
            // predefinedTexts = ["More info", "Contact support", "Main menu"];
          });
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error sending message to DialogFlowtter: $e');
        }
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Error'),
              content: const Text('Failed to send message to DialogFlowtter.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      }
    }
  }

  void addMessage(Message message,
      [bool isUserMessage = false, Map<String, dynamic>? parameters]) {
    final now = DateTime.now();
    final timeString =
        "${now.hour % 12}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}";
    setState(() {
      messages.add({
        'message': message,
        'isUserMessage': isUserMessage,
        'parameters': parameters ?? {},
        'time': timeString,
      });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }
}
