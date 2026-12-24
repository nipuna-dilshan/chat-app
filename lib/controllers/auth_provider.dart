import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService) : _currentUser = _authService.currentUser {
    _authSubscription = _authService.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  final AuthService _authService;
  late final StreamSubscription<User?> _authSubscription;

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> createAccount({
    required String name,
    required String email,
    required String password,
  }) {
    return _run(
      () => _authService.createAccount(
        name: name,
        email: email,
        password: password,
      ),
    );
  }

  Future<bool> signIn({required String email, required String password}) {
    return _run(() => _authService.signIn(email: email, password: password));
  }

  Future<bool> sendPasswordResetEmail(String email) {
    return _run(() async {
      try {
        await _authService.sendPasswordResetEmail(email);
      } on FirebaseAuthException catch (error) {
        if (error.code != 'user-not-found') {
          rethrow;
        }
      }
    });
  }

  Future<bool> signOut() => _run(_authService.signOut);

  Future<bool> _run(Future<void> Function() action) async {
    if (_isLoading) {
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } on FirebaseAuthException catch (error) {
      _errorMessage = _authErrorMessage(error);
      return false;
    } on FirebaseException catch (error) {
      _errorMessage = _firebaseErrorMessage(error);
      return false;
    } on AuthServiceException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _authErrorMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'email-already-in-use' =>
        'An account already exists for that email. Sign in instead.',
      'invalid-email' => 'Enter a valid email address.',
      'weak-password' => 'Choose a password with at least 8 characters.',
      'wrong-password' ||
      'user-not-found' ||
      'invalid-credential' => 'Email or password is incorrect.',
      'too-many-requests' =>
        'Too many attempts. Please wait a moment and try again.',
      'network-request-failed' =>
        'Could not connect. Check your internet connection and try again.',
      _ => 'We could not complete that request. Please try again.',
    };
  }

  String _firebaseErrorMessage(FirebaseException error) {
    if (error.code == 'unavailable' || error.code == 'network-request-failed') {
      return 'Could not connect. Check your internet connection and try again.';
    }
    return 'We could not save your account right now. Please try again.';
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
