import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:campus_guide/services/shared_campus_data.dart';
import 'package:campus_guide/services/sample_data_service.dart';
import 'package:campus_guide/services/campus_navigation.dart';
import 'package:campus_guide/screens/directions_screen.dart';
import 'package:campus_guide/theme/app_theme.dart';
import 'package:campus_guide/widgets/navigation_map.dart';

import 'support/fake_backend.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeBackend backend;
  setUp(() {
    backend = FakeBackend();
    CampusNavigation.bundled = CampusNavigation.current;
  });
  testWidgets(
    'empty choices, explicit routes, swapping and Clear Route reset the map',
    (tester) async {
      await backend.signIn();
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const DirectionsScreen()),
      );
      await tester.pumpAndSettle();
      FilledButton generate() =>
          tester.widget(find.widgetWithText(FilledButton, 'Get Directions'));
      NavigationMap map() => tester.widget(find.byType(NavigationMap));
      void expectEmpty() {
        expect(find.text('Select starting location'), findsOneWidget);
        expect(find.text('Select destination'), findsOneWidget);
        expect(generate().onPressed, isNull);
        expect(map().route, isNull);
        expect(map().selectedId, isNull);
        final viewer = tester.widget<InteractiveViewer>(
          find.descendant(
            of: find.byType(NavigationMap),
            matching: find.byType(InteractiveViewer),
          ),
        );
        expect(viewer.transformationController!.value, Matrix4.identity());
      }

      Future<void> clear() async {
        await tester.ensureVisible(find.text('Clear Route'));
        await tester.tap(find.text('Clear Route'));
        await tester.pumpAndSettle();
        expectEmpty();
      }

      Future<void> select(int index, String label) async {
        final field = find.byType(DropdownButtonFormField<String>).at(index);
        await tester.ensureVisible(field);
        await tester.tap(field);
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }

      expectEmpty();
      await tester.ensureVisible(find.byTooltip('Zoom in'));
      await tester.tap(find.byTooltip('Zoom in'));
      await clear();
      await select(0, 'Printed YOU ARE HERE reference');
      expect(generate().onPressed, isNull);
      final destination = tester.widget<DropdownButton<String>>(
        find.descendant(
          of: find.byType(DropdownButtonFormField<String>).at(1),
          matching: find.byType(DropdownButton<String>),
        ),
      );
      expect(
        destination.items!.singleWhere((x) => x.value == 'REF').enabled,
        isFalse,
      );
      await select(1, 'Library / LIRC');
      expect(generate().onPressed, isNotNull);
      expect(map().route, isNull);
      await tester.ensureVisible(find.text('Get Directions'));
      await tester.tap(find.text('Get Directions'));
      await tester.pumpAndSettle();
      expect(map().route?.status, 'available');
      expect(find.text('Step-by-step walking guide'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Swap start and destination'));
      await tester.tap(find.byTooltip('Swap start and destination'));
      await tester.pumpAndSettle();
      expect(map().route, isNull);
      expect(find.text('Step-by-step walking guide'), findsNothing);
      await tester.ensureVisible(find.text('Get Directions'));
      await tester.tap(find.text('Get Directions'));
      await tester.pumpAndSettle();
      expect(map().route?.to, 'REF');
      expect(map().route?.status, 'available');
      await clear();
      // An unsupported route message is also removed by Clear Route.
      final fields = find.byType(DropdownButtonFormField<String>);
      tester.widget<DropdownButtonFormField<String>>(fields.at(0)).onChanged!(
        'REF',
      );
      await tester.pumpAndSettle();
      tester.widget<DropdownButtonFormField<String>>(fields.at(1)).onChanged!(
        'LOC049',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Get Directions'));
      await tester.tap(find.text('Get Directions'));
      await tester.pumpAndSettle();
      expect(map().route?.status, 'unavailable');
      await clear();
      expect(find.text(unavailableDirections), findsNothing);
    },
  );

  testWidgets('Clear Route cancels an in-flight path refresh', (tester) async {
    await backend.signIn();
    backend.pauseNavigation = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const DirectionsScreen(startId: 'REF', destinationId: 'LOC002'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Get Directions'));
    await tester.tap(find.text('Get Directions'));
    await tester.pump();
    await tester.tap(find.text('Clear Route'));
    await tester.pump();
    backend.pauseNavigation!.complete();
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationMap>(find.byType(NavigationMap)).route,
      isNull,
    );
    expect(find.text('Select starting location'), findsOneWidget);
    expect(find.text('Select destination'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Get Directions'),
          )
          .onPressed,
      isNull,
    );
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
