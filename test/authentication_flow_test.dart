import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_guide/main.dart';
import 'package:campus_guide/screens/account_screen.dart';
import 'package:campus_guide/screens/splash_screen.dart';
import 'package:campus_guide/screens/personal_notes_screen.dart';
import 'package:campus_guide/services/backend_service.dart';
import 'package:campus_guide/services/backend_configuration.dart';

import 'support/fake_backend.dart';

void main() {
  late FakeBackend backend;
  setUp(() {
    backend = FakeBackend();
  });
  tearDown(() => backend.dispose());
  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(const CampusGuideApp());
    expect(find.byType(SplashScreen), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 3201));
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester) async {
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address'),
      'a@example.invalid',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'test-only-value',
    );
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'fresh launch shows Login with no unauthenticated campus navigation',
    (tester) async {
      await launch(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(MainNavigationScreen), findsNothing);
      expect(find.text('Continue as Guest'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      expect(find.byType(LoginScreen), findsOneWidget);
      // Named route attempts cannot bypass the gate either.
      for (final route in [
        '/home',
        '/campus',
        '/procedures',
        '/faq',
        '/information',
        '/favorites',
        '/notes',
      ]) {
        final context = tester.element(find.byType(LoginScreen).last);
        unawaited(Navigator.of(context).pushNamed<void>(route));
        await tester.pumpAndSettle();
        expect(find.byType(MainNavigationScreen), findsNothing);
        expect(find.text('Welcome Back'), findsOneWidget);
      }
      expect(backend.reads, 0);
      expect(backend.writes, 0);
    },
  );

  testWidgets(
    'invalid configuration logs a safe diagnostic and shows no technical form instructions',
    (tester) async {
      final messages = <String>[];
      final originalDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) messages.add(message);
      };
      BackendService.clientForTesting = null;
      try {
        await launch(tester);
      } finally {
        debugPrint = originalDebugPrint;
      }
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(find.text(BackendConfiguration.productionMessage), findsOneWidget);
      expect(find.text('Retry Connection'), findsNothing);
      expect(find.textContaining('SUPABASE'), findsNothing);
      expect(
        messages.any(
          (message) =>
              message.contains('Incomplete Flutter Supabase override.'),
        ),
        isTrue,
      );
      expect(find.text('Continue as Guest'), findsNothing);
      expect(find.byType(MainNavigationScreen), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(MainNavigationScreen), findsNothing);
      await tap(tester, "Don't have an account? Register");
      expect(find.text(BackendConfiguration.productionMessage), findsOneWidget);
      expect(find.textContaining('SUPABASE'), findsNothing);
    },
    skip: BackendService.configured,
  );

  testWidgets('a protected initial deep link cannot bypass Login', (
    tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/campus';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await launch(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(MainNavigationScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Login and separate Register routes return to Login with confirmation instructions',
    (tester) async {
      await launch(tester);
      await tap(tester, "Don't have an account? Register");
      expect(find.byType(RegisterScreen), findsOneWidget);
      await enter(tester);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'),
        'test-only-value',
      );
      await tap(tester, 'Create Account');
      expect(
        backend.signupRequests,
        1,
        reason: tester
            .widgetList<Text>(find.byType(Text))
            .map((x) => x.data)
            .join(' / '),
      );
      expect(
        find.text('Check your email to confirm your account, then sign in.'),
        findsOneWidget,
      );
      expect(find.byType(MainNavigationScreen), findsNothing);
      await tap(tester, 'Already have an account? Login');
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(BackendService.signedIn, isFalse);
    },
  );

  testWidgets('system back from Register returns to Login', (tester) async {
    await launch(tester);
    await tap(tester, "Don't have an account? Register");
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(RegisterScreen), findsNothing);
  });

  testWidgets(
    'signup never opens Home even if server unexpectedly returns a session',
    (tester) async {
      backend.signupReturnsSession = true;
      await launch(tester);
      await tap(tester, "Don't have an account? Register");
      await enter(tester);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'),
        'test-only-value',
      );
      await tap(tester, 'Create Account');
      expect(find.byType(MainNavigationScreen), findsNothing);
      expect(BackendService.client.auth.currentSession, isNull);
      expect(
        find.text('Check your email to confirm your account, then sign in.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'successful login replaces auth stack and logout discards all private routes',
    (tester) async {
      await launch(tester);
      await enter(tester);
      await tap(tester, 'Sign In');
      expect(find.byType(MainNavigationScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      await tester.tap(find.byTooltip('Personal notes'));
      await tester.pumpAndSettle();
      expect(find.byType(PersonalNotesScreen), findsOneWidget);
      // A session loss while a pushed private page is active clears that route too.
      await backend.client.auth.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(PersonalNotesScreen), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(MainNavigationScreen), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets(
    'account Logout returns to Login and system back cannot reopen Home',
    (tester) async {
      await backend.signIn();
      await launch(tester);
      await tester.tap(find.byTooltip('Student account'));
      await tester.pumpAndSettle();
      await tap(tester, 'Log out');
      await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(BackendService.client.auth.currentSession, isNull);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(MainNavigationScreen), findsNothing);
    },
  );

  testWidgets('restored session survives a rebuilt application gate', (
    tester,
  ) async {
    await backend.signIn();
    await launch(tester);
    expect(find.byType(MainNavigationScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const CampusGuideApp());
    await tester.pump(const Duration(milliseconds: 3201));
    await tester.pumpAndSettle();
    expect(find.byType(MainNavigationScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets(
    'invalid restored session is rejected and unconfirmed identity is not authorized',
    (tester) async {
      await backend.signIn();
      backend.rejectUser = true;
      await launch(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(MainNavigationScreen), findsNothing);
      expect(BackendService.signedIn, isFalse);
    },
  );

  testWidgets(
    'unconfirmed restored session never opens Home or private records',
    (tester) async {
      backend.sessionConfirmed = false;
      await backend.signIn();
      expect(BackendService.signedIn, isFalse);
      expect(() => BackendService.requireUser(), throwsStateError);
      await launch(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(MainNavigationScreen), findsNothing);
      expect(find.text('Confirm your email, then sign in.'), findsOneWidget);
    },
  );

  testWidgets('expired restored session refreshes before Home', (tester) async {
    backend.sessionExpired = true;
    await backend.signIn();
    expect(BackendService.signedIn, isFalse);
    await launch(tester);
    expect(backend.loginRequests, 1);
    expect(find.byType(MainNavigationScreen), findsOneWidget);
  });

  testWidgets('failed expired-session refresh returns to Login', (
    tester,
  ) async {
    backend.sessionExpired = true;
    backend.rejectLogin = true;
    await backend.signIn();
    await launch(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(MainNavigationScreen), findsNothing);
  });

  testWidgets(
    'login errors and loading prevent duplicate submissions then recover',
    (tester) async {
      backend.pauseLogin = Completer<void>();
      backend.rejectLogin = true;
      await launch(tester);
      await enter(tester);
      await tester.ensureVisible(find.text('Sign In').last);
      await tester.tap(find.text('Sign In').last);
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(backend.loginRequests, 1);
      backend.pauseLogin!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Invalid login credentials'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets(
    'Login and Register show the simple connection message and recover without guest entry',
    (tester) async {
      backend.connectionDown = true;
      await launch(tester);
      await enter(tester);
      await tap(tester, 'Sign In');
      expect(find.text('Unable to connect. Please try again.'), findsOneWidget);
      expect(find.text('Retry Connection'), findsOneWidget);
      expect(find.byType(MainNavigationScreen), findsNothing);
      await tap(tester, "Don't have an account? Register");
      await enter(tester);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'),
        'test-only-value',
      );
      await tap(tester, 'Create Account');
      expect(find.text('Unable to connect. Please try again.'), findsOneWidget);
      expect(find.textContaining('SUPABASE'), findsNothing);
      expect(find.text('Continue as Guest'), findsNothing);
      backend.connectionDown = false;
      await tap(tester, 'Retry Connection');
      expect(
        find.text('Check your email to confirm your account, then sign in.'),
        findsOneWidget,
      );
      expect(find.byType(MainNavigationScreen), findsNothing);
    },
  );

  testWidgets(
    'validation and visibility controls do not submit invalid credentials',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
      await tap(tester, 'Create Account');
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);
      await enter(tester);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm password'),
        'different',
      );
      await tap(tester, 'Create Account');
      expect(find.text('Passwords do not match.'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'short',
      );
      await tap(tester, 'Create Account');
      expect(find.text('Use at least 8 characters.'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Show Password'));
      await tester.tap(find.byTooltip('Show Password'));
      await tester.pump();
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: find.widgetWithText(TextFormField, 'Password'),
                matching: find.byType(EditableText),
              ),
            )
            .obscureText,
        isFalse,
      );
      await tester.ensureVisible(find.byTooltip('Show Confirm password'));
      await tester.tap(find.byTooltip('Show Confirm password'));
      await tester.pump();
      expect(find.byTooltip('Hide Confirm password'), findsOneWidget);
      expect(backend.signupRequests, 0);
    },
  );
}
