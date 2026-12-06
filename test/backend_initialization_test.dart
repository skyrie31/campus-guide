import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:campus_guide/services/backend_configuration.dart';
import 'package:campus_guide/services/backend_service.dart';
import 'package:campus_guide/services/public_client_configuration.dart';

void main() {
  const enabled = bool.fromEnvironment('RUN_SUPABASE_INITIALIZATION');
  String key(String role) {
    String encode(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    return '${encode({'alg': 'HS256'})}.${encode({'role': role})}.test';
  }

  test('configuration distinguishes missing, invalid and safe public client values', () {
    expect(
      const BackendConfiguration('', '').diagnostic,
      contains('Incomplete Flutter Supabase override'),
    );
    final publicKey = "sb_publishable_${List.filled(24, 'x').join()}";
    expect(
      BackendConfiguration('https://example.invalid', publicKey).valid,
      isTrue,
    );
    expect(
      BackendConfiguration('http://example.invalid', publicKey).valid,
      isFalse,
    );
    expect(
      BackendConfiguration('https://example.invalid/path', publicKey).valid,
      isFalse,
    );
    expect(
      BackendConfiguration(
        'https://example.invalid',
        "sb_secret_${List.filled(24, 'x').join()}",
      ).valid,
      isFalse,
    );
    expect(
      BackendConfiguration('https://example.invalid', key('anon')).valid,
      isTrue,
    );
    expect(
      BackendConfiguration(
        'https://example.invalid',
        key('service_role'),
      ).valid,
      isFalse,
    );
    expect(
      BackendConfiguration(
        'https://example.invalid',
        key('authenticated'),
      ).valid,
      isFalse,
    );
  });
  test(
    'bundled identity is valid and release diagnostics are user friendly',
    () {
      const defaults = BackendConfiguration(
        PublicClientConfiguration.url,
        PublicClientConfiguration.publishableKey,
      );
      expect(defaults.valid, isTrue);
      const invalid = BackendConfiguration('', '');
      expect(invalid.userMessage, BackendConfiguration.productionMessage);
      expect(invalid.userMessage, isNot(contains('SUPABASE')));
      expect(defaults.userMessage, isNull);
    },
  );
  test(
    'omitting both defines selects bundled defaults',
    () {
      expect(BackendService.url, PublicClientConfiguration.url);
      expect(
        BackendService.publicKey,
        PublicClientConfiguration.publishableKey,
      );
    },
    skip:
        const bool.hasEnvironment('SUPABASE_URL') ||
        const bool.hasEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );
  test('missing Dart definitions fail initialization explicitly', () async {
    await expectLater(
      BackendService.initialize(),
      throwsA(isA<BackendConfigurationException>()),
    );
    expect(BackendService.ready, isFalse);
  }, skip: BackendService.configured);
  test(
    'actual Supabase Flutter SDK initializes with the resolved public configuration',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      expect(BackendService.configured, isTrue);
      await BackendService.initialize();
      expect(BackendService.ready, isTrue);
      expect(BackendService.signedIn, isFalse);
      await Supabase.instance.dispose();
    },
    skip: enabled ? false : 'Explicit SDK initialization check; enable RUN_SUPABASE_INITIALIZATION.',
  );
}
