import '../widgets/authenticated_content.dart';
import '../widgets/campus_ui.dart';
import '../widgets/campus_map_panel.dart';
import 'full_screen_map_screen.dart';
import '../widgets/account_aware_state.dart';

import 'package:flutter/material.dart';

import '../widgets/favorite_removal_dialog.dart';

import '../models/location_model.dart';
import '../services/favorites_service.dart';
import '../services/backend_service.dart';
import '../services/shared_campus_data.dart';
import 'directions_screen.dart';
import '../widgets/campus_source_note.dart';

class LocationDetailScreen extends StatefulWidget {
  final LocationModel location;

  const LocationDetailScreen({super.key, required this.location});

  @override
  State<LocationDetailScreen> createState() => _LocationDetailScreenState();
}

class _LocationDetailScreenState extends State<LocationDetailScreen>
    with AccountAwareState<LocationDetailScreen> {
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
      final favorite = await FavoritesService.isFavorite(widget.location.id);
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

  Future<void> _toggleFavorite() async {
    if (!SharedCampusData.canSave(widget.location.id)) {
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
      await FavoritesService.toggleFavorite(widget.location.id);
      final favorite = await FavoritesService.isFavorite(widget.location.id);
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

  @override
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) => Scaffold(
      appBar: AppBar(
        title: const Text('Location details'),
        actions: [
          FavoriteButton(
            selected: _isFavorite,
            busy: _isLoadingFavorite,
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: CampusPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageIntro(
              eyebrow: widget.location.category,
              title: widget.location.name,
              description: widget.location.description,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          DirectionsScreen(destinationId: widget.location.id),
                    ),
                  ),
                  icon: const Icon(Icons.directions_walk),
                  label: const Text('Get Directions'),
                ),
              ],
            ),
            if (!SharedCampusData.canSave(widget.location.id))
              const CampusNotice(
                'Saving this newly reviewed entry becomes available after the shared catalog is published.',
              ),
            CampusSourceNote(contentId: widget.location.id),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, c) {
                final facts = CampusSurface(
                  child: Column(
                    children: [
                      FactRow(
                        'Building',
                        widget.location.building,
                        icon: Icons.business_outlined,
                      ),
                      const Divider(),
                      FactRow(
                        'Room',
                        widget.location.room,
                        icon: Icons.meeting_room_outlined,
                      ),
                      const Divider(),
                      FactRow(
                        'Office Hours',
                        widget.location.officeHours,
                        icon: Icons.schedule_outlined,
                      ),
                      const Divider(),
                      FactRow(
                        'Contact',
                        widget.location.contact,
                        icon: Icons.support_agent_outlined,
                      ),
                      if (widget.location.mapPosition.isNotEmpty) ...[
                        const Divider(),
                        FactRow(
                          'Map reference',
                          widget.location.mapPosition,
                          icon: Icons.near_me_outlined,
                        ),
                      ],
                    ],
                  ),
                );
                final map = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CampusMapPanel(
                      onExpand: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const FullScreenMapScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const FullScreenMapScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.open_in_full_rounded),
                      label: const Text('View on map'),
                    ),
                  ],
                );
                return c.maxWidth >= 760
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: facts),
                          const SizedBox(width: 24),
                          Expanded(child: map),
                        ],
                      )
                    : Column(
                        children: [facts, const SizedBox(height: 24), map],
                      );
              },
            ),
          ],
        ),
      ),
    ),
  );
}
