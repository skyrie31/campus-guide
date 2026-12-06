import 'dart:convert';
import 'dart:io';

import 'package:campus_guide/services/backend_configuration.dart';
import 'package:campus_guide/services/public_client_configuration.dart';

/// Uses the app's validator. Never print input values or exception details.
void main(List<String> arguments) {
  try {
    var configuration = const BackendConfiguration.fromEnvironment();
    final files = arguments.where((value) => value != '--production').toList();
    if (files.length > 1) throw const FormatException();
    if (files.isNotEmpty) {
      final values = jsonDecode(File(files.single).readAsStringSync());
      if (values is! Map ||
          values.length != 2 ||
          values['SUPABASE_URL'] is! String ||
          values['SUPABASE_PUBLISHABLE_KEY'] is! String) {
        throw const FormatException();
      }
      configuration = BackendConfiguration(
        values['SUPABASE_URL'] as String,
        values['SUPABASE_PUBLISHABLE_KEY'] as String,
      );
    }
    if (!configuration.valid) {
      stderr.writeln(configuration.diagnostic);
      exitCode = 1;
      return;
    }
    if (arguments.contains('--production') &&
        (configuration.url != PublicClientConfiguration.url ||
            configuration.publicKey !=
                PublicClientConfiguration.publishableKey)) {
      stderr.writeln(
        'Release configuration must match the approved CampusGuide project.',
      );
      exitCode = 1;
      return;
    }
    stdout.writeln('PASS: valid public Flutter client configuration.');
  } catch (_) {
    stderr.writeln(
      'Invalid configuration file. Expected only the two public client string fields. No values were logged.',
    );
    exitCode = 1;
  }
}
