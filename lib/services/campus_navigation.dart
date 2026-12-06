import 'dart:math' as math;

const guidanceLabel = 'Map-based guidance — physical verification pending.';
const unavailableDirections =
    'Walking directions are not yet available for this location. You can view its position on the campus map.';

class MapPoint {
  final double x, y;
  const MapPoint(this.x, this.y);
  factory MapPoint.json(Map<String, dynamic> value) =>
      MapPoint((value['x'] as num).toDouble(), (value['y'] as num).toDouble());
}

class PathNode extends MapPoint {
  final String id, landmark;
  final bool enabled;
  PathNode(Map<String, dynamic> value)
    : id = value['id'],
      landmark = value['landmark'],
      enabled = value['enabled'] == true,
      super((value['x'] as num).toDouble(), (value['y'] as num).toDouble());
}

class WalkingStep {
  final int number, startIndex, endIndex;
  final String action, text;
  const WalkingStep(
    this.number,
    this.action,
    this.text,
    this.startIndex,
    this.endIndex,
  );
}

class CampusRoute {
  final String status, from, to, message;
  final List<PathNode> points;
  final List<WalkingStep> steps;
  const CampusRoute(
    this.status,
    this.from,
    this.to,
    this.message,
    this.points,
    this.steps,
  );
}

class CampusNavigation {
  static CampusGraph? bundled, current;
  static CampusRoute route(String from, String to, String title) =>
      current?.route(from, to, title) ??
      CampusRoute('unavailable', from, to, unavailableDirections, [], []);
}

class CampusGraph {
  final Map<String, dynamic> data;
  late final nodes = List<Map<String, dynamic>>.from(data['nodes'])
      .map(PathNode.new)
      .toList();
  late final edges = List<Map<String, dynamic>>.from(data['edges']);
  late final destinations = Map<String, String>.from(data['destinations']);
  late final markers = Map<String, dynamic>.from(data['markers']).map(
    (key, value) =>
        MapEntry(key, MapPoint.json(Map<String, dynamic>.from(value))),
  );
  CampusGraph(this.data);
  bool get valid {
    final ids = nodes.map((n) => n.id).toSet();
    if (ids.length != nodes.length ||
        !ids.contains(data['defaultStart']) ||
        data['map']['width'] != 1024 ||
        data['map']['height'] != 589) {
      return false;
    }
    if (nodes.any(
      (n) =>
          !n.x.isFinite ||
          !n.y.isFinite ||
          n.x < 0 ||
          n.x > 1 ||
          n.y < 0 ||
          n.y > 1,
    )) {
      return false;
    }
    if (destinations.values.any((id) => !ids.contains(id)) ||
        edges.map((e) => e['id']).toSet().length != edges.length) {
      return false;
    }
    for (final e in edges) {
      if (!ids.contains(e['from']) ||
          !ids.contains(e['to']) ||
          e['from'] == e['to']) {
        return false;
      }
      final a = nodes.firstWhere((n) => n.id == e['from']),
          b = nodes.firstWhere((n) => n.id == e['to']);
      if (a.x == b.x && a.y == b.y) return false;
      if (e['enabled'] == true && _crossesExcluded(a, b)) return false;
    }
    return markers.values.every(
      (p) =>
          p.x.isFinite &&
          p.y.isFinite &&
          p.x >= 0 &&
          p.x <= 1 &&
          p.y >= 0 &&
          p.y <= 1,
    );
  }

  bool _crossesExcluded(MapPoint a, MapPoint b) {
    for (final area in data['noRouteAreas'] ?? []) {
      final polygon = List<Map<String, dynamic>>.from(area['points'])
          .map(MapPoint.json)
          .toList();
      bool inside(MapPoint p) {
        bool yes = false;
        for (int i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
          final u = polygon[i], v = polygon[j];
          if ((u.y > p.y) != (v.y > p.y) &&
              p.x < (v.x - u.x) * (p.y - u.y) / (v.y - u.y) + u.x) {
            yes = !yes;
          }
        }
        return yes;
      }

      final count =
          (math.sqrt(
                    math.pow((a.x - b.x) * 1024, 2) +
                        math.pow((a.y - b.y) * 589, 2),
                  ) *
                  2)
              .ceil();
      for (int i = 0; i <= count; i++) {
        if (inside(
          MapPoint(
            a.x + (b.x - a.x) * i / count,
            a.y + (b.y - a.y) * i / count,
          ),
        )) {
          return true;
        }
      }
    }
    return false;
  }

