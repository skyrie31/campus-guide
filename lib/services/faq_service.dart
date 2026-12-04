import '../models/faq_model.dart';
import '../utils/search_matcher.dart';
import 'sample_data_service.dart';

class FaqService {
  static FaqModel? findAnswer(String question) {
    final queryTokens = SearchMatcher.tokenize(question);

    if (queryTokens.isEmpty) {
      return null;
    }

    FaqModel? bestFaq;
    var bestScore = 0;

    for (final faq in SampleDataService.faqs) {
      final faqTokens = <String>{
        ...SearchMatcher.tokenize(faq.question),
        ...SearchMatcher.tokenize(faq.answer),
        for (final keyword in faq.keywords) ...SearchMatcher.tokenize(keyword),
      };

      final score = SearchMatcher.matchScore(queryTokens, faqTokens);

      if (score != null && score > bestScore) {
        bestScore = score;
        bestFaq = faq;
      }
    }

    return bestFaq;
  }
}
