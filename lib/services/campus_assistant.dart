import '../utils/search_matcher.dart';
import 'campus_navigation.dart';
import 'shared_campus_data.dart';

class CampusAnswer {
  final String title, text;
  final Map<String, dynamic>? record;
  final String? locationId, startId;
  final CampusRoute? route;
  final List<Map<String, dynamic>> candidates;
  const CampusAnswer(
    this.title,
    this.text, {
    this.record,
    this.locationId,
    this.startId,
    this.route,
    this.candidates = const [],
  });
}

class CampusAssistant {
  static String normalized(String value) => SearchMatcher.normalize(value);
  static const missing = CampusAnswer(
    'No matching information found.',
    'Try a campus location, a student procedure, school information or a CampusGuide question.',
  );
  static List<String> names(Map<String, dynamic> r) => <String>[
    r['title'],
    ...List<String>.from(r['details']['aliases'] ?? []),
    ...switch (r['id']) {
      'PROC001' => ['enrollment', 'enroll', 'registration'],
      'PROC002' => ['student id', 'school id', 'id', 'identification'],
      'PROC003' => [
        'documents',
        'document request',
        'academic records',
        'school documents',
      ],
      'PROC004' => ['clearance'],
      _ => <String>[],
    },
  ].map(normalized).toList();
  static List<Map<String, dynamic>> entities(String q, String kind) {
    final records = SharedCampusData.records
        .where((r) => r['kind'] == kind)
        .toList();
    var matches = records
        .where((r) => names(r).any((n) => ' $q '.contains(' $n ')))
        .toList();
    if (matches.isEmpty) {
      matches = records
          .where(
            (r) => names(r).any(
              (n) =>
                  SearchMatcher.tokenize(n).length == 1 &&
                  SearchMatcher.tokenize(q).any(
                    (w) => SearchMatcher.oneTypo(
                      w,
                      SearchMatcher.tokenize(n).first,
                    ),
                  ),
            ),
          )
          .toList();
    }
    if (matches.length > 1) {
      matches.removeWhere(
        (r) => matches.any(
          (other) =>
              other != r &&
              names(other).any((n) => names(r).any((a) => n.startsWith('$a '))),
        ),
      );
    }
    return matches;
  }

  static CampusAnswer answer(String question, {CampusAnswer? previous}) {
    var q = normalized(question);
    final rules = SharedCampusData.knowledge['matching'] ?? {};
    if (List<String>.from(rules['unsupportedTopics'] ?? []).any(q.contains)) {
      return missing;
    }
    if (previous?.record != null &&
        List<String>.from(rules['followups'] ?? []).contains(q)) {
      q = normalized('$q ${previous!.record!['title']}');
    }
    final words = SearchMatcher.tokenize(q);
    if (words.isEmpty) return missing;
    var locations = entities(q, 'location');
    final procedures = entities(q, 'procedure');
    String? startId;
    final pair = RegExp(
      r'\b(?:from|gikan|mula) (.+?) (?:to|padulong|papunta) (.+)$',
    ).firstMatch(q);
    if (pair != null) {
      final starts = entities(pair[1]!, 'location'),
          ends = entities(pair[2]!, 'location');
      if (starts.length != 1 || ends.length != 1) {
        return CampusAnswer(
          'Which place do you mean?',
          'Choose a specific campus location.',
          candidates: [...starts, ...ends],
        );
      }
      startId = starts.first['id'];
      locations = ends;
    }
    final protected = RegExp(
      r'\b(lost|replace|replacement|scholarship|hours|emergency|fees|deadline|schedule)\b',
    ).hasMatch(q);
    if (procedures.isNotEmpty && !protected && pair == null) {
      if (procedures.length > 1) {
        return CampusAnswer(
          'Which procedure do you mean?',
          'Choose the relevant guide.',
          candidates: procedures,
        );
      }
      final r = procedures.first, d = r['details'];
      final known = SearchMatcher.tokenize(
        '${names(r).join(' ')} requirements steps apply prepare bring need process responsible office student school application enrollment concerns',
      );
      if (words.intersection(known).length / words.length < .6) return missing;
      final requirements = RegExp(
        r'\b(requirement|requirements|prepare|bring|need)\b',
      ).hasMatch(q);
      final steps = RegExp(r'\b(how|steps|apply|enroll)\b').hasMatch(q);
      final list = List<String>.from(
        requirements
            ? d['requirements'] ?? []
            : steps
            ? d['steps'] ?? []
            : [],
      );
      return CampusAnswer(
        r['title'],
        '${r['body']}${list.isNotEmpty ? '\n\n${list.asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n')}' : ''}\n\nConfirm current details with the responsible office.',
        record: r,
        locationId: r['location_id'],
      );
    }
    if (locations.isNotEmpty && !protected) {
      if (locations.length > 1) {
        return CampusAnswer(
          'Which place do you mean?',
          'Choose a specific location.',
          candidates: locations,
        );
      }
      final r = locations.first,
          recognized = SearchMatcher.tokenize(names(r).join(' '));
      if (pair == null &&
          words
                      .where(
                        (w) =>
                            recognized.contains(w) ||
                            recognized.any((c) => SearchMatcher.oneTypo(w, c)),
                      )
                      .length /
                  words.length <
              .6) {
        return missing;
      }
      final needsRoute =
          pair != null ||
          RegExp(
            r'\b(directions|route|reach)\b|how (do i |can i |to )?(get|go|find)',
          ).hasMatch(q);
      final route = needsRoute
          ? CampusNavigation.route(startId ?? 'REF', r['id'], r['title'])
          : null;
      return CampusAnswer(
        r['title'],
        route?.message ??
            [
              if (r['details']['building'] != null)
                'Map reference: ${r['details']['building']}.',
              r['body'],
            ].join('\n\n'),
        record: r,
        locationId: r['id'],
        startId: startId,
        route: route,
      );
    }
    final abbreviation = RegExp(r'\b(iaas|ited|ilegg)\b').firstMatch(q);
    if (abbreviation != null) {
      return CampusAnswer(
        'Which institute building?',
        'Several mapped buildings share that institute label.',
        candidates: SharedCampusData.records
            .where(
              (r) =>
                  r['kind'] == 'location' &&
                  normalized(r['title']).startsWith('${abbreviation[1]} '),
            )
            .toList(),
      );
    }
    final ranked = <({Map<String, dynamic> record, int score})>[];
    for (final r in SharedCampusData.records.where(
      (r) => ['faq', 'information'].contains(r['kind']),
    )) {
      final d = r['details'];
      final primary = SearchMatcher.tokenize(
        '${r['title']} ${List<String>.from(d['keywords'] ?? []).join(' ')}',
      );
      final all = SearchMatcher.tokenize(
        '${r['title']} ${r['body']} ${List<String>.from(d['keywords'] ?? []).join(' ')}',
      );
      final count = words.intersection(all).length;
      if (count / words.length >= .5) {
        ranked.add((
          record: r,
          score:
              count * 10 +
              words.intersection(primary).length * 8 +
              (normalized(r['title']) == q ? 100 : 0),
        ));
      }
    }
    ranked.sort((a, b) => b.score.compareTo(a.score));
    if (ranked.isEmpty) return missing;
    final r = ranked.first.record;
    return CampusAnswer(
      r['title'],
      r['body'],
      record: r,
      locationId: r['details']['relatedLocationId'],
    );
  }
}
