import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/user_service.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._userService);

  final UserService _userService;

  UserProfile? _profile;
  String? _profileUid;
  String? _errorMessage;
  bool _isLoading = false;
  bool _isSaving = false;

  UserProfile? get profile => _profile;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  Future<void> loadProfile(String uid) async {
    if (_profileUid != uid) {
      _profile = null;
      _profileUid = uid;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _userService.getProfile(uid);
      if (_profile == null) {
        _errorMessage = 'Your profile could not be found.';
      }
    } on FirebaseException catch (error) {
      _errorMessage = _firebaseErrorMessage(error);
    } on FormatException {
      _errorMessage = 'Your profile data could not be read.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String uid,
    required String name,
    required String statusNote,
  }) {
    return _save(
      uid,
      () => _userService.updateProfile(
        uid: uid,
        name: name,
        statusNote: statusNote,
      ),
      (profile) =>
          profile.copyWith(name: name.trim(), statusNote: statusNote.trim()),
    );
  }

  Future<bool> updatePreference({
    required String uid,
    required UserPreference preference,
    required bool value,
  }) {
    return _save(
      uid,
      () => _userService.updatePreference(
        uid: uid,
        preference: preference,
        value: value,
      ),
      (profile) => switch (preference) {
        UserPreference.notificationsEnabled => profile.copyWith(
          notificationsEnabled: value,
        ),
        UserPreference.readReceiptsEnabled => profile.copyWith(
          readReceiptsEnabled: value,
        ),
        UserPreference.enterKeySends => profile.copyWith(enterKeySends: value),
      },
    );
  }

  Future<bool> _save(
    String uid,
    Future<void> Function() action,
    UserProfile Function(UserProfile profile) update,
  ) async {
    if (_isSaving) {
      return false;
    }
    if (_profile == null || _profileUid != uid) {
      _errorMessage = 'Your profile is not ready yet. Please try again.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
      _profile = update(_profile!);
      return true;
    } on FirebaseException catch (error) {
      _errorMessage = _firebaseErrorMessage(error);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  String _firebaseErrorMessage(FirebaseException error) {
    if (error.code == 'unavailable' || error.code == 'network-request-failed') {
      return 'Could not connect. Check your internet connection and try again.';
    }
    return 'We could not save your profile right now. Please try again.';
  }
}
