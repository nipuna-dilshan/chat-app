import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chat_app/models/chat_message.dart';

void main() {
  test('reads a Firestore message', () {
    final createdAt = DateTime(2026, 12, 24, 10);
    final message = ChatMessage.fromMap('message-1', {
      'senderId': 'uid-a',
      'text': 'Hello',
      'createdAt': Timestamp.fromDate(createdAt),
    });

    expect(message.id, 'message-1');
    expect(message.senderId, 'uid-a');
    expect(message.text, 'Hello');
    expect(
      message.createdAt.millisecondsSinceEpoch,
      createdAt.millisecondsSinceEpoch,
    );
    expect(message.sendStatus, MessageSendStatus.sent);
  });

  test('groups only nearby messages from the same sender and day', () {
    final first = ChatMessage(
      id: 'one',
      senderId: 'uid-a',
      text: 'First',
      createdAt: DateTime(2026, 12, 24, 10),
    );
    final nearby = ChatMessage(
      id: 'two',
      senderId: 'uid-a',
      text: 'Second',
      createdAt: DateTime(2026, 12, 24, 10, 4),
    );
    final distant = ChatMessage(
      id: 'three',
      senderId: 'uid-a',
      text: 'Later',
      createdAt: DateTime(2026, 12, 24, 10, 6),
    );
    final differentSender = ChatMessage(
      id: 'four',
      senderId: 'uid-b',
      text: 'Reply',
      createdAt: first.createdAt,
    );

    expect(first.canGroupWith(nearby), isTrue);
    expect(first.canGroupWith(distant), isFalse);
    expect(first.canGroupWith(differentSender), isFalse);
  });
}
