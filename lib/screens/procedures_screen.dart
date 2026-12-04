import 'package:flutter/material.dart';

import '../widgets/authenticated_content.dart';
import '../widgets/account_aware_state.dart';
import '../widgets/favorite_removal_dialog.dart';
import '../widgets/campus_ui.dart';
import '../models/procedure_model.dart';
import '../services/backend_service.dart';
import '../services/favorites_service.dart';
import '../services/sample_data_service.dart';
import '../theme/app_colors.dart';
import 'location_detail_screen.dart';
import '../widgets/campus_source_note.dart';
import '../services/shared_campus_data.dart';

class ProceduresScreen extends StatelessWidget {
  const ProceduresScreen({super.key});
  @override
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) => Scaffold(
      appBar: AppBar(title: const Text('Student procedures')),
      body: CampusPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageIntro(
              eyebrow: 'Student services',
              title: 'One step at a time.',
              description:
                  'Know what to prepare, where to go, and what comes next.',
            ),
            const SizedBox(height: 28),
            ResourceList(
              children: [
                for (final p in SampleDataService.procedures)
                  ResourceTile(
                    title: p.title,
                    subtitle: '${p.steps.length} steps - ${p.office}',
                    icon: Icons.assignment_outlined,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ProcedureDetailScreen(procedure: p),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            const CampusNotice(
              'Requirements and processes can change. Confirm current details with the responsible office before your visit.',
            ),
          ],
        ),
      ),
    ),
  );
}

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
    if (!SharedCampusData.canSave(widget.procedure.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Saving becomes available after the shared catalog is published.',
          ),
        ),
      );
      return;
    }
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
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) {
      final p = widget.procedure;
      final linked = SampleDataService.locations
          .where((x) => x.id == p.locationId)
          .toList();
      return Scaffold(
        appBar: AppBar(
          title: const Text('Procedure Details'),
          actions: [
            FavoriteButton(
              selected: _isFavorite,
              busy: _isLoadingFavorite,
              onPressed: _toggleFavorite,
            ),
          ],
        ),
        body: CampusPage(
          maxWidth: 960,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageIntro(
                eyebrow: 'Student procedures',
                title: p.title,
                description: p.description,
              ),
              CampusSourceNote(contentId: p.id),
              if (!SharedCampusData.canSave(p.id))
                const CampusNotice(
                  'Saving this newly reviewed entry becomes available after the shared catalog is published.',
                ),
              const SectionHeading('Requirements'),
              CampusSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (p.requirements.isEmpty)
                      const Text('No requirements listed.'),
                    for (final requirement in p.requirements)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 20,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(requirement)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SectionHeading('Steps'),
              for (var i = 0; i < p.steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.mint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${i + 1}'.padLeft(2, '0'),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: AppColors.primary),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            p.steps[i],
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (p.steps.isEmpty) const Text('No steps listed.'),
              const SectionHeading('Responsible Office'),
              CampusSurface(
                child: FactRow(
                  'Office',
                  p.office,
                  icon: Icons.business_outlined,
                ),
              ),
              if (linked.isNotEmpty) ...[
                const SectionHeading('Campus location'),
                ResourceList(
                  children: [
                    ResourceTile(
                      title: linked.first.name,
                      subtitle:
                          '${linked.first.building}, ${linked.first.room}',
                      icon: Icons.location_on_outlined,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              LocationDetailScreen(location: linked.first),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
