// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:livestream_app/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home screen shows streaming channels and navigation', (tester) async {
    await tester.pumpWidget(const LiveStreamApp());
    await tester.pumpAndSettle();

    expect(find.text('Connexion'), findsWidgets);
    expect(find.text('Se connecter'), findsOneWidget);

    await tester.ensureVisible(find.byType(FilledButton));
    await tester.enterText(find.byType(TextField).at(0), 'alice@streamhub.app');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('StreamHub'), findsOneWidget);
    expect(find.text('Chaînes'), findsOneWidget);
    expect(find.text('Sport Live'), findsOneWidget);
    expect(find.text('News 24'), findsOneWidget);

    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();

    expect(find.text('Guide des programmes'), findsOneWidget);
  });

  testWidgets('Open channel detail screen', (tester) async {
    await tester.pumpWidget(const LiveStreamApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'alice@streamhub.app');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sport Live'));
    await tester.pumpAndSettle();

    expect(find.text('Programme'), findsOneWidget);
    expect(find.text('Match du jour'), findsOneWidget);
  });

  testWidgets('login screen validates user input and authenticates', (tester) async {
    await tester.pumpWidget(const LiveStreamApp());
    await tester.pumpAndSettle();

    expect(find.text('Connexion'), findsWidgets);
    expect(find.text('Se connecter'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), '');
    await tester.enterText(find.byType(TextField).at(1), '');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Saisissez une adresse e-mail valide.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'alice@streamhub.app');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    expect(find.text('Chaînes'), findsOneWidget);
  });

  testWidgets('search filters channels and favorite persists', (tester) async {
    await tester.pumpWidget(const LiveStreamApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'alice@streamhub.app');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Sport');
    await tester.pumpAndSettle();

    expect(find.text('Sport Live'), findsOneWidget);
    expect(find.text('News 24'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ajouter aux favoris').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favoris'));
    await tester.pumpAndSettle();

    expect(find.text('Sport Live'), findsOneWidget);
  });

  testWidgets('guest can browse without account', (tester) async {
    await tester.pumpWidget(const LiveStreamApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continuer sans compte'));
    await tester.tap(find.text('Continuer sans compte'));
    await tester.pumpAndSettle();

    expect(find.text('Chaînes'), findsOneWidget);
    expect(find.text('Sport Live'), findsOneWidget);
  });

  testWidgets('channel detail opens player screen', (tester) async {
    await tester.pumpWidget(const LiveStreamApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'alice@streamhub.app');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sport Live'));
    await tester.pumpAndSettle();

    expect(find.text('Regarder le flux'), findsOneWidget);

    await tester.tap(find.text('Regarder le flux'));
    await tester.pumpAndSettle();

    expect(find.text('Sport Live live'), findsOneWidget);
  });
}
