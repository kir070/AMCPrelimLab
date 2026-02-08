import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String text;
  final String role;
  final Timestamp timeStamp;

  ChatMessage({
    required this.text,
    required this.role,
    Timestamp? timeStamp,
  }) : this.timeStamp = timeStamp ?? Timestamp.now();

  // Convert a ChatMessage object into a Map that can be stored in Firestore
  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'role': role,
      'timeStamp': timeStamp,
    };
  }

  // Create a ChatMessage object from a Firestore document snapshot
  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      text: map['text'],
      role: map['role'],
      timeStamp: map['timeStamp'] as Timestamp,
    );
  }

  bool get isUserMessage => role == "user";
}
