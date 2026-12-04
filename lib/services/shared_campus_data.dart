/// Canonical reviewed content shared with Next.js and the migration exporter.
/// No network, authentication or filesystem access belongs in this model.
class SharedCampusData {
  static Map<String, dynamic> knowledge = {};
  static List<Map<String, dynamic>> records = [];
  static Set<String> pendingIds = {};
  static Map<String, dynamic> details(String id) => Map<String, dynamic>.from(
    records.where((r) => r['id'] == id).firstOrNull?['details'] ?? {},
  );
  static bool canSave(String id) => !pendingIds.contains(id);
  static List<Map<String, dynamic>> merge(List<Map<String, dynamic>> hosted) {
    if (knowledge.isEmpty) return hosted;
    final enrichments = Map<String, dynamic>.from(
      knowledge['enrichments'] ?? {},
    );
    final ids = hosted.map((r) => r['id']).toSet();
    final additions = List<Map<String, dynamic>>.from(knowledge['records']);
    pendingIds = additions
        .where((r) => !ids.contains(r['id']))
        .map((r) => r['id'] as String)
        .toSet();
    records = [
      for (final r in hosted)
        {
          ...r,
          'details': {
            ...Map<String, dynamic>.from(enrichments[r['id']] ?? {}),
            ...Map<String, dynamic>.from(r['details']),
          },
        },
      ...additions.where((r) => !ids.contains(r['id'])),
    ];
    return records;
  }
}
