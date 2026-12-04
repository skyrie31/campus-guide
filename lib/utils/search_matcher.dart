/// Shared word-matching utilities so FAQ and general search logic stay
/// consistent. Matching is done on whole words only (never substrings),
/// with common stopwords removed, so short fragments like "reg" can no
/// longer accidentally match inside unrelated words like "registrar".
class SearchMatcher {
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
    return text
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((w) => (w.length >= 3 || w == 'id') && !stopWords.contains(w))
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
    if (matches.isEmpty) return null;

    final ratio = matches.length / queryTokens.length;
    if (ratio < minRatio) return null;

    return matches.length;
  }
}
