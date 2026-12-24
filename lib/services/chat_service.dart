import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_thread.dart';

class ChatService {
  ChatService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<ChatThread>> watchChats(String uid) {
    return _firestore
        .collection('chats')
        .where('memberIds', arrayContains: uid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) => ChatThread.fromMap(document.id, document.data()),
              )
              .toList(growable: false),
        );
  }

  Future<String> createOrOpenDirectChat({
    required String currentUid,
    required String otherUid,
  }) async {
    final chatId = ChatThread.directChatId(currentUid, otherUid);
    final chatReference = _firestore.collection('chats').doc(chatId);
    final existingChats = await _firestore
        .collection('chats')
        .where('memberIds', arrayContains: currentUid)
        .get();
    if (existingChats.docs.any((document) => document.id == chatId)) {
      return chatId;
    }

    final memberIds = [currentUid, otherUid]..sort();
    await chatReference.set({
      'type': 'direct',
      'memberIds': memberIds,
      'lastMessage': '',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return chatId;
  }

  Future<String> createGroup({
    required String name,
    required String createdBy,
    required List<String> memberIds,
  }) async {
    final chatReference = _firestore.collection('chats').doc();
    final allMemberIds = {...memberIds, createdBy}.toList()..sort();
    await chatReference.set({
      'type': 'group',
      'name': name.trim(),
      'createdBy': createdBy,
      'memberIds': allMemberIds,
      'lastMessage': '',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return chatReference.id;
  }

  Future<void> addGroupMembers({
    required String chatId,
    required List<String> memberIds,
  }) {
    return _firestore.collection('chats').doc(chatId).update({
      'memberIds': FieldValue.arrayUnion(memberIds),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> leaveGroup({required String chatId, required String memberUid}) {
    return _firestore.collection('chats').doc(chatId).update({
      'memberIds': FieldValue.arrayRemove([memberUid]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
