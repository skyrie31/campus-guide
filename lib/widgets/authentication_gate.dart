import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../screens/account_screen.dart';
import '../screens/main_navigation_screen.dart';
import '../screens/splash_screen.dart';
import '../services/backend_configuration.dart';
import '../services/backend_service.dart';
import '../services/catalog_state.dart';

/// Owns and replaces the full route stack. Only authentication screens are
/// available until a confirmed, valid Supabase session has been established.
class AuthenticationGate extends StatefulWidget {
  const AuthenticationGate({super.key});
  @override
  State<AuthenticationGate> createState() => _AuthenticationGateState();
}

class _AuthenticationGateState extends State<AuthenticationGate> {
  StreamSubscription<AuthState>? _subscription;
  GlobalKey<NavigatorState> _navigator = GlobalKey<NavigatorState>();
  bool _ready = false,
      _animationDone = false,
      _retrying = false,
      _canRetry = false;
  String? _owner, _message;
  int _validation = 0;
  static const _connectionError =
      'Unable to connect to CampusGuide. Please check your internet connection and try again.';

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    if (_retrying) return;
    _retrying = true;
    final version = ++_validation;
    String? failure;
    bool canRetry = false;
    try {
      await BackendService.initialize().timeout(const Duration(seconds: 15));
      if (!mounted || version != _validation) return;
      await _subscription?.cancel();
      _subscription = BackendService.client.auth.onAuthStateChange.listen(
        _authChanged,
        onError: (Object _) => _loseSession(_connectionError),
      );
      if (BackendService.client.auth.currentSession != null) {
        if (BackendService.client.auth.currentSession!.isExpired) {
          await BackendService.client.auth.refreshSession().timeout(
            const Duration(seconds: 10),
          );
        }
        final result = await BackendService.client.auth.getUser().timeout(
          const Duration(seconds: 10),
        );
        if (result.user?.emailConfirmedAt == null || !BackendService.signedIn) {
          await BackendService.client.auth.signOut(scope: SignOutScope.local);
          failure = 'Confirm your email, then sign in.';
        }
      }
      // Campus information is loaded only after authentication grants entry.
    } on BackendConfigurationException catch (error) {
      failure = error.diagnostic;
    } on AuthException catch (error) {
      canRetry = error is AuthRetryableFetchException;
      failure = canRetry
          ? _connectionError
          : 'Your session could not be verified. Please sign in again.';
      await _clearInvalidSession();
    } catch (_) {
      failure = _connectionError;
      canRetry = true;
      try {
        if (BackendService.ready) {
          await BackendService.client.auth.signOut(scope: SignOutScope.local);
        }
      } catch (_) {
        /* Private routes remain unavailable after a failure. */
      }
    } finally {
      if (mounted && version == _validation) {
        setState(() {
          _owner = failure == null && BackendService.signedIn
              ? BackendService.currentUser!.id
              : null;
          _message = failure;
          _canRetry = canRetry;
          _ready = true;
          _navigator = GlobalKey<NavigatorState>();
        });
        if (_owner != null) unawaited(CatalogState.load());
      }
      _retrying = false;
    }
  }

  void _authChanged(AuthState state) {
    if (!mounted || !_ready) return;
    final owner = BackendService.signedIn ? state.session?.user.id : null;
    if (owner == _owner) return;
    setState(() {
      _owner = owner;
      _message = owner == null && state.session != null
          ? 'Confirm your email, then sign in.'
          : null;
      _canRetry = false;
      _navigator = GlobalKey<NavigatorState>();
    });
    if (owner != null) unawaited(CatalogState.load());
  }

  void _loseSession(String message) {
    if (!mounted) return;
    setState(() {
      _owner = null;
      _message = message;
      _canRetry = true;
      _navigator = GlobalKey<NavigatorState>();
    });
    unawaited(_clearInvalidSession());
  }

  Future<void> _clearInvalidSession() async {
    try {
      await BackendService.client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      /* The gate still removes all campus routes. */
    }
  }

  void _retry() {
    if (_retrying) return;
    setState(() {
      _ready = false;
      _message = null;
      _canRetry = false;
    });
    _initialize();
  }

  @override
  void dispose() {
    _validation++;
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_animationDone || !_ready) {
      return SplashScreen(
        waiting: _animationDone && !_ready,
        onComplete: () {
          if (mounted) setState(() => _animationDone = true);
        },
      );
    }
    return NavigatorPopHandler<Object?>(
      onPopWithResult: (result) => _navigator.currentState?.pop(result),
      child: Navigator(
        key: _navigator,
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => _owner != null
              ? const MainNavigationScreen()
              : LoginScreen(
                  message: _message,
                  onRetry: _canRetry ? _retry : null,
                ),
        ),
      ),
    );
  }
}
