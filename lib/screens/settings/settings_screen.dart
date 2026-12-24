import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../components/initials_avatar.dart';
import '../../controllers/auth_provider.dart';
import '../../controllers/chat_provider.dart';
import '../../controllers/contacts_provider.dart';
import '../../controllers/profile_provider.dart';
import '../../models/user_profile.dart';
import '../../theme/app_spacing.dart';
import '../auth/login_screen.dart';
import '../profile/edit_profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadProfile();
      }
    });
  }

  void _loadProfile() {
    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid != null) {
      unawaited(context.read<ProfileProvider>().loadProfile(uid));
    }
  }

  Future<void> _updatePreference(UserPreference preference, bool value) async {
    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid == null) {
      return;
    }
    final profileProvider = context.read<ProfileProvider>();
    final succeeded = await profileProvider.updatePreference(
      uid: uid,
      preference: preference,
      value: value,
    );
    if (!mounted || succeeded) {
      return;
    }
    _showMessage(
      profileProvider.errorMessage ??
          'We could not update that setting. Please try again.',
    );
  }

  Future<void> _signOut() async {
    final auth = context.read<AuthProvider>();
    final succeeded = await auth.signOut();
    if (!mounted) {
      return;
    }
    if (succeeded) {
      context.read<ChatProvider>().stopWatching();
      context.read<ContactsProvider>().stopWatching();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    } else {
      _showMessage(
        auth.errorMessage ?? 'We could not sign you out. Please try again.',
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final profileProvider = context.watch<ProfileProvider>();
    final profile = profileProvider.profile;

    if (profileProvider.isLoading && profile == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (profile == null) {
      return _LoadError(
        message:
            profileProvider.errorMessage ?? 'Your profile could not be loaded.',
        onRetry: _loadProfile,
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final status = profile.statusNote?.trim();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Settings', style: textTheme.headlineMedium),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const EditProfileScreen(),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        InitialsAvatar(
                          name: profile.name,
                          uid: profile.uid,
                          size: 56,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.name,
                                style: textTheme.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                status == null || status.isEmpty
                                    ? profile.email
                                    : status,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _SectionLabel(label: 'Preferences'),
                _PreferenceRow(
                  label: 'Notifications',
                  value: profile.notificationsEnabled,
                  isEnabled: !profileProvider.isSaving,
                  onChanged: (value) => _updatePreference(
                    UserPreference.notificationsEnabled,
                    value,
                  ),
                ),
                _PreferenceRow(
                  label: 'Read receipts',
                  value: profile.readReceiptsEnabled,
                  isEnabled: !profileProvider.isSaving,
                  onChanged: (value) => _updatePreference(
                    UserPreference.readReceiptsEnabled,
                    value,
                  ),
                ),
                _PreferenceRow(
                  label: 'Enter key sends',
                  value: profile.enterKeySends,
                  isEnabled: !profileProvider.isSaving,
                  onChanged: (value) =>
                      _updatePreference(UserPreference.enterKeySends, value),
                ),
                const SizedBox(height: AppSpacing.lg),
                const _SectionLabel(label: 'Account'),
                const _AccountRow(label: 'Privacy & blocked'),
                const _AccountRow(label: 'Storage & media'),
                const _AccountRow(label: 'Help'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: TextButton(
              onPressed: authProvider.isLoading ? null : _signOut,
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.onSurfaceVariant,
                textStyle: textTheme.titleMedium,
              ),
              child: const Text('Sign out'),
            ),
          ),
        ],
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
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.label,
    required this.value,
    required this.isEnabled,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final bool isEnabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 48,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Switch(
            value: value,
            onChanged: isEnabled ? onChanged : null,
            activeThumbColor: colorScheme.surface,
            activeTrackColor: colorScheme.onSurface,
            inactiveThumbColor: colorScheme.surface,
            inactiveTrackColor: colorScheme.outline,
          ),
        ],
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 48,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
