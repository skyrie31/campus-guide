import 'package:flutter/foundation.dart';

import 'backend_service.dart';
import 'sample_data_service.dart';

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
      unavailable.value = false;
    } catch (_) {
      unavailable.value = true;
    }
  }
}
