import 'package:flutter/material.dart';

import '../services/backend_service.dart';
import '../services/catalog_state.dart';

import '../services/campus_navigation.dart';
import '../services/sample_data_service.dart';
import '../services/shared_campus_data.dart';
import '../widgets/authenticated_content.dart';
import '../widgets/campus_ui.dart';
import '../widgets/navigation_map.dart';
import 'full_screen_map_screen.dart';
import 'location_detail_screen.dart';

class DirectionsScreen extends StatefulWidget {
  final String destinationId, startId;
  const DirectionsScreen({
    super.key,
    this.destinationId = '',
    this.startId = '',
  });
  @override
  State<DirectionsScreen> createState() => _DirectionsScreenState();
}

class _DirectionsScreenState extends State<DirectionsScreen> {
  late String from = widget.startId, to = widget.destinationId;
  CampusRoute? route;
  bool refreshing = false;
  int request = 0, mapRevision = 0;
  bool get canRoute => from.isNotEmpty && to.isNotEmpty && from != to;
  @override
  void initState() {
    super.initState();
    bool known(String id) =>
        id == 'REF' || SampleDataService.locations.any((x) => x.id == id);
    if (!known(from)) from = '';
    if (!known(to) || from == to) to = '';
  }

  void invalidateRoute() {
    request++;
    refreshing = false;
    route = null;
  }

  Future<void> refreshRoute() async {
    if (refreshing || !canRoute) return;
    final owner = BackendService.requireUser();
    final version = ++request;
    setState(() {
      refreshing = true;
      route = null;
    });
    await CatalogState.refreshNavigation();
    if (!mounted ||
        version != request ||
        owner != BackendService.currentUser?.id) {
      return;
    }
    setState(() {
      refreshing = false;
      getRoute();
    });
  }

  void getRoute() {
    final location = SampleDataService.locations
        .where((x) => x.id == to)
        .firstOrNull;
    route = CampusNavigation.route(
      from,
      to,
      to == 'REF'
          ? 'Printed YOU ARE HERE reference'
          : location?.name ?? 'your destination',
    );
  }

  @override
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) {
      final locations = SampleDataService.locations;
      final destination = locations.where((x) => x.id == to).firstOrNull;
      return Scaffold(
        appBar: AppBar(title: const Text('Walking directions')),
        body: CampusPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageIntro(
                eyebrow: 'Find your way',
                title: 'A way to get there.',
                description: 'Choose a mapped starting reference and destination. This is not live GPS.',
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                key: ValueKey('start-$from'),
                initialValue: from.isEmpty ? null : from,
                hint: const Text('Select starting location'),
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Starting location',
                ),
                items: [
                  DropdownMenuItem(
                    value: 'REF',
                    enabled: to != 'REF',
                    child: const Text('Printed YOU ARE HERE reference'),
                  ),
                  for (final x in locations)
                    DropdownMenuItem(
                      value: x.id,
                      enabled: x.id != to,
                      child: Text(x.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) => setState(() {
                  if (value == null || value == to) return;
                  from = value;
                  invalidateRoute();
                }),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  tooltip: 'Swap start and destination',
                  onPressed: !canRoute
                      ? null
                      : () => setState(() {
                          final previous = from;
                          from = to;
                          to = previous;
                          invalidateRoute();
                        }),
                  icon: const Icon(Icons.swap_vert),
                ),
              ),
              DropdownButtonFormField<String>(
                key: ValueKey('destination-$to'),
                initialValue: to.isEmpty ? null : to,
                hint: const Text('Select destination'),
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Destination'),
                items: [
                  DropdownMenuItem(
                    value: 'REF',
                    enabled: from != 'REF',
                    child: const Text('Printed YOU ARE HERE reference'),
                  ),
                  for (final x in locations)
                    DropdownMenuItem(
                      value: x.id,
                      enabled: x.id != from,
                      child: Text(x.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) => setState(() {
                  if (value == null || value == from) return;
                  to = value;
                  invalidateRoute();
                }),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: refreshing || !canRoute ? null : refreshRoute,
                    icon: const Icon(Icons.directions_walk),
                    label: Text(
                      refreshing ? 'Refreshing paths…' : 'Get Directions',
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => setState(() {
                      from = '';
                      to = '';
                      invalidateRoute();
                      mapRevision++;
                    }),
                    child: const Text('Clear Route'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              CampusSurface(
                padding: EdgeInsets.zero,
                child: NavigationMap(
                  key: ValueKey('$mapRevision:$from:$to:${route?.status}'),
                  route: route,
                  selectedId: to.isEmpty ? null : to,
                ),
              ),
              TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => FullScreenMapScreen(
                      route: route,
                      selectedId: to.isEmpty ? null : to,
                    ),
                  ),
                ),
                icon: const Icon(Icons.fullscreen),
                label: const Text('Full-screen map'),
              ),
              const CampusNotice(
                '$guidanceLabel Check signs and current access. Path-side references do not certify entrances, accessibility, distance or walking time.',
              ),
              if (route != null) ...[
                const SizedBox(height: 20),
                if (route!.status != 'available')
                  CampusNotice(route!.message)
                else ...[
                  const SectionHeading('Step-by-step walking guide'),
                  for (final step in route!.steps)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 16,
                            child: Text(
                              '${step.number}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Text(step.text)),
                        ],
                      ),
                    ),
                ],
              ],
              if (destination != null) ...[
                const SectionHeading('Destination'),
                ResourceList(
                  children: [
                    ResourceTile(
                      title: destination.name,
                      subtitle: destination.building,
                      icon: Icons.location_on_outlined,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              LocationDetailScreen(location: destination),
                        ),
                      ),
                    ),
                  ],
                ),
                if (!SharedCampusData.canSave(to))
                  const CampusNotice(
                    'Saving this newly reviewed entry becomes available after the shared catalog is published.',
                  ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
