import 'package:cloud_firestore/cloud_firestore.dart';

enum UserPreference { notificationsEnabled, readReceiptsEnabled, enterKeySends }

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.createdAt,
    required this.statusNote,
    required this.notificationsEnabled,
    required this.readReceiptsEnabled,
    required this.enterKeySends,
  });

  factory UserProfile.fromMap(String uid, Map<String, dynamic> data) {
    final name = data['name'];
    final email = data['email'];
    if (name is! String || email is! String) {
      throw const FormatException('User profile is missing required fields.');
    }

    final createdAtValue = data['createdAt'];
    return UserProfile(
      uid: uid,
      name: name,
      email: email,
      photoUrl: data['photoUrl'] is String ? data['photoUrl'] as String : null,
      createdAt: createdAtValue is Timestamp ? createdAtValue.toDate() : null,
      statusNote: data['statusNote'] is String
          ? data['statusNote'] as String
          : null,
      notificationsEnabled: data['notificationsEnabled'] is bool
          ? data['notificationsEnabled'] as bool
          : true,
      readReceiptsEnabled: data['readReceiptsEnabled'] is bool
          ? data['readReceiptsEnabled'] as bool
          : true,
      enterKeySends: data['enterKeySends'] is bool
          ? data['enterKeySends'] as bool
          : false,
    );
  }

  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final DateTime? createdAt;
  final String? statusNote;
  final bool notificationsEnabled;
  final bool readReceiptsEnabled;
  final bool enterKeySends;

  Map<String, Object?> toMap() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'createdAt': createdAt == null ? null : Timestamp.fromDate(createdAt!),
      'statusNote': statusNote,
    };
  }

  Map<String, Object?> toPreferencesMap() {
    return {
      'notificationsEnabled': notificationsEnabled,
      'readReceiptsEnabled': readReceiptsEnabled,
      'enterKeySends': enterKeySends,
    };
  }

  UserProfile copyWith({
    String? name,
    String? statusNote,
    bool? notificationsEnabled,
    bool? readReceiptsEnabled,
    bool? enterKeySends,
  }) {
    return UserProfile(
      uid: uid,
      name: name ?? this.name,
      email: email,
      photoUrl: photoUrl,
      createdAt: createdAt,
      statusNote: statusNote ?? this.statusNote,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      readReceiptsEnabled: readReceiptsEnabled ?? this.readReceiptsEnabled,
      enterKeySends: enterKeySends ?? this.enterKeySends,
    );
  }
}
