import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chat_app/models/chat_thread.dart';

void main() {
  test('builds the same one-to-one chat ID for either UID order', () {
    expect(ChatThread.directChatId('uid-b', 'uid-a'), 'uid-a_uid-b');
    expect(
      ChatThread.directChatId('uid-a', 'uid-b'),
      ChatThread.directChatId('uid-b', 'uid-a'),
    );
  });

  test('decodes members and timestamp from a Firestore chat document', () {
    final updatedAt = DateTime(2026, 12, 24);
    final chat = ChatThread.fromMap('uid-a_uid-b', {
      'type': 'direct',
      'memberIds': ['uid-a', 'uid-b'],
      'lastMessage': 'See you soon',
      'updatedAt': Timestamp.fromDate(updatedAt),
    });

    expect(chat.otherMemberId('uid-a'), 'uid-b');
    expect(chat.otherMemberId('uid-c'), isNull);
    expect(chat.lastMessage, 'See you soon');
    expect(
      chat.updatedAt?.millisecondsSinceEpoch,
      updatedAt.millisecondsSinceEpoch,
    );
  });

  test('decodes group name and creator', () {
    final chat = ChatThread.fromMap('group-id', {
      'type': 'group',
      'name': 'Project team',
      'createdBy': 'uid-a',
      'memberIds': ['uid-a', 'uid-b'],
      'lastMessage': '',
    });

    expect(chat.isGroup, isTrue);
    expect(chat.name, 'Project team');
    expect(chat.createdBy, 'uid-a');
  });

  test('rejects a one-to-one chat with the same UID twice', () {
    expect(
      () => ChatThread.directChatId('uid-a', 'uid-a'),
      throwsArgumentError,
    );
  });
}
