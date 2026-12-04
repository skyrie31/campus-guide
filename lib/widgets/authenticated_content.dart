import 'dart:async';

import 'package:flutter/material.dart';

import '../services/backend_service.dart';
import '../screens/account_screen.dart';

/// Defense at every campus screen entry, including direct route construction.
/// The application gate additionally discards the entire old navigation stack.
class AuthenticatedContent extends StatefulWidget {
  final WidgetBuilder builder;
  const AuthenticatedContent({super.key, required this.builder});
  @override
  State<AuthenticatedContent> createState() => _AuthenticatedContentState();
}

class _AuthenticatedContentState extends State<AuthenticatedContent> {
  StreamSubscription<dynamic>? _subscription;
  bool _failed = false;
  @override
  void initState() {
    super.initState();
    if (BackendService.ready) {
      _subscription = BackendService.client.auth.onAuthStateChange.listen(
        (_) {
          if (mounted) setState(() => _failed = false);
        },
        onError: (Object _) {
          if (mounted) setState(() => _failed = true);
        },
      );
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => !_failed && BackendService.signedIn
      ? widget.builder(context)
      : const LoginScreen();
}
