import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../components/initials_avatar.dart';
import '../../controllers/auth_provider.dart';
import '../../controllers/profile_provider.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../theme/app_spacing.dart';

class ChatHomeTab extends StatelessWidget {
  const ChatHomeTab({required this.onOpenContacts, super.key});

  final VoidCallback onOpenContacts;

  @override
  Widget build(BuildContext context) {
    final authUser = context.watch<AuthProvider>().currentUser;
    final profile = context.watch<ProfileProvider>().profile;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final name = profile?.name ?? authUser?.displayName ?? '';
    final uid = authUser?.uid ?? '';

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
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const EditProfileScreen(),
                      ),
                    );
                  },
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
              readOnly: true,
              onTap: onOpenContacts,
              decoration: const InputDecoration(
                hintText: 'Search people or messages',
                prefixIcon: Icon(Icons.search),
              ),
            ),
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
                color: colorScheme.onSurface,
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
            FilledButton(
              onPressed: onOpenContacts,
              child: const Text('Start a chat'),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
