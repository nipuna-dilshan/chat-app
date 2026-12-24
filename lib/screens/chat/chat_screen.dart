import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../components/initials_avatar.dart';
import '../../controllers/message_provider.dart';
import '../../models/chat_message.dart';
import '../../models/chat_thread.dart';
import '../../services/message_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'group_info_screen.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({
    required this.chatId,
    required this.currentUid,
    this.chat,
    this.peerUid,
    this.peerName,
    this.peerEmail,
    super.key,
  });

  final String chatId;
  final String currentUid;
  final ChatThread? chat;
  final String? peerUid;
  final String? peerName;
  final String? peerEmail;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MessageProvider(MessageService()),
      child: _ChatConversation(
        chatId: chatId,
        currentUid: currentUid,
        chat: chat,
        peerUid: peerUid,
        peerName: peerName,
        peerEmail: peerEmail,
      ),
    );
  }
}

class _ChatConversation extends StatefulWidget {
  const _ChatConversation({
    required this.chatId,
    required this.currentUid,
    required this.chat,
    required this.peerUid,
    required this.peerName,
    required this.peerEmail,
  });

  final String chatId;
  final String currentUid;
  final ChatThread? chat;
  final String? peerUid;
  final String? peerName;
  final String? peerEmail;

  @override
  State<_ChatConversation> createState() => _ChatConversationState();
}

class _ChatConversationState extends State<_ChatConversation> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadWhenNearHistory);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<MessageProvider>().watchMessages(
          chatId: widget.chatId,
          currentUid: widget.currentUid,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_loadWhenNearHistory)
      ..dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _loadWhenNearHistory() {
    if (!_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - AppSpacing.xl) {
      unawaited(context.read<MessageProvider>().loadOlderMessages());
    }
  }

  Future<void> _sendText() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) {
      return;
    }
    _messageController.clear();
    await context.read<MessageProvider>().sendText(text);
  }

  Future<void> _openGroupInfo() async {
    final chat = widget.chat;
    if (chat == null) {
      return;
    }
    final leftGroup = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            GroupInfoScreen(chat: chat, currentUid: widget.currentUid),
      ),
    );
    if (leftGroup == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MessageProvider>();
    final messages = provider.messagesNewestFirst;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isGroup = widget.chat?.isGroup == true;
    final displayName = widget.chat?.name ?? widget.peerName ?? 'Chat';
    final avatarUid = isGroup ? widget.chatId : widget.peerUid ?? widget.chatId;
    final subtitle = isGroup
        ? '${widget.chat!.memberIds.length} members'
        : widget.peerEmail;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  InitialsAvatar(name: displayName, uid: avatarUid, size: 40),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle?.isNotEmpty == true)
                          Text(
                            subtitle!,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  if (isGroup)
                    IconButton(
                      onPressed: _openGroupInfo,
                      icon: const Icon(Icons.info_outline),
                    ),
                ],
              ),
            ),
            if (provider.errorMessage != null && messages.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: provider.retryStream,
                  child: const Text('Reconnect'),
                ),
              ),
            Expanded(child: _buildMessageList(context, provider, messages)),
            _MessageComposer(controller: _messageController, onSend: _sendText),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageList(
    BuildContext context,
    MessageProvider provider,
    List<ChatMessage> messages,
  ) {
    if (provider.isLoading && messages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.errorMessage != null && messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(provider.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: provider.retryStream,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    final entries = _buildEntries(messages, provider);
    return ListView.builder(
      controller: _scrollController,
      reverse: true,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return switch (entry.type) {
          _EntryType.message => _MessageBubble(
            message: entry.message!,
            currentUid: widget.currentUid,
            groupWithOlder: entry.groupWithOlder,
            groupWithNewer: entry.groupWithNewer,
            showTimestamp: entry.showTimestamp,
            onRetry: () => provider.retryMessage(entry.message!.id),
          ),
          _EntryType.date => _DateSeparator(label: entry.label!),
          _EntryType.loading => const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          _EntryType.retry => Center(
            child: TextButton(
              onPressed: provider.loadOlderMessages,
              child: const Text('Could not load older messages. Try again.'),
            ),
          ),
          _EntryType.gap => SizedBox(height: entry.gapHeight),
        };
      },
    );
  }

  List<_ConversationEntry> _buildEntries(
    List<ChatMessage> messages,
    MessageProvider provider,
  ) {
    final entries = <_ConversationEntry>[];
    for (var index = 0; index < messages.length; index++) {
      final message = messages[index];
      final groupWithOlder =
          index + 1 < messages.length &&
          message.canGroupWith(messages[index + 1]);
      final groupWithNewer =
          index > 0 && message.canGroupWith(messages[index - 1]);
      entries.add(
        _ConversationEntry.message(
          message,
          groupWithOlder: groupWithOlder,
          groupWithNewer: groupWithNewer,
          showTimestamp: !groupWithNewer,
        ),
      );

      if (index + 1 < messages.length) {
        final olderMessage = messages[index + 1];
        if (!_isSameDay(message.createdAt, olderMessage.createdAt)) {
          entries.add(
            _ConversationEntry.date(_formatDateLabel(olderMessage.createdAt)),
          );
        } else {
          entries.add(
            _ConversationEntry.gap(
              groupWithOlder ? AppSpacing.xs : AppSpacing.md,
            ),
          );
        }
      } else if (provider.paginationError != null) {
        entries.add(const _ConversationEntry.retry());
      } else if (provider.isLoadingMore) {
        entries.add(const _ConversationEntry.loading());
      } else if (!provider.hasMore) {
        entries.add(
          _ConversationEntry.date(_formatDateLabel(message.createdAt)),
        );
      }
    }
    return entries;
  }
}

