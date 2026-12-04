import 'package:flutter_test/flutter_test.dart';
import 'package:campus_guide/services/faq_service.dart';
import 'package:campus_guide/services/search_service.dart';
import 'package:campus_guide/utils/search_matcher.dart';

void main() {
  test('ID is a meaningful campus keyword', () {
    expect(SearchMatcher.tokenize('Where is my ID?'), {'id'});
    expect(FaqService.findAnswer('ID')?.id, 'FAQ004');
    expect(SearchService.search('ID'), isNotEmpty);
  });
  test('FAQ matching rejects partial words and unrelated queries', () {
    for (final text in [
      'reg',
      'lib',
      'accounti',
      'grid',
      'astronomy',
      'the is',
    ]) {
      expect(FaqService.findAnswer(text), isNull, reason: text);
    }
    expect(FaqService.findAnswer('Where is the registrar?')?.id, 'FAQ001');
    expect(FaqService.findAnswer('library astronomy galaxies'), isNull);
  });
}
