import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../components/auth_submit_button.dart';
import '../../components/auth_text_field.dart';
import '../../components/initials_avatar.dart';
import '../../controllers/auth_provider.dart';
import '../../controllers/profile_provider.dart';
import '../../theme/app_spacing.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _statusNoteController = TextEditingController();
  final _emailController = TextEditingController();
  bool _fieldsReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_loadProfile());
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _statusNoteController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid == null) {
      return;
    }

    final profileProvider = context.read<ProfileProvider>();
    await profileProvider.loadProfile(uid);
    if (!mounted) {
      return;
    }

    final profile = profileProvider.profile;
    if (profile != null) {
      _nameController.text = profile.name;
      _statusNoteController.text = profile.statusNote ?? '';
      _emailController.text = profile.email;
      setState(() => _fieldsReady = true);
    }
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid == null) {
      return;
    }

    final profileProvider = context.read<ProfileProvider>();
    final succeeded = await profileProvider.updateProfile(
      uid: uid,
      name: _nameController.text,
      statusNote: _statusNoteController.text,
    );
    if (!mounted) {
      return;
    }

    if (succeeded) {
      Navigator.of(context).pop();
    } else {
      _showMessage(
        profileProvider.errorMessage ??
            'We could not save your profile. Please try again.',
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter your full name.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileProvider>();
    final profile = profileProvider.profile;
    final textTheme = Theme.of(context).textTheme;

    if (!_fieldsReady && profileProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_fieldsReady || profile == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    profileProvider.errorMessage ??
                        'Your profile could not be loaded.',
                    style: textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextButton(
                    onPressed: () => unawaited(_loadProfile()),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Edit profile', style: textTheme.headlineMedium),
                      const SizedBox(height: AppSpacing.xl),
                      Center(
                        child: InitialsAvatar(
                          name: profile.name,
                          uid: profile.uid,
                          size: 96,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AuthTextField(
                        label: 'Full name',
                        controller: _nameController,
                        hintText: 'Full name',
                        textInputAction: TextInputAction.next,
                        validator: _validateName,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AuthTextField(
                        label: 'Status note',
                        controller: _statusNoteController,
                        hintText: 'Add a status note',
                        textInputAction: TextInputAction.next,
                        validator: (_) => null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AuthTextField(
                        label: 'Email',
                        controller: _emailController,
                        hintText: '',
                        readOnly: true,
                        validator: (_) => null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: AuthSubmitButton(
                label: 'Save changes',
                isLoading: profileProvider.isSaving,
                onPressed: _saveProfile,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
