import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controllers/auth_provider.dart';
import '../../controllers/chat_provider.dart';
import '../../models/user_profile.dart';
import '../contacts/contacts_screen.dart';
import 'create_group_screen.dart';

class NewChatScreen extends StatefulWidget {
  const NewChatScreen({super.key});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  Future<void> _openChat(UserProfile contact) async {
    final currentUid = context.read<AuthProvider>().currentUser?.uid;
    if (currentUid == null) {
      return;
    }

    final chatProvider = context.read<ChatProvider>();
    final chatId = await chatProvider.createOrOpenDirectChat(
      currentUid: currentUid,
      otherUid: contact.uid,
    );
    if (!mounted) {
      return;
    }

    if (chatId != null) {
      Navigator.of(context).pop();
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            chatProvider.errorMessage ??
                'We could not start that chat. Please try again.',
          ),
        ),
      );
  }

  Future<void> _createGroup() async {
    final chatId = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const CreateGroupScreen()),
    );
    if (!mounted || chatId == null) {
      return;
    }
    Navigator.of(context).pop(chatId);
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    return Scaffold(
      body: ContactsScreen(
        onContactSelected: _openChat,
        onCreateGroup: _createGroup,
        selectionInProgress: chatProvider.isCreating,
      ),
    );
  }
}
