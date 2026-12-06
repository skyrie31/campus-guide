import 'package:flutter/foundation.dart';

/// Public callback locations, never credentials. Each must be allowlisted in
/// Supabase. Native confirmation uses PKCE bound to this app's stored verifier.
class AuthRedirectConfiguration {
  static Uri? initialBrowserUri;

  static void captureInitialUri({Uri? uri}) {
    if (kIsWeb || uri != null) initialBrowserUri = uri ?? Uri.base;
  }

  static const androidCallback = 'com.campusguide.app://auth/callback';
  static const webMarker = 'campusguide_auth';

  static Uri webCallback(Uri origin) {
    if (!['http', 'https'].contains(origin.scheme) ||
        origin.host.isEmpty ||
        origin.userInfo.isNotEmpty) {
      throw StateError('A browser callback requires the Flutter web origin.');
    }
    // Query callback works with ordinary static preview servers and a subpath
    // deployment. Never send a Flutter preview to Next's /auth/callback.
    final path = origin.path.endsWith('/')
        ? origin.path
        : origin.path.substring(0, origin.path.lastIndexOf('/') + 1);
    return origin
        .replace(
          path: path,
          queryParameters: {webMarker: 'callback'},
          fragment: '',
        )
        .removeFragment();
  }

  static String get registrationRedirect =>
      kIsWeb ? webCallback(Uri.base).toString() : androidCallback;

  static bool accepts(Uri uri, {Uri? browserOrigin}) {
    if (uri.userInfo.isNotEmpty) return false;
    if (browserOrigin != null) {
      final expected = webCallback(browserOrigin);
      return uri.scheme == expected.scheme &&
          uri.host == expected.host &&
          uri.port == expected.port &&
          uri.path == expected.path &&
          uri.queryParametersAll[webMarker]?.length == 1 &&
          uri.queryParameters[webMarker] == 'callback';
    }
    final expected = Uri.parse(androidCallback);
    return uri.scheme == expected.scheme &&
        uri.host == expected.host &&
        !uri.hasPort &&
        uri.path == expected.path;
  }
}