class _MessageComposer extends StatelessWidget {
  const _MessageComposer({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'Message',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.full),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(
              onPressed: onSend,
              style: IconButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
              ),
              icon: const Icon(Icons.arrow_upward),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.currentUid,
    required this.groupWithOlder,
    required this.groupWithNewer,
    required this.showTimestamp,
    required this.onRetry,
  });

  final ChatMessage message;
  final String currentUid;
  final bool groupWithOlder;
  final bool groupWithNewer;
  final bool showTimestamp;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isOutgoing = message.senderId == currentUid;
    final brightness = Theme.of(context).brightness;
    final colorScheme = Theme.of(context).colorScheme;
    final bubbleColor = isOutgoing
        ? colorScheme.secondary
        : brightness == Brightness.dark
        ? AppColors.darkSurfaceCard
        : AppColors.surfaceCard;
    final textColor = isOutgoing
        ? colorScheme.onSecondary
        : colorScheme.onSurface;
    final radius = Radius.circular(AppRadii.lg);
    final innerRadius = Radius.circular(AppRadii.sm);
    final borderRadius = BorderRadius.only(
      topLeft: !isOutgoing && groupWithOlder ? innerRadius : radius,
      bottomLeft: !isOutgoing && groupWithNewer ? innerRadius : radius,
      topRight: isOutgoing && groupWithOlder ? innerRadius : radius,
      bottomRight: isOutgoing && groupWithNewer ? innerRadius : radius,
    );
    final textTheme = Theme.of(context).textTheme;

    return Align(
      alignment: isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.88,
        ),
        child: Column(
          crossAxisAlignment: isOutgoing
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: borderRadius,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    message.text,
                    style: textTheme.bodyLarge?.copyWith(color: textColor),
                  ),
                  if (showTimestamp) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _formatTime(message.createdAt),
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ],
                ],
              ),
            ),
            if (message.sendStatus == MessageSendStatus.failed)
              InkWell(
                onTap: onRetry,
                borderRadius: BorderRadius.circular(AppRadii.full),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 14,
                        color: colorScheme.error,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Not sent · Tap to retry',
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (message.sendStatus == MessageSendStatus.sending)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                child: Text(
                  'Sending…',
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DateSeparator extends StatelessWidget {
  const _DateSeparator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceSubtle
                : AppColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(AppRadii.full),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Text(label, style: Theme.of(context).textTheme.labelSmall),
          ),
        ),
      ),
    );
  }
}

enum _EntryType { message, date, loading, retry, gap }

class _ConversationEntry {
  const _ConversationEntry._({
    required this.type,
    this.message,
    this.label,
    this.groupWithOlder = false,
    this.groupWithNewer = false,
    this.showTimestamp = false,
    this.gapHeight = 0,
  });

  const _ConversationEntry.message(
    ChatMessage message, {
    required bool groupWithOlder,
    required bool groupWithNewer,
    required bool showTimestamp,
  }) : this._(
         type: _EntryType.message,
         message: message,
         groupWithOlder: groupWithOlder,
         groupWithNewer: groupWithNewer,
         showTimestamp: showTimestamp,
       );

  const _ConversationEntry.date(String label)
    : this._(type: _EntryType.date, label: label);

  const _ConversationEntry.loading() : this._(type: _EntryType.loading);

  const _ConversationEntry.retry() : this._(type: _EntryType.retry);

  const _ConversationEntry.gap(double height)
    : this._(type: _EntryType.gap, gapHeight: height);

  final _EntryType type;
  final ChatMessage? message;
  final String? label;
  final bool groupWithOlder;
  final bool groupWithNewer;
  final bool showTimestamp;
  final double gapHeight;
}

bool _isSameDay(DateTime first, DateTime second) {
  final firstLocal = first.toLocal();
  final secondLocal = second.toLocal();
  return firstLocal.year == secondLocal.year &&
      firstLocal.month == secondLocal.month &&
      firstLocal.day == secondLocal.day;
}

String _formatDateLabel(DateTime timestamp) {
  final date = timestamp.toLocal();
  final now = DateTime.now();
  if (_isSameDay(date, now)) {
    return 'Today';
  }
  final yesterday = now.subtract(const Duration(days: 1));
  if (_isSameDay(date, yesterday)) {
    return 'Yesterday';
  }
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}';
}

String _formatTime(DateTime timestamp) {
  final date = timestamp.toLocal();
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $period';
}
