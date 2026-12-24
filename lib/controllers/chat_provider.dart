import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/chat_thread.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  ChatProvider(this._chatService);

  final ChatService _chatService;

  StreamSubscription<List<ChatThread>>? _subscription;
  List<ChatThread> _chats = const [];
  String? _currentUid;
  String? _errorMessage;
  bool _isLoading = false;
  bool _isCreating = false;
  bool _isUpdatingMembers = false;

  List<ChatThread> get chats => _chats;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isUpdatingMembers => _isUpdatingMembers;

  void watchChats(String uid) {
    if (_currentUid == uid && _subscription != null) {
      return;
    }

    unawaited(_subscription?.cancel());
    _currentUid = uid;
    _chats = const [];
    _errorMessage = null;
    _isLoading = true;
    notifyListeners();

    _subscription = _chatService
        .watchChats(uid)
        .listen(
          (chats) {
            _chats = chats;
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
    watchChats(uid);
  }

  void stopWatching() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _currentUid = null;
    _chats = const [];
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  Future<String?> createOrOpenDirectChat({
    required String currentUid,
    required String otherUid,
  }) async {
    if (_isCreating) {
      return null;
    }

    _isCreating = true;
    _errorMessage = null;
    notifyListeners();
    try {
      return await _chatService.createOrOpenDirectChat(
        currentUid: currentUid,
        otherUid: otherUid,
      );
    } on FirebaseException catch (error) {
      _errorMessage = _createErrorMessage(error);
      return null;
    } on ArgumentError {
      _errorMessage = 'Choose another person to start a chat.';
      return null;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  Future<String?> createGroup({
    required String name,
    required String currentUid,
    required List<String> memberIds,
  }) async {
    if (_isCreating) {
      return null;
    }

    _isCreating = true;
    _errorMessage = null;
    notifyListeners();
    try {
      return await _chatService.createGroup(
        name: name,
        createdBy: currentUid,
        memberIds: memberIds,
      );
    } on FirebaseException catch (error) {
      _errorMessage = _createErrorMessage(error);
      return null;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  Future<bool> addGroupMembers({
    required String chatId,
    required List<String> memberIds,
  }) {
    return _updateGroupMembers(
      () => _chatService.addGroupMembers(chatId: chatId, memberIds: memberIds),
    );
  }

  Future<bool> leaveGroup({required String chatId, required String memberUid}) {
    return _updateGroupMembers(
      () => _chatService.leaveGroup(chatId: chatId, memberUid: memberUid),
    );
  }

  Future<bool> _updateGroupMembers(Future<void> Function() update) async {
    if (_isUpdatingMembers) {
      return false;
    }

    _isUpdatingMembers = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await update();
      return true;
    } on FirebaseException catch (error) {
      _errorMessage = _createErrorMessage(error);
      return false;
    } finally {
      _isUpdatingMembers = false;
      notifyListeners();
    }
  }

  void _handleStreamError(Object error) {
    _subscription = null;
    _isLoading = false;
    _errorMessage = error is FirebaseException
        ? _firebaseErrorMessage(error)
        : 'Chats could not be loaded. Please try again.';
    notifyListeners();
  }

  String _firebaseErrorMessage(FirebaseException error) {
    return switch (error.code) {
      'unavailable' || 'network-request-failed' =>
        'Could not connect. Check your internet connection and try again.',
      'permission-denied' =>
        'Chat access was denied. Check the deployed Firestore chat rules.',
      'failed-precondition' =>
        'The chat list index is not ready. Check the Firestore indexes.',
      'unauthenticated' => 'Please sign in again to load your chats.',
      _ => 'Chats could not be loaded. Please try again.',
    };
  }

  String _createErrorMessage(FirebaseException error) {
    return switch (error.code) {
      'unavailable' || 'network-request-failed' =>
        'Could not connect. Check your internet connection and try again.',
      'permission-denied' =>
        'Chat creation was denied. Check the deployed Firestore chat rules.',
      'failed-precondition' =>
        'The chat service is not ready yet. Check the Firestore indexes.',
      'unauthenticated' => 'Please sign in again to start a chat.',
      _ => 'We could not start that chat. Please try again.',
    };
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
