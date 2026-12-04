import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'backend_service.dart';

class FavoritesService {
  static const _locationKey = 'campusguide_location_favorites';
  static const _procedureKey = 'campusguide_procedure_favorites';
  static Future<void> _pending = Future.value();

  // Serialize read-modify-write operations to prevent lost device favorites.
  static Future<void> _serialize(Future<void> Function() operation) {
    final result = _pending.then((_) => operation());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  static Future<Set<String>> _read(String key, String kind) async {
    if (BackendService.configured) {
      final user = BackendService.client.auth.currentUser;
      if (user == null) return {};
      final rows = await BackendService.client
          .from('favorites')
          .select('content_id,campus_content!inner(kind)')
          .eq('user_id', user.id)
          .eq('campus_content.kind', kind);
      return rows.map((row) => row['content_id'] as String).toSet();
    }
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(key) ?? []).toSet();
  }

  static Future<void> _write(String key, String kind, String id, bool? add) =>
      _serialize(() async {
        if (BackendService.configured) {
          final user = BackendService.requireUser();
          final shouldAdd = add ?? !(await _read(key, kind)).contains(id);
          if (shouldAdd) {
            try {
              await BackendService.client.from('favorites').insert({
                'user_id': user,
                'content_id': id,
              });
            } on PostgrestException catch (e) {
              if (e.code != '23505') rethrow;
            }
          } else {
            await BackendService.client
                .from('favorites')
                .delete()
                .eq('user_id', user)
                .eq('content_id', id);
          }
          return;
        }
        final prefs = await SharedPreferences.getInstance();
        final values = (prefs.getStringList(key) ?? []).toSet();
        final shouldAdd = add ?? !values.contains(id);
        if (shouldAdd) {
          values.add(id);
        } else {
          values.remove(id);
        }
        final saved = await prefs.setStringList(key, values.toList());
        if (!saved) {
          throw StateError('Favorites could not be saved on this device.');
        }
      });

  static Future<Set<String>> getLocationFavorites() =>
      _read(_locationKey, 'location');
  static Future<Set<String>> getProcedureFavorites() =>
      _read(_procedureKey, 'procedure');
  static Future<bool> isLocationFavorite(String id) async =>
      (await getLocationFavorites()).contains(id);
  static Future<bool> isProcedureFavorite(String id) async =>
      (await getProcedureFavorites()).contains(id);
  static Future<void> addLocationFavorite(String id) =>
      _write(_locationKey, 'location', id, true);
  static Future<void> addProcedureFavorite(String id) =>
      _write(_procedureKey, 'procedure', id, true);
  static Future<void> removeLocationFavorite(String id) =>
      _write(_locationKey, 'location', id, false);
  static Future<void> removeProcedureFavorite(String id) =>
      _write(_procedureKey, 'procedure', id, false);
  static Future<void> toggleLocationFavorite(String id) =>
      _write(_locationKey, 'location', id, null);
  static Future<void> toggleProcedureFavorite(String id) =>
      _write(_procedureKey, 'procedure', id, null);
  static Future<Set<String>> getFavorites() => getLocationFavorites();
  static Future<bool> isFavorite(String id) => isLocationFavorite(id);
  static Future<void> addFavorite(String id) => addLocationFavorite(id);
  static Future<void> removeFavorite(String id) => removeLocationFavorite(id);
  static Future<void> toggleFavorite(String id) => toggleLocationFavorite(id);
}
