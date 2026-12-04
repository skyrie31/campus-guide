import '../widgets/authenticated_content.dart';
import '../widgets/campus_ui.dart';
import 'campus_screen.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../models/location_model.dart';
import '../models/procedure_model.dart';
import '../services/favorites_service.dart';
import '../services/sample_data_service.dart';
import '../services/backend_service.dart';
import '../widgets/favorite_removal_dialog.dart';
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
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) => Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        actions: [
          IconButton(
            tooltip: 'Refresh saved records',
            onPressed: _isLoading || _busy ? null : _loadFavorites,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Personal notes',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const PersonalNotesScreen(),
              ),
            ),
            icon: const Icon(Icons.edit_note_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadFavorites,
        child: CampusPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageIntro(
                eyebrow: 'Your collection',
                title: 'Saved for later.',
                description:
                    'The places and procedures you want to keep close.',
              ),
              const SizedBox(height: 12),
              Text(
                'Refresh to see changes from your other device.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (_error != null)
                CampusStateView(
                  icon: Icons.cloud_off_outlined,
                  title: 'Unable to load favorites',
                  message: _error!,
                  error: true,
                  onAction: _loadFavorites,
                )
              else if (_isLoading)
                const CampusLoading(label: 'Loading your saved records...')
              else if (_favoriteLocations.isEmpty &&
                  _favoriteProcedures.isEmpty)
                CampusStateView(
                  icon: Icons.star_outline_rounded,
                  title: 'No favorites yet',
                  message: 'Save a campus location or procedure using its star. Add personal notes to remember the details.',
                  actionLabel: 'Explore campus',
                  onAction: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('Campus')),
                        body: const CampusScreen(),
                      ),
                    ),
                  ),
                )
              else ...[
                if (_favoriteLocations.isNotEmpty) ...[
                  const SectionHeading('Saved locations'),
                  ResourceList(
                    children: [
                      for (final l in _favoriteLocations)
                        ResourceTile(
                          title: l.name,
                          subtitle: '${l.building} - ${l.room}',
                          icon: Icons.location_on_outlined,
                          onTap: () => _openLocation(l),
                          trailing: IconButton(
                            tooltip: 'Remove from favorites',
                            onPressed: _busy ? null : () => _removeLocation(l),
                            icon: const Icon(Icons.star_rounded),
                          ),
                        ),
                    ],
                  ),
                ],
                if (_favoriteProcedures.isNotEmpty) ...[
                  const SectionHeading('Saved procedures'),
                  ResourceList(
                    children: [
                      for (final p in _favoriteProcedures)
                        ResourceTile(
                          title: p.title,
                          subtitle: p.office,
                          icon: Icons.assignment_outlined,
                          onTap: () => _openProcedure(p),
                          trailing: IconButton(
                            tooltip: 'Remove from favorites',
                            onPressed: _busy ? null : () => _removeProcedure(p),
                            icon: const Icon(Icons.star_rounded),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
