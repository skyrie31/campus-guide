/// Shared word-matching utilities so FAQ and general search logic stay
/// consistent. Matching is done on whole words only (never substrings),
/// with common stopwords removed, so short fragments like "reg" can no
/// longer accidentally match inside unrelated words like "registrar".
library;

import '../services/shared_campus_data.dart';

class SearchMatcher {
  static String normalize(String text) {
    var value = text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
    final aliases = Map<String, dynamic>.from(
      SharedCampusData.knowledge['matching']?['phraseAliases'] ?? {},
    );
    final phrases = aliases.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final phrase in phrases) {
      value = value.replaceAll(
        RegExp('\\b${RegExp.escape(phrase)}\\b'),
        aliases[phrase] as String,
      );
    }
    return value;
  }

  static bool oneTypo(String a, String b) {
    if (a.length < 5 ||
        b.length < 5 ||
        (a.length - b.length).abs() > 1 ||
        a.startsWith(b) ||
        b.startsWith(a)) {
      return false;
    }
    if (a.length == b.length) {
      final diff = [
        for (int i = 0; i < a.length; i++)
          if (a[i] != b[i]) i,
      ];
      return diff.length == 1 ||
          (diff.length == 2 &&
              diff[1] == diff[0] + 1 &&
              a[diff[0]] == b[diff[1]] &&
              a[diff[1]] == b[diff[0]]);
    }
    final shorter = a.length < b.length ? a : b,
        longer = a.length < b.length ? b : a;
    int i = 0, j = 0;
    bool skipped = false;
    while (i < shorter.length && j < longer.length) {
      if (shorter[i] == longer[j]) {
        i++;
        j++;
      } else if (!skipped) {
        skipped = true;
        j++;
      } else {
        return false;
      }
    }
    return true;
  }

  static const Set<String> stopWords = {
    'a',
    'an',
    'the',
    'is',
    'are',
    'was',
    'were',
    'be',
    'been',
    'being',
    'of',
    'in',
    'on',
    'at',
    'to',
    'for',
    'and',
    'or',
    'but',
    'with',
    'this',
    'that',
    'these',
    'those',
    'it',
    'its',
    'as',
    'by',
    'from',
    'i',
    'you',
    'he',
    'she',
    'we',
    'they',
    'do',
    'does',
    'did',
    'can',
    'could',
    'will',
    'would',
    'should',
    'my',
    'your',
    'his',
    'her',
    'our',
    'their',
    'what',
    'where',
    'when',
    'who',
    'how',
    'which',
    'why',
    'me',
    'about',
    'have',
    'has',
    'had',
    'so',
    'if',
    'not',
  };

  /// Splits [text] into lowercase whole-word tokens, dropping stopwords
  /// and words shorter than 3 characters, except the campus keyword "ID".
  static Set<String> tokenize(String text) {
    final fillers = Set<String>.from(
      SharedCampusData.knowledge['matching']?['queryFillers'] ?? stopWords,
    );
    return normalize(text)
        .split(RegExp(r'[^a-z0-9]+'))
        .where(
          (w) =>
              (w.length >= 3 || w == 'id' || w == 'ic') && !fillers.contains(w),
        )
        .toSet();
  }

  /// Returns how many query tokens meaningfully overlap with
  /// [candidateTokens], or null if the overlap isn't strong enough to
  /// count as a real match (fewer than half the query's significant
  /// words are recognized).
  static int? matchScore(
    Set<String> queryTokens,
    Set<String> candidateTokens, {
    double minRatio = 0.5,
  }) {
    if (queryTokens.isEmpty) return null;

    final matches = queryTokens.intersection(candidateTokens);
    final fuzzy = queryTokens
        .where(
          (w) =>
              !matches.contains(w) && candidateTokens.any((c) => oneTypo(w, c)),
        )
        .length;
    if (matches.isEmpty && fuzzy == 0) return null;

    final ratio = (matches.length + fuzzy * .8) / queryTokens.length;
    if (ratio < minRatio) return null;

    return matches.length + fuzzy;
  }
}
