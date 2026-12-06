import 'package:flutter_test/flutter_test.dart';
import 'package:campus_guide/services/faq_service.dart';
import 'package:campus_guide/services/search_service.dart';
import 'package:campus_guide/services/sample_data_service.dart';
import 'package:campus_guide/utils/search_matcher.dart';

void main() {
  test('every original predefined FAQ returns its stored relevant answer', () {
    const expected = {
      'FAQ001': 'registrar',
      'FAQ002': 'library',
      'FAQ003': 'accounting',
      'FAQ004': 'student ID',
      'FAQ005': 'enroll',
    };
    for (final entry in expected.entries) {
      final faq = SampleDataService.faqs.singleWhere((f) => f.id == entry.key);
      for (final query in [faq.question, entry.value]) {
        final answer = FaqService.findAnswer(query);
        expect(answer?.id, entry.key, reason: query);
        expect(answer?.answer, faq.answer, reason: query);
        expect(answer!.answer.trim(), isNotEmpty);
      }
    }
  });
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
