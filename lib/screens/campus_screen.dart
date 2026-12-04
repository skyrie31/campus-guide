import '../widgets/authenticated_content.dart';
import '../widgets/responsive_content.dart';
import '../widgets/account_aware_state.dart';

import 'package:flutter/material.dart';

import '../services/backend_service.dart';

import '../widgets/favorite_removal_dialog.dart';

import '../models/location_model.dart';
import '../services/favorites_service.dart';
import '../services/sample_data_service.dart';
import '../theme/app_colors.dart';
import 'location_detail_screen.dart';
import 'full_screen_map_screen.dart';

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

  final List<String> _filters = ['All', 'Offices', 'Academic', 'Services'];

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
  Widget build(BuildContext context) =>
      AuthenticatedContent(builder: _buildContent);

  Widget _buildContent(BuildContext context) {
    return SafeArea(
      child: ResponsiveContent(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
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
                      Icons.map_rounded,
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
                          'Explore Campus',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Find places around campus',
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

              const SizedBox(height: 22),

              // ========================================================
              // SEARCH
              // ========================================================
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search a building, office, or room...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.clear_rounded),
                        )
                      : null,
                ),
              ),

              const SizedBox(height: 14),

              // ========================================================
              // FILTER CHIPS
              // ========================================================
              SizedBox(
                height:
                    48 +
                    20 *
                        (MediaQuery.textScalerOf(context).scale(1) - 1).clamp(
                          0,
                          2,
                        ),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (context, index) {
                    return const SizedBox(width: 8);
                  },
                  itemBuilder: (context, index) {
                    final filter = _filters[index];

                    final selected = filter == _selectedFilter;

                    return ChoiceChip(
                      label: Text(filter),
                      selected: selected,
                      onSelected: (_) {
                        _selectFilter(filter);
                      },
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.textPrimary,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontSize: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // ========================================================
              // MAP HEADER
              // ========================================================
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  const Text(
                    'Campus Map',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      // ==================================================
                      // PINCH TO ZOOM
                      // ==================================================

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.mint,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.zoom_in_rounded,
                              size: 15,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Pinch to zoom',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      // ==================================================
                      // FULL SCREEN / EXPAND BUTTON
                      // ==================================================
                      Material(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: _openFullScreenMap,
                          borderRadius: BorderRadius.circular(14),
                          child: const SizedBox(
                            width: 42,
                            height: 42,
                            child: Icon(
                              Icons.fullscreen_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // ========================================================
              // DNSC CAMPUS MAP
              // ========================================================
              Container(
                width: double.infinity,
                height: 300,
                decoration: BoxDecoration(
                  color: AppColors.mapBackground,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 4,
                    boundaryMargin: const EdgeInsets.all(50),
                    panEnabled: true,
                    scaleEnabled: true,
                    child: Image.asset(
                      'assets/images/DNSC_MAP.jpg',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.broken_image_outlined,
                                  size: 48,
                                  color: AppColors.textMuted,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Campus map could not be loaded.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'Check the map asset.',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 26),

              // ========================================================
              // LOCATION HEADER
              // ========================================================
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  const Text(
                    'Locations',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  Text(
                    '${_filteredLocations.length} found',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ========================================================
              // LOCATION RESULTS
              // ========================================================
              if (_filteredLocations.isEmpty)
                const _NoLocationFound()
              else
                ..._filteredLocations.map((location) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _LocationCard(
                      key: ValueKey('${location.id}:$_favoriteRevision'),
                      location: location,
                      onTap: () {
                        _openLocation(location);
                      },
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// LOCATION CARD
// ============================================================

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
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              // ======================================================
              // LOCATION ICON
              // ======================================================

              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),

              const SizedBox(width: 12),

              // ======================================================
              // LOCATION INFORMATION
              // ======================================================
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.location.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      '${widget.location.building} • ${widget.location.room}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 6),

              // ======================================================
              // FAVORITE
              // ======================================================
              if (!_isLoading)
                IconButton(
                  onPressed: _isLoading ? null : _toggleFavorite,
                  tooltip: _isFavorite
                      ? 'Remove from favorites'
                      : 'Add to favorites',
                  icon: Icon(
                    _isFavorite
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: _isFavorite ? AppColors.accent : AppColors.textMuted,
                    size: 22,
                  ),
                ),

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
// NO LOCATION FOUND
// ============================================================

class _NoLocationFound extends StatelessWidget {
  const _NoLocationFound();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.location_off_outlined,
            size: 44,
            color: AppColors.textMuted,
          ),

          SizedBox(height: 12),

          Text(
            'No location found',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),

          SizedBox(height: 5),

          Text(
            'Try another building, office, or room.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
