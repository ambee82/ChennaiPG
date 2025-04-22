class Message {
  final String message;
  final String userId;
  final DateTime timestamp;

  Message(
      {required this.message, required this.userId, required this.timestamp});

  factory Message.fromMap(Map<String, dynamic> data) {
    return Message(
      message: data['message'],
      userId: data['userId'],
      timestamp: (data['timestamp']).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'message': message,
      'userId': userId,
      'timestamp': timestamp,
    };
  }
}