  static String turn(MapPoint a, MapPoint b, MapPoint c) {
    final x = (b.x - a.x) * 1024,
        y = (b.y - a.y) * 589,
        u = (c.x - b.x) * 1024,
        v = (c.y - b.y) * 589;
    final angle = math.atan2(x * v - y * u, x * u + y * v) * 180 / math.pi;
    if (angle.abs() >= 155) return 'around';
    if (angle.abs() < 25) return 'straight';
    return angle > 0 ? 'right' : 'left';
  }

  CampusRoute route(String from, String to, String title) {
    CampusRoute unavailable() =>
        CampusRoute('unavailable', from, to, unavailableDirections, [], []);
    if (!valid) return unavailable();
    final first =
            destinations[from] ?? (from == data['defaultStart'] ? from : null),
        last = destinations[to] ?? (to == data['defaultStart'] ? to : null);
    final active = {for (final n in nodes.where((n) => n.enabled)) n.id: n};
    if (first == null ||
        last == null ||
        !active.containsKey(first) ||
        !active.containsKey(last)) {
      return unavailable();
    }
    if (first == last) {
      return CampusRoute(
        'same-reference',
        from,
        to,
        'These destinations share the same mapped building reference. Ask campus staff for the individual office; indoor directions are not verified.',
        [active[first]!],
        [],
      );
    }
    final adjacency = <String, List<({String id, double cost})>>{};
    for (final e in edges) {
      if (e['enabled'] != true ||
          !['map-reviewed', 'walkthrough-confirmed'].contains(e['status']) ||
          (e['restriction'] ?? '').toString().isNotEmpty ||
          !active.containsKey(e['from']) ||
          !active.containsKey(e['to'])) {
        continue;
      }
      final a = active[e['from']]!, b = active[e['to']]!;
      final cost = math.sqrt(
        math.pow((b.x - a.x) * 1024, 2) + math.pow((b.y - a.y) * 589, 2),
      );
      (adjacency[e['from']] ??= []).add((id: e['to'], cost: cost));
      if (e['bidirectional'] == true) {
        (adjacency[e['to']] ??= []).add((id: e['from'], cost: cost));
      }
    }
    final distances = <String, double>{first: 0},
        previous = <String, String>{},
        todo = active.keys.toSet();
    while (todo.isNotEmpty) {
      final sorted = todo.toList()
        ..sort((a, b) {
          final order = (distances[a] ?? double.infinity).compareTo(
            distances[b] ?? double.infinity,
          );
          return order != 0 ? order : a.compareTo(b);
        });
      final current = sorted.first;
      if (!(distances[current] ?? double.infinity).isFinite) break;
      todo.remove(current);
      if (current == last) break;
      for (final next in adjacency[current] ?? <({String id, double cost})>[]) {
        final distance = distances[current]! + next.cost;
        if (todo.contains(next.id) &&
            distance < (distances[next.id] ?? double.infinity)) {
          distances[next.id] = distance;
          previous[next.id] = current;
        }
      }
    }
    if (!previous.containsKey(last)) return unavailable();
    final path = [last];
    while (path.first != first) {
      final p = previous[path.first];
      if (p == null) return unavailable();
      path.insert(0, p);
    }
    final points = path.map((id) => active[id]!).toList(),
        steps = <WalkingStep>[];
    int start = 0;
    while (start < points.length - 1) {
      int end = start + 1;
      while (end < points.length - 1 &&
          turn(points[end - 1], points[end], points[end + 1]) == 'straight') {
        end++;
      }
      final action = start == 0
          ? 'start'
          : turn(points[start - 1], points[start], points[start + 1]);
      final angle =
          (math.atan2(
                    (points[1].x - points[0].x) * 1024,
                    -(points[1].y - points[0].y) * 589,
                  ) *
                  180 /
                  math.pi +
              360) %
          360;
      final facing = [
        'north',
        'northeast',
        'east',
        'southeast',
        'south',
        'southwest',
        'west',
        'northwest',
      ][(angle / 45).round() % 8];
      final movement = action == 'start'
          ? 'Face $facing and follow the mapped path'
          : action == 'straight'
          ? 'Continue along the mapped path'
          : action == 'around'
          ? 'Turn around on the mapped path'
          : 'Turn $action';
      steps.add(
        WalkingStep(
          steps.length + 1,
          action,
          '$movement toward ${points[end].landmark}.',
          start,
          end,
        ),
      );
      start = end;
    }
    steps.add(
      WalkingStep(
        steps.length + 1,
        'arrive',
        'Stop at the mapped path reference beside $title. Confirm the entrance and current access with campus staff.',
        points.length - 1,
        points.length - 1,
      ),
    );
    return CampusRoute('available', from, to, guidanceLabel, points, steps);
  }
}
