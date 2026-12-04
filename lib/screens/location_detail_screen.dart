import '../widgets/authenticated_content.dart';
import '../widgets/responsive_content.dart';
import '../widgets/account_aware_state.dart';

import 'package:flutter/material.dart';

import '../widgets/favorite_removal_dialog.dart';

import '../models/location_model.dart';
import '../services/favorites_service.dart';
import '../services/backend_service.dart';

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
  Widget build(BuildContext context) =>
      AuthenticatedContent(builder: _buildContent);

  Widget _buildContent(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.location.name),
        actions: [
          if (_isLoadingFavorite)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              onPressed: _toggleFavorite,
              tooltip: _isFavorite
                  ? 'Remove from favorites'
                  : 'Add to favorites',
              icon: Icon(_isFavorite ? Icons.star : Icons.star_border),
            ),
        ],
      ),
      body: ResponsiveContent(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 34,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                widget.location.name,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              _DetailCard(
                icon: Icons.business_outlined,
                title: 'Building',
                value: widget.location.building,
              ),

              const SizedBox(height: 12),

              _DetailCard(
                icon: Icons.meeting_room_outlined,
                title: 'Room',
                value: widget.location.room,
              ),

              const SizedBox(height: 12),

              _DetailCard(
                icon: Icons.description_outlined,
                title: 'Description',
                value: widget.location.description,
              ),

              const SizedBox(height: 12),

              _DetailCard(
                icon: Icons.access_time_outlined,
                title: 'Office Hours',
                value: widget.location.officeHours,
              ),

              const SizedBox(height: 12),

              _DetailCard(
                icon: Icons.phone_outlined,
                title: 'Contact',
                value: widget.location.contact,
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _DetailCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 5),

                  Text(value, style: const TextStyle(height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
