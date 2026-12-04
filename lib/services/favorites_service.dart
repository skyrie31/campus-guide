import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'backend_service.dart';
import 'shared_campus_data.dart';

class FavoritesService {
  static final _reads = <String, Future<Set<String>>>{};
  static Future<Set<String>> _read(String kind) async {
    final key = '${BackendService.requireUser()}:$kind';
    return _reads.putIfAbsent(
      key,
      () => _fetch(kind).whenComplete(() {
        _reads.remove(key);
      }),
    );
  }

  static Future<void> _pending = Future.value();
  static Future<void> _serialize(Future<void> Function() operation) {
    final result = _pending.then((_) => operation());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  static Future<Set<String>> _fetch(String kind) async {
    final user = BackendService.requireUser();
    final rows = await BackendService.client
        .from('favorites')
        .select('content_id,campus_content!inner(kind)')
        .eq('user_id', user)
        .eq('campus_content.kind', kind);
    return rows.map((row) => row['content_id'] as String).toSet();
  }

  static Future<void> _write(String kind, String id, bool? add) async {
    if (add != false && !SharedCampusData.canSave(id)) {
      throw StateError(
        'This reviewed entry is not yet published to the shared catalog.',
      );
    }
    final user = BackendService.requireUser();
    await _serialize(() async {
      if (BackendService.requireUser() != user) {
        throw StateError('Account changed. Please retry.');
      }
      final shouldAdd = add ?? !(await _read(kind)).contains(id);
      if (BackendService.requireUser() != user) {
        throw StateError('Account changed. Please retry.');
      }
      if (shouldAdd) {
        try {
          await BackendService.client.from('favorites').insert({
            'user_id': user,
            'content_id': id,
          });
        } on PostgrestException catch (error) {
          if (error.code != '23505') rethrow;
        }
      } else {
        await BackendService.client
            .from('favorites')
            .delete()
            .eq('user_id', user)
            .eq('content_id', id);
      }
    });
  }

  static Future<Set<String>> getLocationFavorites() => _read('location');
  static Future<Set<String>> getProcedureFavorites() => _read('procedure');
  static Future<bool> isLocationFavorite(String id) async =>
      (await getLocationFavorites()).contains(id);
  static Future<bool> isProcedureFavorite(String id) async =>
      (await getProcedureFavorites()).contains(id);
  static Future<void> addLocationFavorite(String id) =>
      _write('location', id, true);
  static Future<void> addProcedureFavorite(String id) =>
      _write('procedure', id, true);
  static Future<void> removeLocationFavorite(String id) =>
      _write('location', id, false);
  static Future<void> removeProcedureFavorite(String id) =>
      _write('procedure', id, false);
  static Future<void> toggleLocationFavorite(String id) =>
      _write('location', id, null);
  static Future<void> toggleProcedureFavorite(String id) =>
      _write('procedure', id, null);
  static Future<Set<String>> getFavorites() => getLocationFavorites();
  static Future<bool> isFavorite(String id) => isLocationFavorite(id);
  static Future<void> addFavorite(String id) => addLocationFavorite(id);
  static Future<void> removeFavorite(String id) => removeLocationFavorite(id);
  static Future<void> toggleFavorite(String id) => toggleLocationFavorite(id);
}
