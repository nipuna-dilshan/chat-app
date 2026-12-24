import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_message.dart';

class MessagePage {
  const MessagePage({
    required this.messages,
    required this.oldestDocument,
    required this.hasMore,
  });

  factory MessagePage.fromSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final documents = snapshot.docs;
    return MessagePage(
      messages: documents
          .map((document) {
            final message = ChatMessage.fromMap(document.id, document.data());
            return document.metadata.hasPendingWrites
                ? message.copyWith(sendStatus: MessageSendStatus.sending)
                : message;
          })
          .toList(growable: false),
      oldestDocument: documents.isEmpty ? null : documents.last,
      hasMore: documents.length == pageSize,
    );
  }

  static const int pageSize = 30;

  final List<ChatMessage> messages;
  final DocumentSnapshot<Map<String, dynamic>>? oldestDocument;
  final bool hasMore;
}

class MessageService {
  MessageService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _messages(String chatId) {
    return _firestore.collection('chats').doc(chatId).collection('messages');
  }

  Stream<MessagePage> watchLatestMessages(String chatId) {
    return _messages(chatId)
        .orderBy('createdAt', descending: true)
        .limit(MessagePage.pageSize)
        .snapshots()
        .map(MessagePage.fromSnapshot);
  }

  Future<MessagePage> fetchOlderMessages({
    required String chatId,
    required DocumentSnapshot<Map<String, dynamic>> cursor,
  }) async {
    final snapshot = await _messages(chatId)
        .orderBy('createdAt', descending: true)
        .startAfterDocument(cursor)
        .limit(MessagePage.pageSize)
        .get();
    return MessagePage.fromSnapshot(snapshot);
  }

  String newMessageId(String chatId) => _messages(chatId).doc().id;

  Future<void> sendText({
    required String chatId,
    required String messageId,
    required String senderId,
    required String text,
  }) async {
    final firestoreBatch = _firestore.batch();
    final messageReference = _messages(chatId).doc(messageId);
    final chatReference = _firestore.collection('chats').doc(chatId);

    firestoreBatch.set(messageReference, {
      'senderId': senderId,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });
    firestoreBatch.update(chatReference, {
      'lastMessage': text,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await firestoreBatch.commit();
  }
}
