import 'dart:convert';

import 'package:flutter/services.dart';

import 'sample_data_service.dart';
import 'shared_campus_data.dart';
import 'campus_navigation.dart';

class SharedCampusAssets {
  static Future<void>? _loading;
  static Future<void> load() => _loading ??= _load().onError((error, stack) {
    _loading = null;
    Error.throwWithStackTrace(error!, stack);
  });
  static Future<void> _load() async {
    final values = await Future.wait([
      rootBundle.loadString('shared/campus-knowledge.json'),
      rootBundle.loadString('shared/campus-navigation.json'),
      rootBundle.loadString('next-app/src/data/catalog.json'),
    ]);
    SharedCampusData.knowledge = jsonDecode(values[0]);
    CampusNavigation.bundled = CampusGraph(jsonDecode(values[1]));
    CampusNavigation.current = CampusNavigation.bundled;
    SampleDataService.replaceRemote(
      List<Map<String, dynamic>>.from(jsonDecode(values[2])),
    );
  }
}
