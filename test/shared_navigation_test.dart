import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:campus_guide/services/campus_navigation.dart';
import 'package:campus_guide/services/shared_campus_data.dart';
import 'package:campus_guide/services/sample_data_service.dart';
import 'package:campus_guide/services/campus_assistant.dart';

void main() {
  Map<String, dynamic> graphData() =>
      jsonDecode(File('shared/campus-navigation.json').readAsStringSync());
  setUp(() {
    SharedCampusData.knowledge = jsonDecode(
      File('shared/campus-knowledge.json').readAsStringSync(),
    );
    SampleDataService.replaceRemote(
      List<Map<String, dynamic>>.from(
        jsonDecode(File('next-app/src/data/catalog.json').readAsStringSync()),
      ),
    );
    CampusNavigation.current = CampusGraph(graphData());
  });
  test(
    'same bundle preserves originals and expands all four public content kinds',
    () {
      expect(SampleDataService.locations.length, 65);
      expect(SampleDataService.faqs.length, 60);
      expect(SampleDataService.procedures.length, 6);
      expect(SampleDataService.schoolInformation.length, 16);
      final originals = List<Map<String, dynamic>>.from(
        jsonDecode(File('next-app/src/data/catalog.json').readAsStringSync()),
      );
      for (final row in originals) {
        expect(
          SharedCampusData.records.firstWhere(
            (r) => r['id'] == row['id'],
          )['body'],
          row['body'],
        );
        expect(SharedCampusData.canSave(row['id']), true);
      }
      expect(SharedCampusData.canSave('LOC006'), false);
      SampleDataService.replaceRemote(SharedCampusData.records.toList());
      expect(SharedCampusData.pendingIds, isEmpty);
    },
  );
  test('Dijkstra/turn instructions match the web route and never claim real measurements', () {
    final graph = CampusNavigation.current!;
    expect(graph.valid, true);
    final route = graph.route('REF', 'LOC002', 'Library / LIRC');
    final reverse = graph.route(
      'LOC002',
      'REF',
      'Printed YOU ARE HERE reference',
    );
    expect(reverse.status, 'available');
    expect(
      reverse.points.map((n) => n.id),
      route.points.reversed.map((n) => n.id),
    );
    expect(route.status, 'available');
    expect(route.points.map((n) => n.id), [
      'REF',
      'REF_SE',
      'REF_LOWER',
      'SCJ',
      'SC_E',
      'BEND',
      'SPINE',
      'SP_S',
      'NAV',
      'LIRC',
    ]);
    expect(route.steps.first.text, contains('southeast'));
    expect(route.steps.any((s) => s.action == 'left'), true);
    expect(route.steps.any((s) => s.action == 'right'), true);
    expect(
      route.steps.map((s) => s.text).join(' '),
      isNot(matches(RegExp(r'\b(minutes|meters|metres|accessible)\b'))),
    );
    expect(
      CampusGraph.turn(
        const MapPoint(.2, .5),
        const MapPoint(.5, .5),
        const MapPoint(.5, .8),
      ),
      'right',
    );
    expect(
      CampusGraph.turn(
        const MapPoint(.8, .5),
        const MapPoint(.5, .5),
        const MapPoint(.5, .8),
      ),
      'left',
    );
    for (final a in graph.destinations.keys) {
      for (final b in graph.destinations.keys) {
        expect(
          graph.route(a, b, b).status,
          a == b || graph.destinations[a] == graph.destinations[b]
              ? 'same-reference'
              : 'available',
        );
      }
    }
  });
  test(
    'closures restrictions missing routes and building crossings fail safely',
    () {
      for (final change in [
        {'enabled': false},
        {'status': 'closed'},
        {'restriction': 'Synthetic closure'},
      ]) {
        final data = graphData();
        for (final edge in data['edges'] as List) {
          if (edge['from'] == 'REF' || edge['to'] == 'REF') {
            edge.addAll(change);
          }
        }
        expect(
          CampusGraph(data).route('REF', 'LOC002', 'Library').status,
          'unavailable',
        );
      }
      final data = graphData();
      data['edges'].add({
        'id': 'unsafe-shortcut',
        'from': 'ADM',
        'to': 'LIRC',
        'enabled': true,
        'status': 'map-reviewed',
        'bidirectional': true,
      });
      expect(CampusGraph(data).valid, false);
      expect(
        CampusNavigation.route('REF', 'unknown', 'unknown').message,
        unavailableDirections,
      );
      expect(
        CampusNavigation.route('LOC001', 'LOC003', 'Accounting').status,
        'same-reference',
      );
    },
  );
  test('Ask Campus handles shared phrases context requirements ambiguity and unsupported topics', () {
    for (final q in [
      'Where is the library?',
      'Asa dapit ang library?',
      'Saan ang library?',
      'Where is the libray?',
    ]) {
      expect(CampusAssistant.answer(q).locationId, 'LOC002', reason: q);
    }
    expect(
      CampusAssistant.answer('How do I get to the library?').route?.status,
      'available',
    );
    final first = CampusAssistant.answer('Where is the library?');
    expect(
      CampusAssistant.answer('How do I get there?', previous: first).locationId,
      'LOC002',
    );
    expect(
      CampusAssistant.answer('What are the requirements for student ID?')
          .record?['id'],
      'PROC002',
    );
    expect(
      CampusAssistant.answer('Where is IAAS?').candidates.length,
      greaterThan(1),
    );
    for (final q in [
      'id xyzzy quantum',
      'Where is the moon?',
      'bridge',
      'reg',
      'football betting',
    ]) {
      expect(CampusAssistant.answer(q).record, isNull, reason: q);
    }
  });
}
