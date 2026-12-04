import '../widgets/responsive_content.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../models/location_model.dart';
import '../models/procedure_model.dart';
import '../services/favorites_service.dart';
import '../services/sample_data_service.dart';
import '../theme/app_colors.dart';
import '../services/backend_service.dart';
import '../widgets/favorite_removal_dialog.dart';
import '../widgets/guest_account_prompt.dart';
import 'personal_notes_screen.dart';
import 'location_detail_screen.dart';
import 'procedures_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with WidgetsBindingObserver {
  Set<String> _favoriteLocationIds = {};
  Set<String> _favoriteProcedureIds = {};

  bool _isLoading = true;
  bool _busy = false;
  String? _error;
  int _loadVersion = 0;
  String? _owner;
  StreamSubscription<dynamic>? _authSubscription;
  bool get _signedIn => BackendService.signedIn;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _owner = BackendService.currentUser?.id;
    if (BackendService.ready) {
      _authSubscription = BackendService.client.auth.onAuthStateChange.listen(
        (_) {
          if (!mounted) return;
          final owner = BackendService.currentUser?.id;
          if (owner == _owner) return;
          _owner = owner;
          setState(() {
            _favoriteLocationIds = {};
            _favoriteProcedureIds = {};
            _busy = false;
            _isLoading = true;
            _error = null;
          });
          _loadFavorites();
        },
        onError: (Object _) {
          if (!mounted) return;
          _loadVersion++;
          setState(() {
            _favoriteLocationIds = {};
            _favoriteProcedureIds = {};
            _isLoading = false;
            _error = 'Your account could not be refreshed. Check your connection and retry.';
          });
        },
      );
    }
    _loadFavorites();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_busy) _loadFavorites();
  }

  // ============================================================
  // LOAD FAVORITES
  // ============================================================

  Future<void> _loadFavorites() async {
    if (!mounted) return;
    final version = ++_loadVersion;
    final owner = BackendService.currentUser?.id;
    if (!_signedIn) {
      setState(() {
        _favoriteLocationIds = {};
        _favoriteProcedureIds = {};
        _isLoading = false;
        _error = null;
      });
      return;
    }
    try {
      final locationFavorites = await FavoritesService.getLocationFavorites();
      final procedureFavorites = await FavoritesService.getProcedureFavorites();
      if (mounted &&
          version == _loadVersion &&
          owner == BackendService.currentUser?.id) {
        setState(() {
          _favoriteLocationIds = locationFavorites;
          _favoriteProcedureIds = procedureFavorites;
          _error = null;
        });
      }
    } catch (_) {
      if (mounted &&
          version == _loadVersion &&
          owner == BackendService.currentUser?.id) {
        setState(
          () => _error = 'Favorites could not be loaded. Please try again.',
        );
      }
    } finally {
      if (mounted && version == _loadVersion) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ============================================================
  // FAVORITE LOCATIONS
  // ============================================================

  List<LocationModel> get _favoriteLocations {
    return SampleDataService.locations
        .where((location) => _favoriteLocationIds.contains(location.id))
        .toList();
  }

  // ============================================================
  // FAVORITE PROCEDURES
  // ============================================================

  List<ProcedureModel> get _favoriteProcedures {
    return SampleDataService.procedures
        .where((procedure) => _favoriteProcedureIds.contains(procedure.id))
        .toList();
  }

  // ============================================================
  // REMOVE LOCATION
  // ============================================================

  Future<void> _removeLocation(LocationModel location) async {
    if (_busy) return;
    final owner = BackendService.currentUser?.id;
    setState(() => _busy = true);
    try {
      if (!await confirmFavoriteRemoval(context)) return;
      if (owner == null || owner != BackendService.currentUser?.id) return;
      await FavoritesService.removeLocationFavorite(location.id);
      if (mounted && owner == BackendService.currentUser?.id) {
        setState(() => _favoriteLocationIds.remove(location.id));
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Favorite removed.')));
      }
    } catch (_) {
      if (mounted && owner == BackendService.currentUser?.id) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to remove favorite. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted && owner == BackendService.currentUser?.id) {
        setState(() => _busy = false);
      }
    }
  }

  // ============================================================
  // REMOVE PROCEDURE
  // ============================================================

  Future<void> _removeProcedure(ProcedureModel procedure) async {
    if (_busy) return;
    final owner = BackendService.currentUser?.id;
    setState(() => _busy = true);
    try {
      if (!await confirmFavoriteRemoval(context)) return;
      if (owner == null || owner != BackendService.currentUser?.id) return;
      await FavoritesService.removeProcedureFavorite(procedure.id);
      if (mounted && owner == BackendService.currentUser?.id) {
        setState(() => _favoriteProcedureIds.remove(procedure.id));
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Favorite removed.')));
      }
    } catch (_) {
      if (mounted && owner == BackendService.currentUser?.id) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to remove favorite. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted && owner == BackendService.currentUser?.id) {
        setState(() => _busy = false);
      }
    }
  }

  // ============================================================
  // OPEN LOCATION
  // ============================================================

  void _openLocation(LocationModel location) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return LocationDetailScreen(location: location);
        },
      ),
    ).then((_) {
      _loadFavorites();
    });
  }

  // ============================================================
  // OPEN PROCEDURE
  // ============================================================

  void _openProcedure(ProcedureModel procedure) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return ProcedureDetailScreen(procedure: procedure);
        },
      ),
    ).then((_) {
      _loadFavorites();
    });
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final locations = _favoriteLocations;
    final procedures = _favoriteProcedures;

    final hasFavorites = locations.isNotEmpty || procedures.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,

      // ==========================================================
      // APP BAR WITH BACK BUTTON
      // ==========================================================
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

        actions: [
          if (_signedIn)
            IconButton(
              tooltip: 'Refresh saved records',
              icon: const Icon(Icons.refresh),
              onPressed: _isLoading || _busy ? null : _loadFavorites,
            ),
          IconButton(
            tooltip: 'Personal notes',
            icon: const Icon(Icons.edit_note),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const PersonalNotesScreen(),
              ),
            ),
          ),
        ],
        title: const Text(
          'Favorites',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      body: !_signedIn
          ? GuestAccountPrompt(
              feature: 'favorites',
              onAccountChanged: _loadFavorites,
            )
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!),
                  TextButton(
                    onPressed: _loadFavorites,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : !hasFavorites
          ? const _EmptyFavorites()
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _loadFavorites,
              child: ResponsiveContent(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ==================================================
                      // HEADER
                      // ==================================================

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
                              Icons.star_rounded,
                              color: Colors.white,
                              size: 25,
                            ),
                          ),

                          const SizedBox(width: 12),

                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your Favorites',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Your saved campus resources',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Total count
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
                              '${locations.length + procedures.length}',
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

                      // ==================================================
                      // INTRO CARD
                      // ==================================================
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
                              width: 45,
                              height: 45,
                              decoration: BoxDecoration(
                                color: AppColors.accent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.bookmark_rounded,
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
                                    'Your saved resources',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Quickly access the locations and procedures you use most often.',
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

                      const SizedBox(height: 28),

                      // ==================================================
                      // LOCATIONS
                      // ==================================================
                      if (locations.isNotEmpty) ...[
                        const _SectionHeader(
                          icon: Icons.location_on_outlined,
                          title: 'Saved Locations',
                        ),

                        const SizedBox(height: 12),

                        ...locations.map((location) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _FavoriteLocationCard(
                              location: location,
                              onTap: () {
                                _openLocation(location);
                              },
                              onRemove: () {
                                _removeLocation(location);
                              },
                            ),
                          );
                        }),
                      ],

                      // ==================================================
                      // PROCEDURES
                      // ==================================================
                      if (procedures.isNotEmpty) ...[
                        const SizedBox(height: 12),

                        const _SectionHeader(
                          icon: Icons.assignment_outlined,
                          title: 'Saved Procedures',
                        ),

                        const SizedBox(height: 12),

                        ...procedures.map((procedure) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _FavoriteProcedureCard(
                              procedure: procedure,
                              onTap: () {
                                _openProcedure(procedure);
                              },
                              onRemove: () {
                                _removeProcedure(procedure);
                              },
                            ),
                          );
                        }),
                      ],

                      const SizedBox(height: 8),

                      // ==================================================
                      // TIP
                      // ==================================================
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.mintLight,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.lightbulb_outline_rounded,
                              color: AppColors.primary,
                              size: 21,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Tip: Tap the star icon on a location or procedure to save it here for quick access.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

