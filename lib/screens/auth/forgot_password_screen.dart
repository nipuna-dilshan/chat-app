import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../components/auth_submit_button.dart';
import '../../components/auth_text_field.dart';
import '../../controllers/auth_provider.dart';
import '../../theme/app_spacing.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final auth = context.read<AuthProvider>();
    final succeeded = await auth.sendPasswordResetEmail(_emailController.text);
    if (!mounted) {
      return;
    }

    _showMessage(
      succeeded
          ? 'If that email is registered, we will send a reset link.'
          : auth.errorMessage ?? 'We could not send a reset link. Try again.',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Enter your email.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Spacer(flex: 3),
                        Text('Reset password', style: textTheme.headlineLarge),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          "Enter your email and we'll send you a reset link.",
                          style: textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AuthTextField(
                          label: 'Email',
                          controller: _emailController,
                          hintText: 'kasun@uom.lk',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          validator: _validateEmail,
                          onFieldSubmitted: (_) => _sendResetLink(),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AuthSubmitButton(
                          label: 'Send reset link',
                          isLoading: auth.isLoading,
                          onPressed: _sendResetLink,
                        ),
                        const Spacer(flex: 3),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              foregroundColor: colorScheme.onSurface,
                              textStyle: textTheme.bodySmall,
                            ),
                            child: const Text('Back to sign in'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
