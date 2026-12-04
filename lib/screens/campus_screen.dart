import '../widgets/authenticated_content.dart';
import '../widgets/campus_ui.dart';
import '../widgets/campus_map_panel.dart';
import '../widgets/account_aware_state.dart';

import 'package:flutter/material.dart';

import '../services/backend_service.dart';

import '../widgets/favorite_removal_dialog.dart';

import '../models/location_model.dart';
import '../services/favorites_service.dart';
import '../services/sample_data_service.dart';
import 'location_detail_screen.dart';
import 'full_screen_map_screen.dart';
import 'directions_screen.dart';
import '../services/shared_campus_data.dart';

class CampusScreen extends StatefulWidget {
  const CampusScreen({super.key});

  @override
  State<CampusScreen> createState() => _CampusScreenState();
}

class _CampusScreenState extends State<CampusScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<LocationModel> _filteredLocations = SampleDataService.locations;

  String _selectedFilter = 'All';
  int _favoriteRevision = 0;

  List<String> get _filters => [
    'All',
    ...SampleDataService.locations.map((x) => x.category).toSet(),
  ];
  @override
  void didUpdateWidget(covariant CampusScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _filterLocations(_searchController.text.trim().toLowerCase());
  }

  @override
  void initState() {
    super.initState();

    _searchController.addListener(_searchLocations);
  }

  // ============================================================
  // SEARCH LOCATIONS
  // ============================================================

  void _searchLocations() {
    final query = _searchController.text.trim().toLowerCase();

    _filterLocations(query);
  }

  void _filterLocations(String query) {
    var locations = SampleDataService.locations;

    // ==========================================================
    // CATEGORY FILTER
    // ==========================================================

    if (_selectedFilter != 'All') {
      locations = locations
          .where((location) => location.category == _selectedFilter)
          .toList();
    }

    // ==========================================================
    // SEARCH FILTER
    // ==========================================================

    if (query.isNotEmpty) {
      locations = locations.where((location) {
        final name = location.name.toLowerCase();

        final building = location.building.toLowerCase();

        final room = location.room.toLowerCase();

        final description = location.description.toLowerCase();

        final officeHours = location.officeHours.toLowerCase();

        final contact = location.contact.toLowerCase();

        return name.contains(query) ||
            building.contains(query) ||
            room.contains(query) ||
            description.contains(query) ||
            officeHours.contains(query) ||
            contact.contains(query);
      }).toList();
    }

    if (!mounted) return;

    setState(() {
      _filteredLocations = locations;
    });
  }

  // ============================================================
  // SELECT FILTER
  // ============================================================

  void _selectFilter(String filter) {
    setState(() {
      _selectedFilter = filter;
    });

    _filterLocations(_searchController.text.trim().toLowerCase());
  }

  // ============================================================
  // CLEAR SEARCH
  // ============================================================

  void _clearSearch() {
    _searchController.clear();
  }

  // ============================================================
  // OPEN LOCATION DETAILS
  // ============================================================

  Future<void> _openLocation(LocationModel location) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return LocationDetailScreen(location: location);
        },
      ),
    );
    if (mounted) setState(() => _favoriteRevision++);
  }

  // ============================================================
  // OPEN FULL-SCREEN MAP
  // ============================================================

  void _openFullScreenMap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return const FullScreenMapScreen();
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) => CampusPage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageIntro(
            eyebrow: 'Find your way',
            title: 'Explore Campus',
            description: 'Find the right place, then make it familiar.',
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const DirectionsScreen()),
            ),
            icon: const Icon(Icons.directions_walk),
            label: const Text('Walking directions'),
          ),
          const SizedBox(height: 16),
          CampusSearchField(
            controller: _searchController,
            label: 'Search campus locations',
            hint: 'Building, office or room',
            onClear: _searchController.text.isEmpty ? null : _clearSearch,
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final filter in _filters)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: filter == _selectedFilter,
                      onSelected: (_) => _selectFilter(filter),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, c) {
              final results = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeading(
                    'Locations',
                    action: Text(
                      '${_filteredLocations.length} found',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  if (_filteredLocations.isEmpty)
                    CampusStateView(
                      icon: Icons.search_off_rounded,
                      title: 'No locations found',
                      message:
                          'Try a different name or choose another category.',
                      actionLabel: 'Clear search',
                      onAction: _clearSearch,
                    )
                  else
                    ResourceList(
                      children: [
                        for (final location in _filteredLocations)
                          _LocationCard(
                            key: ValueKey('${location.id}:$_favoriteRevision'),
                            location: location,
                            onTap: () => _openLocation(location),
                          ),
                      ],
                    ),
                ],
              );
              final map = CampusMapPanel(onExpand: _openFullScreenMap);
              return c.maxWidth >= 760
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: map),
                        const SizedBox(width: 24),
                        Expanded(flex: 4, child: results),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [map, results],
                    );
            },
          ),
        ],
      ),
    ),
  );
}

class _LocationCard extends StatefulWidget {
  final LocationModel location;
  final VoidCallback onTap;

  const _LocationCard({super.key, required this.location, required this.onTap});

  @override
  State<_LocationCard> createState() => _LocationCardState();
}

class _LocationCardState extends State<_LocationCard>
    with AccountAwareState<_LocationCard> {
  int _loadVersion = 0;
  @override
  void accountChanged() {
    setState(() => _isFavorite = false);
    _loadFavorite();
  }

  bool _isFavorite = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _loadFavorite();
  }

  // ============================================================
  // LOAD FAVORITE
  // ============================================================

  Future<void> _loadFavorite() async {
    final version = ++_loadVersion;
    final owner = BackendService.currentUser?.id;
    if (!BackendService.signedIn) {
      if (mounted &&
          version == _loadVersion &&
          owner == BackendService.currentUser?.id) {
        setState(() {
          _isFavorite = false;
          _isLoading = false;
        });
      }
      return;
    }
    try {
      final favorite = await FavoritesService.isLocationFavorite(
        widget.location.id,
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
        setState(() => _isLoading = false);
      }
    }
  }

  // ============================================================
  // TOGGLE FAVORITE
  // ============================================================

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
    if (_isLoading) return;
    if (!BackendService.signedIn) {
      return;
    }
    final owner = BackendService.currentUser?.id;
    setState(() => _isLoading = true);
    try {
      if (_isFavorite && !await confirmFavoriteRemoval(context)) return;
      if (owner != BackendService.currentUser?.id) return;
      await FavoritesService.toggleLocationFavorite(widget.location.id);
      final favorite = await FavoritesService.isLocationFavorite(
        widget.location.id,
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
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => ResourceTile(
    title: widget.location.name,
    category: widget.location.category,
    subtitle: '${widget.location.building} - ${widget.location.room}',
    icon: Icons.location_on_outlined,
    onTap: widget.onTap,
    trailing: FavoriteButton(
      selected: _isFavorite,
      busy: _isLoading,
      onPressed: _toggleFavorite,
    ),
  );
}
