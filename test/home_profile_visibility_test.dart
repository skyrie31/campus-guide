import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_guide/screens/home_screen.dart';
import 'package:campus_guide/screens/main_navigation_screen.dart';
import 'package:campus_guide/widgets/profile_identity.dart';
import 'package:campus_guide/theme/app_theme.dart';

import 'support/fake_backend.dart';

void main() {
  late FakeBackend backend;
  setUp(() => backend = FakeBackend());
  tearDown(() => backend.dispose());
  testWidgets(
    'Home starts with its heading and retains the compact header account avatar',
    (tester) async {
      await backend.signIn();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MainNavigationScreen(),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(HomeScreen),
          matching: find.byType(ProfileIdentity),
        ),
        findsNothing,
      );
      expect(find.text('YOUR STUDENT COMPANION'), findsOneWidget);
      final identities = tester.widgetList<ProfileIdentity>(
        find.byType(ProfileIdentity),
      );
      expect(identities, isNotEmpty);
      expect(identities.every((identity) => identity.compact), isTrue);
      expect(find.byType(AppBar), findsOneWidget);
    },
  );
}
