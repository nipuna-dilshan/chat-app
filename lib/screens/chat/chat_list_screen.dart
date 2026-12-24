import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../components/initials_avatar.dart';
import '../../controllers/auth_provider.dart';
import '../../controllers/chat_provider.dart';
import '../../controllers/contacts_provider.dart';
import '../../controllers/profile_provider.dart';
import '../../models/chat_thread.dart';
import '../../models/user_profile.dart';
import '../../theme/app_spacing.dart';
import 'chat_screen.dart';
import 'new_chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final uid = context.read<AuthProvider>().currentUser?.uid;
      if (uid != null) {
        context.read<ChatProvider>().watchChats(uid);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openNewChat() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const NewChatScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final authUser = context.watch<AuthProvider>().currentUser;
    final profile = context.watch<ProfileProvider>().profile;
    final chatProvider = context.watch<ChatProvider>();
    final contactsProvider = context.watch<ContactsProvider>();
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final name = profile?.name ?? authUser?.displayName ?? '';
    final uid = authUser?.uid ?? '';
    final matchingChats = _matchingChats(
      chatProvider.chats,
      contactsProvider.contacts,
      uid,
      _searchController.text,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Chatter', style: textTheme.headlineLarge),
                ),
                InitialsAvatar(name: name, uid: uid, size: 40),
                const SizedBox(width: AppSpacing.sm),
                IconButton.filled(
                  onPressed: _openNewChat,
                  style: IconButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                  ),
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Search people or messages',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: _buildChatBody(
                context,
                chatProvider,
                contactsProvider,
                matchingChats,
                uid,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<ChatThread> _matchingChats(
    List<ChatThread> chats,
    List<UserProfile> contacts,
    String currentUid,
    String query,
  ) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return chats;
    }

    return chats
        .where((chat) {
          final peerUid = chat.otherMemberId(currentUid);
          final peer = _findContact(contacts, peerUid);
          return (chat.name?.toLowerCase().contains(normalizedQuery) ??
                  false) ||
              (peer?.name.toLowerCase().contains(normalizedQuery) ?? false) ||
              (peer?.email.toLowerCase().contains(normalizedQuery) ?? false) ||
              (chat.lastMessage?.toLowerCase().contains(normalizedQuery) ??
                  false);
        })
        .toList(growable: false);
  }

  UserProfile? _findContact(List<UserProfile> contacts, String? uid) {
    if (uid == null) {
      return null;
    }
    for (final contact in contacts) {
      if (contact.uid == uid) {
        return contact;
      }
    }
    return null;
  }

  Widget _buildChatBody(
    BuildContext context,
    ChatProvider chatProvider,
    ContactsProvider contactsProvider,
    List<ChatThread> chats,
    String currentUid,
  ) {
    if (chatProvider.isLoading && chatProvider.chats.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (chatProvider.errorMessage != null && chatProvider.chats.isEmpty) {
      return _LoadError(
        message: chatProvider.errorMessage!,
        onRetry: chatProvider.retry,
      );
    }
    if (chatProvider.chats.isEmpty) {
      return _EmptyChats(onStartChat: _openNewChat);
    }
    if (chats.isEmpty) {
      return Center(
        child: Text(
          'No conversations match your search.',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      );
    }
    if (contactsProvider.isLoading && contactsProvider.contacts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView.separated(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      itemCount: chats.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
      itemBuilder: (context, index) {
        final chat = chats[index];
        final peerUid = chat.otherMemberId(currentUid);
        final peer = _findContact(contactsProvider.contacts, peerUid);
        return _ChatRow(
          chat: chat,
          peer: peer,
          peerUid: peerUid ?? chat.id,
          onTap: chat.isGroup || (peer != null && peerUid != null)
              ? () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ChatScreen(
                        chatId: chat.id,
                        currentUid: currentUid,
                        chat: chat.isGroup ? chat : null,
                        peerUid: peer?.uid,
                        peerName: peer?.name,
                        peerEmail: peer?.email,
                      ),
                    ),
                  );
                }
              : null,
        );
      },
    );
  }
}

class _EmptyChats extends StatelessWidget {
  const _EmptyChats({required this.onStartChat});

  final VoidCallback onStartChat;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        const Spacer(),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: colorScheme.secondary,
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          child: Icon(
            Icons.chat_bubble_outline,
            color: colorScheme.onSecondary,
            size: 28,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('No conversations yet', style: textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Start a chat with a classmate or teammate.',
          style: textTheme.bodyLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(onPressed: onStartChat, child: const Text('Start a chat')),
        const Spacer(),
      ],
    );
  }
}

class _ChatRow extends StatelessWidget {
  const _ChatRow({
    required this.chat,
    required this.peer,
    required this.peerUid,
    required this.onTap,
  });

  final ChatThread chat;
  final UserProfile? peer;
  final String peerUid;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final displayName = chat.isGroup
        ? chat.name ?? 'Group'
        : peer?.name ?? 'Unknown contact';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            InitialsAvatar(name: displayName, uid: peerUid, size: 48),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          displayName,
                          style: textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        _formatTimestamp(chat.updatedAt),
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    chat.lastMessage?.isNotEmpty == true
                        ? chat.lastMessage!
                        : 'Start a conversation',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.md),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}

String _formatTimestamp(DateTime? timestamp) {
  if (timestamp == null) {
    return '';
  }
  final date = timestamp.toLocal();
  final now = DateTime.now();
  if (date.year == now.year && date.month == now.month && date.day == now.day) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  final yesterday = now.subtract(const Duration(days: 1));
  if (date.year == yesterday.year &&
      date.month == yesterday.month &&
      date.day == yesterday.day) {
    return 'Yesterday';
  }

  if (now.difference(date).inDays < 7) {
    return const [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ][date.weekday - 1];
  }
  return '${date.month}/${date.day}';
}
