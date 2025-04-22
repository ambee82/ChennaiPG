import 'package:flutter/material.dart';
import 'package:who_we/modal/chatMessageModal.dart';
import 'package:who_we/service/chat_service.dart';

class ChatViewModel extends ChangeNotifier {
  final ChatService _chatService = ChatService();

  Stream<List<Message>> get messages => _chatService.getMessages();

  Future<void> sendMessage(String message, String userId) async {
    Message newMessage = Message(
      message: message,
      userId: userId,
      timestamp: DateTime.now(),
    );
    await _chatService.sendMessage(newMessage);
    notifyListeners();
  }
}
