import '../models/faq_model.dart';
import '../models/location_model.dart';
import '../models/procedure_model.dart';
import '../models/school_info_model.dart';
import '../utils/search_matcher.dart';
import 'sample_data_service.dart';
import 'shared_campus_data.dart';

class SearchResult {
  final String title;
  final String description;
  final String category;
  final Object data;

  const SearchResult({
    required this.title,
    required this.description,
    required this.category,
    required this.data,
  });
}

class _ScoredResult {
  final SearchResult result;
  final int score;

  const _ScoredResult(this.result, this.score);
}

class SearchService {
  static List<SearchResult> search(String query) {
    final queryTokens = SearchMatcher.tokenize(query);

    if (queryTokens.isEmpty) {
      return [];
    }

    final scored = <_ScoredResult>[];

    // ==========================================================
    // LOCATIONS
    // ==========================================================

    for (final LocationModel location in SampleDataService.locations) {
      final tokens = SearchMatcher.tokenize(
        [
          location.name,
          ...List<String>.from(
            SharedCampusData.details(location.id)['aliases'] ?? [],
          ),
          location.building,
          location.room,
          location.description,
          location.officeHours,
          location.contact,
        ].join(' '),
      );

      final score = SearchMatcher.matchScore(queryTokens, tokens);

      if (score != null) {
        scored.add(
          _ScoredResult(
            SearchResult(
              title: location.name,
              description: '${location.building} • Room ${location.room}',
              category: 'Location',
              data: location,
            ),
            score * 10 +
                queryTokens
                        .intersection(SearchMatcher.tokenize(location.name))
                        .length *
                    3,
          ),
        );
      }
    }

    // ==========================================================
    // PROCEDURES
    // ==========================================================

    for (final ProcedureModel procedure in SampleDataService.procedures) {
      final tokens = SearchMatcher.tokenize(
        [
          procedure.title,
          procedure.description,
          procedure.office,
          ...procedure.requirements,
          ...procedure.steps,
        ].join(' '),
      );

      final score = SearchMatcher.matchScore(queryTokens, tokens);

      if (score != null) {
        scored.add(
          _ScoredResult(
            SearchResult(
              title: procedure.title,
              description: procedure.description,
              category: 'Procedure',
              data: procedure,
            ),
            score * 10 +
                queryTokens
                        .intersection(SearchMatcher.tokenize(procedure.title))
                        .length *
                    3,
          ),
        );
      }
    }

    // ==========================================================
    // FAQ
    // ==========================================================

    for (final FaqModel faq in SampleDataService.faqs) {
      final tokens = SearchMatcher.tokenize(
        [faq.question, faq.answer, faq.category, ...faq.keywords].join(' '),
      );

      final score = SearchMatcher.matchScore(queryTokens, tokens);

      if (score != null) {
        scored.add(
          _ScoredResult(
            SearchResult(
              title: faq.question,
              description: faq.answer,
              category: 'FAQ',
              data: faq,
            ),
            score * 10 +
                queryTokens
                        .intersection(SearchMatcher.tokenize(faq.question))
                        .length *
                    3,
          ),
        );
      }
    }

    // ==========================================================
    // SCHOOL INFORMATION
    // ==========================================================

    for (final SchoolInfoModel information
        in SampleDataService.schoolInformation) {
      final tokens = SearchMatcher.tokenize(
        [
          information.title,
          information.category,
          information.content,
        ].join(' '),
      );

      final score = SearchMatcher.matchScore(queryTokens, tokens);

      if (score != null) {
        scored.add(
          _ScoredResult(
            SearchResult(
              title: information.title,
              description: information.content,
              category: 'School Info',
              data: information,
            ),
            score * 10 +
                queryTokens
                        .intersection(SearchMatcher.tokenize(information.title))
                        .length *
                    3,
          ),
        );
      }
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.map((s) => s.result).toList();
  }
}
