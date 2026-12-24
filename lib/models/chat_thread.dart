import 'package:cloud_firestore/cloud_firestore.dart';

class ChatThread {
  const ChatThread({
    required this.id,
    required this.type,
    required this.memberIds,
    required this.lastMessage,
    required this.updatedAt,
    this.name,
    this.createdBy,
  });

  factory ChatThread.fromMap(String id, Map<String, dynamic> data) {
    final type = data['type'];
    final members = data['memberIds'];
    if (type is! String || members is! List) {
      throw const FormatException('Chat data is missing required fields.');
    }
    final name = data['name'];
    final createdBy = data['createdBy'];
    if (type == 'group' &&
        (name is! String || createdBy is! String || createdBy.isEmpty)) {
      throw const FormatException('Group data is missing required fields.');
    }

    final memberIds = members.whereType<String>().toList(growable: false);
    if (memberIds.length != members.length) {
      throw const FormatException('Chat member data is invalid.');
    }

    final updatedAtValue = data['updatedAt'];
    return ChatThread(
      id: id,
      type: type,
      memberIds: memberIds,
      lastMessage: data['lastMessage'] is String
          ? data['lastMessage'] as String
          : null,
      updatedAt: updatedAtValue is Timestamp ? updatedAtValue.toDate() : null,
      name: name is String ? name : null,
      createdBy: createdBy is String ? createdBy : null,
    );
  }

  final String id;
  final String type;
  final List<String> memberIds;
  final String? lastMessage;
  final DateTime? updatedAt;
  final String? name;
  final String? createdBy;

  Map<String, Object?> toMap() {
    return {
      'type': type,
      'memberIds': memberIds,
      'lastMessage': lastMessage,
      'updatedAt': updatedAt == null ? null : Timestamp.fromDate(updatedAt!),
      if (name != null) 'name': name,
      if (createdBy != null) 'createdBy': createdBy,
    };
  }

  bool get isGroup => type == 'group';

  String? otherMemberId(String currentUid) {
    if (type != 'direct' ||
        memberIds.length != 2 ||
        !memberIds.contains(currentUid)) {
      return null;
    }
    return memberIds.firstWhere(
      (memberId) => memberId != currentUid,
      orElse: () => '',
    );
  }

  static String directChatId(String firstUid, String secondUid) {
    if (firstUid.isEmpty || secondUid.isEmpty || firstUid == secondUid) {
      throw ArgumentError('A direct chat needs two different user IDs.');
    }
    final memberIds = [firstUid, secondUid]..sort();
    return memberIds.join('_');
  }
}
