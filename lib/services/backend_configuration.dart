import 'dart:convert';

/// Validates client configuration without logging or bundling local file contents.
class BackendConfiguration {
  final String url, publicKey;
  const BackendConfiguration(this.url, this.publicKey);
  String? get diagnostic {
    if (url.isEmpty || publicKey.isEmpty) {
      return 'Missing Flutter Supabase configuration. Stop the app and relaunch with --dart-define-from-file=.env.flutter.json. Hot reload cannot add Dart defines.';
    }
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      return 'Invalid SUPABASE_URL. Use the hosted project HTTPS URL in the ignored .env.flutter.json, then rebuild the app.';
    }
    if (publicKey.startsWith('sb_publishable_') && publicKey.length > 20) {
      return null;
    }
    try {
      final parts = publicKey.split('.');
      if (parts.length == 3 && parts.every((part) => part.isNotEmpty)) {
        final claims = jsonDecode(
          utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
        );
        if (claims is Map && claims['role'] == 'anon') return null;
      }
    } catch (_) {
      /* Invalid or non-client key; never echo it. */
    }
    return 'Invalid SUPABASE_PUBLISHABLE_KEY. Use a public publishable or supported anon key in the ignored .env.flutter.json; secret/service-role keys are not allowed.';
  }

  bool get valid => diagnostic == null;
}

class BackendConfigurationException implements Exception {
  final String diagnostic;
  const BackendConfigurationException(this.diagnostic);
  @override
  String toString() => diagnostic;
}
