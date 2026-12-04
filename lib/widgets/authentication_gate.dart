import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../screens/account_screen.dart';
import '../screens/main_navigation_screen.dart';
import '../screens/splash_screen.dart';
import '../services/backend_service.dart';
import '../services/catalog_state.dart';

/// Owns the entire Flutter route stack, including pushed personal/detail pages.
/// A new owner or sign-out replaces the nested Navigator, discarding old routes.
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
      _guest = false,
      _retrying = false;
  String? _owner, _message;
  int _validation = 0;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    if (_retrying) return;
    _retrying = true;
    final version = ++_validation;
    try {
      await BackendService.initialize().timeout(const Duration(seconds: 15));
      if (!mounted || version != _validation) return;
      if (BackendService.configured) {
        await _subscription?.cancel();
        _subscription = BackendService.client.auth.onAuthStateChange.listen(
          _authChanged,
          onError: (Object _) => _loseSession(
            'Your session could not be refreshed. Please sign in again.',
          ),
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
          if (result.user?.emailConfirmedAt == null ||
              !BackendService.signedIn) {
            await BackendService.client.auth.signOut(scope: SignOutScope.local);
            _message = 'Confirm your email, then sign in.';
          }
        }
        unawaited(CatalogState.load());
      }
      if (!mounted || version != _validation) return;
      setState(() {
        _owner = BackendService.signedIn
            ? BackendService.currentUser!.id
            : null;
        _ready = true;
        _message ??= BackendService.configured ? null : 'Account services are not configured. You can continue as a guest.';
      });
    } catch (_) {
      // A cached user is insufficient after validation/initialization fails.
      if (BackendService.configured) {
        try {
          await BackendService.client.auth.signOut(scope: SignOutScope.local);
        } catch (_) {
          /* Initialization may not have created a client. */
        }
      }
      if (mounted && version == _validation) {
        setState(() {
          _owner = null;
          _ready = true;
          _message = 'Unable to verify your session. Check your connection, then retry or sign in.';
        });
      }
    } finally {
      _retrying = false;
    }
  }

  void _authChanged(AuthState state) {
    if (!mounted || !_ready) return; // Startup validates the restored session.
    final owner = BackendService.signedIn ? state.session?.user.id : null;
    if (owner == _owner && (owner != null || !_guest)) return;
    setState(() {
      _owner = owner;
      _guest = false;
      _message = owner == null && state.session != null
          ? 'Confirm your email, then sign in.'
          : null;
      _navigator = GlobalKey<NavigatorState>();
    });
  }

  void _loseSession(String message) {
    if (!mounted) return;
    setState(() {
      _owner = null;
      _guest = false;
      _message = message;
      _navigator = GlobalKey<NavigatorState>();
    });
    unawaited(_clearInvalidSession());
  }

  Future<void> _clearInvalidSession() async {
    try {
      await BackendService.client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      /* The gate still removes private routes. */
    }
  }

  void _continueAsGuest() {
    setState(() {
      _guest = true;
      _navigator = GlobalKey<NavigatorState>();
    });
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
    return AuthNavigation(
      continueAsGuest: _continueAsGuest,
      child: NavigatorPopHandler<Object?>(
        onPopWithResult: (result) => _navigator.currentState?.pop(result),
        child: Navigator(
          key: _navigator,
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => _owner != null || _guest
                ? const MainNavigationScreen()
                : LoginScreen(
                    message: _message,
                    onRetry: () {
                      setState(() {
                        _ready = false;
                        _message = null;
                      });
                      _initialize();
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class AuthNavigation extends InheritedWidget {
  final VoidCallback continueAsGuest;
  const AuthNavigation({
    super.key,
    required this.continueAsGuest,
    required super.child,
  });
  static AuthNavigation? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuthNavigation>();
  @override
  bool updateShouldNotify(AuthNavigation oldWidget) => false;
}
