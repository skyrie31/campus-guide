import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:campus_guide/main.dart';
import 'package:campus_guide/screens/campus_screen.dart';
import 'package:campus_guide/screens/full_screen_map_screen.dart';

import 'support/fake_backend.dart';

void main() {
  late FakeBackend backend;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    backend = FakeBackend();
  });
  tearDown(() => backend.dispose());
  for (final size in [
    const Size(360, 800),
    const Size(768, 1024),
    const Size(1366, 900),
  ]) {
    testWidgets('main navigation is usable at $size', (tester) async {
      await backend.signIn();
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: MainNavigationScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Campus').last);
      await tester.pumpAndSettle();
      expect(find.byType(CampusScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Ask').last);
      await tester.pumpAndSettle();
      expect(find.text('Ask Campus'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Info').last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('map zoom, pan and reset change its transform', (tester) async {
    await backend.signIn();
    await tester.pumpWidget(const MaterialApp(home: FullScreenMapScreen()));
    await tester.pumpAndSettle();
    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    final controller = viewer.transformationController!;
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pump();
    expect(controller.value.getMaxScaleOnAxis(), greaterThan(1));
    await tester.tap(find.byTooltip('Zoom out'));
    await tester.pump();
    expect(controller.value.getMaxScaleOnAxis(), closeTo(1, .001));
    controller.value = Matrix4.identity()..scaleByDouble(2, 2, 2, 1);
    await tester.pump();
    await tester.drag(find.byType(InteractiveViewer), const Offset(70, 20));
    await tester.pumpAndSettle();
    expect(controller.value.getMaxScaleOnAxis(), greaterThan(1));
    await tester.tap(find.byIcon(Icons.fit_screen_rounded));
    await tester.pumpAndSettle();
    expect(controller.value, Matrix4.identity());
  });
  testWidgets(
    'location filters keep favorite status attached to the correct record',
    (tester) async {
      await backend.signIn();
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: CampusScreen())),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove from favorites'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Academic'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove from favorites'), findsNothing);
      expect(find.byTooltip('Add to favorites'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove from favorites'), findsOneWidget);
    },
  );
  testWidgets('campus favorite status refreshes after changing it in details', (
    tester,
  ) async {
    await backend.signIn();
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CampusScreen())),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text("Registrar's Office"));
    await tester.tap(find.text("Registrar's Office"));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove from favorites'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove from favorites'), findsNothing);
  });
}
