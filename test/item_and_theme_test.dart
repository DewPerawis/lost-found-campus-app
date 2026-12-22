import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_found_campus/firebase_options.dart';
import 'package:lost_found_campus/models/item.dart';
import 'package:lost_found_campus/models/mock_data.dart';
import 'package:lost_found_campus/theme.dart';
import 'package:lost_found_campus/widgets/app_button.dart';
import 'package:lost_found_campus/widgets/app_input.dart';
import 'package:lost_found_campus/widgets/item_tile.dart';

// None of these tests initialize Firebase or use the network.

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('Item', () {
    test('keeps every field', () {
      final date = DateTime(2025, 11, 1);
      final item = Item(
        id: 'a1',
        title: 'Blue umbrella',
        status: 'found',
        imageUrl: 'https://example.com/a.jpg',
        place: 'Library',
        date: date,
        desc: 'Left on the second floor',
      );
      expect(item.id, 'a1');
      expect(item.title, 'Blue umbrella');
      expect(item.status, 'found');
      expect(item.imageUrl, 'https://example.com/a.jpg');
      expect(item.place, 'Library');
      expect(item.date, date);
      expect(item.desc, 'Left on the second floor');
    });

    test('optional fields default to null', () {
      final item = Item(id: 'a2', title: 'Keys', status: 'lost');
      expect(item.imageUrl, isNull);
      expect(item.place, isNull);
      expect(item.date, isNull);
      expect(item.desc, isNull);
    });
  });

  test('mock items have unique ids and valid statuses', () {
    expect(mockItems, hasLength(6));
    expect(mockItems.map((i) => i.id).toSet(), hasLength(6));
    expect(mockItems.map((i) => i.status).toSet(), {'lost', 'found'});
    expect(mockItems.every((i) => i.title.isNotEmpty), isTrue);
  });

  testWidgets('AppTheme uses the app colors', (tester) async {
    // google_fonts tries to download Poppins, which tests do not allow. Only
    // that asynchronous failure is ignored; building the theme must succeed.
    late ThemeData theme;
    runZonedGuarded(() => theme = AppTheme.theme, (error, stack) {});

    expect(theme.useMaterial3, isTrue);
    expect(theme.scaffoldBackgroundColor, AppTheme.cream);
    expect(theme.colorScheme.primary, AppTheme.peach);
    expect(theme.colorScheme.secondary, AppTheme.softYellow);
    expect(theme.textTheme.bodyMedium?.color, AppTheme.brownText);
    expect(theme.appBarTheme.centerTitle, isTrue);
  });

  group('AppButton', () {
    testWidgets('shows its label and icon and reports taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(wrap(
        AppButton(text: 'Sign in', icon: Icons.login, onPressed: () => taps++),
      ));
      expect(find.byIcon(Icons.login), findsOneWidget);
      await tester.tap(find.text('Sign in'));
      expect(taps, 1);
    });

    testWidgets('is disabled without a callback', (tester) async {
      await tester.pumpWidget(wrap(const AppButton(text: 'Sign in')));
      final button = tester.widget<ButtonStyleButton>(
        find.byWidgetPredicate((w) => w is ButtonStyleButton),
      );
      expect(button.enabled, isFalse);
    });
  });

  group('AppInput', () {
    testWidgets('shows the hint and updates its controller', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        wrap(AppInput(controller: controller, hint: 'Email')),
      );
      expect(find.text('Email'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'someone@example.com');
      expect(controller.text, 'someone@example.com');
    });

    testWidgets('password fields are hidden and single-line', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(wrap(AppInput(
        controller: controller,
        hint: 'Password',
        obscure: true,
        maxLines: 3,
      )));
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.obscureText, isTrue);
      expect(field.maxLines, 1);
    });
  });

  group('ItemTile', () {
    testWidgets('shows the item and reports taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(wrap(
        ItemTile(title: 'Blue umbrella', place: 'Library', onTap: () => taps++),
      ));
      expect(find.text('PLACE: Library'), findsOneWidget);
      expect(find.byIcon(Icons.image), findsOneWidget);
      await tester.tap(find.text('Blue umbrella'));
      expect(taps, 1);
    });

    testWidgets('shows a dash when the place is unknown', (tester) async {
      await tester.pumpWidget(wrap(ItemTile(title: 'Keys', onTap: () {})));
      expect(find.text('PLACE: -'), findsOneWidget);
    });
  });

  test('Firebase options are placeholders', () {
    const options = [
      DefaultFirebaseOptions.web,
      DefaultFirebaseOptions.android,
      DefaultFirebaseOptions.ios,
      DefaultFirebaseOptions.macos,
      DefaultFirebaseOptions.windows,
    ];
    for (final option in options) {
      expect(option.apiKey, startsWith('YOUR_'));
      expect(option.projectId, 'your-firebase-project-id');
    }
    // Split so that this file does not contain the key prefix itself.
    final source = File('lib/firebase_options.dart').readAsStringSync();
    expect(source, isNot(contains('AI' 'za')));
  });
}
