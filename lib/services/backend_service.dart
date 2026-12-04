import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class BackendService {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publicKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static SupabaseClient? _testClient;
  static bool _initialized = false;
  static Future<void>? _initialization;
  static bool _registering = false;
  static bool get configured =>
      _testClient != null || (url.isNotEmpty && publicKey.isNotEmpty);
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
    if (!configured || _initialized) return;
    // A gate timeout must not start a second SDK initialization on Retry.
    final pending = _initialization ??=
        Supabase.initialize(url: url, publishableKey: publicKey).then<void>((
          _,
        ) {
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
