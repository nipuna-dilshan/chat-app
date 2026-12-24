import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../components/initials_avatar.dart';
import '../../controllers/auth_provider.dart';
import '../../controllers/chat_provider.dart';
import '../../controllers/contacts_provider.dart';
import '../../models/user_profile.dart';
import '../../theme/app_spacing.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _nameController = TextEditingController();
  final _searchController = TextEditingController();
  final _selectedMemberIds = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final uid = context.read<AuthProvider>().currentUser?.uid;
      if (uid != null) {
        context.read<ContactsProvider>().watchContacts(uid);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _createGroup() async {
    final name = _nameController.text.trim();
    final currentUid = context.read<AuthProvider>().currentUser?.uid;
    if (name.isEmpty || _selectedMemberIds.isEmpty || currentUid == null) {
      return;
    }

    final chatProvider = context.read<ChatProvider>();
    final chatId = await chatProvider.createGroup(
      name: name,
      currentUid: currentUid,
      memberIds: _selectedMemberIds.toList(growable: false),
    );
    if (!mounted) {
      return;
    }
    if (chatId != null) {
      Navigator.of(context).pop(chatId);
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            chatProvider.errorMessage ??
                'We could not create the group. Please try again.',
          ),
        ),
      );
  }

  void _toggleMember(UserProfile contact, bool selected) {
    setState(() {
      if (selected) {
        _selectedMemberIds.add(contact.uid);
      } else {
        _selectedMemberIds.remove(contact.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final contactsProvider = context.watch<ContactsProvider>();
    final chatProvider = context.watch<ChatProvider>();
    final query = _searchController.text.trim().toLowerCase();
    final contacts = contactsProvider.contacts
        .where(
          (contact) =>
              contact.name.toLowerCase().contains(query) ||
              contact.email.toLowerCase().contains(query),
        )
        .toList(growable: false);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final canCreate =
        _nameController.text.trim().isNotEmpty &&
        _selectedMemberIds.isNotEmpty &&
        !chatProvider.isCreating;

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
                    child: Text('New group', style: textTheme.headlineMedium),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _nameController,
                maxLength: 80,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Group name',
                  hintText: 'Name this group',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search name or email',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.full),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'People · ${_selectedMemberIds.length} selected',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: _buildContactList(
                  contactsProvider,
                  contacts,
                  textTheme,
                  colorScheme,
                ),
              ),
              FilledButton(
                onPressed: canCreate ? _createGroup : null,
                child: chatProvider.isCreating
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create group'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactList(
    ContactsProvider provider,
    List<UserProfile> contacts,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    if (provider.isLoading && provider.contacts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.errorMessage != null && provider.contacts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(provider.errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.md),
            TextButton(
              onPressed: provider.retry,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }
    if (contacts.isEmpty) {
      return Center(
        child: Text(
          'No people match your search.',
          style: textTheme.bodyLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.separated(
      itemCount: contacts.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final contact = contacts[index];
        final selected = _selectedMemberIds.contains(contact.uid);
        return InkWell(
          onTap: () => _toggleMember(contact, !selected),
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              children: [
                InitialsAvatar(name: contact.name, uid: contact.uid, size: 44),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact.name,
                        style: textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        contact.email,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Checkbox(
                  value: selected,
                  onChanged: (value) => _toggleMember(contact, value == true),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
