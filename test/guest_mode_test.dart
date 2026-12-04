import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_guide/screens/account_screen.dart';
import 'package:campus_guide/screens/campus_screen.dart';
import 'package:campus_guide/screens/favorites_screen.dart';
import 'package:campus_guide/screens/location_detail_screen.dart';
import 'package:campus_guide/screens/personal_notes_screen.dart';
import 'package:campus_guide/screens/procedures_screen.dart';
import 'package:campus_guide/services/sample_data_service.dart';

import 'support/fake_backend.dart';

void main() {
  late FakeBackend backend;
  setUp(() {
    backend = FakeBackend();
  });
  tearDown(() => backend.dispose());

  void expectGuestChoices() {
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Create an Account'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
  }

  testWidgets(
    'guest favorite prompts without saving and Continue keeps public detail',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: LocationDetailScreen(
            location: SampleDataService.locations.first,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add to favorites'));
      await tester.pumpAndSettle();
      expectGuestChoices();
      await tester.tap(find.text('Continue as Guest'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(LocationDetailScreen), findsOneWidget);
      expect(backend.reads, 0);
      expect(backend.writes, 0);
    },
  );

  testWidgets('guest procedure and campus stars use the same prompt', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProcedureDetailScreen(
          procedure: SampleDataService.procedures.first,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add to favorites'));
    await tester.pumpAndSettle();
    expectGuestChoices();
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CampusScreen())),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Add to favorites').first);
    await tester.tap(find.byTooltip('Add to favorites').first);
    await tester.pumpAndSettle();
    expectGuestChoices();
    expect(backend.writes, 0);
  });

  testWidgets(
    'guest personal pages offer sign in, signup and return to public home',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const FavoritesScreen(),
                  ),
                ),
                child: const Text('Open favorites'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open favorites'));
      await tester.pumpAndSettle();
      expectGuestChoices();
      await tester.tap(find.text('Create an Account'));
      await tester.pumpAndSettle();
      expect(find.byType(AccountScreen), findsOneWidget);
      expect(find.text('Confirm password'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue as Guest'));
      await tester.pumpAndSettle();
      expect(find.text('Open favorites'), findsOneWidget);
      await tester.pumpWidget(const MaterialApp(home: PersonalNotesScreen()));
      await tester.pumpAndSettle();
      expectGuestChoices();
      expect(backend.reads, 0);
      expect(backend.writes, 0);
    },
  );

  testWidgets('saved favorites clear on account switch and logout', (
    tester,
  ) async {
    await backend.signIn();
    await tester.pumpWidget(const MaterialApp(home: FavoritesScreen()));
    await tester.pumpAndSettle();
    expect(
      find.text("Registrar's Office"),
      findsOneWidget,
      reason:
          '${backend.trace} ${tester.widgetList<Text>(find.byType(Text)).map((text) => text.data).toList()}',
    );
    await backend.signIn(FakeBackend.b);
    await tester.pumpAndSettle();
    expect(find.text("Registrar's Office"), findsNothing);
    expect(find.text('Library / LIRC'), findsOneWidget);
    await backend.client.auth.signOut();
    await tester.pumpAndSettle();
    expectGuestChoices();
    expect(find.text('Library / LIRC'), findsNothing);
  });

  testWidgets(
    'notes refresh other-device changes and clear on account switch',
    (tester) async {
      await backend.signIn();
      await tester.pumpWidget(const MaterialApp(home: PersonalNotesScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Test reminder A'), findsOneWidget);
      backend.notes[FakeBackend.a]!.first['body'] = 'Changed on another device';
      await tester.tap(find.byTooltip('Refresh saved records'));
      await tester.pumpAndSettle();
      expect(find.text('Changed on another device'), findsOneWidget);
      await backend.signIn(FakeBackend.b);
      await tester.pumpAndSettle();
      expect(find.text('Changed on another device'), findsNothing);
      expect(find.text('Test reminder B'), findsOneWidget);
      await backend.client.auth.signOut();
      await tester.pumpAndSettle();
      expectGuestChoices();
      expect(find.text('Test reminder B'), findsNothing);
    },
  );

  testWidgets(
    'in-flight notes from the previous account cannot replace current records',
    (tester) async {
      await backend.signIn();
      backend.pauseNotesForA = Completer<void>();
      await tester.pumpWidget(const MaterialApp(home: PersonalNotesScreen()));
      await tester.pump(const Duration(milliseconds: 100));
      await backend.signIn(FakeBackend.b);
      await tester.pumpAndSettle();
      expect(find.text('Test reminder B'), findsOneWidget);
      backend.pauseNotesForA!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Test reminder B'), findsOneWidget);
      expect(find.text('Test reminder A'), findsNothing);
    },
  );

  testWidgets('an open private-note editor closes when the account changes', (
    tester,
  ) async {
    await backend.signIn();
    await tester.pumpWidget(const MaterialApp(home: PersonalNotesScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await backend.signIn(FakeBackend.b);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Test reminder B'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a pending favorite removal cannot act on a different account', (
    tester,
  ) async {
    backend.favorites[FakeBackend.b]!.add('LOC001');
    await backend.signIn();
    await tester.pumpWidget(
      MaterialApp(
        home: LocationDetailScreen(location: SampleDataService.locations.first),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove from favorites'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await backend.signIn(FakeBackend.b);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(backend.favorites[FakeBackend.b], contains('LOC001'));
    expect(backend.writes, 0);
  });
}
