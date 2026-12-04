import 'dart:convert';
import 'dart:io';

import 'package:campus_guide/services/sample_data_service.dart';

// Preserve the existing catalog verbatim; do not invent school information.
void main() {
  final records = <Map<String, dynamic>>[
    for (final x in SampleDataService.locations)
      {
        'id': x.id,
        'kind': 'location',
        'title': x.name,
        'category': x.category,
        'body': x.description,
        'details': {
          'building': x.building,
          'room': x.room,
          'officeHours': x.officeHours,
          'contact': x.contact,
          'mapPosition': x.mapPosition,
        },
      },
    for (final x in SampleDataService.procedures)
      {
        'id': x.id,
        'kind': 'procedure',
        'title': x.title,
        'category': 'Procedures',
        'body': x.description,
        'location_id': x.locationId,
        'details': {
          'requirements': x.requirements,
          'steps': x.steps,
          'office': x.office,
        },
      },
    for (final x in SampleDataService.faqs)
      {
        'id': x.id,
        'kind': 'faq',
        'title': x.question,
        'category': x.category,
        'body': x.answer,
        'details': {'keywords': x.keywords},
      },
    for (final x in SampleDataService.schoolInformation)
      {
        'id': x.id,
        'kind': 'information',
        'title': x.title,
        'category': x.category,
        'body': x.content,
        'details': {},
      },
  ];
  Directory('next-app/src/data').createSync(recursive: true);
  File('next-app/src/data/catalog.json')
      .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(records));
  final sql = StringBuffer(
    '-- Atomic seed: all 25 original inserts succeed together or none are committed.\n'
    'begin;\n'
    '-- Preserved from the original Flutter catalog. Review school facts before production use.\n',
  );
  for (final record in records) {
    final json = jsonEncode(record).replaceAll("'", "''");
    sql.writeln(
      "insert into public.campus_content (id, kind, title, category, body, details, location_id) "
      "select x.id, x.kind, x.title, x.category, x.body, x.details, x.location_id "
      "from jsonb_to_record('$json'::jsonb) as x(id text, kind text, title text, category text, body text, details jsonb, location_id text) "
      'on conflict (id) do nothing;',
    );
  }
  sql.writeln('commit;');
  File('supabase/seed.sql').writeAsStringSync(sql.toString());
  stdout.writeln('Exported ${records.length} original catalog records.');
}
