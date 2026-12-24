import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../services/message_service.dart';

class MessageProvider extends ChangeNotifier {
  MessageProvider(this._messageService);

  final MessageService _messageService;

  StreamSubscription<MessagePage>? _subscription;
  final Map<String, ChatMessage> _messages = {};
  String? _chatId;
  String? _currentUid;
  String? _errorMessage;
  String? _paginationError;
  DocumentSnapshot<Map<String, dynamic>>? _oldestDocument;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  bool _hasLoadedOlder = false;

  String? get errorMessage => _errorMessage;
  String? get paginationError => _paginationError;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;

  List<ChatMessage> get messagesNewestFirst {
    final messages = _messages.values.toList(growable: false)
      ..sort((first, second) => second.createdAt.compareTo(first.createdAt));
    return messages;
  }

  void watchMessages({required String chatId, required String currentUid}) {
    if (_chatId == chatId &&
        _currentUid == currentUid &&
        _subscription != null) {
      return;
    }

    unawaited(_subscription?.cancel());
    _subscription = null;
    _chatId = chatId;
    _currentUid = currentUid;
    _messages.clear();
    _oldestDocument = null;
    _errorMessage = null;
    _paginationError = null;
    _isLoading = true;
    _isLoadingMore = false;
    _hasMore = false;
    _hasLoadedOlder = false;
    notifyListeners();

    _listenForMessages(chatId);
  }

  void _listenForMessages(String chatId) {
    _subscription = _messageService
        .watchLatestMessages(chatId)
        .listen(
          _receiveLatestPage,
          onError: _handleStreamError,
          onDone: () => _subscription = null,
        );
  }

  void _receiveLatestPage(MessagePage page) {
    final liveMessageIds = page.messages.map((message) => message.id).toSet();
    if (!_hasLoadedOlder) {
      _messages.removeWhere(
        (id, message) =>
            !liveMessageIds.contains(id) &&
            message.sendStatus == MessageSendStatus.sent,
      );
    }
    for (final message in page.messages) {
      _messages[message.id] = message;
    }

    if (!_hasLoadedOlder) {
      _oldestDocument = page.oldestDocument;
      _hasMore = page.hasMore;
    }
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadOlderMessages() async {
    final chatId = _chatId;
    final cursor = _oldestDocument;
    if (_isLoadingMore || !_hasMore || chatId == null || cursor == null) {
      return;
    }

    _isLoadingMore = true;
    _paginationError = null;
    notifyListeners();
    try {
      final page = await _messageService.fetchOlderMessages(
        chatId: chatId,
        cursor: cursor,
      );
      for (final message in page.messages) {
        _messages[message.id] = message;
      }
      _hasLoadedOlder = true;
      _oldestDocument = page.oldestDocument ?? cursor;
      _hasMore = page.hasMore;
    } on FirebaseException catch (error) {
      _paginationError = _firebaseErrorMessage(error);
    } on FormatException {
      _paginationError = 'Older messages could not be read. Please try again.';
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<bool> sendText(String text) async {
    final chatId = _chatId;
    final currentUid = _currentUid;
    final cleanText = text.trim();
    if (chatId == null || currentUid == null || cleanText.isEmpty) {
      return false;
    }

    final message = ChatMessage(
      id: _messageService.newMessageId(chatId),
      senderId: currentUid,
      text: cleanText,
      createdAt: DateTime.now(),
      sendStatus: MessageSendStatus.sending,
    );
    _messages[message.id] = message;
    notifyListeners();
    return _persistMessage(message, chatId);
  }

  Future<void> retryMessage(String messageId) async {
    final message = _messages[messageId];
    final chatId = _chatId;
    if (message == null ||
        chatId == null ||
        message.sendStatus != MessageSendStatus.failed) {
      return;
    }
    final retryingMessage = message.copyWith(
      sendStatus: MessageSendStatus.sending,
    );
    _messages[messageId] = retryingMessage;
    notifyListeners();
    await _persistMessage(retryingMessage, chatId);
  }

  Future<bool> _persistMessage(ChatMessage message, String chatId) async {
    try {
      await _messageService.sendText(
        chatId: chatId,
        messageId: message.id,
        senderId: message.senderId,
        text: message.text,
      );
      _messages[message.id] = message.copyWith(
        sendStatus: MessageSendStatus.sent,
      );
      return true;
    } on FirebaseException {
      _messages[message.id] = message.copyWith(
        sendStatus: MessageSendStatus.failed,
      );
      return false;
    } finally {
      notifyListeners();
    }
  }

  void retryStream() {
    final chatId = _chatId;
    if (chatId == null) {
      return;
    }
    unawaited(_subscription?.cancel());
    _subscription = null;
    _isLoading = _messages.isEmpty;
    _errorMessage = null;
    notifyListeners();
    _listenForMessages(chatId);
  }

  void _handleStreamError(Object error) {
    _subscription = null;
    _isLoading = false;
    _errorMessage = error is FirebaseException
        ? _firebaseErrorMessage(error)
        : 'Messages could not be loaded. Please try again.';
    notifyListeners();
  }

  String _firebaseErrorMessage(FirebaseException error) {
    if (error.code == 'unavailable' || error.code == 'network-request-failed') {
      return 'Could not connect. Check your internet connection and try again.';
    }
    return 'Messages could not be loaded. Please try again.';
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
