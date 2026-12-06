import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:campus_guide/main.dart';
import 'package:campus_guide/screens/account_screen.dart';
import 'package:campus_guide/services/auth_callback_service.dart';
import 'package:campus_guide/services/auth_redirect_configuration.dart';
import 'package:campus_guide/services/backend_service.dart';
import 'package:campus_guide/widgets/campus_ui.dart';

import 'support/fake_backend.dart';

class MemoryPkceStorage extends GotrueAsyncStorage {
  final values = <String, String>{};
  @override
  Future<String?> getItem({required String key}) async => values[key];
  @override
  Future<void> removeItem({required String key}) async {
    values.remove(key);
  }

  @override
  Future<void> setItem({required String key, required String value}) async {
    values[key] = value;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeBackend backend;
  final uri = Uri.parse(
    '${AuthRedirectConfiguration.androidCallback}?code=synthetic-confirmation',
  );
  AuthCallbackService getService() => BackendService.authCallbacks;
  setUp(() => backend = FakeBackend(pkceStorage: MemoryPkceStorage()));
  tearDown(() => backend.dispose());
  Future<void> register() =>
      BackendService.register('a@example.invalid', 'test-only-value');

  test('initial browser snapshot preserves expired fragments before route normalization', () async {
    final original = Uri.parse(
      'http://127.0.0.1:4300/?campusguide_auth=callback#error=access_denied&error_code=otp_expired',
    );
    AuthRedirectConfiguration.captureInitialUri(uri: original);
    await getService().start(
      webUri: AuthRedirectConfiguration.initialBrowserUri,
    );
    expect(getService().state.value.phase, ConfirmationPhase.failed);
    expect(
      getService().state.value.message,
      AuthCallbackService.invalidMessage,
    );
    expect(BackendService.signedIn, isFalse);
    AuthRedirectConfiguration.initialBrowserUri = null;
  });

  test(
    'signup supplies the native redirect and a persisted PKCE challenge',
    () async {
      await register();
      expect(
        backend.lastSignupRedirect,
        AuthRedirectConfiguration.androidCallback,
      );
      expect(backend.signupUsedPkce, isTrue);
      expect(BackendService.signedIn, isFalse);
    },
  );

  test(
    'browser callbacks stay on the Flutter origin and reject foreign routes',
    () {
      final origin = Uri.parse('http://127.0.0.1:4300/preview/?old=value#old');
      final redirect = AuthRedirectConfiguration.webCallback(origin);
      expect(
        redirect.toString(),
        'http://127.0.0.1:4300/preview/?campusguide_auth=callback',
      );
      expect(
        AuthRedirectConfiguration.accepts(redirect, browserOrigin: origin),
        isTrue,
      );
      for (final invalid in [
        'https://elsewhere.invalid/preview/?campusguide_auth=callback',
        'http://127.0.0.1:4300/auth/callback?code=synthetic',
        'com.campusguide.app://auth/callback',
      ]) {
        expect(
          AuthRedirectConfiguration.accepts(
            Uri.parse(invalid),
            browserOrigin: origin,
          ),
          isFalse,
        );
      }
      expect(
        AuthRedirectConfiguration.accepts(
          Uri.parse('com.campusguide.app://auth/callback/extra?code=synthetic'),
        ),
        isFalse,
      );
    },
  );

  test(
    'cold initial callback and repeated warm/background delivery exchange once',
    () async {
      await register();
      final links = StreamController<Uri>.broadcast();
      await getService().start(
        initialLink: () async => uri,
        links: links.stream,
      );
      expect(getService().state.value.phase, ConfirmationPhase.authenticated);
      links.add(uri);
      links.add(uri);
      await Future<void>.delayed(Duration.zero);
      expect(backend.callbackRequests, 1);
      expect(BackendService.signedIn, isTrue);
      await links.close();
    },
  );

  test(
    'missing verifier gives Login guidance without granting access',
    () async {
      await getService().handle(uri);
      expect(getService().state.value.phase, ConfirmationPhase.signInRequired);
      expect(
        getService().state.value.message,
        AuthCallbackService.openedMessage,
      );
      expect(backend.callbackRequests, 0);
      expect(BackendService.signedIn, isFalse);
    },
  );

  test('invalid, expired, injected-token and unconfirmed callbacks never authenticate', () async {
    await register();
    backend.rejectCallback = true;
    await getService().handle(uri);
    expect(
      getService().state.value.message,
      AuthCallbackService.invalidMessage,
    );
    expect(BackendService.signedIn, isFalse);
    for (final fragment in [
      'error=access_denied&error_code=otp_expired',
      'access_token=synthetic&refresh_token=synthetic',
    ]) {
      await getService().handle(
        Uri.parse('${AuthRedirectConfiguration.androidCallback}#$fragment'),
      );
      expect(getService().state.value.phase, ConfirmationPhase.failed);
      expect(BackendService.signedIn, isFalse);
    }
    backend.rejectCallback = false;
    backend.sessionConfirmed = false;
    await getService().handle(
      Uri.parse(
        '${AuthRedirectConfiguration.androidCallback}?code=another-synthetic',
      ),
    );
    expect(BackendService.signedIn, isFalse);
    expect(backend.client.auth.currentSession, isNull);
  });

  testWidgets(
    'warm callback replaces the full stack only after verification, duplicate does not navigate twice',
    (tester) async {
      await register();
      backend.pauseCallback = Completer<void>();
      await tester.pumpWidget(const CampusGuideApp());
      await tester.pump(const Duration(milliseconds: 3201));
      await tester.pumpAndSettle();
      final pending = getService().handle(uri);
      await tester.pump();
      expect(BackendService.signedIn, isFalse);
      expect(find.byType(MainNavigationScreen), findsNothing);
      backend.pauseCallback!.complete();
      await pending;
      await tester.pumpAndSettle();
      expect(find.byType(MainNavigationScreen), findsOneWidget);
      final navigation = tester.state(find.byType(MainNavigationScreen));
      await getService().handle(uri);
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(MainNavigationScreen)), same(navigation));
      expect(backend.callbackRequests, 1);
      await BackendService.logout();
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      await getService().handle(uri);
      await tester.pumpAndSettle();
      expect(find.byType(MainNavigationScreen), findsNothing);
    },
  );

  testWidgets(
    'callback without a session shows a positive Login notice and no private screen',
    (tester) async {
      await tester.pumpWidget(const CampusGuideApp());
      await tester.pump(const Duration(milliseconds: 3201));
      await tester.pumpAndSettle();
      await getService().handle(
        Uri.parse(AuthRedirectConfiguration.androidCallback),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text(AuthCallbackService.openedMessage), findsOneWidget);
      expect(
        tester
            .widget<CampusNotice>(find.byKey(const ValueKey('auth-message')))
            .error,
        isFalse,
      );
      expect(find.byType(MainNavigationScreen), findsNothing);
    },
  );

  test(
    'timeout discards a late exchange instead of restoring access',
    () async {
      await register();
      backend.pauseCallback = Completer<void>();
      final pending = getService().handle(uri);
      await Future<void>.delayed(const Duration(seconds: 16));
      await pending;
      expect(
        getService().state.value.message,
        AuthCallbackService.connectionMessage,
      );
      expect(BackendService.signedIn, isFalse);
      backend.pauseCallback!.complete();
      await Future<void>.delayed(Duration.zero);
      expect(backend.client.auth.currentSession, isNull);
      expect(BackendService.signedIn, isFalse);
    },
  );
}
