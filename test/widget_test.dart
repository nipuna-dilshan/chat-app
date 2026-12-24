// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:chat_app/main.dart';
import 'package:chat_app/components/initials_avatar.dart';
import 'package:chat_app/theme/app_theme.dart';

void main() {
  testWidgets('shows the designed splash with the configured themes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'Chatter');
    expect(app.theme, same(AppTheme.light));
    expect(app.darkTheme, same(AppTheme.dark));
    expect(find.text('Chatter'), findsOneWidget);
  });

  testWidgets('renders initials instead of a profile photo', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const InitialsAvatar(
          name: 'Nethmi Perera',
          uid: 'user-1',
          size: 48,
        ),
      ),
    );

    expect(find.text('NP'), findsOneWidget);
  });
}
