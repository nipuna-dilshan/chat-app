import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_provider.dart';
import '../../screens/home/home_screen.dart';
import '../../theme/app_spacing.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 900), _openNextScreen);
  }

  void _openNextScreen() {
    if (!mounted) {
      return;
    }

    final user = context.read<AuthProvider>().currentUser;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => user == null ? const LoginScreen() : const HomeScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
            const SizedBox(height: AppSpacing.md),
            Text('Chatter', style: textTheme.headlineLarge),
          ],
        ),
      ),
    );
  }
}
