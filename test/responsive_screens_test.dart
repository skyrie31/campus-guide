import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_guide/main.dart';
import 'package:campus_guide/screens/account_screen.dart';
import 'package:campus_guide/screens/campus_screen.dart';
import 'package:campus_guide/screens/faq_screen.dart';
import 'package:campus_guide/screens/favorites_screen.dart';
import 'package:campus_guide/screens/full_screen_map_screen.dart';
import 'package:campus_guide/screens/location_detail_screen.dart';
import 'package:campus_guide/screens/personal_notes_screen.dart';
import 'package:campus_guide/screens/procedures_screen.dart';
import 'package:campus_guide/screens/school_info_detail_screen.dart';
import 'package:campus_guide/screens/search_screen.dart';
import 'package:campus_guide/screens/splash_screen.dart';
import 'package:campus_guide/services/sample_data_service.dart';
import 'package:campus_guide/theme/app_theme.dart';

import 'support/fake_backend.dart';

void main() {
  late FakeBackend backend;
  setUp(() {
    backend = FakeBackend();
  });
  tearDown(() => backend.dispose());
  const sizes = [
    Size(320, 568),
    Size(360, 640),
    Size(390, 844),
    Size(412, 915),
    Size(600, 960),
    Size(768, 1024),
    Size(844, 390),
    Size(568, 320),
    Size(1024, 768),
  ];
  void size(WidgetTester tester, Size value) {
    tester.view.physicalSize = value;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
  }

  Widget app(Widget screen, {double scale = 1}) => MaterialApp(
    theme: AppTheme.lightTheme,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: Scaffold(body: screen),
  );

  testWidgets('navigation changes to a rail without losing the campus filter', (
    tester,
  ) async {
    size(tester, const Size(390, 844));
    await backend.signIn();
    await tester.pumpWidget(app(const MainNavigationScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.tap(find.text('Campus').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Academic'));
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(
      tester.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex,
      1,
    );
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Academic'))
          .selected,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'reduced-motion splash completes once without an artificial wait',
    (tester) async {
      var completions = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: SplashScreen(onComplete: () => completions++),
          ),
        ),
      );
      await tester.pump();
      expect(completions, 1);
      await tester.pump(const Duration(seconds: 2));
      expect(completions, 1);
    },
  );

  testWidgets('selecting a FAQ reveals the answer heading below the app bar', (
    tester,
  ) async {
    size(tester, const Size(390, 844));
    await backend.signIn();
    await tester.pumpWidget(app(const MainNavigationScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ask').last);
    await tester.pumpAndSettle();
    final question = find.text(SampleDataService.faqs.first.question);
    await tester.ensureVisible(question);
    await tester.tap(question);
    await tester.pumpAndSettle();
    final heading = tester.getRect(find.text('Your answer'));
    expect(heading.top, greaterThanOrEqualTo(64));
    expect(heading.bottom, lessThan(844));
    expect(tester.takeException(), isNull);
  });

  for (final viewport in sizes) {
    testWidgets(
      'auth forms and splash fit $viewport with large text and keyboard',
      (tester) async {
        size(tester, viewport);
        for (final screen in [const LoginScreen(), const RegisterScreen()]) {
          tester.view.viewInsets = FakeViewPadding(
            bottom: viewport.height * .4,
          );
          await tester.pumpWidget(app(screen, scale: 1.6));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final submit = find.byType(FilledButton);
          await tester.ensureVisible(submit);
          await tester.tap(submit);
          await tester.pumpAndSettle();
          expect(find.text('Enter a valid email address.'), findsOneWidget);
          expect(tester.takeException(), isNull);
          final link = find.text(
            screen is LoginScreen
                ? "Don't have an account? Register"
                : 'Already have an account? Login',
          );
          await tester.ensureVisible(link);
          expect(
            tester.getRect(link).bottom,
            lessThanOrEqualTo(viewport.height - viewport.height * .4),
          );
          expect(find.text('Continue as Guest'), findsNothing);
          await tester.pumpWidget(const SizedBox());
        }
        tester.view.resetViewInsets();
        await tester.pumpWidget(app(const SplashScreen(), scale: 2));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'all authenticated modules and saved records fit $viewport at enlarged text',
      (tester) async {
        size(tester, viewport);
        await backend.signIn();
        // Main tabs exercise Home, Campus Map/Search, Ask Campus and School Info.
        await tester.pumpWidget(app(const MainNavigationScreen(), scale: 1.6));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (final tab in ['Campus', 'Ask', 'Info', 'Home']) {
          await tester.tap(find.text(tab).last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: tab);
        }
        final screens = <Widget>[
          const CampusScreen(),
          const FaqScreen(),
          const ProceduresScreen(),
          ProcedureDetailScreen(procedure: SampleDataService.procedures.first),
          LocationDetailScreen(location: SampleDataService.locations.first),
          SchoolInfoDetailScreen(
            information: SampleDataService.schoolInformation.first,
          ),
          const SearchScreen(),
          const FullScreenMapScreen(),
          const FavoritesScreen(),
          const PersonalNotesScreen(),
          const AccountScreen(),
        ];
        for (final screen in screens) {
          await tester.pumpWidget(app(screen, scale: 1.6));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: screen.runtimeType.toString(),
          );
          if (screen is PersonalNotesScreen) {
            tester.view.viewInsets = FakeViewPadding(
              bottom: viewport.height * .4,
            );
            await tester.ensureVisible(find.text('Edit').first);
            await tester.tap(find.text('Edit').first);
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: 'notes editor with keyboard',
            );
            await tester.ensureVisible(find.text('Save').last);
            await tester.ensureVisible(find.text('Cancel').last);
            await tester.tap(find.text('Cancel').last);
            await tester.pumpAndSettle();
            tester.view.resetViewInsets();
            await tester.pump(const Duration(seconds: 1));
          }
          final scrolls = find.byType(Scrollable);
          if (scrolls.evaluate().isNotEmpty) {
            for (var i = 0; i < 3; i++) {
              await tester.drag(scrolls.first, const Offset(0, -500));
              await tester.pumpAndSettle();
              expect(
                tester.takeException(),
                isNull,
                reason: screen.runtimeType.toString(),
              );
            }
          }
          await tester.pumpWidget(const SizedBox());
        }
      },
    );
  }
}
