import '../widgets/authenticated_content.dart';
import '../widgets/campus_ui.dart';
import 'search_screen.dart';

import 'package:flutter/material.dart';

import '../models/faq_model.dart';
import '../services/faq_service.dart';
import '../services/sample_data_service.dart';
import '../services/campus_assistant.dart';
import '../services/shared_campus_data.dart';
import '../widgets/campus_source_note.dart';
import 'directions_screen.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _questionController = TextEditingController();

  final _answerKey = GlobalKey();
  String _answer = '';
  String? _selectedQuestion;
  bool _hasAsked = false;
  CampusAnswer? _structured;

  List<FaqModel> get _faqs => SampleDataService.faqs;

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  // ============================================================
  // ASK QUESTION
  // ============================================================

  void _askQuestion() {
    final question = _questionController.text.trim();

    if (question.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a question first.')),
      );
      return;
    }

    final matchedFaq = FaqService.findAnswer(question);
    final structured = SharedCampusData.records.isEmpty
        ? null
        : CampusAssistant.answer(question, previous: _structured);

    setState(() {
      _hasAsked = true;
      _selectedQuestion = question;
      _structured = structured;
      _answer =
          structured?.text ??
          matchedFaq?.answer ??
          'No matching information found.';
    });
    _revealAnswer();
  }

  // ============================================================
  // SELECT FAQ
  // ============================================================

  void _selectFaq(FaqModel faq) {
    _questionController.text = faq.question;

    setState(() {
      _hasAsked = true;
      _selectedQuestion = faq.question;
      _answer = faq.answer;
      _structured = SharedCampusData.records.isEmpty
          ? null
          : CampusAssistant.answer(faq.question);
    });
    _revealAnswer();
  }

  // ============================================================
  // CLEAR QUESTION
  // ============================================================

  void _clearQuestion() {
    _questionController.clear();

    setState(() {
      _hasAsked = false;
      _selectedQuestion = null;
      _answer = '';
      _structured = null;
    });
  }

  void _revealAnswer() {
    FocusScope.of(context).unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final answer = _answerKey.currentContext;
      if (mounted && answer != null) {
        Scrollable.ensureVisible(
          answer,
          alignment: .05,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) => CampusPage(
      maxWidth: 840,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageIntro(
            eyebrow: 'A little clarity',
            title: 'Ask Campus',
            description:
                'Straightforward answers to everyday student questions.',
          ),
          const SizedBox(height: 24),
          CampusSearchField(
            controller: _questionController,
            label: 'Your campus question',
            hint: 'Ask about enrollment, the library or ID',
            onSubmitted: (_) => _askQuestion(),
            onClear: _questionController.text.isEmpty ? null : _clearQuestion,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _askQuestion,
            icon: const Icon(Icons.search_rounded),
            label: const Text('Find an answer'),
          ),
          if (_hasAsked) ...[
            SectionHeading('Your answer', key: _answerKey),
            CampusSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedQuestion ?? '',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Text(_answer, style: Theme.of(context).textTheme.bodyLarge),
                  if (_structured?.route?.status == 'available') ...[
                    const SizedBox(height: 12),
                    for (final step in _structured!.route!.steps)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text('${step.number}. ${step.text}'),
                      ),
                  ],
                  if (_structured?.candidates.isNotEmpty ?? false)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final r in _structured!.candidates)
                          OutlinedButton(
                            onPressed: () {
                              _questionController.text = r['title'];
                              _askQuestion();
                            },
                            child: Text(r['title']),
                          ),
                      ],
                    ),
                  if (_structured?.locationId != null)
                    TextButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => DirectionsScreen(
                            destinationId: _structured!.locationId!,
                            startId: _structured!.startId ?? 'REF',
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.directions_walk),
                      label: const Text('View Route on Map'),
                    ),
                  if (_structured?.record != null)
                    CampusSourceNote(contentId: _structured!.record!['id']),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            SearchScreen(initialQuery: _selectedQuestion ?? ''),
                      ),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Explore related information'),
                  ),
                ],
              ),
            ),
          ],
          const SectionHeading('Common questions'),
          ResourceList(
            children: [
              for (final faq in _faqs)
                ResourceTile(
                  title: faq.question,
                  subtitle: faq.category,
                  icon: Icons.help_outline_rounded,
                  onTap: () => _selectFaq(faq),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Answers come from the campus information in this guide. For individual concerns, contact the responsible office.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}
