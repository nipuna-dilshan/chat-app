import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';

class UserService {
  UserService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<UserProfile?> getProfile(String uid) async {
    final userReference = _firestore.collection('users').doc(uid);
    final snapshots = await Future.wait([
      userReference.get(),
      userReference.collection('settings').doc('preferences').get(),
    ]);
    final snapshot = snapshots.first;
    final data = snapshot.data();
    if (data == null) {
      return null;
    }

    return UserProfile.fromMap(snapshot.id, {
      ...data,
      ...?snapshots.last.data(),
    });
  }

  Future<void> updateProfile({
    required String uid,
    required String name,
    required String statusNote,
  }) {
    return _firestore.collection('users').doc(uid).update({
      'name': name.trim(),
      'statusNote': statusNote.trim(),
    });
  }

  Future<void> updatePreference({
    required String uid,
    required UserPreference preference,
    required bool value,
  }) {
    final field = switch (preference) {
      UserPreference.notificationsEnabled => 'notificationsEnabled',
      UserPreference.readReceiptsEnabled => 'readReceiptsEnabled',
      UserPreference.enterKeySends => 'enterKeySends',
    };
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('settings')
        .doc('preferences')
        .set({field: value}, SetOptions(merge: true));
  }

  Stream<List<UserProfile>> watchContacts() {
    return _firestore
        .collection('users')
        .orderBy('name')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) => UserProfile.fromMap(document.id, document.data()),
              )
              .toList(growable: false),
        );
  }
}
