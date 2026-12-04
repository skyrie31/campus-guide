import '../widgets/authenticated_content.dart';
import '../widgets/campus_ui.dart';

import 'package:flutter/material.dart';

import '../models/faq_model.dart';
import '../models/location_model.dart';
import '../models/procedure_model.dart';
import '../models/school_info_model.dart';
import '../services/search_service.dart';
import 'location_detail_screen.dart';
import 'procedures_screen.dart';
import 'school_info_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final String initialQuery;

  const SearchScreen({super.key, this.initialQuery = ''});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller;

  List<SearchResult> _results = [];

  bool _isSearching = false;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(text: widget.initialQuery);

    if (widget.initialQuery.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _performSearch();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ============================================================
  // SEARCH
  // ============================================================

  void _performSearch() {
    final query = _controller.text.trim();

    // Empty input validation
    if (query.isEmpty) {
      setState(() {
        _results = [];
        _isSearching = false;
      });

      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final results = SearchService.search(query);

      if (!mounted) return;

      setState(() {
        _results = results;
        _isSearching = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _results = [];
        _isSearching = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Something went wrong while searching. Please try again.',
          ),
        ),
      );
    }
  }

  // ============================================================
  // CLEAR SEARCH
  // ============================================================

  void _clearSearch() {
    _controller.clear();

    setState(() {
      _results = [];
      _isSearching = false;
    });
  }

  // ============================================================
  // OPEN RESULT
  // ============================================================

  void _openResult(SearchResult result) {
    if (result.data is LocationModel) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return LocationDetailScreen(location: result.data as LocationModel);
          },
        ),
      );

      return;
    }

    if (result.data is ProcedureModel) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return ProcedureDetailScreen(
              procedure: result.data as ProcedureModel,
            );
          },
        ),
      );

      return;
    }

    if (result.data is SchoolInfoModel) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return SchoolInfoDetailScreen(
              information: result.data as SchoolInfoModel,
            );
          },
        ),
      );

      return;
    }

    if (result.data is FaqModel) {
      final faq = result.data as FaqModel;

      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(faq.question),
          content: Text(
            faq.answer,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );

      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This search result cannot be opened.')),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) => Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: CampusPage(
        maxWidth: 840,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageIntro(
              eyebrow: 'Across CampusGuide',
              title: 'What are you looking for?',
              description: 'Search locations, procedures, answers and school information.',
            ),
            const SizedBox(height: 24),
            CampusSearchField(
              controller: _controller,
              label: 'Search campus information',
              hint: 'Try Library, Enrollment or ID',
              autofocus: true,
              onChanged: (_) => _performSearch(),
              onSubmitted: (_) => _performSearch(),
              onClear: _controller.text.isEmpty ? null : _clearSearch,
            ),
            const SizedBox(height: 12),
            if (_controller.text.trim().isEmpty) ...[
              const SectionHeading('A good place to start'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final q in ['Registrar', 'Library', 'Enrollment', 'ID'])
                    ActionChip(
                      label: Text(q),
                      onPressed: () {
                        _controller.text = q;
                        _performSearch();
                      },
                    ),
                ],
              ),
              const CampusStateView(
                icon: Icons.travel_explore_rounded,
                title: 'Search CampusGuide',
                message: 'Find the place or information you need with a few meaningful keywords.',
              ),
            ] else if (_isSearching)
              const CampusLoading(label: 'Searching campus information...')
            else if (_results.isEmpty)
              CampusStateView(
                icon: Icons.search_off_rounded,
                title: 'No results found',
                message:
                    'No matching campus information for "${_controller.text.trim()}". Try a different keyword.',
                actionLabel: 'Clear search',
                onAction: _clearSearch,
              )
            else ...[
              SectionHeading('${_results.length} results'),
              ResourceList(
                children: [
                  for (final r in _results)
                    ResourceTile(
                      category: r.category,
                      title: r.title,
                      subtitle: r.description,
                      icon: switch (r.category) {
                        'Location' => Icons.location_on_outlined,
                        'Procedure' => Icons.assignment_outlined,
                        'FAQ' => Icons.chat_bubble_outline_rounded,
                        _ => Icons.auto_stories_outlined,
                      },
                      onTap: () => _openResult(r),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
