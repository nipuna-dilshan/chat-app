import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/user_service.dart';

class ContactsProvider extends ChangeNotifier {
  ContactsProvider(this._userService);

  final UserService _userService;

  StreamSubscription<List<UserProfile>>? _subscription;
  String? _currentUid;
  List<UserProfile> _contacts = const [];
  String? _errorMessage;
  bool _isLoading = false;

  List<UserProfile> get contacts => _contacts;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  void watchContacts(String currentUid) {
    if (_currentUid == currentUid && _subscription != null) {
      return;
    }

    unawaited(_subscription?.cancel());
    _currentUid = currentUid;
    _contacts = const [];
    _errorMessage = null;
    _isLoading = true;
    notifyListeners();

    _subscription = _userService.watchContacts().listen(
      (users) {
        _contacts = users
            .where((user) => user.uid != currentUid)
            .toList(growable: false);
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: _handleStreamError,
      onDone: () => _subscription = null,
    );
  }

  void retry() {
    final uid = _currentUid;
    if (uid == null) {
      return;
    }
    _currentUid = null;
    watchContacts(uid);
  }

  void stopWatching() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _currentUid = null;
    _contacts = const [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  void _handleStreamError(Object error) {
    _subscription = null;
    _isLoading = false;
    _errorMessage =
        error is FirebaseException &&
            (error.code == 'unavailable' ||
                error.code == 'network-request-failed')
        ? 'Could not connect. Check your internet connection and try again.'
        : 'Contacts could not be loaded. Please try again.';
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
