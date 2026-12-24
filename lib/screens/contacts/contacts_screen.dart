import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../components/initials_avatar.dart';
import '../../controllers/auth_provider.dart';
import '../../controllers/contacts_provider.dart';
import '../../models/user_profile.dart';
import '../../theme/app_spacing.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({
    this.onContactSelected,
    this.onCreateGroup,
    this.selectionInProgress = false,
    super.key,
  });

  final ValueChanged<UserProfile>? onContactSelected;
  final VoidCallback? onCreateGroup;
  final bool selectionInProgress;

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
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
        context.read<ContactsProvider>().watchContacts(uid);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contactsProvider = context.watch<ContactsProvider>();
    final searchQuery = _searchController.text.trim().toLowerCase();
    final contacts = contactsProvider.contacts
        .where(
          (contact) =>
              contact.name.toLowerCase().contains(searchQuery) ||
              contact.email.toLowerCase().contains(searchQuery),
        )
        .toList(growable: false);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.onContactSelected == null)
              Text('Contacts', style: textTheme.headlineMedium)
            else
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Text('New chat', style: textTheme.headlineMedium),
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration:
                  const InputDecoration(
                    hintText: 'Search name or email',
                    prefixIcon: Icon(Icons.search),
                  ).copyWith(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.full),
                      borderSide: BorderSide.none,
                    ),
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (widget.onCreateGroup != null) ...[
              _NewGroupRow(
                onTap: widget.selectionInProgress ? null : widget.onCreateGroup,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            Text(
              'People',
              style: textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: _buildContacts(
                context,
                contactsProvider,
                contacts,
                searchQuery.isNotEmpty,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContacts(
    BuildContext context,
    ContactsProvider provider,
    List<UserProfile> contacts,
    bool isSearching,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    if (provider.isLoading && provider.contacts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.errorMessage != null && provider.contacts.isEmpty) {
      return _ContactsError(
        message: provider.errorMessage!,
        onRetry: provider.retry,
      );
    }
    if (contacts.isEmpty) {
      return Center(
        child: Text(
          isSearching
              ? 'No people match your search.'
              : 'No other people are available yet.',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: colorScheme.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      itemCount: contacts.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) => _ContactRow(
        contact: contacts[index],
        onTap: widget.onContactSelected == null || widget.selectionInProgress
            ? null
            : () => widget.onContactSelected!(contacts[index]),
      ),
    );
  }
}

class _NewGroupRow extends StatelessWidget {
  const _NewGroupRow({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: colorScheme.secondary,
              child: Icon(
                Icons.group_add_outlined,
                color: colorScheme.onSecondary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('New group', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Start a thread with your team or classmates',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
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

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.contact, this.onTap});

  final UserProfile contact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            InitialsAvatar(name: contact.name, uid: contact.uid, size: 48),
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
                  const SizedBox(height: AppSpacing.xs),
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
          ],
        ),
      ),
    );
  }
}

class _ContactsError extends StatelessWidget {
  const _ContactsError({required this.message, required this.onRetry});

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
