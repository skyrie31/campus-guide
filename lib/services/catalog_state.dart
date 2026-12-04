import 'package:flutter/foundation.dart';

import 'backend_service.dart';
import 'sample_data_service.dart';
import 'campus_navigation.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

class CatalogState {
  static final unavailable = ValueNotifier<bool>(false);

  static Future<void> load() async {
    if (!BackendService.configured) return;
    try {
      final rows = await BackendService.client
          .from('campus_content')
          .select()
          .order('id', ascending: true)
          .timeout(const Duration(seconds: 15));
      SampleDataService.replaceRemote(rows);
      await _loadNavigation();
      unavailable.value = false;
    } catch (_) {
      CampusNavigation.current = null;
      unavailable.value = true;
    }
  }

  static Future<void> refreshNavigation() async {
    if (BackendService.configured) await _loadNavigation();
  }

  static Future<void> _loadNavigation() async {
    final bundled = CampusNavigation.bundled;
    if (bundled == null) return;
    try {
      Future<List<Map<String, dynamic>>?> read(String table) async {
        try {
          return await BackendService.client
              .from(table)
              .select()
              .eq('map_id', bundled.data['id']);
        } on PostgrestException catch (e) {
          if (['PGRST205', '42P01'].contains(e.code)) return null;
          rethrow;
        }
      }

      final fetched = await Future.wait(
        [
          'campus_nav_nodes',
          'campus_nav_edges',
          'campus_location_navigation',
        ].map(read),
      ).timeout(const Duration(seconds: 15));
      if (fetched.every((rows) => rows == null)) {
        CampusNavigation.current = bundled;
        return;
      }
      if (fetched.any((rows) => rows == null)) {
        CampusNavigation.current = null;
        return;
      }
      final values = fetched.map((rows) => rows!).toList();
      if (values[0].any((n) => n['map_sha'] != bundled.data['map']['sha256'])) {
        CampusNavigation.current = null;
        return;
      }
      final graph = CampusGraph({
        ...bundled.data,
        'nodes': values[0],
        'edges': [
          for (final e in values[1])
            {...e, 'from': e['from_id'], 'to': e['to_id']},
        ],
        'destinations': {
          for (final x in values[2].where((x) => x['node_id'] != null))
            x['content_id']: x['node_id'],
        },
        'markers': {
          for (final x in values[2])
            x['content_id']: {
              'x': num.parse(x['position_x'].toString()),
              'y': num.parse(x['position_y'].toString()),
            },
        },
      });
      CampusNavigation.current = graph.valid ? graph : null;
    } catch (_) {
      CampusNavigation.current = null;
    }
  }
}
