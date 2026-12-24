import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageSendStatus { sent, sending, failed }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.createdAt,
    this.sendStatus = MessageSendStatus.sent,
  });

  factory ChatMessage.fromMap(String id, Map<String, dynamic> data) {
    final senderId = data['senderId'];
    final text = data['text'];
    if (senderId is! String || text is! String) {
      throw const FormatException('Message data is missing required fields.');
    }

    final createdAtValue = data['createdAt'];
    return ChatMessage(
      id: id,
      senderId: senderId,
      text: text,
      createdAt: createdAtValue is Timestamp
          ? createdAtValue.toDate()
          : DateTime.now(),
    );
  }

  final String id;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final MessageSendStatus sendStatus;

  Map<String, Object?> toMap() {
    return {
      'senderId': senderId,
      'text': text,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  ChatMessage copyWith({MessageSendStatus? sendStatus, DateTime? createdAt}) {
    return ChatMessage(
      id: id,
      senderId: senderId,
      text: text,
      createdAt: createdAt ?? this.createdAt,
      sendStatus: sendStatus ?? this.sendStatus,
    );
  }

  bool canGroupWith(ChatMessage other) {
    final firstTime = createdAt;
    final secondTime = other.createdAt;
    return senderId == other.senderId &&
        firstTime.year == secondTime.year &&
        firstTime.month == secondTime.month &&
        firstTime.day == secondTime.day &&
        firstTime.difference(secondTime).abs() <= const Duration(minutes: 5);
  }
}
