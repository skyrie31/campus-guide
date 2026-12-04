import '../widgets/authenticated_content.dart';
import '../widgets/responsive_content.dart';

import 'package:flutter/material.dart';

import '../models/faq_model.dart';
import '../models/location_model.dart';
import '../models/procedure_model.dart';
import '../models/school_info_model.dart';
import '../services/search_service.dart';
import '../theme/app_colors.dart';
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

      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            title: Text(
              faq.question,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
            content: ResponsiveContent(
              child: SingleChildScrollView(
                child: Text(
                  faq.answer,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  'Close',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          );
        },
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
  Widget build(BuildContext context) =>
      AuthenticatedContent(builder: _buildContent);

  Widget _buildContent(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,

        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: const Text(
          'Search',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      body: ResponsiveContent(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            children: [
              // ========================================================
              // SEARCH FIELD
              // ========================================================

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) {
                    _performSearch();
                  },
                  decoration: InputDecoration(
                    hintText: 'Search campus resources...',
                    hintStyle: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),

                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.primary,
                    ),

                    suffixIcon: _controller.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: _clearSearch,
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                            ),
                          ),

                    filled: true,
                    fillColor: Colors.white,

                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 17,
                    ),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: AppColors.border),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: AppColors.border),
                    ),

                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                  onChanged: (_) {
                    _performSearch();
                  },
                ),
              ),

              // ========================================================
              // QUICK SEARCH CATEGORIES
              // ========================================================
              if (_controller.text.trim().isEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: _SearchCategories(),
                ),

              // ========================================================
              // RESULTS
              // ========================================================
              _buildResults(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // RESULTS BUILDER
  // ============================================================

  Widget _buildResults() {
    if (_isSearching) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    final query = _controller.text.trim();

    // ==========================================================
    // EMPTY QUERY
    // ==========================================================

    if (query.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SearchEmptyIcon(),

              SizedBox(height: 18),

              Text(
                'Search CampusGuide',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),

              SizedBox(height: 8),

              Text(
                'Find locations, procedures, FAQs, and school information.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ==========================================================
    // NO RESULTS
    // ==========================================================

    if (_results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.search_off_rounded,
                  size: 40,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'No results found',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'We could not find anything for "$query".',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Try keywords such as Registrar, Library, Enrollment, Accounting, or ID.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ==========================================================
    // RESULTS
    // ==========================================================

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
      itemCount: _results.length,
      separatorBuilder: (context, index) {
        return const SizedBox(height: 10);
      },
      itemBuilder: (context, index) {
        final result = _results[index];

        return _SearchResultCard(
          result: result,
          onTap: () {
            _openResult(result);
          },
        );
      },
    );
  }
}

// ============================================================
// SEARCH CATEGORIES
// ============================================================

class _SearchCategories extends StatelessWidget {
  const _SearchCategories();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CategoryChip(
            icon: Icons.location_on_outlined,
            label: 'Locations',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _CategoryChip(
            icon: Icons.assignment_outlined,
            label: 'Procedures',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _CategoryChip(icon: Icons.chat_bubble_outline, label: 'FAQs'),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _CategoryChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.mintLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Icon(icon, size: 19, color: AppColors.primary),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SEARCH EMPTY ICON
// ============================================================

class _SearchEmptyIcon extends StatelessWidget {
  const _SearchEmptyIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(26),
      ),
      child: const Icon(
        Icons.search_rounded,
        size: 42,
        color: AppColors.primary,
      ),
    );
  }
}

// ============================================================
// SEARCH RESULT CARD
// ============================================================

class _SearchResultCard extends StatelessWidget {
  final SearchResult result;
  final VoidCallback onTap;

  const _SearchResultCard({required this.result, required this.onTap});

  IconData _getIcon() {
    switch (result.category) {
      case 'Location':
        return Icons.location_on_outlined;

      case 'Procedure':
        return Icons.assignment_outlined;

      case 'FAQ':
        return Icons.chat_bubble_outline;

      case 'School Info':
        return Icons.info_outline;

      default:
        return Icons.search_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(21),
      child: InkWell(
        borderRadius: BorderRadius.circular(21),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              // ==================================================
              // ICON
              // ==================================================

              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(_getIcon(), color: AppColors.primary, size: 25),
              ),

              const SizedBox(width: 13),

              // ==================================================
              // CONTENT
              // ==================================================
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mintLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        result.category,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      result.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // ==================================================
              // ARROW
              // ==================================================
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
