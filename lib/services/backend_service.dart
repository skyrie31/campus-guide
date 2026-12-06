import 'backend_configuration.dart';
import 'auth_callback_service.dart';
import 'auth_redirect_configuration.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class BackendService {
  static final authCallbacks = AuthCallbackService(() => client);
  static const connectionMessage = 'Unable to connect. Please try again.';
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

  static const configuration = BackendConfiguration.fromEnvironment();
  static final url = configuration.url;
  static final publicKey = configuration.publicKey;
  static SupabaseClient? _testClient;
  static bool _initialized = false;
  static Future<void>? _initialization;
  static bool _registering = false;
  static bool get configured => _testClient != null || configuration.valid;
  static String? get setupDiagnostic => configured
      ? (ready ? null : connectionMessage)
      : configuration.userMessage;
  static SupabaseClient get client => _testClient ?? Supabase.instance.client;
  static bool get ready => _testClient != null || _initialized;
  static Future<void> startAuthCallbacks() async {
    if (_testClient == null) {
      await authCallbacks.start(
        webUri: AuthRedirectConfiguration.initialBrowserUri,
      );
    }
  }

  static User? get currentUser => ready ? client.auth.currentUser : null;
  static bool get signedIn =>
      ready &&
      !_registering &&
      !authCallbacks.blocksAccess &&
      client.auth.currentSession != null &&
      !client.auth.currentSession!.isExpired &&
      currentUser?.emailConfirmedAt != null;

  @visibleForTesting
  static set clientForTesting(SupabaseClient? value) => _testClient = value;

  static Future<void> initialize() async {
    if (_testClient != null) return;
    if (!configured) {
      if (kDebugMode) {
        debugPrint('CampusGuide setup: ${configuration.diagnostic}');
      }
      throw BackendConfigurationException(configuration.diagnostic!);
    }
    if (_initialized) return;
    // A gate timeout must not start a second SDK initialization on Retry.
    final pending = _initialization ??=
        Supabase.initialize(
          url: url,
          publishableKey: publicKey,
          debug: false,
          authOptions: const FlutterAuthClientOptions(
            authFlowType: AuthFlowType.pkce,
            detectSessionInUri: false,
          ),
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
      await client.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: AuthRedirectConfiguration.registrationRedirect,
      );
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
