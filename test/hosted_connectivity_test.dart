import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:campus_guide/services/backend_service.dart';
import 'package:campus_guide/services/sample_data_service.dart';

// Explicit opt-in only; ordinary flutter test never contacts a hosted project.
void main() {
  const enabled = bool.fromEnvironment('RUN_HOSTED_CONNECTIVITY');
  test(
    'Flutter SDK retrieves the preserved hosted catalog read-only',
    () async {
      expect(
        BackendService.configured,
        isTrue,
        reason: 'Pass the ignored Flutter configuration through --dart-define-from-file.',
      );
      expect(
        BackendService.publicKey.startsWith('sb_publishable_'),
        isTrue,
        reason: 'Use a public publishable key only.',
      );
      final client = SupabaseClient(
        BackendService.url,
        BackendService.publicKey,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      try {
        late final List<Map<String, dynamic>> rows;
        try {
          rows = await client
              .from('campus_content')
              .select('id,kind,title,category,body,details,location_id')
              .order('id', ascending: true)
              .timeout(const Duration(seconds: 25));
        } on PostgrestException {
          fail(
            'Hosted catalog read was rejected; inspect schema/RLS configuration.',
          );
        } catch (error) {
          // Report the exception type only: messages may contain URLs or headers.
          fail(
            'Hosted catalog transport failed (${error.runtimeType}); no configuration values were printed.',
          );
        }
        final original =
            (jsonDecode(
                  await File('next-app/src/data/catalog.json').readAsString(),
                ) as List)
                .map(
                  (row) => <String, dynamic>{
                    ...Map<String, dynamic>.from(row),
                    'location_id': row['location_id'],
                  },
                )
                .toList()
              ..sort(
                (a, b) => (a['id'] as String).compareTo(b['id'] as String),
              );
        expect(
          rows,
          original,
          reason: 'Hosted content must match all 25 preserved records.',
        );
        SampleDataService.replaceRemote(rows);
        expect(SampleDataService.locations.length, 4);
        expect(SampleDataService.procedures.length, 4);
        expect(SampleDataService.faqs.length, 5);
        expect(SampleDataService.schoolInformation.length, 12);
      } finally {
        await client.dispose();
      }
    },
    skip: enabled ? false : 'Explicit read-only hosted check; enable RUN_HOSTED_CONNECTIVITY and supply the ignored configuration.',
  );
}
