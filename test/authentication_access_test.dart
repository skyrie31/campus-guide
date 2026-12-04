import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_guide/main.dart';
import 'package:campus_guide/screens/account_screen.dart';
import 'package:campus_guide/screens/home_screen.dart';
import 'package:campus_guide/screens/campus_screen.dart';
import 'package:campus_guide/screens/faq_screen.dart';
import 'package:campus_guide/screens/school_info_screen.dart';
import 'package:campus_guide/screens/school_info_detail_screen.dart';
import 'package:campus_guide/screens/search_screen.dart';
import 'package:campus_guide/screens/favorites_screen.dart';
import 'package:campus_guide/screens/full_screen_map_screen.dart';
import 'package:campus_guide/screens/location_detail_screen.dart';
import 'package:campus_guide/screens/personal_notes_screen.dart';
import 'package:campus_guide/screens/procedures_screen.dart';
import 'package:campus_guide/screens/directions_screen.dart';
import 'package:campus_guide/services/sample_data_service.dart';

import 'support/fake_backend.dart';

void main() {
  late FakeBackend backend;
  setUp(() => backend = FakeBackend());
  tearDown(() => backend.dispose());
  testWidgets(
    'every campus screen rejects direct construction without a session',
    (tester) async {
      final screens = <Widget>[
        const MainNavigationScreen(),
        HomeScreen(onNavigate: (_) {}),
        const CampusScreen(),
        const DirectionsScreen(),
        const FaqScreen(),
        const SchoolInfoScreen(),
        SchoolInfoDetailScreen(
          information: SampleDataService.schoolInformation.first,
        ),
        const SearchScreen(),
        const FavoritesScreen(),
        const FullScreenMapScreen(),
        LocationDetailScreen(location: SampleDataService.locations.first),
        const PersonalNotesScreen(),
        const ProceduresScreen(),
        ProcedureDetailScreen(procedure: SampleDataService.procedures.first),
        const AccountScreen(),
      ];
      for (final screen in screens) {
        await tester.pumpWidget(MaterialApp(home: screen));
        await tester.pumpAndSettle();
        expect(
          find.byType(LoginScreen),
          findsOneWidget,
          reason: screen.runtimeType.toString(),
        );
        expect(find.text('Welcome Back'), findsOneWidget);
        expect(find.text('Continue as Guest'), findsNothing);
        expect(find.byTooltip('Add to favorites'), findsNothing);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
      expect(backend.reads, 0);
      expect(backend.writes, 0);
    },
  );
  testWidgets('a direct Home route loses its campus UI when the session ends', (
    tester,
  ) async {
    await backend.signIn();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HomeScreen(onNavigate: (_) {})),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('What can we help you find today?'), findsOneWidget);
    await backend.client.auth.signOut();
    await tester.pumpAndSettle();
    expect(find.text('What can we help you find today?'), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
  testWidgets(
    'a direct account screen clears profile details after session loss',
    (tester) async {
      await backend.signIn();
      await tester.pumpWidget(const MaterialApp(home: AccountScreen()));
      await tester.pumpAndSettle();
      expect(find.text('a@example.invalid'), findsOneWidget);
      await backend.client.auth.signOut();
      await tester.pumpAndSettle();
      expect(find.text('a@example.invalid'), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );
}
