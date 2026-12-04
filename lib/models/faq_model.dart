class FaqModel {
  final String id;
  final String question;
  final String answer;
  final List<String> keywords;
  final String category;

  const FaqModel({
    required this.id,
    required this.question,
    required this.answer,
    required this.keywords,
    required this.category,
  });
}