// ============================================================
// SECTION HEADER
// ============================================================

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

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
// LOCATION FAVORITE CARD
// ============================================================

class _FavoriteLocationCard extends StatelessWidget {
  final LocationModel location;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _FavoriteLocationCard({
    required this.location,
    required this.onTap,
    required this.onRemove,
  });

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
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      '${location.building} • Room ${location.room}',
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

              IconButton(
                onPressed: onRemove,
                tooltip: 'Remove from favorites',
                icon: const Icon(
                  Icons.star_rounded,
                  color: AppColors.accent,
                  size: 25,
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
// PROCEDURE FAVORITE CARD
// ============================================================

class _FavoriteProcedureCard extends StatelessWidget {
  final ProcedureModel procedure;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _FavoriteProcedureCard({
    required this.procedure,
    required this.onTap,
    required this.onRemove,
  });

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
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.assignment_rounded,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),

              const SizedBox(width: 13),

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

              IconButton(
                onPressed: onRemove,
                tooltip: 'Remove from favorites',
                icon: const Icon(
                  Icons.star_rounded,
                  color: AppColors.accent,
                  size: 25,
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
// EMPTY FAVORITES
// ============================================================

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return ResponsiveContent(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        child: Column(
          children: [
            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: AppColors.mint,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.star_border_rounded,
                      size: 42,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'No Favorites Yet',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 9),

                  const Text(
                    'Save useful locations and procedures by tapping the star icon. They will appear here for quick access.',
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
          ],
        ),
      ),
    );
  }
}
