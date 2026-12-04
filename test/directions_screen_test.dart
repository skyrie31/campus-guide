import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dart:convert';
import 'dart:io';

import 'package:campus_guide/services/shared_campus_data.dart';
import 'package:campus_guide/services/sample_data_service.dart';
import 'package:campus_guide/services/campus_navigation.dart';
import 'package:campus_guide/screens/directions_screen.dart';
import 'package:campus_guide/theme/app_theme.dart';

import 'support/fake_backend.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeBackend backend;
  setUp(() {
    backend = FakeBackend();
  });
  tearDown(() => backend.dispose());
  setUpAll(() {
    SharedCampusData.knowledge = jsonDecode(
      File('shared/campus-knowledge.json').readAsStringSync(),
    );
    SampleDataService.replaceRemote(
      List<Map<String, dynamic>>.from(
        jsonDecode(File('next-app/src/data/catalog.json').readAsStringSync()),
      ),
    );
    CampusNavigation.current = CampusGraph(
      jsonDecode(File('shared/campus-navigation.json').readAsStringSync()),
    );
  });
  testWidgets(
    'directions layout remains usable across phones landscape tablets and large text',
    (tester) async {
      await backend.signIn();
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      for (final size in [
        const Size(320, 568),
        const Size(390, 844),
        const Size(844, 390),
        const Size(768, 1024),
        const Size(1024, 768),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: DirectionsScreen(key: ValueKey(size)),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Get Directions'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$size');
        await tester.ensureVisible(find.text('Clear Route'));
        await tester.tap(find.text('Clear Route'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    },
  );
}
