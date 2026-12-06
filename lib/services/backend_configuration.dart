import 'dart:convert';

import 'public_client_configuration.dart';

/// Bundled public defaults work without machine-local files. If either define is
/// supplied, require the complete pair; never mix projects or hide bad overrides.
class BackendConfiguration {
  final String url, publicKey;
  const BackendConfiguration(this.url, this.publicKey);
  const BackendConfiguration.fromEnvironment()
    : url =
          const bool.hasEnvironment('SUPABASE_URL') ||
              const bool.hasEnvironment('SUPABASE_PUBLISHABLE_KEY')
          ? const String.fromEnvironment('SUPABASE_URL')
          : PublicClientConfiguration.url,
      publicKey =
          const bool.hasEnvironment('SUPABASE_URL') ||
              const bool.hasEnvironment('SUPABASE_PUBLISHABLE_KEY')
          ? const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY')
          : PublicClientConfiguration.publishableKey;

  static const productionMessage =
      'CampusGuide could not start. Please install the latest version from the official download page. If the problem continues, contact the CampusGuide team.';

  // Technical instructions belong only in developer logs, in every build mode.
  String? get userMessage => valid ? null : productionMessage;
  String? get diagnostic {
    if (url.isEmpty || publicKey.isEmpty) {
      return 'Incomplete Flutter Supabase override. Supply both SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY, or omit both to use the bundled public configuration. Rebuild after changing Dart defines.';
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
    if (RegExp(r'^sb_publishable_[A-Za-z0-9_-]{20,}$').hasMatch(publicKey)) {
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
