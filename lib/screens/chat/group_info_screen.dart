import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../components/initials_avatar.dart';
import '../../controllers/chat_provider.dart';
import '../../controllers/contacts_provider.dart';
import '../../controllers/profile_provider.dart';
import '../../models/chat_thread.dart';
import '../../models/user_profile.dart';
import '../../theme/app_spacing.dart';
import 'group_member_picker_screen.dart';

class GroupInfoScreen extends StatefulWidget {
  const GroupInfoScreen({
    required this.chat,
    required this.currentUid,
    super.key,
  });

  final ChatThread chat;
  final String currentUid;

  @override
  State<GroupInfoScreen> createState() => _GroupInfoScreenState();
}

class _GroupInfoScreenState extends State<GroupInfoScreen> {
  ChatThread _currentChat(List<ChatThread> chats) {
    for (final chat in chats) {
      if (chat.id == widget.chat.id) {
        return chat;
      }
    }
    return widget.chat;
  }

  Future<void> _openAddMembers(ChatThread chat) async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            GroupMemberPickerScreen(chatId: chat.id, memberIds: chat.memberIds),
      ),
    );
    if (added == true && mounted) {
      setState(() {});
    }
  }

  Future<void> _leaveGroup(ChatThread chat) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave group?'),
        content: const Text(
          'You will no longer see this group or its messages.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave group'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    final provider = context.read<ChatProvider>();
    final left = await provider.leaveGroup(
      chatId: chat.id,
      memberUid: widget.currentUid,
    );
    if (!mounted) {
      return;
    }
    if (left) {
      Navigator.of(context).pop(true);
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ??
                'We could not leave the group. Please try again.',
          ),
        ),
      );
  }

  String _memberName(
    String uid,
    List<UserProfile> contacts,
    UserProfile? ownProfile,
  ) {
    if (uid == widget.currentUid) {
      return ownProfile?.name ?? 'You';
    }
    for (final contact in contacts) {
      if (contact.uid == uid) {
        return contact.name;
      }
    }
    return 'Unknown member';
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final contactsProvider = context.watch<ContactsProvider>();
    final ownProfile = context.watch<ProfileProvider>().profile;
    final chat = _currentChat(chatProvider.chats);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isCreator = chat.createdBy == widget.currentUid;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: Text('Group info', style: textTheme.headlineMedium),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              InitialsAvatar(
                name: chat.name ?? 'Group',
                uid: chat.id,
                size: 88,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                chat.name ?? 'Group',
                style: textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${chat.memberIds.length} members',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: Text('Members', style: textTheme.titleMedium),
                  ),
                  if (isCreator)
                    TextButton.icon(
                      onPressed: chatProvider.isUpdatingMembers
                          ? null
                          : () => _openAddMembers(chat),
                      icon: const Icon(Icons.person_add_alt_1),
                      label: const Text('Add'),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: ListView.separated(
                  itemCount: chat.memberIds.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final uid = chat.memberIds[index];
                    final memberName = _memberName(
                      uid,
                      contactsProvider.contacts,
                      ownProfile,
                    );
                    final isGroupCreator = uid == chat.createdBy;
                    return Row(
                      children: [
                        InitialsAvatar(name: memberName, uid: uid, size: 44),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            memberName,
                            style: textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isGroupCreator)
                          Text(
                            'Creator',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              OutlinedButton(
                onPressed: chatProvider.isUpdatingMembers
                    ? null
                    : () => _leaveGroup(chat),
                child: chatProvider.isUpdatingMembers
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Leave group'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
