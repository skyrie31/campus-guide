import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_redirect_configuration.dart';
import 'auth_callback_url_stub.dart'
    if (dart.library.js_interop) 'auth_callback_url_web.dart';

enum ConfirmationPhase {
  idle,
  processing,
  authenticated,
  signInRequired,
  failed,
}

class ConfirmationState {
  final ConfirmationPhase phase;
  final String? message;
  const ConfirmationState(this.phase, [this.message]);
  bool get processing => phase == ConfirmationPhase.processing;
  bool get positive => phase == ConfirmationPhase.signInRequired;
}

/// Owns callback exchange once for the app lifetime. SDK URI detection is
/// disabled so neither Flutter's router nor a second observer consumes a code.
/// Only a PKCE code is exchanged; URL-supplied bearer sessions are never used.
class AuthCallbackService {
  static const invalidMessage =
      'This confirmation link is invalid or has expired. Please sign in or request a new confirmation email.';
  static const openedMessage =
      'Email confirmation link opened. Please sign in to continue.';
  static const confirmedMessage =
      'Email confirmed. Please sign in to continue.';
  static const connectionMessage = 'Unable to connect. Please try again.';
  final SupabaseClient Function() client;
  final state = ValueNotifier(const ConfirmationState(ConfirmationPhase.idle));
  final _seen = <String>{};
  StreamSubscription<Uri>? _links;
  bool _started = false;
  bool _exchangePending = false;
  bool get blocksAccess => state.value.processing || _exchangePending;
  int _version = 0;
  AuthCallbackService(this.client);

  Future<void> start({
    Future<Uri?> Function()? initialLink,
    Stream<Uri>? links,
    Uri? webUri,
  }) async {
    if (_started) return;
    _started = true;
    if (kIsWeb || webUri != null) {
      final uri = webUri ?? Uri.base;
      await handle(uri, browserOrigin: uri);
      return;
    }
    final appLinks = AppLinks();
    _links = (links ?? appLinks.uriLinkStream).listen(
      (uri) => unawaited(handle(uri)),
      onError: (Object _) => state.value = const ConfirmationState(
        ConfirmationPhase.failed,
        invalidMessage,
      ),
    );
    final uri = await (initialLink ?? appLinks.getInitialLink)();
    if (uri != null) await handle(uri);
  }

  Future<bool> handle(Uri uri, {Uri? browserOrigin}) async {
    if (!AuthRedirectConfiguration.accepts(uri, browserOrigin: browserOrigin)) {
      return false;
    }
    final identity = uri.toString();
    if (blocksAccess || _seen.contains(identity)) return false;
    if (_seen.length >= 16) _seen.remove(_seen.first);
    _seen.add(identity);
    final version = ++_version;
    state.value = const ConfirmationState(ConfirmationPhase.processing);
    ConfirmationState result;
    bool exchanged = false;
    final auth = client().auth;
    try {
      final params = {
        ...uri.queryParameters,
        ...Uri.splitQueryString(uri.fragment),
      };
      if ([
            'error',
            'error_code',
            'error_description',
            'access_token',
            'refresh_token',
          ].any(params.containsKey) ||
          (uri.queryParametersAll['code']?.length ?? 0) > 1) {
        throw const FormatException();
      }
      final code = uri.queryParameters['code'];
      if (code != null) {
        if (code.isEmpty || code.length > 8192) throw const FormatException();
        await _exchange(auth, code, version);
        exchanged = true;
      }
      final session = auth.currentSession;
      if (session == null) {
        // A callback URI alone cannot prove confirmation. Do not grant access
        // or claim confirmed identity without Supabase verification.
        result = const ConfirmationState(
          ConfirmationPhase.signInRequired,
          openedMessage,
        );
      } else {
        final user = (await auth.getUser().timeout(const Duration(seconds: 10)))
            .user;
        final valid =
            user != null &&
            user.emailConfirmedAt != null &&
            user.id == session.user.id &&
            !session.isExpired;
        if (valid) {
          result = const ConfirmationState(ConfirmationPhase.authenticated);
        } else {
          await auth.signOut(scope: SignOutScope.local);
          result = user?.emailConfirmedAt != null
              ? const ConfirmationState(
                  ConfirmationPhase.signInRequired,
                  confirmedMessage,
                )
              : const ConfirmationState(
                  ConfirmationPhase.failed,
                  invalidMessage,
                );
        }
      }
    } on AuthRetryableFetchException {
      _seen.remove(identity); // A transport failure may be retried.
      result = const ConfirmationState(
        ConfirmationPhase.failed,
        connectionMessage,
      );
    } on TimeoutException {
      _seen.remove(identity);
      result = const ConfirmationState(
        ConfirmationPhase.failed,
        connectionMessage,
      );
    } on AuthException catch (error) {
      // The original registration can be confirmed on another browser/device,
      // where the app's verifier is unavailable. Offer Login without a bypass.
      final noVerifier =
          error.message == 'Code verifier could not be found in local storage.';
      result = noVerifier
          ? const ConfirmationState(
              ConfirmationPhase.signInRequired,
              openedMessage,
            )
          : const ConfirmationState(ConfirmationPhase.failed, invalidMessage);
    } catch (_) {
      result = const ConfirmationState(
        ConfirmationPhase.failed,
        invalidMessage,
      );
    } finally {
      if (browserOrigin != null) clearAuthCallbackUrl(uri);
    }
    if (version != _version) return false;
    if (exchanged && result.phase != ConfirmationPhase.authenticated) {
      try {
        await auth.signOut(scope: SignOutScope.local);
      } catch (_) {
        /* Never grant entry on failure. */
      }
    }
    state.value = result;
    return true;
  }

  Future<void> _exchange(GoTrueClient auth, String code, int version) async {
    _exchangePending = true;
    var timedOut = false;
    final operation = auth.exchangeCodeForSession(code);
    try {
      await operation.timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          timedOut = true;
          // A Dart timeout does not cancel HTTP. Discard a late exchange rather
          // than allowing it to restore a session after a reported failure.
          unawaited(
            operation
                .then<void>((response) async {
                  if (auth.currentSession?.accessToken ==
                      response.session.accessToken) {
                    try {
                      await auth.signOut(scope: SignOutScope.local);
                    } catch (_) {
                      /* Entry stays blocked. */
                    }
                  }
                })
                .catchError((Object _) {})
                .whenComplete(() {
                  if (version == _version) {
                    _exchangePending = false;
                    state.value = ConfirmationState(
                      state.value.phase,
                      state.value.message,
                    );
                  }
                }),
          );
          throw TimeoutException('Confirmation exchange timed out');
        },
      );
    } finally {
      if (!timedOut && version == _version) _exchangePending = false;
    }
  }

  @visibleForTesting
  Future<void> resetForTesting() async {
    _version++;
    await _links?.cancel();
    _links = null;
    _started = false;
    _exchangePending = false;
    _seen.clear();
    state.value = const ConfirmationState(ConfirmationPhase.idle);
  }
}
