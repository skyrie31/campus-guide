import 'backend_configuration.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class BackendService {
  static final logoutNotice = ValueNotifier<String?>(null);
  static Future<void> logout() async {
    logoutNotice.value = null;
    try {
      await client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      // The installed Dart SDK clears this device before revoking remotely.
      // Never restore a cleared session just to display a network error.
      logoutNotice.value = client.auth.currentSession == null
          ? 'You are signed out on this device, but remote sign-out could not be confirmed. Check your connection before signing in again.'
          : 'Unable to log out. Check your connection and try again.';
      rethrow;
    }
  }

  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publicKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static SupabaseClient? _testClient;
  static bool _initialized = false;
  static Future<void>? _initialization;
  static bool _registering = false;
  static const configuration = BackendConfiguration(url, publicKey);
  static bool get configured => _testClient != null || configuration.valid;
  static String? get setupDiagnostic => configured
      ? (ready
            ? null
            : 'Unable to connect to CampusGuide. Please check your internet connection and try again.')
      : configuration.diagnostic;
  static SupabaseClient get client => _testClient ?? Supabase.instance.client;
  static bool get ready => _testClient != null || _initialized;
  static User? get currentUser => ready ? client.auth.currentUser : null;
  static bool get signedIn =>
      ready &&
      !_registering &&
      client.auth.currentSession != null &&
      !client.auth.currentSession!.isExpired &&
      currentUser?.emailConfirmedAt != null;

  @visibleForTesting
  static set clientForTesting(SupabaseClient? value) => _testClient = value;

  static Future<void> initialize() async {
    if (_testClient != null) return;
    if (!configured) {
      throw BackendConfigurationException(configuration.diagnostic!);
    }
    if (_initialized) return;
    // A gate timeout must not start a second SDK initialization on Retry.
    final pending = _initialization ??=
        Supabase.initialize(
          url: url,
          publishableKey: publicKey,
          debug: false,
        ).then<void>((_) {
          _initialized = true;
        });
    try {
      await pending;
    } catch (_) {
      if (identical(_initialization, pending)) _initialization = null;
      rethrow;
    }
  }

  static Future<void> register(String email, String password) async {
    _registering = true;
    try {
      await client.auth.signUp(email: email, password: password);
      // Never enter Home through signup, even if confirmation was accidentally
      // disabled in a hosted project's settings. Do not change those settings.
      if (client.auth.currentSession != null) {
        await client.auth.signOut(scope: SignOutScope.local);
      }
    } finally {
      _registering = false;
    }
  }

  static String requireUser() {
    final user = currentUser;
    if (!signedIn || user == null) {
      throw StateError('Please sign in to access your saved records.');
    }
    return user.id;
  }
}
