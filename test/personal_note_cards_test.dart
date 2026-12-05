import 'package:campus_guide/screens/personal_notes_screen.dart';
import 'package:campus_guide/theme/app_theme.dart';
import 'package:campus_guide/widgets/campus_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_backend.dart';

void main() {
  late FakeBackend backend;
  setUp(() {
    backend = FakeBackend();
  });
  tearDown(() => backend.dispose());
  Future<void> open(WidgetTester tester) async {
    await backend.signIn();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const PersonalNotesScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'note cards add multiline text, edit, confirm deletion and show feedback/empty state',
    (tester) async {
      backend.notes[FakeBackend.a]!.clear();
      await open(tester);
      expect(find.text('Room for a reminder'), findsOneWidget);
      await tap(tester, find.widgetWithText(FilledButton, 'Add note'));
      const original = 'Bring my student ID.\nAsk about office hours.';
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Personal note'),
        original,
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text('Note added.'), findsOneWidget);
      expect(find.text(original), findsOneWidget);
      expect(find.text('Personal Note'), findsOneWidget);
      expect(find.text("Registrar's Office"), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'^Updated .*2026.*UTC$')),
        findsOneWidget,
      );
      await tap(tester, find.widgetWithText(TextButton, 'Edit'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Personal note'),
        'Revised reminder\nSecond line',
      );
      await tap(tester, find.widgetWithText(FilledButton, 'Save'));
      expect(find.text('Note updated.'), findsOneWidget);
      expect(find.text('Revised reminder\nSecond line'), findsOneWidget);
      await tap(tester, find.widgetWithText(TextButton, 'Delete'));
      await tap(tester, find.widgetWithText(TextButton, 'Cancel'));
      expect(backend.notes[FakeBackend.a], hasLength(1));
      await tap(tester, find.widgetWithText(TextButton, 'Delete'));
      await tap(tester, find.widgetWithText(FilledButton, 'Delete'));
      expect(find.text('Note deleted.'), findsOneWidget);
      expect(find.text('Room for a reminder'), findsOneWidget);
      expect(backend.favorites[FakeBackend.a], contains('LOC001'));
      await tester.pump(const Duration(seconds: 1));
    },
  );
  testWidgets(
    'short, long and multiple cards preserve lines, timestamps and 48px actions without overflow',
    (tester) async {
      final long = 'First line\n${'x' * 1900}\nLast line';
      backend.favorites[FakeBackend.a]!.add('PROC001');
      backend.notes[FakeBackend.a]!.addAll([
        {
          'id': 'long',
          'content_id': 'PROC001',
          'body': long,
          'updated_at': '2026-12-05T00:30:00Z',
        },
        {
          'id': 'short',
          'content_id': 'LOC001',
          'body': 'Short reminder',
          'updated_at': '2026-12-05T00:45:00Z',
        },
      ]);
      for (final size in [
        const Size(320, 568),
        const Size(390, 844),
        const Size(844, 390),
        const Size(768, 1024),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        await open(tester);
        expect(find.text('Personal Note'), findsNWidgets(3));
        expect(find.text(long), findsOneWidget);
        expect(find.text('Enrollment'), findsOneWidget);
        expect(tester.widget<Text>(find.text(long)).maxLines, isNull);
        final card = find
            .ancestor(of: find.text(long), matching: find.byType(CampusSurface))
            .first;
        expect(
          tester.widget<CampusSurface>(card).color,
          const Color(0xFFFAF7EB),
        );
        final edit = find.widgetWithText(TextButton, 'Edit').last;
        await tester.ensureVisible(edit);
        await tester.pumpAndSettle();
        expect(tester.getSize(edit).height, greaterThanOrEqualTo(48));
        expect(tester.takeException(), isNull, reason: '$size');
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      }
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );
}
