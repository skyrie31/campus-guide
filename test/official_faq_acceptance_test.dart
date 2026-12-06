import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_guide/screens/faq_screen.dart';
import 'package:campus_guide/services/sample_data_service.dart';
import 'package:campus_guide/theme/app_theme.dart';

import 'support/fake_backend.dart';

// Actual screen and matcher, isolated confirmed session. No hosted Auth claim.
void main() {
  late FakeBackend backend;
  setUp(() => backend = FakeBackend());
  tearDown(() => backend.dispose());

  testWidgets(
    'all five original common questions display their stored answers',
    (tester) async {
      await backend.signIn();
      for (final faq in SampleDataService.faqs) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: FaqScreen()),
          ),
        );
        await tester.pumpAndSettle();
        final question = find.text(faq.question);
        await tester.ensureVisible(question);
        await tester.tap(question);
        await tester.pumpAndSettle();
        expect(find.text(faq.answer), findsOneWidget, reason: faq.id);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets('empty and unrelated submissions give actionable feedback', (
    tester,
  ) async {
    await backend.signIn();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: FaqScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Find an answer'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a question first.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'grid');
    await tester.tap(find.text('Find an answer'));
    await tester.pumpAndSettle();
    expect(find.text('No matching information found.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
