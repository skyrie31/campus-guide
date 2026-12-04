import 'package:flutter/material.dart';

import '../services/shared_campus_data.dart';

class CampusSourceNote extends StatelessWidget {
  final String contentId;
  const CampusSourceNote({super.key, required this.contentId});
  @override
  Widget build(BuildContext context) {
    final d = SharedCampusData.details(contentId),
        sources = SharedCampusData.knowledge['sources'] ?? {};
    final labels = [
      for (final id in d['sourceIds'] ?? ['project'])
        if (sources[id] != null) sources[id]['title'],
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        '${labels.isEmpty ? 'Preserved project guide' : labels}${d['verifiedOn'] != null ? ' · Reviewed ${d['verifiedOn']}' : ''}\n${d['reviewNote'] ?? 'Confirm changing details with the responsible campus office.'}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
