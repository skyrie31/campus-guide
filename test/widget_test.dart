import 'package:flutter_test/flutter_test.dart';

import 'package:campus_guide/main.dart';
import 'package:campus_guide/services/sample_data_service.dart';
import 'package:campus_guide/services/search_service.dart';

import 'support/fake_backend.dart';

void main() {
  late FakeBackend backend;
  setUp(() => backend = FakeBackend());
  tearDown(() => backend.dispose());
  // ============================================================
  // TEST 1 — APPLICATION STARTUP
  // ============================================================

  testWidgets('CampusGuide application starts successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CampusGuideApp());
    await tester.pump(const Duration(milliseconds: 3201));
    await tester.pumpAndSettle();

    expect(find.byType(CampusGuideApp), findsOneWidget);
  });

  // ============================================================
  // TEST 2 — LOCATION DATA
  // ============================================================

  test('Campus locations are available', () {
    expect(SampleDataService.locations.isNotEmpty, true);

    expect(SampleDataService.locations.length, greaterThanOrEqualTo(3));
  });

  // ============================================================
  // TEST 3 — PROCEDURE DATA
  // ============================================================

  test('Campus procedures are available', () {
    expect(SampleDataService.procedures.isNotEmpty, true);

    expect(SampleDataService.procedures.length, greaterThanOrEqualTo(3));
  });

  // ============================================================
  // TEST 4 — SEARCH PROCESSING
  // ============================================================

  test('Search returns results for a valid keyword', () {
    final results = SearchService.search('Registrar');

    expect(results.isNotEmpty, true);
  });
}
