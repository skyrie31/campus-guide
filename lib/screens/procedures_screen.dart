import '../widgets/authenticated_content.dart';
import '../widgets/responsive_content.dart';
import '../widgets/account_aware_state.dart';

import 'package:flutter/material.dart';

import '../services/backend_service.dart';

import '../widgets/favorite_removal_dialog.dart';

import '../models/procedure_model.dart';
import '../services/favorites_service.dart';
import '../services/sample_data_service.dart';
import '../theme/app_colors.dart';

// ============================================================
// PROCEDURES SCREEN
// ============================================================

class ProceduresScreen extends StatelessWidget {
  const ProceduresScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      AuthenticatedContent(builder: _buildContent);

  Widget _buildContent(BuildContext context) {
    final procedures = SampleDataService.procedures;

    return Scaffold(
      backgroundColor: AppColors.background,

      // ======================================================
      // APP BAR
      // ======================================================
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),

      body: SafeArea(
        top: false,
        child: ResponsiveContent(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ======================================================
                // HEADER
                // ======================================================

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
                        Icons.assignment_rounded,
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
                            'Procedures',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Step-by-step student guides',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Procedure count
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${procedures.length}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ======================================================
                // INTRODUCTION CARD
                // ======================================================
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
                          Icons.format_list_numbered_rounded,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),

                      const SizedBox(width: 14),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Need help with a procedure?',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),

                            SizedBox(height: 6),

                            Text(
                              'Choose a procedure below to view its requirements, steps, responsible office, and location.',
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

                const SizedBox(height: 26),

                // ======================================================
                // SECTION TITLE
                // ======================================================
                const Text(
                  'Student Procedures',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Select a procedure to view the complete guide.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 14),

                // ======================================================
                // PROCEDURE LIST
                // ======================================================
                if (procedures.isEmpty)
                  const _NoProcedures()
                else
                  ...procedures.map((procedure) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ProcedureCard(procedure: procedure),
                    );
                  }),

                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// PROCEDURE CARD
// ============================================================

class _ProcedureCard extends StatelessWidget {
  final ProcedureModel procedure;

  const _ProcedureCard({required this.procedure});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(21),
      child: InkWell(
        borderRadius: BorderRadius.circular(21),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) {
                return ProcedureDetailScreen(procedure: procedure);
              },
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              // ======================================================
              // ICON
              // ======================================================

              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),

              const SizedBox(width: 13),

              // ======================================================
              // INFORMATION
              // ======================================================
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      procedure.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      procedure.description,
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

              // ======================================================
              // ARROW
              // ======================================================
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.textMuted,
                  size: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// PROCEDURE DETAIL SCREEN
// ============================================================

class ProcedureDetailScreen extends StatefulWidget {
  final ProcedureModel procedure;

  const ProcedureDetailScreen({super.key, required this.procedure});

  @override
  State<ProcedureDetailScreen> createState() => _ProcedureDetailScreenState();
}

class _ProcedureDetailScreenState extends State<ProcedureDetailScreen>
    with AccountAwareState<ProcedureDetailScreen> {
  int _loadVersion = 0;
  @override
  void accountChanged() {
    setState(() => _isFavorite = false);
    _loadFavoriteStatus();
  }

  bool _isFavorite = false;
  bool _isLoadingFavorite = true;

  @override
  void initState() {
    super.initState();
    _loadFavoriteStatus();
  }

  // ==========================================================
  // LOAD FAVORITE STATUS
  // ==========================================================

  Future<void> _loadFavoriteStatus() async {
    final version = ++_loadVersion;
    final owner = BackendService.currentUser?.id;
    if (!BackendService.signedIn) {
      if (mounted &&
          version == _loadVersion &&
          owner == BackendService.currentUser?.id) {
        setState(() {
          _isFavorite = false;
          _isLoadingFavorite = false;
        });
      }
      return;
    }
    try {
      final favorite = await FavoritesService.isProcedureFavorite(
        widget.procedure.id,
      );
      if (mounted &&
          version == _loadVersion &&
          owner == BackendService.currentUser?.id) {
        setState(() => _isFavorite = favorite);
      }
    } catch (_) {
      if (mounted &&
          version == _loadVersion &&
          owner == BackendService.currentUser?.id) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to load favorites. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted &&
          version == _loadVersion &&
          owner == BackendService.currentUser?.id) {
        setState(() => _isLoadingFavorite = false);
      }
    }
  }

  // ==========================================================
  // TOGGLE FAVORITE
  // ==========================================================

  Future<void> _toggleFavorite() async {
    if (_isLoadingFavorite) return;
    if (!BackendService.signedIn) {
      return;
    }
    final owner = BackendService.currentUser?.id;
    setState(() => _isLoadingFavorite = true);
    try {
      if (_isFavorite && !await confirmFavoriteRemoval(context)) return;
      if (owner != BackendService.currentUser?.id) return;
      await FavoritesService.toggleProcedureFavorite(widget.procedure.id);
      final favorite = await FavoritesService.isProcedureFavorite(
        widget.procedure.id,
      );
      if (!mounted || owner != BackendService.currentUser?.id) return;
      setState(() => _isFavorite = favorite);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            favorite ? 'Added to favorites' : 'Removed from favorites',
          ),
        ),
      );
    } catch (_) {
      if (mounted && owner == BackendService.currentUser?.id) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to update favorite. Sign in and check your connection, then try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted && owner == BackendService.currentUser?.id) {
        setState(() => _isLoadingFavorite = false);
      }
    }
  }

  // ==========================================================
  // BUILD DETAIL SCREEN
  // ==========================================================

  @override
  Widget build(BuildContext context) =>
      AuthenticatedContent(builder: _buildContent);

  Widget _buildContent(BuildContext context) {
    final procedure = widget.procedure;

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Procedure Details'),
        actions: [
          if (_isLoadingFavorite)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            )
          else
            IconButton(
              onPressed: _toggleFavorite,
              tooltip: _isFavorite
                  ? 'Remove from favorites'
                  : 'Add to favorites',
              icon: Icon(
                _isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                color: Colors.white,
              ),
            ),
        ],
      ),

      body: ResponsiveContent(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ========================================================
              // TITLE CARD
              // ========================================================

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.mint,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.assignment_rounded,
                        color: AppColors.primary,
                        size: 25,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      procedure.title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      procedure.description,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ========================================================
              // REQUIREMENTS
              // ========================================================
              const _SectionTitle(
                icon: Icons.checklist_rounded,
                title: 'Requirements',
              ),

              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    if (procedure.requirements.isEmpty)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'No requirements listed.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    else
                      ...procedure.requirements.map((requirement) {
                        return _BulletItem(text: requirement);
                      }),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // ========================================================
              // STEPS
              // ========================================================
              const _SectionTitle(
                icon: Icons.format_list_numbered_rounded,
                title: 'Steps',
              ),

              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    if (procedure.steps.isEmpty)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'No steps listed.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    else
                      ...List.generate(procedure.steps.length, (index) {
                        return _StepItem(
                          number: index + 1,
                          text: procedure.steps[index],
                        );
                      }),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // ========================================================
              // RESPONSIBLE OFFICE
              // ========================================================
              const _SectionTitle(
                icon: Icons.business_outlined,
                title: 'Responsible Office',
              ),

              const SizedBox(height: 12),

              _InformationCard(
                icon: Icons.business_rounded,
                title: 'Office',
                text: procedure.office,
              ),

              const SizedBox(height: 26),

              // ========================================================
              // LOCATION
              // ========================================================
              const _SectionTitle(
                icon: Icons.location_on_outlined,
                title: 'Location',
              ),

              const SizedBox(height: 12),

              _InformationCard(
                icon: Icons.location_on_rounded,
                title: 'Campus Location',
                text: _getLocationName(procedure.locationId),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // GET LOCATION NAME
  // ==========================================================

  String _getLocationName(String locationId) {
    for (final location in SampleDataService.locations) {
      if (location.id == locationId) {
        return '${location.building}, ${location.room}';
      }
    }

    return 'Campus location';
  }
}

// ============================================================
// SECTION TITLE
// ============================================================

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// BULLET ITEM
// ============================================================

class _BulletItem extends StatelessWidget {
  final String text;

  const _BulletItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 5),
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// STEP ITEM
// ============================================================

class _StepItem extends StatelessWidget {
  final int number;
  final String text;

  const _StepItem({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Center(
              child: Text(
                '$number',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                text,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// INFORMATION CARD
// ============================================================

class _InformationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _InformationCard({
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  text,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// EMPTY PROCEDURES
// ============================================================

class _NoProcedures extends StatelessWidget {
  const _NoProcedures();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(Icons.assignment_outlined, size: 46, color: AppColors.textMuted),

          SizedBox(height: 12),

          Text(
            'No procedures available',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),

          SizedBox(height: 5),

          Text(
            'Procedure information will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
