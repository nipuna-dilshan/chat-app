import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chat_app/models/user_profile.dart';

void main() {
  test('reads Firestore profile fields and timestamps', () {
    final createdAt = DateTime.utc(2026, 12, 24);
    final profile = UserProfile.fromMap('user-1', {
      'name': 'Nethmi Perera',
      'email': 'nethmi@example.com',
      'photoUrl': null,
      'createdAt': Timestamp.fromDate(createdAt),
      'statusNote': 'In studio',
      'notificationsEnabled': false,
      'readReceiptsEnabled': true,
      'enterKeySends': true,
    });

    expect(profile.uid, 'user-1');
    expect(profile.name, 'Nethmi Perera');
    expect(profile.email, 'nethmi@example.com');
    expect(
      profile.createdAt?.millisecondsSinceEpoch,
      createdAt.millisecondsSinceEpoch,
    );
    expect(profile.statusNote, 'In studio');
    expect(profile.notificationsEnabled, isFalse);
    expect(profile.readReceiptsEnabled, isTrue);
    expect(profile.enterKeySends, isTrue);
    expect(profile.toMap().containsKey('notificationsEnabled'), isFalse);
    expect(profile.toPreferencesMap(), {
      'notificationsEnabled': false,
      'readReceiptsEnabled': true,
      'enterKeySends': true,
    });
  });

  test('uses settings defaults for existing profile documents', () {
    final profile = UserProfile.fromMap('user-2', {
      'name': 'Kasun Jayawardena',
      'email': 'kasun@example.com',
      'photoUrl': null,
      'createdAt': Timestamp.fromDate(DateTime.utc(2026, 12, 24)),
    });

    expect(profile.notificationsEnabled, isTrue);
    expect(profile.readReceiptsEnabled, isTrue);
    expect(profile.enterKeySends, isFalse);
  });
}
