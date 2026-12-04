import 'dart:async';

import 'package:flutter/widgets.dart';

import '../services/backend_service.dart';

/// Clear/reload personal UI when the account changes, including on a detail route.
mixin AccountAwareState<T extends StatefulWidget> on State<T> {
  StreamSubscription<dynamic>? _accountSubscription;
  String? _owner;

  void accountChanged();

  @override
  void initState() {
    super.initState();
    _owner = BackendService.currentUser?.id;
    if (BackendService.configured) {
      _accountSubscription = BackendService.client.auth.onAuthStateChange
          .listen(
            (_) {
              final owner = BackendService.currentUser?.id;
              if (mounted && owner != _owner) {
                _owner = owner;
                accountChanged();
              }
            },
            onError: (Object _) {
              // Queries report connectivity failures; a refresh error is not an account switch.
            },
          );
    }
  }

  @override
  void dispose() {
    _accountSubscription?.cancel();
    super.dispose();
  }
}
