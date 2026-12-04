import 'package:flutter/material.dart';

import '../models/faq_model.dart';
import '../services/faq_service.dart';
import '../services/sample_data_service.dart';
import '../theme/app_colors.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _questionController =
      TextEditingController();

  String _answer = '';
  String? _selectedQuestion;
  bool _hasAsked = false;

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
        const SnackBar(
          content: Text(
            'Please enter a question first.',
          ),
        ),
      );
      return;
    }

    final matchedFaq = FaqService.findAnswer(question);

    setState(() {
      _hasAsked = true;
      _selectedQuestion = question;
      _answer = matchedFaq?.answer ?? 'No matching information found.';
    });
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
    });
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
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          20,
          18,
          20,
          30,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ========================================================
            // HEADER
            // ========================================================

            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.chat_bubble_rounded,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ask Campus',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Get answers to common questions',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ========================================================
            // HERO CARD
            // ========================================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.question_mark_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How can we help?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Ask a question about campus services, procedures, offices, or student concerns.',
                          style: TextStyle(
                            color: Color(0xFFD7E8E1),
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // ========================================================
            // QUESTION INPUT
            // ========================================================

            TextField(
              controller: _questionController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) {
                _askQuestion();
              },
              decoration: InputDecoration(
                hintText: 'Type your question...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                ),
                suffixIcon:
                    _questionController.text.isNotEmpty
                        ? IconButton(
                            onPressed: _clearQuestion,
                            icon: const Icon(
                              Icons.clear_rounded,
                            ),
                          )
                        : null,
              ),
            ),

            const SizedBox(height: 12),

            // ========================================================
            // ASK BUTTON
            // ========================================================

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _askQuestion,
                icon: const Icon(
                  Icons.send_rounded,
                  size: 19,
                ),
                label: const Text(
                  'Ask CampusGuide',
                ),
              ),
            ),

            // ========================================================
            // ANSWER
            // ========================================================

            if (_hasAsked) ...[
              const SizedBox(height: 26),

              const Text(
                'Answer',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppColors.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    if (_selectedQuestion != null) ...[
                      Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.mint,
                              borderRadius:
                                  BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.person_outline_rounded,
                              color: AppColors.primary,
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _selectedQuestion!,
                              style: const TextStyle(
                                color:
                                    AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight:
                                    FontWeight.w700,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      const Divider(),

                      const SizedBox(height: 16),
                    ],

                    Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius:
                                BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.smart_toy_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _answer,
                            style: const TextStyle(
                              color:
                                  AppColors.textSecondary,
                              fontSize: 14,
                              height: 1.55,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 28),

            // ========================================================
            // COMMON QUESTIONS
            // ========================================================

            const Text(
              'Common Questions',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Tap a question to get a quick answer.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 12),

            if (_faqs.isEmpty)
              const _NoFaqs()
            else
              ..._faqs.map(
                (faq) {
                  return Padding(
                    padding:
                        const EdgeInsets.only(
                      bottom: 10,
                    ),
                    child: _FaqCard(
                      faq: faq,
                      onTap: () {
                        _selectFaq(faq);
                      },
                    ),
                  );
                },
              ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// FAQ CARD
// ============================================================

class _FaqCard extends StatelessWidget {
  final FaqModel faq;
  final VoidCallback onTap;

  const _FaqCard({
    required this.faq,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.question_mark_rounded,
                  color: AppColors.primary,
                  size: 21,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  faq.question,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
              ),

              const SizedBox(width: 8),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.textMuted,
                size: 13,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// EMPTY FAQ STATE
// ============================================================

class _NoFaqs extends StatelessWidget {
  const _NoFaqs();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.help_outline_rounded,
            size: 44,
            color: AppColors.textMuted,
          ),

          SizedBox(height: 10),

          Text(
            'No FAQs available',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}